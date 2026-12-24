#!/usr/bin/env python3
"""Tidewell gateway: a small mock server for practising payment API tests.

    python tidewell-mock-server.py            listens on http://127.0.0.1:8085
    python tidewell-mock-server.py --port 9000

Python 3.8 or later, standard library only. Nothing leaves your computer: the
server accepts connections from this machine only, keeps everything in memory
and forgets it when you stop it (Ctrl+C) or call POST /v1/test/reset.

Tidewell Payments and Dunebrook Markets are fictional. No real card, key,
merchant or gateway is involved. The behaviour is described in
tidewell-gateway-openapi.yaml; the guide that uses it is
https://elikalinn.com/guides/api-testing-for-payment-analysts/

Licence: free to use and change, with attribution to elikalinn.com.
"""
import argparse
import base64
import copy
import datetime as dt
import hashlib
import hmac
import json
import os
import re
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlsplit

VERSION = '1.0.0'

# Dummy values, the same as in the Postman environment file.
KEYS = {'test-key-full-0001': 'full', 'test-key-read-0002': 'read'}
WEBHOOK_SECRET = 'ZHVtbXktc2VjcmV0LWZvci10ZXN0cy1vbmx5'     # base64 of "dummy-secret-for-tests-only"
TOLERANCE = 300                                                # seconds a webhook timestamp may differ from the clock

# Payment tokens stand in for cards. The token decides what the "issuer" answers.
TOKENS = {
    'tok_visa_ok': ('visa', '1111', '00'),
    'tok_mastercard_ok': ('mastercard', '4444', '00'),
    'tok_visa_low_funds': ('visa', '1111', '51'),
    'tok_mastercard_do_not_honour': ('mastercard', '4444', '05'),
}
DECIMALS = {'AED': 2, 'SAR': 2, 'QAR': 2, 'USD': 2, 'KWD': 3, 'BHD': 3, 'OMR': 3}
SCENARIOS = ('answer-lost', 'rate-limited', 'slow')

LOCK = threading.RLock()


class State:
    """Everything the sandbox remembers."""

    def __init__(self):
        self.payments = {}       # id -> payment
        self.order = []          # ids in the order of creation
        self.idempotency = {}    # (key name, idempotency key) -> stored answer
        self.messages = []       # webhook messages the gateway would post
        self.clearing = []       # clearing records written so far
        self.cleared = set()     # capture and refund ids already cleared
        self.shops = {'naive': {}, 'safe': {}}
        self.seen = set()        # webhook ids the safe shop has processed
        self.counters = {}

    def next(self, prefix):
        self.counters[prefix] = self.counters.get(prefix, 0) + 1
        return '%s_%06d' % (prefix, self.counters[prefix])


STATE = State()


class Problem(Exception):
    """An error answer in the application/problem+json format (RFC 9457)."""

    def __init__(self, status, code, title, detail='', field=None, headers=None):
        super().__init__(title)
        self.status, self.headers = status, headers or {}
        self.body = {'type': 'about:blank', 'title': title, 'status': status, 'code': code, 'detail': detail}
        if field:
            self.body['field'] = field


def now():
    return dt.datetime.now(dt.timezone.utc)


def iso(moment):
    return moment.strftime('%Y-%m-%dT%H:%M:%SZ')


