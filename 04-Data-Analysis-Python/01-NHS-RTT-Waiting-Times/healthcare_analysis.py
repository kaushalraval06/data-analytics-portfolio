"""
healthcare_analysis.py

The script runs the whole six-stage pipeline in order:
    1. Load      - read the combined monthly NHS file
    2. Explore   - shape, column types, first/last rows, summary statistics
    3. Assess    - eight data quality checks
    4. Clean     - fix what the checks found, with every decision explained
    5. Analyse   - answer six questions about the waiting list
    6. Visualise - build six charts and save them to the /charts folder

"""

import os                        # file paths, and creating the /charts folder
import numpy as np               # labelling NHS vs private providers (np.where)
import pandas as pd              # loading, cleaning and analysing the table
import matplotlib.pyplot as plt  # drawing and saving charts
import seaborn as sns            # histogram, scatter plot and box plot

# Build every file path from the folder this script lives in. That way the script
# finds its data and saves its outputs correctly on any computer, from any starting
# folder, without any hard-coded absolute paths.
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_FILE = os.path.join(BASE_DIR, "nhs_rtt_combined_apr25_mar26.csv")
CLEANED_FILE = os.path.join(BASE_DIR, "nhs_rtt_cleaned.csv")
CHARTS_DIR = os.path.join(BASE_DIR, "charts")


# ======================================================================
# STAGE 1 - LOAD
# ======================================================================
def load_data():
    """Read the combined NHS RTT file and return it as a DataFrame."""
    print("STAGE 1 - Load")

    # low_memory=False makes pandas read the whole file before deciding each
    # column's data type, so a column is not guessed differently in different
    # parts of this very large file
    df = pd.read_csv(DATA_FILE, low_memory=False)

    # Confirm the whole file arrived: 12 months combined should give
    # 2,194,667 rows and 121 columns
    print(f"Loaded {df.shape[0]} rows and {df.shape[1]} columns")
    return df


# ======================================================================
# STAGE 2 - EXPLORE
# ======================================================================
def explore_data(df):
    """Print the basic shape and structure of the dataset."""
    print("\nSTAGE 2 - Explore")

    # Size of the table, as (rows, columns)
    print("Shape:", df.shape)

    # 121 columns are too many to list one by one, so count how many columns
    # have each data type instead (numbers with decimals, whole numbers, text)
    print("\nColumn types (how many columns of each type):")
    print(df.dtypes.value_counts())

    # Show just five key columns so the first and last rows fit on screen.
    # .to_string() prints the table in full instead of hiding columns behind "..."
    key_columns = ["Period", "Provider Org Name", "Treatment Function Name",
                   "RTT Part Description", "Total"]

    print("\nFirst five rows (key columns only):")
    print(df[key_columns].head().to_string())

    print("\nLast five rows (key columns only):")
    print(df[key_columns].tail().to_string())

    # describe() gives count, mean, spread, minimum, quartiles and maximum for
    # every numeric column. .T flips the table so each of the 108 numeric columns
    # becomes one readable row. The "count" column shows how many cells are filled.
    print("\nSummary statistics for every numeric column:")
    print(df.describe().T.to_string())

    # For each text column, count how many different values it holds, and list
    # them when there are 12 or fewer (the months and the pathway types)
    print("\nUnique values in each text column:")
    for col in df.select_dtypes(include="str").columns:
        print(f"  {col}: {df[col].nunique()} unique")
        if df[col].nunique() <= 12:
            print("    values:", df[col].unique().tolist())

    # Total All is the main measure. Unlike "Total", it is filled in on every row,
    # which Stage 3 shows ("Total" is blank by design for the waiting list).
    print("\nDistribution of the main measure (Total All):")
    print(df["Total All"].describe(percentiles=[0.5, 0.9, 0.99]))


