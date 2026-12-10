
from datetime import datetime, timezone, timedelta


def normalize(event):
    if event.get("shipper_id") != "SHP01" or event.get("mode") != "ocean":
        return None

    required = (
        "event_id",
        "shipment_id",
        "lane",
        "planned_arrival",
        "actual_arrival"
    )

    if any(not isinstance(event.get(k), str) or not event[k]
           for k in required):
        raise ValueError("Missing or invalid event fields")

    def parse(value):
        t = datetime.fromisoformat(value.replace("Z", "+00:00"))

        if t.tzinfo is None:
            raise ValueError("Timezone required")

        return t.astimezone(timezone.utc)

    planned = parse(event["planned_arrival"])
    actual = parse(event["actual_arrival"])

    return dict(
        event_id=event["event_id"],
        shipment_id=event["shipment_id"],
        lane=event["lane"],
        planned_arrival=planned.isoformat(),
        actual_arrival=actual.isoformat(),
        on_time=actual <= planned + timedelta(hours=24),
        received_at=datetime.now(timezone.utc).isoformat()
    )
