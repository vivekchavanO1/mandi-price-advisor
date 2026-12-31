-- 1. Which commodities are reported by the most markets?
SELECT c.commodity, COUNT(DISTINCT f.market_id) AS markets
FROM fact_prices f JOIN dim_commodity c USING (commodity_id)
GROUP BY c.commodity ORDER BY markets DESC LIMIT 10;

-- 2. Maharashtra: best-paying market for each commodity (Rs/quintal)
SELECT c.commodity, m.market, m.district, ROUND(AVG(f.modal_price)) AS avg_modal
FROM fact_prices f
JOIN dim_commodity c USING (commodity_id)
JOIN dim_market m USING (market_id)
WHERE m.state = 'Maharashtra'
  AND c.commodity IN ('Onion','Tomato','Potato','Soyabean','Wheat','Pomegranate')
GROUP BY c.commodity, m.market, m.district
QUALIFY ROW_NUMBER() OVER (PARTITION BY c.commodity ORDER BY AVG(f.modal_price) DESC) = 1;

-- 3. Most unstable prices in Maharashtra (spread as % of modal price)
SELECT c.commodity, COUNT(*) AS records,
       ROUND(AVG(f.price_spread / f.modal_price) * 100, 1) AS avg_spread_pct
FROM fact_prices f
JOIN dim_commodity c USING (commodity_id)
JOIN dim_market m USING (market_id)
WHERE m.state = 'Maharashtra' AND f.modal_price > 0
GROUP BY c.commodity HAVING COUNT(*) >= 5
ORDER BY avg_spread_pct DESC LIMIT 10;

-- 4. Where does Onion sell highest? (by state)
SELECT m.state, COUNT(DISTINCT m.market) AS markets,
       ROUND(AVG(f.modal_price)) AS avg_modal
FROM fact_prices f
JOIN dim_commodity c USING (commodity_id)
JOIN dim_market m USING (market_id)
WHERE c.commodity = 'Onion'
GROUP BY m.state HAVING COUNT(DISTINCT m.market) >= 3
ORDER BY avg_modal DESC;