# ======================================================================
# STAGE 3 - DATA QUALITY ASSESSMENT (eight checks)
# ======================================================================
def assess_quality(df):
    """Run the eight data quality checks and print the findings."""
    print("\nSTAGE 3 - Data quality assessment")
    total_rows = len(df)

    # The 105 weekly-band columns ("Gt 00 To 01 Weeks" ... "Gt 104 Weeks") all
    # follow one pattern, so they are checked as a single group. df_main holds
    # the other 16 columns, which are checked one by one.
    band_columns = df.filter(like="Weeks").columns
    df_main = df.drop(columns=band_columns)

    # CHECK 1 - Missing values: isna() marks each blank cell True, sum() counts
    # them per column, and dividing by the row count turns that into a percentage
    print("CHECK 1 - Missing values (% of rows blank), non-band columns:")
    missing_pct = (df_main.isna().sum() / total_rows * 100).round(1)
    print(missing_pct.to_string())

    # One summary line covers all 105 weekly-band columns: the lowest and
    # highest percentage of blanks among them
    band_missing_pct = (df[band_columns].isna().sum() / total_rows * 100).round(1)
    print(f"\nThe {len(band_columns)} weekly-band columns are each missing between "
          f"{band_missing_pct.min()}% and {band_missing_pct.max()}%")

    # CHECK 1b - Are the blanks in "Total" random, or do they follow a pattern?
    # Group the blank/not-blank markers by pathway type; the mean of True/False
    # gives the share of blanks in each group
    print("\nCHECK 1b - Where are the blanks in 'Total'? (% blank, by pathway type)")
    total_blank_by_type = df["Total"].isna().groupby(df["RTT Part Description"]).mean() * 100
    print(total_blank_by_type.round(1).to_string())

    # CHECK 2 - Duplicate rows, tested two ways:
    # (a) rows identical in all 16 non-band columns. Checking all 121 columns at
    #     once would need about 3.8 GB of extra memory, enough to crash a laptop.
    # (b) rows repeating the key that should be unique: one row per month,
    #     provider, commissioner, pathway type and specialty
    print("\nCHECK 2 - Duplicate rows")
    exact_duplicates = df_main.duplicated().sum()
    print(f"Rows identical in all {len(df_main.columns)} non-band columns: {exact_duplicates}")

    key_columns = ["Period", "Provider Org Code", "Commissioner Org Code",
                   "RTT Part Type", "Treatment Function Code"]
    key_duplicates = df.duplicated(subset=key_columns).sum()
    print(f"Rows repeating the same month/provider/commissioner/pathway/specialty: {key_duplicates}")

    # CHECK 3 - Data types: is the month stored as a real date, and did every
    # count column load as numbers (no text suppression markers such as "*")?
    print("\nCHECK 3 - Data types")
    print(f"Period is stored as: {df['Period'].dtype} | example value: {df['Period'].iloc[0]}")
    numeric_columns = df.select_dtypes(include="number").columns
    print(f"Numeric columns: {len(numeric_columns)} of {len(df.columns)} "
          f"(expected 108: 105 weekly bands + 3 totals)")

    # CHECK 4 - Impossible values: a patient count can never be negative, and a
    # row should not exist if nobody is waiting (Total All = 0)
    print("\nCHECK 4 - Impossible values")
    negative_cells = (df[numeric_columns] < 0).sum().sum()
    print(f"Negative patient counts anywhere in the data: {negative_cells}")
    zero_total_rows = (df["Total All"] == 0).sum()
    print(f"Rows where Total All is 0 (a row with no patients at all): {zero_total_rows}")

    # CHECK 5 - Category consistency: each organisation code should have exactly
    # one name. Codes with several names are listed so we can see whether they
    # are typos or genuine renames.
    print("\nCHECK 5 - Category consistency (one code should have one name)")
    provider_names_per_code = df.groupby("Provider Org Code")["Provider Org Name"].nunique()
    provider_codes_renamed = provider_names_per_code[provider_names_per_code > 1].index
    print(f"Provider codes with more than one name: {len(provider_codes_renamed)}")
    provider_examples = df[df["Provider Org Code"].isin(provider_codes_renamed)]
    print(provider_examples[["Provider Org Code", "Provider Org Name"]]
          .drop_duplicates().to_string(index=False))

    commissioner_names_per_code = df.groupby("Commissioner Org Code")["Commissioner Org Name"].nunique()
    print(f"\nCommissioner codes with more than one name: {(commissioner_names_per_code > 1).sum()}")

    # A specialty called "Total" is not a real specialty: it is a subtotal row
    # that repeats the other rows added together
    subtotal_rows = (df["Treatment Function Name"] == "Total").sum()
    print(f"\nRows where the specialty is 'Total' (a subtotal, not a real specialty): "
          f"{subtotal_rows} ({subtotal_rows / total_rows * 100:.1f}%)")

    # CHECK 6 - Outliers, using the IQR rule: the middle half of the values lies
    # between Q1 and Q3, and anything more than 1.5 middle-halves above Q3 is
    # flagged. Flagged rows are only counted, not removed: in healthcare, very
    # large values are often real, so the five largest are printed to investigate.
    print("\nCHECK 6 - Outliers in Total All (IQR method)")
    q1 = df["Total All"].quantile(0.25)
    q3 = df["Total All"].quantile(0.75)
    upper_limit = q3 + 1.5 * (q3 - q1)
    outlier_count = (df["Total All"] > upper_limit).sum()
    print(f"Q1 = {q1}, Q3 = {q3}, upper limit = {upper_limit}")
    print(f"Rows above the upper limit: {outlier_count} ({outlier_count / total_rows * 100:.1f}%)")
    print("The five largest values, to investigate:")
    show_columns = ["Period", "Provider Org Name", "Treatment Function Name",
                    "RTT Part Description", "Total All"]
    print(df.nlargest(5, "Total All")[show_columns].to_string(index=False))

    # CHECK 7 - Date range: turn "RTT-April-2025" into a real date, find the first
    # and last month, and compare the months present with the months expected
    # between them. If the two numbers match, no month is missing.
    print("\nCHECK 7 - Date range")
    period_dates = pd.to_datetime(df["Period"].str.replace("RTT-", ""), format="%B-%Y")
    print(f"From {period_dates.min().date()} to {period_dates.max().date()}, "
          f"{period_dates.nunique()} distinct months")
    expected_months = pd.date_range(period_dates.min(), period_dates.max(), freq="MS")
    print(f"Months expected in that range: {len(expected_months)}")

    # CHECK 8 - Completeness: how many providers report each month, and how many
    # providers appear in all 12 months
    print("\nCHECK 8 - Completeness")
    providers_per_month = df.groupby(period_dates)["Provider Org Code"].nunique()
    print(f"Providers reporting each month: between {providers_per_month.min()} "
          f"and {providers_per_month.max()}")
    months_per_provider = df.groupby("Provider Org Code")["Period"].nunique()
    print(f"Providers present in all 12 months: {(months_per_provider == 12).sum()}")
    print(f"Providers missing at least one month: {(months_per_provider < 12).sum()}")


