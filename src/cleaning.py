import numpy as np
import pandas as pd


def clean_ctg_data(raw_df: pd.DataFrame):
  """Cleans the raw Fetal Health CTG dataset and returns both the cleaned

  DataFrame and a structured cleaning log dictionary.

  Parameters
  ----------
  raw_df : pd.DataFrame
      Raw dataframe loaded from data/fetal_health.csv.

  Returns
  -------
  tuple[pd.DataFrame, dict]
      (cleaned_df, cleaning_log)
  """
  cleaned = raw_df.copy()
  rows_before = len(cleaned)
  missing_before = int(cleaned.isnull().sum().sum())
  duplicates_found = int(cleaned.duplicated().sum())

  # 1. Standardize column names (e.g., 'baseline value' -> 'baseline_value')
  original_cols = list(cleaned.columns)
  cleaned.columns = (
      cleaned.columns.str.strip()
      .str.lower()
      .str.replace(r"\s+", "_", regex=True)
  )
  renamed_cols = {
      old: new for old, new in zip(original_cols, cleaned.columns) if old != new
  }

  # 2. Drop any missing values (defensive check for future batches)
  cleaned = cleaned.dropna().copy()

  # 3. Remove exact duplicate tracings
  cleaned = cleaned.drop_duplicates().reset_index(drop=True)

  # 4. Enforce integer data type on target variable (1=Normal, 2=Suspect, 3=Pathological)
  cleaned["fetal_health"] = cleaned["fetal_health"].astype(int)

  # 5. Filter out any physiologically invalid baseline FHR values (<50 or >240 bpm)
  invalid_fhr = int(
      (
          (cleaned["baseline_value"] < 50) | (cleaned["baseline_value"] > 240)
      ).sum()
  )
  cleaned = cleaned[
      (cleaned["baseline_value"] >= 50) & (cleaned["baseline_value"] <= 240)
  ].reset_index(drop=True)

  # 6. Add primary key (record_id) and documented audit batch date for relational SQLite modeling
  cleaned.insert(0, "record_id", np.arange(1001, 1001 + len(cleaned)))
  cleaned.insert(
      1,
      "audit_batch_date",
      pd.date_range(start="2025-01-01", periods=len(cleaned), freq="6h").strftime(
          "%Y-%m-%d"
      ),
  )

  cleaning_log = {
      "rows_before": rows_before,
      "missing_values_found": missing_before,
      "exact_duplicates_removed": duplicates_found,
      "invalid_fhr_rows_removed": invalid_fhr,
      "rows_after": len(cleaned),
      "columns_renamed": renamed_cols,
      "added_columns": ["record_id", "audit_batch_date"],
  }

  return cleaned, cleaning_log
