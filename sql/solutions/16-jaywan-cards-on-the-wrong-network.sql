-- Task 16. Jaywan cards on the wrong network
-- "Domestic Jaywan cards should go to Jaywan. How many went elsewhere, and from which terminals?"
-- Expected: 10 rows: model, entry_mode, jaywan_range_requests, routed_to_jaywan, routed_elsewhere.
-- Check: first row, routed_elsewhere = 31.

SELECT t.model,
       a.entry_mode,
       COUNT(*) AS jaywan_range_requests,
       SUM(a.network = 'Jaywan') AS routed_to_jaywan,
       SUM(a.network <> 'Jaywan') AS routed_elsewhere
FROM authorisations a
JOIN card_ranges c ON c.bin6 = a.bin6
JOIN terminals t ON t.terminal_id = a.terminal_id
WHERE c.is_jaywan = 1
  AND a.mti = '0100' AND a.processing_code = '00'
GROUP BY t.model, a.entry_mode
ORDER BY routed_elsewhere DESC, t.model, a.entry_mode;
