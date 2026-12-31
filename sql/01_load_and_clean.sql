CREATE OR REPLACE TABLE raw_prices AS
SELECT * FROM read_csv_auto('data/raw/*.csv', all_varchar=true);

CREATE OR REPLACE TABLE stg_prices AS
SELECT DISTINCT
  CASE TRIM(state) WHEN 'Keralam' THEN 'Kerala' ELSE TRIM(state) END AS state,
  TRIM(district)  AS district,
  TRIM(market)    AS market,
  TRIM(commodity) AS commodity,
  TRIM(variety)   AS variety,
  TRIM(grade)     AS grade,
  strptime(arrival_date, '%d/%m/%Y')::DATE AS price_date,
  TRY_CAST(min_price   AS DOUBLE) AS min_price,
  TRY_CAST(max_price   AS DOUBLE) AS max_price,
  TRY_CAST(modal_price AS DOUBLE) AS modal_price
FROM raw_prices
WHERE TRY_CAST(modal_price AS DOUBLE) > 0;