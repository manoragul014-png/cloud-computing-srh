
#!/usr/bin/env bash
set -euo pipefail

P="${1:?Project ID required}"

python3 - <<'PY' | while IFS= read -r event; do
import json
import uuid
from datetime import datetime, timezone, timedelta

now = datetime.now(timezone.utc)

lanes = (
    "NLRTM-USHOU",
    "KRPUS-USLGB",
    "CNNGB-DEHAM",
    "GBFXT-CNSHA"
)

planned = now - timedelta(hours=48)

for lane in lanes:
    for delay_hours in (-1, 12, 30):
        actual = planned + timedelta(hours=delay_hours)

        print(json.dumps(dict(
            event_id=str(uuid.uuid4()),
            shipment_id=str(uuid.uuid4()),
            shipper_id="SHP01",
            mode="ocean",
            lane=lane,
            planned_arrival=planned.isoformat(),
            actual_arrival=actual.isoformat()
        )))
PY

gcloud pubsub topics publish alpine-ocean \
    --project="$P" \
    --message="$event"

done

echo "Wait for delivery, then run bash results.sh $P"
