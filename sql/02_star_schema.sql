CREATE OR REPLACE TABLE dim_commodity AS
SELECT ROW_NUMBER() OVER (ORDER BY commodity) AS commodity_id, commodity
FROM (SELECT DISTINCT commodity FROM stg_prices);

CREATE OR REPLACE TABLE dim_market AS
SELECT ROW_NUMBER() OVER (ORDER BY state, district, market) AS market_id,
       state, district, market
FROM (SELECT DISTINCT state, district, market FROM stg_prices);

CREATE OR REPLACE TABLE fact_prices AS
SELECT m.market_id, c.commodity_id, s.variety, s.grade, s.price_date,
       s.min_price, s.max_price, s.modal_price,
       s.max_price - s.min_price AS price_spread
FROM stg_prices s
JOIN dim_market m    USING (state, district, market)
JOIN dim_commodity c USING (commodity);