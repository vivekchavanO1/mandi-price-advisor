import os, sys, time, requests, pandas as pd

KEY = os.environ["DATA_GOV_API_KEY"]
URL = "https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070"
HEADERS = {"User-Agent": "Mozilla/5.0", "Accept": "application/json"}


def fetch(state=None, limit=1000, max_rows=None, retries=6):
    rows, offset = [], 0
    while True:
        params = {"api-key": KEY, "format": "json",
                  "limit": limit, "offset": offset}
        if state:
            params["filters[state.keyword]"] = state
        for attempt in range(retries):
            try:
                r = requests.get(URL, params=params, headers=HEADERS,
                                 timeout=(10, 180))
                if r.status_code in (502, 503, 504):
                    raise requests.exceptions.ConnectionError(
                        f"HTTP {r.status_code}")
                r.raise_for_status()
                break
            except (requests.exceptions.Timeout,
                    requests.exceptions.ConnectionError) as e:
                print(f"Retry {attempt + 1}/{retries}: {type(e).__name__}")
                time.sleep(5 * (attempt + 1))
        else:
            raise RuntimeError("API not responding, try again later")
        recs = r.json().get("records", [])
        if not recs:
            break
        rows += recs
        offset += limit
        print(f"Fetched {len(rows)} rows so far")
        if max_rows and len(rows) >= max_rows:
            break
    return pd.DataFrame(rows)


if __name__ == "__main__":
    test = "--test" in sys.argv
    df = fetch(state=None,
               limit=10 if test else 1000,
               max_rows=10 if test else None)
    print("Shape:", df.shape)
    print("Columns:", df.columns.tolist())
    print(df.head())
    if not df.empty:
        print("Date range:", df["arrival_date"].min(), "to", df["arrival_date"].max())
    if not test and not df.empty:
        from datetime import date
        keep = ["Maharashtra", "Gujarat", "Madhya Pradesh", "Karnataka", "Telangana"]
        df = df[df["state"].isin(keep)]
        os.makedirs("data/raw", exist_ok=True)
        path = f"data/raw/prices_{date.today()}.csv"
        df.to_csv(path, index=False)
        print("Saved", path, df.shape)