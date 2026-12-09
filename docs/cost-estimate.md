# Cost estimate

Launch customer: Alpine Outdoor (SHP01)
Monthly budget: $20 (configured as €20 in GCP)
Freshness target: 15 minutes
Project: mano-515116

## What you've spent so far

Source: Google Cloud Billing → Reports
Period: 16 November 2026 to 9 December 2026
Grouped by: Service
Promotional credits: Excluded
Currency: EUR

| Service | Spent so far | What it was |
|---|---:|---|
| Compute Engine | €36.11 | Virtual machines and Kubernetes worker nodes |
| Kubernetes Engine | €0.00 | Kubernetes cluster management, covered by remaining savings |
| Dataflow | €0.31 | Streaming data processing |
| Dataproc | Not listed | Spark-based batch processing |
| BigQuery | €0.02 | Data storage and analytical SQL queries |
| Cloud Storage | €0.02 | Storage of raw freight data and other files |
| Pub/Sub | €0.00 | Event ingestion and messaging |
| App Engine | Not listed | Application hosting |
| Cloud Monitoring | €2.47 | Infrastructure and pipeline monitoring |
| Networking | €0.00 | Network usage, covered by remaining savings |
| **Total** | **€38.92** | Reported cost excluding promotional credits |

Note: The total usage cost before savings was €76.98.
The reported subtotal after excluding promotional credits
was €38.92. Minor rounding differences may occur.

### Findings

- Compute Engine was the largest expense, accounting
  for approximately 92.8% of the reported cost.
- The workshop expenditure already exceeds the
  configured monthly customer budget of €20 by €18.92.
- Alpine Outdoor is a cost-focused customer, so reducing
  unnecessary infrastructure usage is important.
- A production platform requires further cost estimation
  because it must operate continuously.

## What it would cost for a month in production

The workshops switch things off at the end of each session.
The production platform must operate continuously for
approximately 730 hours per month.

| Part of your platform | What runs | Per month |
|---|---|---|
| | | |
| | | |
| | | |
| **Total** | | |

To be completed during the project lab.

## Against the budget

- Total monthly production cost against the budget: TBD.
- Most expensive production component and justification: TBD.
- Cost optimisation strategy and customer trade-offs: TBD.