# ======================================================================
# STAGE 4 - CLEAN
# ======================================================================
def clean_data(df):
    """Apply the cleaning decisions and return a cleaned copy."""
    print("\nSTAGE 4 - Cleaning")
    rows_before = len(df)
    band_columns = df.filter(like="Weeks").columns

    # DECISION 1 - Keep only "Incomplete Pathways", the current waiting list.
    # The five pathway types measure different things (people waiting, people
    # treated, new referrals, and a subset of the waiting list), so adding them
    # together would be meaningless. This is a scope decision, not bad data.
    is_waiting_list = df["RTT Part Description"] == "Incomplete Pathways"

    # DECISION 2 - Remove the "Total" subtotal rows. Each one repeats the
    # specialty rows added together, so keeping it would count patients twice.
    is_real_specialty = df["Treatment Function Name"] != "Total"

    # Keep only rows that pass BOTH tests (& means AND). .copy() makes an
    # independent table, so changing it later cannot affect the original.
    df_clean = df[is_waiting_list & is_real_specialty].copy()
    rows_after = len(df_clean)
    removed = rows_before - rows_after
    print(f"Rows before: {rows_before} | after filtering: {rows_after} | "
          f"removed: {removed} ({removed / rows_before * 100:.1f}%)")

    # DECISION 3 - A blank weekly band means zero patients, not lost data.
    # Proof: with blanks counted as 0, the 105 bands plus the patients with an
    # unknown clock start add up exactly to Total All on every row.
    # sum(axis=1) adds across each row instead of down each column.
    bands_filled = df_clean[band_columns].fillna(0)
    unknown_clock = df_clean["Patients with unknown clock start date"].fillna(0)
    mismatches = (bands_filled.sum(axis=1) + unknown_clock != df_clean["Total All"]).sum()
    print(f"Rows where bands (blanks as 0) do not add up to Total All: {mismatches}")

    # DECISION 4 - Turn the text month into a real date. As text, the months
    # sort alphabetically (April, August, December...), not in time order.
    df_clean["month"] = pd.to_datetime(df_clean["Period"].str.replace("RTT-", ""), format="%B-%Y")

    # DECISION 5 - Build the NHS's two headline waiting-time measures from the
    # weekly bands. band_columns[18:] means "from position 18 to the end", which
    # starts at "Gt 18 To 19 Weeks", so it counts everyone waiting over 18 weeks.
    # band_columns[52:] starts at "Gt 52 To 53 Weeks": everyone waiting over a year.
    df_clean["waiting_over_18_weeks"] = bands_filled[band_columns[18:]].sum(axis=1)
    df_clean["waiting_over_52_weeks"] = bands_filled[band_columns[52:]].sum(axis=1)

    # DECISION 6 - Six providers were renamed during the year. Identify every
    # provider by its code, and display the most recent name it used: sort by
    # month, then take each code's last name.
    latest_name = df_clean.sort_values("month").groupby("Provider Org Code")["Provider Org Name"].last()

    # DECISION 7 - Add up across commissioners, giving one row per month,
    # provider and specialty. Commissioner names changed mid-year and are not
    # needed for this analysis. The patient count before and after must match,
    # which proves nobody was lost or double counted by the merge.
    patients_before = df_clean["Total All"].sum()
    df_clean = df_clean.groupby(["month", "Provider Org Code", "Treatment Function Name"],
                                as_index=False)[["Total All", "waiting_over_18_weeks",
                                                 "waiting_over_52_weeks"]].sum()
    df_clean["provider"] = df_clean["Provider Org Code"].map(latest_name)

    # Give the columns short, meaningful names for the analysis stages
    df_clean = df_clean.rename(columns={"Provider Org Code": "provider_code",
                                        "Treatment Function Name": "specialty",
                                        "Total All": "total_waiting"})
    print(f"Patients counted before adding up: {patients_before:,.0f} | after: "
          f"{df_clean['total_waiting'].sum():,.0f}")
    print(f"Final cleaned table: {df_clean.shape[0]} rows, {df_clean.shape[1]} columns")
    print(df_clean.head().to_string(index=False))

    # Save the cleaned table, so it can be submitted and reloaded quickly
    df_clean.to_csv(CLEANED_FILE, index=False)
    print("Cleaned data saved to nhs_rtt_cleaned.csv")
    return df_clean


