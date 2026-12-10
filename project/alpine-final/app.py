import base64, json, os
from datetime import datetime, timezone
from flask import Flask, request
from google.cloud import bigquery

app = Flask(__name__)

from transform import normalize

@app.post("/")
def receive():
    try:
        msg = request.get_json()["message"]
        event = json.loads(base64.b64decode(msg["data"],validate=True))
        if not isinstance(event,dict): raise ValueError("Expected object")
        row = normalize(event)
        if row is None: return "",204
        row["published_at"] = msg["publishTime"]
    except (ValueError,TypeError,KeyError,AttributeError) as exc:
        app.logger.warning("Rejected invalid message: %s",exc)
        return "",204
    try:
        errors = bigquery.Client().insert_rows_json(os.environ["TABLE_ID"],[row],row_ids=[row["event_id"]])
        if errors: raise RuntimeError(str(errors))
    except Exception:
        app.logger.exception("BigQuery write failed; Pub/Sub will retry")
        return "",500
    return "",204
