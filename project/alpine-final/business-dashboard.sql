
CREATE OR REPLACE VIEW
  `mano-515116.alpine_final.business_dashboard` AS

WITH unique_shipments AS (
  SELECT * REPLACE (
    (
      actual_arrival <= TIMESTAMP_ADD(
        planned_arrival, INTERVAL 24 HOUR
      )
    ) AS on_time
  )
  FROM `mano-515116.alpine_final.arrivals`
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY shipment_id
    ORDER BY received_at DESC, event_id DESC
  ) = 1
)

SELECT
  lane,
  COUNT(*) AS total_shipments,
  COUNTIF(on_time) AS on_time_shipments,
  COUNTIF(NOT on_time) AS delayed_shipments,

  ROUND(100 * AVG(IF(on_time, 1, 0)), 2)
    AS reliability_pct,

  55 AS reliability_target_pct,

  ROUND(AVG(TIMESTAMP_DIFF(
    received_at, published_at, SECOND
  )) / 60.0, 2) AS avg_processing_minutes,

  ROUND(MAX(TIMESTAMP_DIFF(
    received_at, published_at, SECOND
  )) / 60.0, 2) AS max_processing_minutes,

  15 AS freshness_target_minutes,

  IF(
    AVG(IF(on_time, 1, 0)) >= 0.55,
    'PASS',
    'FAIL'
  ) AS reliability_status

FROM unique_shipments
GROUP BY lane;
