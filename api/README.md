# Payment API practice

The interface of a fictional payment gateway, Tidewell: a description in OpenAPI 3.1, a Postman collection with 40 requests and a small server that runs on your own computer. No account and no real payment is involved. All keys and secrets are dummies, and the only card number is a public test number that the gateway must refuse.

- [`tidewell-gateway-openapi.yaml`](tidewell-gateway-openapi.yaml)
- [`tidewell-gateway-postman-collection.json`](tidewell-gateway-postman-collection.json)
- [`tidewell-gateway-postman-environment.json`](tidewell-gateway-postman-environment.json)
- [`tidewell-mock-server.py`](tidewell-mock-server.py)

## Run it

You need Python 3.8 or later. Start the server and leave the window open:

    python tidewell-mock-server.py

Then import the collection and the environment into Postman and run the collection from the top. Without Postman, use newman (it needs Node.js) in a second window:

    npx newman run tidewell-gateway-postman-collection.json -e tidewell-gateway-postman-environment.json

A full run makes 48 calls and 200 checks, and all of them should pass. The server accepts connections from your computer only and forgets everything when it stops.

What to test and why: [Testing a payment API](https://elikalinn.com/guides/api-testing-for-payment-analysts/).
