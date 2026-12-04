# Week 3 – Lambda, Kappa and Lakehouse Architecture

## 1. Lambda and Kappa Architecture

### Lambda Architecture

The batch processing path uses Google Cloud Storage, Apache Spark on Dataproc and BigQuery. Historical freight events are processed using Spark to calculate carrier reliability.

The batch job successfully generated 18 result rows covering six carriers across three arrival dates.

### Kappa Architecture

The Kappa architecture uses Apache Kafka for event ingestion and replay, Apache Beam on Dataflow for stream processing, and BigQuery for storing the processed results.

The replay and stream reliability tables exist in BigQuery. However, both contained zero records during validation. Therefore, the successful end-to-end operation of the Kappa replay path could not be confirmed.

## 2. Batch, Stream and Gold Comparison

In Workshop 8, the batch reliability table returned 18 rows, while the stream comparison returned NULL values.

In Workshop 9, the raw freight archive was exported to Databricks and processed using the Medallion Architecture.

| Layer | Result |
|---|---|
| Bronze | 300,775 raw event records |
| Silver | 300,775 cleaned event records |
| Distinct Silver events | 300,775 |
| Records removed | 0 |

No records needed to be removed based on the implemented null checks and deduplication rules.

The Gold table was created from the Silver layer to calculate carrier reliability. The comparison returned 18 rows, with matching Batch and Gold shipment arrival counts in the displayed results.

The Stream CSV was empty because its source BigQuery table contained zero records. An empty temporary view with the required schema was used to complete the comparison without generating artificial data. The Stream results remain unavailable.

The Gold table is a suitable candidate for business reporting, subject to further validation of all reliability metrics.

## 3. Delta Lake Time Travel

Delta Lake maintains table version history through its transaction log. The original Silver table was recorded as version 0.

The Time Travel exercise demonstrates how an accidental overwrite can be recovered by restoring an earlier table version without reprocessing the Bronze data.

## 4. Machine Learning and MLflow

Two Logistic Regression models were trained using 38,263 arrived ocean shipments, approximately 45% of which reported delays.

| Metric | Lane only | With carrier |
|---|---:|---:|
| Test accuracy | 55.1% | 74.0% |
| Test balanced accuracy | 50.0% | 74.3% |
| Always-on-time baseline | 55.1% | 55.1% |
| Training accuracy | 55.1% | 73.6% |
| Training F1 score | 39.2% | 73.7% |
| Training log loss | 0.688 | 0.496 |

Adding carrier information improved test accuracy by 18.9 percentage points and balanced accuracy by 24.3 percentage points.

MLflow was used to track model parameters, metrics and artifacts. The second model could support shippers in comparing predicted delay risks across candidate carriers.

## 5. Lakehouse Recommendation

A lakehouse would be useful for the launch customer when historical data processing, data cleaning, version control and machine learning are required within a unified platform.

Databricks provides Bronze, Silver and Gold layers, Delta Lake Time Travel and MLflow experiment tracking.

However, if the customer primarily requires SQL analytics, dashboards and business reporting, BigQuery may be sufficient. Introducing another platform could increase architectural complexity, operational effort and cost.

I recommend retaining BigQuery for existing reporting requirements and considering Databricks for advanced analytics and machine learning where it provides additional business value.

## Conclusion

The workshop demonstrated batch processing, streaming architecture, lakehouse data processing, Delta Lake versioning and machine learning. Batch and Gold results showed consistency in the displayed arrival counts, while the missing Stream data remains a limitation requiring further investigation.
