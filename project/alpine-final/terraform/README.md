# Alpine Outdoor – Terraform Infrastructure

## Overview

This directory contains the Infrastructure as Code (IaC) configuration for the Alpine Outdoor freight analytics platform (SHP01).

The platform uses a serverless, event-driven architecture on Google Cloud, designed to meet the customer's freshness, shipment reliability and monthly budget requirements.

## Infrastructure Components

| File | Purpose |
|---|---|
| versions.tf | Terraform and Google Cloud provider configuration |
| variables.tf | Configurable deployment parameters |
| main.tf | VPC, subnet, service accounts, IAM and BigQuery resources |
| streaming.tf | Pub/Sub ingestion and Cloud Run processing |
| archive.tf | Cloud Storage event archiving |
| analytics.tf | BigQuery business dashboard view and Cloud Monitoring |
| outputs.tf | Infrastructure resource identifiers and service endpoints |

## Deployment Configuration

- Google Cloud project: mano-515116
- Region: europe-west3
- Customer: Alpine Outdoor (SHP01)
- Transport mode: Ocean freight
- Architecture: Kappa-style streaming architecture
- Processing service: Cloud Run
- Messaging service: Pub/Sub
- Analytical storage: BigQuery
- Historical event archive: Cloud Storage
- Visualization: Looker Studio
- Operational monitoring: Cloud Monitoring

## Validation

The Terraform configuration was validated using:

    terraform init -backend=false
    terraform fmt
    terraform validate

Validation completed successfully using Terraform v1.17.3 and Google provider v7.46.2.

## Deployment Status

The original platform was deployed using Google Cloud CLI commands and deployment scripts.

This Terraform configuration documents the core infrastructure as code.

Terraform apply was intentionally not executed because the resources already exist in Google Cloud. Applying the configuration without importing existing resources could cause resource conflicts.

Existing resources must be imported and the Terraform plan reviewed before transferring infrastructure management to Terraform.

Successful configuration validation does not establish that the Terraform configuration has been applied or that it exactly matches every live resource.

## Cost Considerations

The architecture minimizes infrastructure costs through:

- Cloud Run scale-to-zero configuration.
- Request-based serverless processing.
- Managed Pub/Sub messaging.
- Partitioned BigQuery storage.
- Controlled analytical query consumption.
- Historical event archiving.

The estimated monthly operating cost is USD 7.25, including contingency, against the customer's USD 20 monthly budget under the documented workload assumptions.

Actual production costs remain to be validated.

## Security

The architecture uses dedicated service accounts, scoped IAM permissions, authenticated Pub/Sub delivery and a custom VPC network.

Terraform state files, credentials and downloaded provider binaries must not be committed to GitHub.

## Conclusion

The Terraform configuration provides a validated Infrastructure as Code representation of the Alpine Outdoor platform and supports future reproducibility, infrastructure maintenance and architectural evolution.