# ======================================================================
# STAGE 5 - ANALYSE (six questions)
# ======================================================================
def analyse(df_clean):
    """Answer the six analytical questions, print the results, and return the
    summary tables that the charts need."""
    print("\nSTAGE 5 - Analysis")

    # Each month is a snapshot of who is waiting at that moment, so adding
    # months together would count the same patients again and again. Questions
    # about the current state therefore use one snapshot: the most recent month.
    latest_month = df_clean["month"].max()
    latest = df_clean[df_clean["month"] == latest_month]
    month_label = latest_month.strftime("%B %Y")

    # Q1 - DESCRIPTIVE SUMMARY: how big is the waiting list, what share has
    # waited over 18 weeks and over a year, and how much do list sizes vary?
    print(f"\nQ1 - DESCRIPTIVE SUMMARY ({month_label})")
    total = latest["total_waiting"].sum()
    over_18 = latest["waiting_over_18_weeks"].sum()
    over_52 = latest["waiting_over_52_weeks"].sum()
    print(f"Patients on the waiting list: {total:,.0f}")
    print(f"Waiting over 18 weeks: {over_18:,.0f} ({over_18 / total * 100:.1f}%)")
    print(f"Waiting over 52 weeks: {over_52:,.0f} ({over_52 / total * 100:.1f}%)")
    print("\nSpread of waiting-list size per provider and specialty:")
    print(latest["total_waiting"].describe().round(1).to_string())

    # Q2 - GROUPED COMPARISON: which specialties have the most long waits?
    # agg() adds up three columns per specialty in one step; the percentage
    # columns are then derived from those totals
    print(f"\nQ2 - GROUPED COMPARISON: waiting by specialty ({month_label})")
    by_specialty = latest.groupby("specialty").agg(
        total_waiting=("total_waiting", "sum"),
        over_18=("waiting_over_18_weeks", "sum"),
        over_52=("waiting_over_52_weeks", "sum"),
    )
    by_specialty["pct_over_18"] = (by_specialty["over_18"] / by_specialty["total_waiting"] * 100).round(1)
    by_specialty["pct_over_52"] = (by_specialty["over_52"] / by_specialty["total_waiting"] * 100).round(1)
    print(by_specialty.sort_values("pct_over_18", ascending=False).to_string())

    # Q3 - TREND OVER TIME: one national total per month. Comparing snapshots
    # month by month is fair (it is adding them together that would not be).
    # diff() subtracts the previous month, giving the month-on-month change.
    print("\nQ3 - TREND OVER TIME: national waiting list by month")
    by_month = df_clean.groupby("month").agg(
        total_waiting=("total_waiting", "sum"),
        over_18=("waiting_over_18_weeks", "sum"),
        over_52=("waiting_over_52_weeks", "sum"),
    )
    by_month["pct_over_18"] = (by_month["over_18"] / by_month["total_waiting"] * 100).round(1)
    by_month["change_from_last_month"] = by_month["total_waiting"].diff()
    print(by_month.to_string())

    # Q4 - RANKING: which providers have the highest and lowest share waiting
    # over 18 weeks? Only providers with 1,000+ patients are ranked, because tiny
    # providers swing wildly by chance (3 patients all over 18 weeks = 100%).
    print(f"\nQ4 - RANKING: providers by share waiting over 18 weeks ({month_label})")
    by_provider = latest.groupby(["provider_code", "provider"]).agg(
        total_waiting=("total_waiting", "sum"),
        over_18=("waiting_over_18_weeks", "sum"),
    )
    by_provider["pct_over_18"] = (by_provider["over_18"] / by_provider["total_waiting"] * 100).round(1)
    large_providers = by_provider[by_provider["total_waiting"] >= 1000]
    print(f"Providers with at least 1,000 patients waiting: {len(large_providers)} of {len(by_provider)}")
    print("\nHighest share waiting over 18 weeks (worst 10):")
    print(large_providers.nlargest(10, "pct_over_18").to_string())
    print("\nLowest share waiting over 18 weeks (best 10):")
    print(large_providers.nsmallest(10, "pct_over_18").to_string())

    # Q5 - RELATIONSHIP: do bigger providers have longer waits? corr() measures
    # how closely two columns move together, from -1 (opposite) through 0 (no
    # link) to +1 (move together perfectly). It shows a link, not a cause.
    print(f"\nQ5 - RELATIONSHIP: do bigger providers have longer waits? ({month_label})")
    provider_waits = latest.groupby("provider_code").agg(
        total_waiting=("total_waiting", "sum"),
        over_18=("waiting_over_18_weeks", "sum"),
        over_52=("waiting_over_52_weeks", "sum"),
    )
    provider_waits["pct_over_18"] = provider_waits["over_18"] / provider_waits["total_waiting"] * 100
    provider_waits["pct_over_52"] = provider_waits["over_52"] / provider_waits["total_waiting"] * 100
    provider_waits = provider_waits[provider_waits["total_waiting"] >= 1000]
    print("Correlation between measures (providers with 1,000+ patients waiting):")
    print(provider_waits[["total_waiting", "pct_over_18", "pct_over_52"]].corr().round(2).to_string())

    # Q6 - OWN QUESTION: do NHS trusts and private providers differ?
    # np.where labels each row "NHS trust" if the provider's name contains "NHS",
    # otherwise "Private/independent". This rule was checked against the
    # organisation codes, and the edge cases were all labelled correctly.
    print(f"\nQ6 - OWN QUESTION: do NHS trusts and private providers differ? ({month_label})")
    provider_type = np.where(latest["provider"].str.contains("NHS"), "NHS trust", "Private/independent")
    typed = latest.assign(provider_type=provider_type)

    # Compare the two groups overall: how many providers, how many patients,
    # what share waits over 18 and 52 weeks, and each group's share of all patients
    by_type = typed.groupby("provider_type").agg(
        providers=("provider_code", "nunique"),
        total_waiting=("total_waiting", "sum"),
        over_18=("waiting_over_18_weeks", "sum"),
        over_52=("waiting_over_52_weeks", "sum"),
    )
    by_type["pct_over_18"] = (by_type["over_18"] / by_type["total_waiting"] * 100).round(1)
    by_type["pct_over_52"] = (by_type["over_52"] / by_type["total_waiting"] * 100).round(1)
    by_type["share_of_all_waiting"] = (by_type["total_waiting"] / by_type["total_waiting"].sum() * 100).round(1)
    print(by_type.to_string())

    # A fairer comparison: the same specialty, side by side. pivot_table builds a
    # two-way table (specialties down the side, provider type across the top)
    # adding up patients and long-waiters; dividing one by the other gives the %.
    # Only specialties where private providers have 10,000+ patients are shown.
    sums = typed.pivot_table(index="specialty", columns="provider_type",
                             values=["total_waiting", "waiting_over_18_weeks"], aggfunc="sum")
    pct_table = (sums["waiting_over_18_weeks"] / sums["total_waiting"] * 100).round(1)
    private_volume = sums["total_waiting"]["Private/independent"]
    print("\n% waiting over 18 weeks in the same specialty, by provider type")
    print("(specialties where private providers have 10,000+ patients waiting):")
    print(pct_table[private_volume >= 10000].to_string())

    # Hand the summary tables to Stage 6, so the charts reuse these results
    # instead of calculating everything a second time
    return {"by_month": by_month, "by_specialty": by_specialty, "typed": typed}


