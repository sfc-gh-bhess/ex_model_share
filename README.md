# Sharing ML Models via Snowflake Native App Framework

This example demonstrates how to share machine learning models from one Snowflake account
to another using the Native App Framework.

## What You'll Learn

- Training a model and logging it to the Snowflake Model Registry
- Exporting model artifacts into a Native App Application Package
- Creating a setup script that recreates the model in the consumer account
- Exposing a feature engineering stored procedure
- Sharing the app via a listing (private or internal marketplace)
- Installing and using the shared model as a consumer

## Architecture

```
Provider Account                          Consumer Account
┌─────────────────────────────┐          ┌─────────────────────────────┐
│                             │          │                             │
│  Train Ridge Models         │          │  Install App                │
│         │                   │          │         │                   │
│         ▼                   │          │         ▼                   │
│  Model Registry             │          │  RIDGE_DIABETES Model       │
│  (RIDGE_DIABETES)           │          │  ├── Version ALPHA_1        │
│  ├── Version ALPHA_1        │          │  └── Version ALPHA_10       │
│  └── Version ALPHA_10       │          │                             │
│         │                   │          │  TRANSFORM_FEATURES SP      │
│         ▼                   │          │         │                   │
│  Export Artifacts ──────────┤          │         ▼                   │
│         │                   │  Listing │  Consumer's Tables          │
│         ▼                   │ ───────► │  (raw data → features)      │
│  APPLICATION PACKAGE        │          │         │                   │
│  (EX_MODEL_SHARING_PKG)     │          │         ▼                   │
│                             │          │  Predictions                │
└─────────────────────────────┘          └─────────────────────────────┘
```

## Project Structure

```
├── README.md                       # This file
├── provider/
│   ├── provider_notebook.ipynb     # Provider workflow (run in Snowflake)
│   └── app_src/                    # Native App source files (for reference)
│       ├── manifest.yml            # App manifest
│       ├── setup.sql               # Setup script run at install time
│       └── readme.md               # App readme shown in Snowsight
└── consumer/
    └── consumer_notebook.ipynb     # Consumer workflow (run in Snowflake)
```

## Prerequisites

- **Two Snowflake accounts** (or one account for testing both roles)
- **ACCOUNTADMIN** role (or equivalent privileges)
- **Snowflake Notebook with SPCS runtime** (for running the notebooks)
- A warehouse for compute

## Quick Start

### Provider Side

1. Import `provider/provider_notebook.ipynb` into Snowflake as a Notebook (SPCS runtime)
2. Run all cells in order
3. When prompted, create a listing in Snowsight to share with the consumer account

### Consumer Side

1. Install the app from the listing (or from the application package if same account)
2. Import `consumer/consumer_notebook.ipynb` into Snowflake as a Notebook (SPCS runtime)
3. Run all cells in order

## Model Details

| Property | Value |
|----------|-------|
| Algorithm | Ridge Regression (sklearn.linear_model.Ridge) |
| Dataset | sklearn diabetes dataset (442 samples, 10 features) |
| Version ALPHA_1 | alpha=1.0 (light regularization) |
| Version ALPHA_10 | alpha=10.0 (heavy regularization) |
| Input Features | AGE, SEX, BMI, BP, S1, S2, S3, S4, S5, S6 (all FLOAT) |
| Output | Disease progression score (continuous FLOAT) |

## Key Concepts Demonstrated

### Provider
- `snowflake.ml.registry.Registry.log_model()` -- log models to the registry
- `CREATE APPLICATION PACKAGE` -- create the app container
- Exporting model artifacts from registry to stage
- `ALTER APPLICATION PACKAGE ... ADD VERSION` -- versioning
- `SET DEFAULT RELEASE DIRECTIVE` -- make version installable

### Consumer
- `DESCRIBE VIEW <app>.app_code.RAW_DATA_TEMPLATE` -- discover expected input schema
- `CREATE TABLE ... LIKE <app>.app_code.FEATURE_TEMPLATE` -- create tables from templates
- `GRANT ... TO APPLICATION` -- grant access to consumer tables
- `CALL <app>.app_code.TRANSFORM_FEATURES(...)` -- feature engineering
- `<app>.app_code.RIDGE_DIABETES!PREDICT(...) USING (VERSION => ...)` -- inference
- Comparing predictions across model versions

## Cleanup

### Provider
```sql
DROP APPLICATION PACKAGE IF EXISTS EX_MODEL_SHARING_PKG;
DROP DATABASE IF EXISTS EX_MODEL_SHARING;
```

### Consumer
```sql
DROP APPLICATION IF EXISTS EX_MODEL_SHARING_APP;
DROP DATABASE IF EXISTS EX_CONSUMER_DATA;
```
