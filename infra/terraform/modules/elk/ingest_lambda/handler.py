import base64
import gzip
import json
import os
import time
import urllib.request
from typing import Any, Dict, List


def _post_bulk(es_url: str, lines: List[str]) -> Dict[str, Any]:
    body = ("\n".join(lines) + "\n").encode("utf-8")
    req = urllib.request.Request(
        url=f"{es_url}/_bulk",
        data=body,
        headers={"Content-Type": "application/x-ndjson"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=10) as resp:
        return {"status": resp.status, "body": resp.read().decode("utf-8")[:4000]}


def handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    es_url = os.environ["ELASTICSEARCH_URL"].rstrip("/")
    index_name = os.environ.get("INDEX_NAME", "logs")

    # CloudWatch Logs subscriptions deliver base64+gzip data.
    data = event.get("awslogs", {}).get("data", "")
    if not data:
        return {"ok": True, "skipped": True}

    decoded = base64.b64decode(data)
    decompressed = gzip.decompress(decoded)
    payload = json.loads(decompressed.decode("utf-8"))

    log_events = payload.get("logEvents", [])
    now_ms = int(time.time() * 1000)

    bulk_lines: List[str] = []
    for e in log_events:
        bulk_lines.append(json.dumps({"index": {"_index": index_name}}))
        doc = {
            "@timestamp": e.get("timestamp", now_ms),
            "message": e.get("message", ""),
            "logGroup": payload.get("logGroup"),
            "logStream": payload.get("logStream"),
            "owner": payload.get("owner"),
            "subscriptionFilters": payload.get("subscriptionFilters", []),
        }
        bulk_lines.append(json.dumps(doc))

    result = _post_bulk(es_url, bulk_lines)
    return {"ok": True, "ingested": len(log_events), "es": result}