# ======================================================================
# STAGE 6 - VISUALISE (six charts, five chart types)
# ======================================================================
# Every chart follows the same pattern: create an empty figure of a fixed size,
# draw on it, add a title that states the finding plus labelled axes, then save
# it and close it. Numbers in titles are calculated from the data, never typed in.

def save_chart(file_name):
    """Tidy the layout, save the current chart into /charts, and close it."""
    plt.tight_layout()
    plt.savefig(os.path.join(CHARTS_DIR, file_name), dpi=150)
    # Close instead of plt.show(), so the script never stops to wait for a window
    plt.close()


def plot_waiting_list_trend(by_month):
    """Line chart: size of the national waiting list each month."""
    # Months as short text labels ("Apr 2025"), and the change from the first
    # month to the last as a percentage, for the title
    month_labels = by_month.index.strftime("%b %Y")
    start = by_month["total_waiting"].iloc[0] / 1_000_000
    end = by_month["total_waiting"].iloc[-1] / 1_000_000
    change_pct = (end - start) / start * 100

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.plot(month_labels, by_month["total_waiting"] / 1_000_000, marker="o", color="#2E5EAA")
    # The y-axis does not start at zero, which makes the fall look steeper than
    # it is, so the title states the real size of the change
    ax.set_title(f"England's waiting list shrank by {abs(change_pct):.0f}% over the year, "
                 f"from {start:.2f}m to {end:.2f}m")
    ax.set_xlabel("Month")
    ax.set_ylabel("Patients waiting (millions)")
    ax.tick_params(axis="x", rotation=45)  # tilt the month labels so they don't overlap
    save_chart("01_waiting_list_trend.png")


