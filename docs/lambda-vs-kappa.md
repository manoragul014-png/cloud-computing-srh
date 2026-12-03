
# Workshop 8 – Lambda vs Kappa Architecture

**Date:** December 3, 2026  
**Project:** Freight Data Processing and Carrier Reliability  
**Project ID:** mano-515116

## 1. Objective

The objective of this workshop was to calculate daily ocean freight carrier reliability using two different data processing architectures: Lambda architecture through Spark batch processing and Kappa architecture through Kafka streaming replay.

Both approaches use the same reliability SQL query to calculate:

- Number of shipments arrived.
- Number of shipments delayed.
- On-time share for each carrier and arrival date.

## 2. Lambda vs Kappa Comparison

| Criteria | Lambda Architecture | Kappa Architecture |
|---|---|---|
| Data source | Cloud Storage raw archive | Kafka event log |
| Processing engine | Apache Spark on Dataproc | Apache Beam on Dataflow and BigQuery |
| Processing method | Batch processing | Streaming replay |
| Execution time | Approximately 3 minutes for the successful Spark job, excluding cluster creation and troubleshooting | Full execution time not verified |
| Computing resources | Single-node Dataproc cluster with 4 vCPUs | Dataflow streaming worker and existing Kafka infrastructure |
| Running cost | Dataproc, Cloud Storage and BigQuery | Dataflow, Kafka and BigQuery |
| Actual cost | Not measured separately | Not measured separately |
| Code maintenance | Separate batch and streaming processing paths | Reuses the existing streaming pipeline |
| SQL logic | Shared reliability.sql | Shared reliability.sql |
| Results | 18 successfully generated rows | No matching stream values |
| Validation status | Successfully validated | Not yet validated |

## 3. Reliability Query

The reliability query was implemented using LEFT JOIN, COUNT DISTINCT, GROUP BY and ROUND functions.

COUNT DISTINCT was used to avoid counting duplicate shipment records. LEFT JOIN ensured that shipments without reported delays were also included.

The on-time share was calculated using:

On-time share = (Shipments arrived - Shipments delayed) / Shipments arrived

The result was rounded to three decimal places.

## 4. Lambda Batch Processing Results

The Spark batch job successfully processed the raw freight archive and generated 18 rows in the BigQuery table:

`freight.carrier_reliability_batch`

The results covered six carriers across three arrival dates.

| Carrier | Nov 29, 2026 | Nov 30, 2026 | Dec 1, 2026 |
|---|---:|---:|---:|
| ATL | 17.6% | 16.9% | 15.0% |
| BLC | 32.8% | 31.3% | 32.0% |
| HRZ | 100% | 100% | 100% |
| KST | 56.3% | 58.7% | 60.8% |
| NWL | 77.9% | 77.6% | 78.2% |
| ORS | 45.8% | 45.2% | 42.7% |

### Key Findings

- HRZ achieved a 100% on-time share with no reported delays among arrived shipments.
- NWL maintained a stable on-time share of approximately 78%.
- KST showed continuous improvement from 56.3% to 60.8%.
- ORS showed a gradual decline in reliability.
- ATL recorded the lowest on-time share, decreasing from 17.6% to 15.0%.

These findings represent the workshop dataset.

## 5. Spark Execution Plan

The Spark physical execution plan showed the following operations:

- Exchange hashpartitioning
- Exchange rangepartitioning
- BroadcastExchange
- BroadcastHashJoin
- HashAggregate

The Exchange operations demonstrate how Spark redistributes data for joining, grouping and sorting.

The Spark job completed successfully with the status DONE. The Dataproc cluster was deleted after verifying the results in BigQuery to release computing resources and avoid unnecessary charges.

## 6. Kappa Replay and Comparison Results

The replay pipeline was launched to process historical Kafka events using the existing streaming code.

The comparison query, compare.sql, was executed in BigQuery twice, at approximately 6:27 PM and 6:31 PM on December 3, 2026.

Both executions returned the same results.

| Validation metric | Result |
|---|---|
| Total comparison rows | 18 |
| Batch arrival counts | Available |
| Stream arrival counts | NULL for all 18 rows |
| Batch on-time share | Available |
| Stream on-time share | NULL for all 18 rows |
| Results matched | No |

The Lambda architecture successfully generated the expected reliability results. However, the corresponding Kappa results were not available at the time of comparison.

Possible reasons include:

- The Kafka replay pipeline had not completed processing.
- The stream reliability table was generated before all replay events became available.
- The replay table did not contain matching shipment records.
- Pending Dataflow processing or BigQuery writes.

The exact root cause has not been confirmed. Further validation of the Kafka consumer lag, Dataflow job status and replay event table is required.

NULL values indicate missing comparison results rather than zero shipments.

## 7. Execution Time and Cost

The successful Spark batch job took approximately three minutes, excluding infrastructure setup and earlier troubleshooting.

The complete Kappa replay execution time could not be verified.

Lambda requires separate computing resources for batch processing, while Kappa can reuse the existing streaming pipeline.

The exact cost of each processing path was not measured separately. Therefore, a direct numerical cost comparison cannot be provided.

## 8. Recommended Architecture for the Launch Customer

I would recommend Kappa architecture for the launch customer's real-time freight monitoring system, provided that replay processing is successfully validated.

The main reasons are:

- Reuses the existing streaming pipeline.
- Reduces duplicated processing code.
- Simplifies code maintenance.
- Supports real-time processing.
- Allows historical events to be reprocessed when sufficient Kafka retention is available.

However, since the current Kappa results have not been successfully validated, I would retain the Lambda batch architecture and raw archive as a fallback for historical analysis and data recovery.

## 9. Conclusion

This workshop demonstrated two different approaches to building a carrier reliability table using the same SQL logic.

The Lambda batch path was successfully implemented, executed and validated in BigQuery. The Kappa replay path was initiated, but the comparison returned NULL values for all corresponding stream results in both executions.

The workshop highlighted the importance of complete event processing, data consistency, resource management and validation when selecting a data processing architecture.
