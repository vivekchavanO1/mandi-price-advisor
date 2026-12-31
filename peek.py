import duckdb
con = duckdb.connect("mandi.duckdb")
print(con.sql("SELECT * FROM stg_prices LIMIT 10"))
print(con.sql("SELECT state, COUNT(*) n FROM stg_prices GROUP BY state ORDER BY n DESC LIMIT 10"))