def major(minor, currency):
    """24500, AED -> '245.00'; 12340, KWD -> '12.340'."""
    d = DECIMALS[currency]
    return '%d.%0*d' % (minor // 10 ** d, d, minor % 10 ** d)


def luhn(body):
    total = 0
    for i, ch in enumerate(reversed(body)):
        n = int(ch) * (2 if i % 2 == 0 else 1)
        total += n - 9 if n > 9 else n
    return str((10 - total % 10) % 10)


def make_rrn(moment, number):
    """Retrieval reference number: last digit of the year, day of the year, hour, six-digit counter."""
    return '%s%03d%02d%06d' % (str(moment.year)[-1], moment.timetuple().tm_yday, moment.hour, number)


def make_arn(moment, number):
    """Acquirer reference number, 23 digits. 999101 is an invented acquirer identifier."""
    body = '7999101%s%03d%011d' % (str(moment.year)[-1], moment.timetuple().tm_yday, number)
    return body + luhn(body)


def sign(message_id, timestamp, body):
    content = ('%s.%s.%s' % (message_id, timestamp, body)).encode('utf-8')
    digest = hmac.new(base64.b64decode(WEBHOOK_SECRET), content, hashlib.sha256).digest()
    return 'v1,' + base64.b64encode(digest).decode('ascii')


# ------------------------------------------------------------------ gateway

def check_fields(data, required, optional):
    if not isinstance(data, dict):
        raise Problem(400, 'malformed_body', 'The body must be a JSON object')
    for name in data:
        if name not in required and name not in optional:
            raise Problem(400, 'unknown_field', 'Unknown field', 'The field is not part of this request.', name)
    for name in required:
        if name not in data:
            raise Problem(400, 'missing_field', 'Missing field', 'The field is required.', name)


def check_amount(value, currency, field='amount'):
    if isinstance(value, bool) or not isinstance(value, int):
        raise Problem(400, 'invalid_type', 'Wrong type', 'Send the amount as a whole number of minor units.', field)
    if value < 1 or value > 99999999:
        raise Problem(422, 'amount_out_of_range', 'Amount out of range', 'The amount must be from 1 to 99999999.', field)
    if DECIMALS[currency] == 3 and value % 10:
        raise Problem(422, 'amount_not_payable', 'Amount not payable',
                      'For currencies with three decimals the last digit must be 0.', field)


def has_card_number(text):
    for run in re.findall(r'\d{13,19}', text):
        if luhn(run[:-1]) == run[-1]:
            return True
    return False


def public(payment):
    return {k: v for k, v in payment.items() if not k.startswith('_')}


def emit(payment, kind):
    """Write the webhook message the gateway would post to the merchant."""
    message_id = STATE.next('msg')
    body = json.dumps({'type': kind, 'occurred_at': iso(now()), 'data': public(payment)}, separators=(',', ':'))
    STATE.messages.append({'payment_id': payment['id'], 'type': kind, 'message_id': message_id, 'body': body})


def settle_status(p):
    if p['amount_refunded']:
        p['status'] = 'refunded' if p['amount_refunded'] == p['amount_captured'] else 'partially_refunded'
    elif p['amount_captured']:
        p['status'] = 'captured' if p['amount_captured'] == p['amount'] else 'partially_captured'


def add_capture(p, amount):
    p['amount_captured'] += amount
    p['captures'].append({'id': STATE.next('cap'), 'amount': amount, 'created_at': iso(now())})
    settle_status(p)
    emit(p, 'payment.captured')


def create_payment(data):
    check_fields(data, ('amount', 'currency', 'merchant_reference', 'payment_token'), ('capture', 'description'))
    if data['currency'] not in DECIMALS:
        raise Problem(422, 'currency_not_supported', 'Currency not supported',
                      'Use one of: ' + ', '.join(sorted(DECIMALS)) + '.', 'currency')
    check_amount(data['amount'], data['currency'])
    reference = data['merchant_reference']
    if not isinstance(reference, str) or not 1 <= len(reference) <= 40:
        raise Problem(422, 'invalid_reference', 'Invalid reference', 'Send 1 to 40 characters.', 'merchant_reference')
    capture = data.get('capture', 'automatic')
    if capture not in ('automatic', 'manual'):
        raise Problem(422, 'invalid_capture', 'Invalid capture mode', 'Use automatic or manual.', 'capture')
    if data['payment_token'] not in TOKENS:
        raise Problem(422, 'token_not_found', 'Payment token not found', 'Use a token from the sandbox list.', 'payment_token')
    network, last4, code = TOKENS[data['payment_token']]
    moment, pid = now(), STATE.next('pay')
    number = STATE.counters['pay']
    approved = code == '00'
    payment = {
        'id': pid, 'merchant_reference': reference, 'status': 'authorised' if approved else 'declined',
        'amount': data['amount'], 'currency': data['currency'], 'amount_captured': 0, 'amount_refunded': 0,
        'capture': capture, 'card': {'network': network, 'last4': last4}, 'response_code': code,
        'approval_code': 'T%05d' % number if approved else None, 'rrn': make_rrn(moment, number),
        'captures': [], 'refunds': [], 'created_at': iso(moment)}
    STATE.payments[pid] = payment
    STATE.order.append(pid)
    if not approved:
        emit(payment, 'payment.declined')
    elif capture == 'automatic':
        add_capture(payment, payment['amount'])
    else:
        emit(payment, 'payment.authorised')
    return 201, public(payment)


def find(pid):
    if pid not in STATE.payments:
        raise Problem(404, 'payment_not_found', 'Payment not found')
    return STATE.payments[pid]


def capture_payment(pid, data):
    p = find(pid)
    check_fields(data, ('amount',), ())
    check_amount(data['amount'], p['currency'])
    if p['status'] not in ('authorised', 'partially_captured'):
        raise Problem(409, 'state_conflict', 'Not possible in this state', 'The payment is %s.' % p['status'])
    left = p['amount'] - p['amount_captured']
    if data['amount'] > left:
        raise Problem(422, 'amount_too_high', 'Amount too high', 'Left to capture: %d.' % left, 'amount')
    add_capture(p, data['amount'])
    return 201, public(p)


def void_payment(pid, data):
    p = find(pid)
    check_fields(data, (), ())
    if p['status'] != 'authorised':
        raise Problem(409, 'state_conflict', 'Not possible in this state',
                      'The payment is %s. Money that was captured goes back as a refund.' % p['status'])
    p['status'] = 'voided'
    emit(p, 'payment.voided')
    return 200, public(p)


def refund_payment(pid, data):
    p = find(pid)
    check_fields(data, ('amount',), ('reason',))
    check_amount(data['amount'], p['currency'])
    if not p['amount_captured']:
        raise Problem(409, 'state_conflict', 'Not possible in this state', 'Nothing has been captured.')
    left = p['amount_captured'] - p['amount_refunded']
    if data['amount'] > left:
        raise Problem(422, 'amount_too_high', 'Amount too high', 'Left to refund: %d.' % left, 'amount')
    p['amount_refunded'] += data['amount']
    moment, rid = now(), STATE.next('ref')
    number = 500000 + STATE.counters['ref']          # a refund is a new message with numbers of its own
    p['refunds'].append({'id': rid, 'amount': data['amount'], 'approval_code': 'R%05d' % STATE.counters['ref'],
                         'rrn': make_rrn(moment, number), 'created_at': iso(moment)})
    settle_status(p)
    emit(p, 'payment.refunded')
    return 201, public(p)


def close_day():
    """Write one clearing record per capture and one per refund that has not been cleared yet."""
    moment, new = now(), []
    for pid in STATE.order:
        p = STATE.payments[pid]
        for kind, rows in (('sale', p['captures']), ('refund', p['refunds'])):
            for row in rows:
                if row['id'] in STATE.cleared:
                    continue
                STATE.cleared.add(row['id'])
                record_id = STATE.next('clr')
                new.append({
                    'record_id': record_id, 'record_type': kind, 'processing_date': moment.strftime('%Y-%m-%d'),
                    'arn': make_arn(moment, STATE.counters['clr']), 'payment_id': pid, 'source_id': row['id'],
                    'merchant_reference': p['merchant_reference'],
                    'approval_code': row.get('approval_code', p['approval_code']), 'rrn': row.get('rrn', p['rrn']),
                    'amount': major(row['amount'], p['currency']), 'currency': p['currency']})
    STATE.clearing.extend(new)
    totals = {}
    for r in new:
        t = totals.setdefault(r['currency'], {'sales': 0, 'refunds': 0})
        t['sales' if r['record_type'] == 'sale' else 'refunds'] += int(r['amount'].replace('.', ''))
    return 200, {'records': len(new), 'totals': {
        c: {k: major(v, c) for k, v in t.items()} for c, t in sorted(totals.items())}}


# ------------------------------------------------------------------ demo shop: two ways to receive the same webhook

def shop_order(kind, reference):
    return STATE.shops[kind].setdefault(reference, {
        'merchant_reference': reference, 'status': 'waiting_for_payment', 'parcels_sent': 0, 'messages_received': 0})


def naive_shop(headers, raw):
    """Believes every message, in the order of arrival, and acts each time."""
    event = json.loads(raw)
    order = shop_order('naive', event['data']['merchant_reference'])
    order['messages_received'] += 1
    if event['type'] == 'payment.captured':
        order['status'] = 'paid'
        order['parcels_sent'] += 1
    elif event['type'] == 'payment.refunded':
        order['status'] = 'refunded'
    return 200, {'result': 'applied', 'order': copy.deepcopy(order)}


def safe_shop(headers, raw):
    """Checks the signature and the time, processes a message id once, and asks the gateway for the current state."""
    message_id, stamp = headers.get('webhook-id', ''), headers.get('webhook-timestamp', '')
    signatures = headers.get('webhook-signature', '').split()
    if not any(hmac.compare_digest(s, sign(message_id, stamp, raw)) for s in signatures):
        raise Problem(401, 'signature_invalid', 'Signature does not match', headers={'WWW-Authenticate': 'Webhook-Signature'})
    if not stamp.isdigit() or abs(time.time() - int(stamp)) > TOLERANCE:
        raise Problem(401, 'timestamp_too_old', 'Timestamp outside the tolerance',
                      headers={'WWW-Authenticate': 'Webhook-Signature'})
    event = json.loads(raw)
    order = shop_order('safe', event['data']['merchant_reference'])
    order['messages_received'] += 1
    if message_id in STATE.seen:
        return 200, {'result': 'duplicate', 'order': copy.deepcopy(order)}
    STATE.seen.add(message_id)
    current = STATE.payments.get(event['data']['id'])           # in real life: GET /v1/payments/{id}
    if current and current['status'] == 'captured':
        order['status'] = 'paid'
        if not order['parcels_sent']:
            order['parcels_sent'] = 1
    elif current:
        order['status'] = current['status']
    return 200, {'result': 'applied', 'order': copy.deepcopy(order)}


# ------------------------------------------------------------------ HTTP

class Handler(BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    server_version = 'TidewellMock/' + VERSION
    sys_version = ''

    def log_message(self, fmt, *args):
        print('%s  %s' % (time.strftime('%H:%M:%S'), fmt % args))

    def reply(self, status, body, headers=None):
        raw = json.dumps(body, indent=2).encode('utf-8')
        self.send_response(status)
        kind = 'application/problem+json' if status >= 400 else 'application/json'
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(raw)))
        for k, v in (headers or {}).items():
            self.send_header(k, v)
        self.end_headers()
        self.wfile.write(raw)

    def role(self, need):
        header = self.headers.get('Authorization', '')
        role = KEYS.get(header[7:]) if header.startswith('Bearer ') else None
        if not role:
            raise Problem(401, 'unauthenticated', 'No valid API key', 'Send Authorization: Bearer <key>.',
                          headers={'WWW-Authenticate': 'Bearer realm="tidewell-sandbox"'})
        if need == 'full' and role != 'full':
            raise Problem(403, 'not_allowed', 'This key may only read')
        return header[7:]

    def body(self):
        length = int(self.headers.get('Content-Length') or 0)
        if length > 100000:
            self.close_connection = True
            raise Problem(413, 'body_too_large', 'Body too large')
        return self.rfile.read(length).decode('utf-8', 'replace')

    def handle_one(self, method):
        parts = urlsplit(self.path)
        path, query = parts.path.rstrip('/'), parse_qs(parts.query)
        try:
            raw = self.body() if method == 'POST' else ''
            status, body, headers = self.route(method, path, query, raw)
        except Problem as p:
            status, body, headers = p.status, p.body, p.headers
        except (ValueError, KeyError, TypeError):
            status, headers = 400, {}
            body = Problem(400, 'malformed_body', 'The body is not the expected JSON').body
        self.reply(status, body, headers)

    def do_GET(self):
        self.handle_one('GET')

    def do_POST(self):
        self.handle_one('POST')

    def route(self, method, path, query, raw):
        global STATE
        if path == '/v1/test/reset' and method == 'POST':
            self.role('full')
            with LOCK:
                STATE = State()
            return 200, {'state': 'empty', 'api_version': VERSION}, {}
        if path == '/v1/test/close-day' and method == 'POST':
            self.role('full')
            with LOCK:
                return close_day() + ({},)
        if path == '/v1/test/messages' and method == 'GET':
            self.role('read')
            with LOCK:
                stamp = str(int(time.time()))
                rows = [dict(m, timestamp=stamp, signature=sign(m['message_id'], stamp, m['body'])) for m in STATE.messages]
            return 200, {'count': len(rows), 'messages': rows}, {}
        if path == '/v1/clearing-records' and method == 'GET':
            self.role('read')
            with LOCK:
                rows = [r for r in STATE.clearing if r['payment_id'] in query.get('payment_id', [r['payment_id']])]
            return 200, {'count': len(rows), 'records': rows}, {}
        if path == '/v1/payments' and method == 'GET':
            self.role('read')
            if 'merchant_reference' not in query:
                raise Problem(400, 'missing_field', 'Missing parameter', 'The parameter is required.', 'merchant_reference')
            with LOCK:
                rows = [public(STATE.payments[i]) for i in STATE.order
                        if STATE.payments[i]['merchant_reference'] in query['merchant_reference']]
                return 200, copy.deepcopy({'count': len(rows), 'payments': rows}), {}
        m = re.fullmatch(r'/v1/payments/([a-z0-9_]+)', path)
        if m and method == 'GET':
            self.role('read')
            with LOCK:
                return 200, copy.deepcopy(public(find(m.group(1)))), {}
        m = re.fullmatch(r'/v1/payments(?:/([a-z0-9_]+)/(captures|voids|refunds))?', path)
        if m and method == 'POST':
            return self.money_request(m.group(1), m.group(2), path, raw)
        m = re.fullmatch(r'/shop/(naive|safe)/webhooks', path)
        if m and method == 'POST':
            lower = {k.lower(): v for k, v in self.headers.items()}
            with LOCK:
                return (naive_shop if m.group(1) == 'naive' else safe_shop)(lower, raw) + ({},)
        raise Problem(404, 'no_such_path', 'No such path')

    def money_request(self, pid, action, path, raw):
        """Every request that can move money: key, idempotency, then the operation itself."""
        api_key = self.role('full')
        scenario = self.headers.get('Mock-Scenario')
        if scenario and scenario not in SCENARIOS:
            raise Problem(400, 'unknown_scenario', 'Unknown Mock-Scenario', 'Use one of: ' + ', '.join(SCENARIOS) + '.')
        if scenario == 'rate-limited':
            raise Problem(429, 'too_many_requests', 'Too many requests', 'Nothing was processed.', headers={'Retry-After': '2'})
        if has_card_number(raw):
            raise Problem(422, 'card_number_not_accepted', 'Card numbers are not accepted',
                          'Send a payment token. The request was not stored.')
        idem = self.headers.get('Idempotency-Key', '')
        if not idem or len(idem) > 64:
            raise Problem(400, 'idempotency_key_missing', 'Idempotency-Key header missing',
                          'Send a value of 1 to 64 characters, new for every new operation.')
        data = json.loads(raw or '{}')
        fingerprint = hashlib.sha256((path + json.dumps(data, sort_keys=True)).encode('utf-8')).hexdigest()
        slot = (api_key, idem)
        with LOCK:
            state = STATE                      # a reset during a slow request must not leave a half-open key behind
            known = state.idempotency.get(slot)
            if known and known['fingerprint'] != fingerprint:
                raise Problem(422, 'idempotency_key_reused', 'Idempotency-Key used for another request')
            if known and known['answer'] is None:
                raise Problem(409, 'still_processing', 'The first request with this key is still being processed',
                              headers={'Retry-After': '2'})
            if known:
                status, body = known['answer']
                return status, copy.deepcopy(body), {'Idempotent-Replayed': 'true'}
            state.idempotency[slot] = {'fingerprint': fingerprint, 'answer': None}
        try:
            if scenario == 'slow':
                time.sleep(2)
            with LOCK:
                if action is None:
                    status, body = create_payment(data)
                else:
                    status, body = {'captures': capture_payment, 'voids': void_payment, 'refunds': refund_payment}[action](pid, data)
                body = copy.deepcopy(body)
                state.idempotency[slot]['answer'] = (status, body)
        except Exception:                      # a refused request does not use up the key
            with LOCK:
                state.idempotency.pop(slot, None)
            raise
        if scenario == 'answer-lost':          # the payment is done, only the answer does not arrive
            raise Problem(504, 'gateway_timeout', 'No answer in time', 'The result of the request is unknown.')
        return status, copy.deepcopy(body), {}


def main():
    ap = argparse.ArgumentParser(description='Mock of the fictional Tidewell payment gateway')
    ap.add_argument('--port', type=int, default=8085)
    port = ap.parse_args().port
    ThreadingHTTPServer.allow_reuse_address = os.name != 'nt'     # on Windows two servers could share the port
    try:
        server = ThreadingHTTPServer(('127.0.0.1', port), Handler)
    except OSError as e:
        raise SystemExit('Cannot listen on port %d (%s). Try: --port 9000, and change base_url in the environment.' % (port, e.strerror))
    server.daemon_threads = True
    print('Tidewell mock gateway on http://127.0.0.1:%d  (Ctrl+C to stop)' % port)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print('Stopped.')


if __name__ == '__main__':
    main()