def plot_18_week_performance(by_month):
    """Line chart: share waiting under 18 weeks each month, against the targets."""
    month_labels = by_month.index.strftime("%b %Y")
    within_18 = 100 - by_month["pct_over_18"]

    fig, ax = plt.subplots(figsize=(10, 6))
    ax.plot(month_labels, within_18, marker="o", color="#2E5EAA", label="Waiting under 18 weeks")
    # Reference lines: NHS England's March 2026 target, and the long-term standard
    ax.axhline(65, color="#E07B00", linestyle="--", label="March 2026 target (65%)")
    ax.axhline(92, color="#C0392B", linestyle=":", label="NHS standard (92%)")
    ax.set_title(f"The share waiting under 18 weeks reached {within_18.iloc[-1]:.1f}% in "
                 f"{month_labels[-1]}, still far below the 92% standard")
    ax.set_xlabel("Month")
    ax.set_ylabel("Patients waiting under 18 weeks (%)")
    ax.set_ylim(50, 100)
    ax.tick_params(axis="x", rotation=45)
    ax.legend()  # three lines on one chart, so a legend explains each
    save_chart("02_18_week_performance.png")


def plot_specialty_long_waits(by_specialty):
    """Horizontal bar chart: share waiting over 18 weeks in each specialty."""
    # Horizontal bars keep the long specialty names readable; sorted so the
    # worst specialty sits at the top
    ordered = by_specialty.sort_values("pct_over_18")
    national_pct = by_specialty["over_18"].sum() / by_specialty["total_waiting"].sum() * 100

    fig, ax = plt.subplots(figsize=(10, 8))
    ax.barh(ordered.index, ordered["pct_over_18"], color="#6B44DB", label="Specialty")
    # A dashed line at the all-specialty figure shows which are above or below it
    ax.axvline(national_pct, color="#C0392B", linestyle="--", label=f"All specialties ({national_pct:.1f}%)")
    ax.set_title(f"{ordered.index[-1]} has the highest share of long waits,\n"
                 f"{ordered.index[0]} the lowest")
    ax.set_xlabel("Patients waiting over 18 weeks (%)")
    ax.set_ylabel("")
    ax.legend(loc="lower right")  # the bottom-right corner is empty, so nothing is hidden
    save_chart("03_specialty_long_waits.png")


