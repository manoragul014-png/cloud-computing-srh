
#!/usr/bin/env bash
set -euo pipefail

P="${1:?Project ID required}"

bq --project_id="$P" \
--location=europe-west3 \
query --use_legacy_sql=false "

WITH unique_events AS (
  SELECT * REPLACE (
    (
      actual_arrival <= TIMESTAMP_ADD(
        planned_arrival, INTERVAL 24 HOUR
      )
    ) AS on_time
  )
  FROM \`$P.alpine_final.arrivals\`

  WHERE received_at >= TIMESTAMP_SUB(
    CURRENT_TIMESTAMP(), INTERVAL 1 DAY
  )

  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY shipment_id
    ORDER BY received_at DESC, event_id DESC
  ) = 1
)

SELECT
  lane,
  COUNT(*) AS shipments,
  ROUND(100 * AVG(IF(on_time,1,0)),2) AS on_time_pct,

  ROUND(MAX(TIMESTAMP_DIFF(
    received_at,published_at,SECOND
  ))/60.0,2) AS max_processing_minutes,

  COUNTIF(TIMESTAMP_DIFF(
    received_at,published_at,SECOND
  ) > 900) AS late_processing,

  IF(
    AVG(IF(on_time,1,0)) >= 0.55,
    'PASS',
    'FAIL'
  ) AS reliability_target

FROM unique_events
GROUP BY lane
ORDER BY lane"
