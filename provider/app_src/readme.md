# Ridge Diabetes Model

This app provides a Ridge regression model trained on the sklearn diabetes dataset.

## Available Model Versions

| Version | Alpha | Description |
|---------|-------|-------------|
| ALPHA_1 | 1.0 | Light regularization - higher variance, more complex |
| ALPHA_10 | 10.0 | Heavy regularization - lower variance, simpler |

## Features (Input Columns)

The model expects 10 numeric features: AGE, SEX, BMI, BP, S1, S2, S3, S4, S5, S6.
All features are standardized (mean=0, std=1) float values from the diabetes dataset.

## Schema Templates

The app provides two template views that show the expected table schemas:

- **`app_code.RAW_DATA_TEMPLATE`** -- Expected shape of your raw input data
- **`app_code.FEATURE_TEMPLATE`** -- Expected shape of the engineered features (model input)

To inspect the expected schema:
```sql
DESCRIBE VIEW <app_name>.app_code.RAW_DATA_TEMPLATE;
DESCRIBE VIEW <app_name>.app_code.FEATURE_TEMPLATE;
```

To create tables with the right schema:
```sql
CREATE TABLE my_db.my_schema.raw_data LIKE <app_name>.app_code.RAW_DATA_TEMPLATE;
CREATE TABLE my_db.my_schema.features LIKE <app_name>.app_code.FEATURE_TEMPLATE;
```

## Setup

Before using the feature engineering procedure, grant the app access to your tables:

```sql
GRANT USAGE ON DATABASE <your_db> TO APPLICATION <app_name>;
GRANT USAGE ON SCHEMA <your_db>.<your_schema> TO APPLICATION <app_name>;
GRANT SELECT ON TABLE <your_raw_data_table> TO APPLICATION <app_name>;
GRANT SELECT, INSERT ON TABLE <your_features_table> TO APPLICATION <app_name>;
```

## Usage

### Single Prediction
```sql
SELECT <app_name>.app_code.RIDGE_DIABETES!PREDICT(
    0.05, -0.04, 0.06, 0.02, -0.04, -0.03, -0.04, 0.07, 0.01, -0.02
) USING (VERSION => 'ALPHA_1');
```

### Feature Engineering
```sql
-- Create your features table from the template
CREATE TABLE my_db.my_schema.features
  LIKE <app_name>.app_code.FEATURE_TEMPLATE;

-- Transform raw data into features
CALL <app_name>.app_code.TRANSFORM_FEATURES(
  'my_db.my_schema.raw_data',
  'my_db.my_schema.features'
);
```

### Bulk Prediction
```sql
SELECT *,
  <app_name>.app_code.RIDGE_DIABETES!PREDICT(*)
    USING (VERSION => 'ALPHA_1') AS pred_v1,
  <app_name>.app_code.RIDGE_DIABETES!PREDICT(*)
    USING (VERSION => 'ALPHA_10') AS pred_v2
FROM my_db.my_schema.features;
```
