# rk.gsub.sub: Batch Pattern Replacement (sub/gsub) for RKWard

![Version](https://img.shields.io/badge/Version-0.1.0-blue.svg)
[![License: GPL v3](https://img.shields.io/badge/License-GPL%20v3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
![RKWard](https://img.shields.io/badge/Platform-RKWard-green)
[![R Linter](https://github.com/AlfCano/rk.gsub.sub/actions/workflows/lintr.yml/badge.svg)](https://github.com/AlfCano/rk.gsub.sub/actions/workflows/lintr.yml)
![AI Gemini](https://img.shields.io/badge/AI-Gemini-4285F4?logo=googlegemini&logoColor=white)

# RKWard Plugin: Pattern Replacement (sub/gsub) (`rk.gsub.sub`)

An RKWard plugin that provides a graphical user interface (GUI) for the base R functions `sub()` and `gsub()`. This tool allows users to perform batch pattern finding and replacement across multiple character or factor columns of a `data.frame` without needing to write code.

## 🚀 What's New in Version 0.1.0

*   **Batch Multi-Variable Processing:** Select one or multiple columns simultaneously instead of processing one vector at a time.
*   **Data Frame Auto-Focus:** Selecting a `data.frame` automatically filters the variable selector to display only its columns.
*   **Configurable Output Suffix:** Append a custom suffix (default `_rep`) to create new cleaned columns, or leave the suffix blank to overwrite columns inside the saved `data.frame`.
*   **Compact Tabbed UI:** Reorganized into `Data & Pattern` and `Options & Output` tabs.
*   **True `NA` Pattern Matching:** Checking *Use NA as pattern* now cleanly replaces missing values (`is.na()`) instead of propagating `NA` across the vector.

## Features

*   **Switch Functions:** Easily toggle between `gsub` (replace all occurrences) and `sub` (replace first occurrence per string).
*   **Flexible Inputs:** Use text strings, regular expressions, or `NA` values for both the pattern to find and the replacement text.
*   **Full Regex Control:** Control key matching arguments:
    *   `ignore.case`: For case-insensitive matching.
    *   `perl`: To use the Perl-compatible regular expression engine.
    *   `fixed`: To treat the pattern as a literal string instead of a regex.
    *   `useBytes`: For byte-by-byte matching.
*   **Data Preview:** A live data preview shows the first 50 rows of the selected and replaced columns before committing.
*   **Type Conversion:** Optionally convert the resulting columns into factors.
*   **Save Output:** Save the modified `data.frame` to a new or existing object in the R workspace (`replaced.df` by default).

## Installation

To install this plugin, you will need R, RKWard, and the `devtools` (or `remotes`) package installed.

```r
local({
  ## Preparar
  require(devtools)
  ## Computar
  install_github(
    repo = "AlfCano/rk.gsub.sub"
  )
  ## Imprimir el resultado
  rk.header("Resultados de Instalar desde git")
})
```

**Restart RKWard:** Close and reopen RKWard. The plugin will be available in the top menu.

## How to Use

1. Find the plugin in the RKWard menu under **Data > Pattern Replacement (sub/gsub)**.
2. In the **Data & Pattern** tab:
   * Select your **Data frame** (the variable selector on the left will automatically focus on its columns).
   * Select one or more target columns in **Variables to process (x)** (`character` or `factor`).
   * Choose `gsub` or `sub`, and fill in the **Pattern** and **Replacement** fields (or check *Use NA*).
3. In the **Options & Output** tab:
   * Adjust **Matching Options** (`ignore.case`, `perl`, `fixed`, `useBytes`).
   * Set the **New column suffix** (e.g., `_rep`, or leave blank to overwrite the selected columns inside the output `data.frame`).
   * (Optional) Check **Convert results to factor**.
   * Specify the output object name in **Save result data frame to** (default: `replaced.df`).
4. Click **Preview** to inspect the first 50 rows of the processed columns.
5. Click **Submit** to create the updated `data.frame`.

## Examples & Practical Exercise

### Example 1: Cleaning Age Groups in the `esoph` Dataset

The `esoph` dataset has an `agegp` factor column with values like `"25-34"` and `"75+"`.

1. Load the data in R: `data(esoph)`
2. Open the plugin (**Data > Pattern Replacement (sub/gsub)**).
3. In **Data & Pattern**:
   * **Data frame:** `esoph`
   * **Variables to process (x):** `agegp`
   * **Function to use:** `Global replacement (gsub)`
   * **Pattern:** `[+-]` *(matches `+` or `-`)*
   * **Replacement:** *(leave blank)*
4. In **Options & Output**:
   * **fixed:** Unchecked, **perl:** Checked
   * **New column suffix:** `_rep`
5. Click **Submit**. The resulting `replaced.df` data frame will include `agegp_rep` with values like `"2534"` and `"75"`.

### Example 2: Replacing `NA` Values Inside a Data Frame

1. Create a test data frame in R:
   ```r
   test_df <- data.frame(color = c("Red", "Blue", NA, "Green"), stringsAsFactors = FALSE)
   ```
2. Open the plugin and select **Data frame:** `test_df` and **Variables to process (x):** `color`.
3. Check **Use NA as pattern** and type `Unknown` in **Replacement**.
4. Set **New column suffix** to `_clean` (or leave blank to overwrite `color`) and click **Submit**.

The resulting column will contain `"Red"`, `"Blue"`, `"Unknown"`, `"Green"`.

### Example 3 (Practical Exercise): Batch Cleaning Multiple Survey Columns

Use this short exercise to test **Auto-Focus**, **multi-variable selection**, and **live preview** simultaneously:

1. Run this in the RKWard console to simulate messy currency/text columns:
   ```r
   messy_survey <- data.frame(
     id = 1:4,
     income_jan = c("$12,500", "$8,000", NA, "$15,200"),
     income_feb = c("$13,000", "$8,500", "$9,100", NA),
     state = factor(c("21-Puebla", "09-CDMX", "14-Jalisco", "21-Puebla")),
     stringsAsFactors = FALSE
   )
   ```
2. Open **Data > Pattern Replacement (sub/gsub)**.
3. **Test Auto-Focus:** Select `messy_survey` in **Data frame** and confirm the left selector immediately filters to `id`, `income_jan`, `income_feb`, and `state`.
4. **Test Multi-Variable Batch Cleaning:**
   * Select **both** `income_jan` and `income_feb` in **Variables to process (x)**.
   * **Function to use:** `Global replacement (gsub)`
   * **Pattern:** `[$,]`
   * **Replacement:** *(leave blank)*
5. Go to **Options & Output**:
   * Uncheck **fixed** and check **perl**.
   * Set **New column suffix** to `_clean`.
6. Click **Preview** and verify that both `income_jan_clean` (`"12500"`, `"8000"`, `NA`, `"15200"`) and `income_feb_clean` (`"13000"`, `"8500"`, `"9100"`, `NA`) appear cleanly side-by-side.
7. Click **Submit** and inspect `replaced.df` in your workspace.

## Author

*   Alfonso Cano Robles
*   Assisted by Gemini, a large language model by Google.