def plot_waiting_list_size_distribution(typed):
    """Histogram: how big each provider-specialty waiting list is."""
    median_size = typed["total_waiting"].median()

    fig, ax = plt.subplots(figsize=(10, 6))
    # A log scale is used because sizes range from 1 to over 30,000 patients;
    # on a normal scale almost every bar would be squashed against the left edge
    sns.histplot(typed["total_waiting"], bins=40, log_scale=True, color="#2E5EAA",
                 label="Waiting lists", ax=ax)
    ax.axvline(median_size, color="#C0392B", linestyle="--", label=f"Median ({median_size:,.0f} patients)")
    # Show plain numbers on the axis instead of 10 to the power of 3
    ax.set_xticks([1, 10, 100, 1000, 10000])
    ax.set_xticklabels(["1", "10", "100", "1,000", "10,000"])
    ax.set_title("Most provider-specialty waiting lists hold hundreds to a few thousand patients")
    ax.set_xlabel("Patients waiting per provider and specialty (log scale)")
    ax.set_ylabel("Number of waiting lists")
    ax.legend()
    save_chart("04_waiting_list_size_distribution.png")


def provider_summary(typed):
    """Return one row per provider with 1,000+ patients waiting, with its type and share over 18 weeks."""
    # Shared by charts 5 and 6: add up each provider's patients and long waiters,
    # work out its share over 18 weeks, and keep providers with 1,000+ patients
    # (the same threshold used for the ranking in Q4 and the correlation in Q5)
    providers = typed.groupby(["provider_code", "provider_type"], as_index=False).agg(
        total_waiting=("total_waiting", "sum"),
        over_18=("waiting_over_18_weeks", "sum"),
    )
    providers["pct_over_18"] = providers["over_18"] / providers["total_waiting"] * 100
    return providers[providers["total_waiting"] >= 1000]


