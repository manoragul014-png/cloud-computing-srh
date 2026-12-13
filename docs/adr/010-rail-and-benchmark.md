# ADR 010: Monday rail CSV ingestion

## Status
Proposed

Date: 2026-12-13

## Context
Shipper: Alpine Outdoor (SHP01).

Alpine introduces rail routes CNCKG-DEDUI and CNWUH-DEHAM. Partners deliver CSV files by SFTP every Monday.

## Options considered
1. **Option 1:** Manual CSV upload.
2. **Option 2:** Separate dedicated batch-processing platform.
3. **Option 3:** Scheduled serverless SFTP poller using the existing event pipeline.

## Decision
Option 3. Poll every 15 minutes on Mondays. Verify host keys, preserve file hashes, validate rows and normalize events before publishing to Pub/Sub.

**Priority:** Now. Additional dedicated clusters and always-running disaster recovery are not justified by the current forecast.

## Consequences
- **Cost:** Scheduler, Secret Manager and Cloud Run usage are included in the redesign forecast.
- **Freshness:** Measure freshness from the time the partner file becomes available.
- **Complexity:** CSV validation, retries, duplicate prevention and quarantine.
- **What gets harder:** Late files, schema changes and partner connectivity.
