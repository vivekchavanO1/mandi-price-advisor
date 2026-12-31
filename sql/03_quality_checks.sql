SELECT 'min > max' AS issue, COUNT(*) AS n
FROM fact_prices WHERE min_price > max_price
UNION ALL
SELECT 'modal outside range', COUNT(*)
FROM fact_prices WHERE modal_price < min_price OR modal_price > max_price
UNION ALL
SELECT 'duplicate keys', COUNT(*) FROM (
  SELECT market_id, commodity_id, variety, grade, price_date
  FROM fact_prices GROUP BY ALL HAVING COUNT(*) > 1);