def plot_size_vs_long_waits(providers):
    """Scatter plot: provider size against share waiting over 18 weeks."""
    # The correlation in the title is calculated here, matching Q5
    correlation = providers["total_waiting"].corr(providers["pct_over_18"])

    fig, ax = plt.subplots(figsize=(10, 6))
    # One dot per provider, coloured by type so the Q6 groups are visible too
    sns.scatterplot(data=providers, x="total_waiting", y="pct_over_18", hue="provider_type",
                    palette={"NHS trust": "#2E5EAA", "Private/independent": "#E07B00"}, alpha=0.7, ax=ax)
    ax.set_xscale("log")  # provider sizes range from 1,000 to over 100,000
    ax.set_xticks([1000, 10000, 100000])
    ax.set_xticklabels(["1,000", "10,000", "100,000"])
    ax.set_title(f"Bigger providers tend to have a higher share of long waits (correlation {correlation:.2f})")
    ax.set_xlabel("Patients waiting at the provider (log scale)")
    ax.set_ylabel("Patients waiting over 18 weeks (%)")
    ax.legend(title="Provider type", loc="lower right")
    save_chart("05_size_vs_long_waits.png")


def plot_nhs_vs_private(providers):
    """Box plot: spread of long-wait shares for NHS trusts and private providers."""
    fig, ax = plt.subplots(figsize=(8, 6))
    # Each box shows the middle half of providers in that group, and the line
    # inside it is the median; whiskers and dots show the full spread
    sns.boxplot(data=providers, x="provider_type", y="pct_over_18", hue="provider_type",
                order=["NHS trust", "Private/independent"],
                palette={"NHS trust": "#2E5EAA", "Private/independent": "#E07B00"}, legend=False, ax=ax)
    ax.set_title("Private providers have a lower median share of long waits,\nbut vary far more than NHS trusts")
    ax.set_xlabel("Provider type")
    ax.set_ylabel("Patients waiting over 18 weeks (%)")
    save_chart("06_nhs_vs_private.png")


def visualise(results):
    """Build every chart and save it to the /charts folder."""
    # Create /charts if it does not exist yet, so the script works on a clean machine
    os.makedirs(CHARTS_DIR, exist_ok=True)
    plot_waiting_list_trend(results["by_month"])
    plot_18_week_performance(results["by_month"])
    plot_specialty_long_waits(results["by_specialty"])
    plot_waiting_list_size_distribution(results["typed"])
    providers = provider_summary(results["typed"])
    plot_size_vs_long_waits(providers)
    plot_nhs_vs_private(providers)
    print(f"\nSTAGE 6 - charts saved to {CHARTS_DIR}")


# ======================================================================
# RUN THE PIPELINE
# ======================================================================
def main():
    """Run the six pipeline stages in order."""
    df = load_data()
    explore_data(df)
    assess_quality(df)
    df_clean = clean_data(df)
    results = analyse(df_clean)
    visualise(results)


# Run main() only when this file is run directly, not when it is imported
if __name__ == "__main__":
    main()
