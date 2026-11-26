"""
combine_rtt_months.py

One-time utility — NOT part of the graded healthcare_analysis.py pipeline.
Run this once to combine your 12 downloaded monthly NHS RTT "Full CSV data
file" extracts into a single working dataset.

Before running: place this script in the same folder as your 12 unzipped
monthly CSVs (the files named like "20250430-RTT-April-2025-full-extract-
revised.csv"), then run it once:

    python combine_rtt_months.py

It writes nhs_rtt_combined_apr25_mar26.csv in the same folder — that combined
file becomes your approved dataset, the one load_data() reads in your real
analysis script.

Nothing is filtered, cleaned, or removed here — every row from all 12 months
is kept exactly as published. All the real cleaning work (duplicate subtotal
rows, mixed pathway types, etc.) belongs in your actual pipeline's
clean_data() function, not here.
"""

import csv
import glob

# Matches the 12 monthly filenames as downloaded from NHS England
input_files = sorted(glob.glob("*RTT*full-extract*.csv"))

output_file = "nhs_rtt_combined_apr25_mar26.csv"

print(f"Found {len(input_files)} input files:")
for f in input_files:
    print(" ", f)

if len(input_files) != 12:
    print(f"\nWARNING: expected 12 monthly files, found {len(input_files)}.")
    print("Check that all 12 unzipped CSVs are in this folder before continuing.")

total_rows = 0
header_written = False

with open(output_file, "w", newline="", encoding="utf-8") as out_f:
    writer = None
    for f in input_files:
        with open(f, newline="", encoding="utf-8") as in_f:
            reader = csv.reader(in_f)
            header = next(reader)
            if not header_written:
                writer = csv.writer(out_f)
                writer.writerow(header)
                header_written = True
            count = 0
            for row in reader:
                writer.writerow(row)
                count += 1
            total_rows += count
            print(f"{f}: {count} rows appended")

print()
print(f"Done. Combined file: {output_file}")
print(f"Total rows: {total_rows}")
print("Expected: 2,194,667 rows, 121 columns (verified during planning).")


import pandas as pd

small = pd.DataFrame({
    "trust": ["Trust A", "Trust B", "Trust C"],
    "waiting": [100, 250, 80],
})

print(small)
print(small.shape)
print(small["waiting"])
print(small["waiting"].sum())
