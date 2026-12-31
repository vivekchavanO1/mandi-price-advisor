import duckdb, sys

con = duckdb.connect("mandi.duckdb")
for stmt in open(sys.argv[1]).read().split(";"):
    if stmt.strip():
        res = con.execute(stmt)
        if res.description:
            print(res.fetchdf().to_string(index=False))
            print()