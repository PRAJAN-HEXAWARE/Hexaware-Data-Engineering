import pandas as pd
import random

rng = random.Random(42)
genres = ["Comedy", "Drama", "Action", "Thriller", "Family"]
cities = ["Hyderabad", "Pune", "Mumbai", "Delhi", "Chennai",
          "Kochi", "Jaipur", "Kolkata", "Bengaluru", "Surat"]
slots = ["MORNING", "AFTERNOON", "EVENING", "NIGHT"]
capacity = pd.Series({"A": 150, "B": 120, "C": 90, "D": 60})

films = pd.DataFrame({
    "FilmID": [f"F{i:04d}" for i in range(1, 2001)],
    "Title": [f"Film {i:04d}" for i in range(1, 2001)],
    "Genre": rng.choices(genres, k=2000),
    "Minutes": [rng.randint(80, 165) for _ in range(2000)]
})

rows = []
for i in range(10000):
    screen = "ABCD"[(i // 4) % 4]
    rows.append([
        i + 1, f"2026-01-{1 + i // 400:02d}",
        f"F{rng.randint(1, 1800):04d}", cities[(i // 40) % 10],
        screen, slots[i % 4], rng.randint(0, int(capacity[screen])),
        rng.choice([120, 150, 180, 200, 250]),
        rng.choice(["GOOD", "FAIR", "EXCELLENT", None])
    ])

columns = ["ShowID", "Date", "FilmID", "City", "Screen",
           "Slot", "Tickets", "Price", "Rating"]
jan = pd.DataFrame(rows, columns=columns)
print(films.shape, jan.shape)



# 1. Shapes, loc on capacity Series, and iloc for the last 5 January screenings
print("Shapes:", films.shape, jan.shape)
print("Capacity of Screen C:", capacity.loc["C"])
print("\nLast 5 January screenings:")
print(jan.iloc[-5:])

# 2. Comedies under 100 minutes, sorted by Minutes (shortest 10)
short_comedies = (
    films[(films["Genre"] == "Comedy") & (films["Minutes"] < 100)]
    .sort_values("Minutes")
    .head(10)
)
print("\nShortest 10 comedies under 100 minutes:")
print(short_comedies)

# 3. Add Length column using apply()
films["Length"] = films["Minutes"].apply(lambda m: "Long" if m >= 120 else "Standard")
print("\nLength value counts:")
print(films["Length"].value_counts())



### Section 2: Import, Inspect, and Clean `Screenings.csv`
# Load CSV with text dtypes and custom missing-value markers
types = {name: "string" for name in columns}
types["ShowID"] = "int32"
raw = pd.read_csv("Screenings.csv", dtype=types, na_values=["?", "-"])
print("Raw shape:", raw.shape)

# 1. First 5, last 5, info(), and dtypes
print(raw.head())
print(raw.tail())
raw.info()
print("\nColumn dtypes:\n", raw.dtypes)

# 2. Missing values by column
na_counts = raw.isna().sum()
print("\nMissing values per column:\n", na_counts)
print("Column with most missing values:", na_counts.idxmax(), f"({na_counts.max()})")

# 3. Inspect unique values for formatting issues
for col in ["Screen", "Slot", "Rating"]:
    print(f"\nUnique values in {col}:", raw[col].unique())

# 4. Find and remove exact duplicate rows
dupes = raw[raw.duplicated(keep=False)]
print(f"\nRows involved in exact duplicates (both copies): {len(dupes)}")
print(dupes.sort_values("ShowID").head(10))

dedup = raw.drop_duplicates()
print("Deduplicated CSV shape:", dedup.shape)

# 5. Combine jan and deduplicated CSV
shows = pd.concat([jan, dedup], ignore_index=True)
print("Combined shows shape:", shows.shape)
print("Is ShowID unique?", shows["ShowID"].is_unique)



### Section 3: Standardize Values and Validate Counts

# 1. Strip spaces and standardize casing
for col in ["FilmID", "City", "Screen", "Slot", "Rating"]:
    shows[col] = shows[col].astype("string").str.strip()

shows["City"] = shows["City"].str.title()
for col in ["FilmID", "Screen", "Slot", "Rating"]:
    shows[col] = shows[col].str.upper()

# 2. Standardize Slot abbreviations
shows["Slot"] = shows["Slot"].replace({
    "AM": "MORNING",
    "PM": "AFTERNOON",
    "EVE": "EVENING"
})

# 3. Replace empty ratings with pd.NA, then fill missing ratings with "UNKNOWN"
shows["Rating"] = shows["Rating"].replace("", pd.NA).fillna("UNKNOWN")

# 4. Convert Tickets, Price, and Date with errors="coerce"
print("\nMissing BEFORE numeric conversion:")
print(shows[["Tickets", "Price", "Date"]].isna().sum())

shows["Tickets"] = pd.to_numeric(shows["Tickets"], errors="coerce")
shows["Price"] = pd.to_numeric(shows["Price"], errors="coerce")
shows["Date"] = pd.to_datetime(shows["Date"], errors="coerce")

print("\nMissing AFTER numeric/date conversion:")
print(shows[["Tickets", "Price", "Date"]].isna().sum())
# Step 1: Drop rows missing FilmID, Date, Tickets, or Price (expect 105,700)
clean = shows.dropna(subset=["FilmID", "Date", "Tickets", "Price"]).copy()
print("After Step 1 (dropna):", len(clean))

# Step 2: Convert Tickets and Price to integers
clean["Tickets"] = clean["Tickets"].astype("int64")
clean["Price"] = clean["Price"].astype("int64")
print("After Step 2 (astype int):", len(clean))

# Step 3: Map Screen to the capacity Series
clean["Capacity"] = clean["Screen"].map(capacity)
print("After Step 3 (map Capacity):", len(clean))

# Step 4: Keep 0 <= Tickets <= Capacity and Price > 0
clean = clean[
    (clean["Tickets"] >= 0)
    & (clean["Tickets"] <= clean["Capacity"])
    & (clean["Price"] > 0)
]
print("After Step 4 (range filter):", len(clean))

# Step 5: Reset index (expect 104,800 rows)
clean = clean.reset_index(drop=True)
print("After Step 5 (reset_index):", len(clean))



### Section 4: Match the Film Records (Joins)
# 1. Left join: find unknown FilmIDs in screenings
left_join = clean.merge(films, on="FilmID", how="left", indicator=True)
unknown_shows = left_join[left_join["_merge"] == "left_only"]
print("\nUnknown FilmID counts in screenings:")
print(unknown_shows["FilmID"].value_counts())

# 2. Right join: find catalogue films with no screenings
right_join = clean.merge(films, on="FilmID", how="right", indicator=True)
unscreened = right_join[right_join["_merge"] == "right_only"]
print("\nFilms with no screenings (count):", len(unscreened))
print(unscreened["Title"].tolist())

# 3. Outer join: check all three _merge counts
outer_join = clean.merge(films, on="FilmID", how="outer", indicator=True)
print("\nOuter join _merge counts:")
print(outer_join["_merge"].value_counts())

# 4. Inner join: create matched dataset for all remaining tasks
report = clean.merge(films, on="FilmID", how="inner")
print("\nInner join report shape:", report.shape)



### Section 5: Calculate and Compare Performance
# 1. Add Revenue and OccupancyPct
report["Revenue"] = report["Tickets"] * report["Price"]
report["OccupancyPct"] = (report["Tickets"] / report["Capacity"]) * 100

# 2. Evening screenings in Hyderabad with >= 90% occupancy (top 10 by Revenue)
hyd_evening = (
    report[
        (report["City"] == "Hyderabad")
        & (report["Slot"] == "EVENING")
        & (report["OccupancyPct"] >= 90)
    ]
    .sort_values("Revenue", ascending=False)
    .head(10)[["Date", "Title", "Tickets", "Price", "OccupancyPct", "Revenue"]]
)
print("\nTop 10 Hyderabad Evening Screenings (>=90% occupancy):")
print(hyd_evening)

# 3. Shows, total tickets, and total revenue per film (top 5 by Revenue)
film_stats = (
    report.groupby(["FilmID", "Title"], as_index=False)
    .agg(
        Shows=("ShowID", "count"),
        TotalTickets=("Tickets", "sum"),
        TotalRevenue=("Revenue", "sum")
    )
    .sort_values("TotalRevenue", ascending=False)
)
print("\nTop 5 Films by Revenue:")
print(film_stats.head(5))

# 4. Group by City and Genre: total revenue and avg OccupancyPct (rounded to 2 dp)
city_genre = (
    report.groupby(["City", "Genre"], as_index=False)
    .agg(
        TotalRevenue=("Revenue", "sum"),
        AvgOccupancyPct=("OccupancyPct", "mean")
    )
)
city_genre["AvgOccupancyPct"] = city_genre["AvgOccupancyPct"].round(2)
print("\nCity & Genre summary (first 10 rows):")
print(city_genre.head(10))

# 5. transform("sum") to attach city total revenue to every row
report["CityTotalRevenue"] = report.groupby("City")["Revenue"].transform("sum")
print("\nreport row count after transform:", len(report))

# 6. Group by Slot and rank by total tickets sold
slot_stats = (
    report.groupby("Slot", as_index=False)
    .agg(
        TotalTickets=("Tickets", "sum"),
        TotalRevenue=("Revenue", "sum")
    )
    .sort_values("TotalTickets", ascending=False)
)
slot_stats["TicketRank"] = slot_stats["TotalTickets"].rank(ascending=False).astype(int)
print("\nSlot performance ranked by tickets:")
print(slot_stats)

# Verify grand totals
print("\nGrand total Tickets:", report["Tickets"].sum())
print("Grand total Revenue:", report["Revenue"].sum())


### Section 6: Reshape and Export
# 1. Pivot table: City x Slot with sum of Revenue
pivot = report.pivot_table(
    index="City",
    columns="Slot",
    values="Revenue",
    aggfunc="sum",
    fill_value=0
)
print("\nPivot table shape:", pivot.shape)  # Expect (10, 4)
print(pivot)

# 2. Reset index and melt into 40 rows
melted = pivot.reset_index().melt(
    id_vars="City",
    var_name="Slot",
    value_name="Revenue"
)
print("\nMelted shape:", melted.shape)  # Expect (40, 3)

# 3. Verify totals across report, pivot, and melted
total_report = report["Revenue"].sum()
total_pivot = pivot.to_numpy().sum()
total_melted = melted["Revenue"].sum()
print(f"\nRevenue totals -> report: {total_report}, pivot: {total_pivot}, melted: {total_melted}")
assert total_report == total_pivot == total_melted, "Totals do not match!"

# 4. Export both CSVs without index
report.to_csv("MatchedShows.csv", index=False)
melted.to_csv("CitySlotRevenue.csv", index=False)
print("Exported MatchedShows.csv and CitySlotRevenue.csv successfully.")