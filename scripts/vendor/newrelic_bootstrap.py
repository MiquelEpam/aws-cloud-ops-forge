#!/usr/bin/env python3
import argparse
import json
import os
import sys
import urllib.request


def gql_request(api_key: str, payload: dict) -> dict:
    req = urllib.request.Request(
        url="https://api.newrelic.com/graphql",
        data=json.dumps(payload).encode("utf-8"),
        headers={
            "Content-Type": "application/json",
            "API-Key": api_key,
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode("utf-8"))


def load_dashboard(path: str, account_id: int) -> dict:
    with open(path, "r", encoding="utf-8") as f:
        doc = json.load(f)

    # Replace placeholders in-place (minimal: accountId in widgets).
    for page in doc.get("pages", []):
        for w in page.get("widgets", []):
            raw = w.get("rawConfiguration", {})
            for q in raw.get("nrqlQueries", []):
                q["accountId"] = account_id
    return doc


def main():
    p = argparse.ArgumentParser(description="Provision New Relic dashboards/alerts (dry-run friendly)")
    p.add_argument("--api-key", default=os.environ.get("NEW_RELIC_API_KEY", ""))
    p.add_argument("--account-id", type=int, default=int(os.environ.get("NEW_RELIC_ACCOUNT_ID", "0") or 0))
    p.add_argument("--dashboard-json", default="monitoring/newrelic/dashboards/aws-cloud-ops-forge.json")
    p.add_argument("--dry-run", action="store_true")
    args = p.parse_args()

    dashboard = load_dashboard(args.dashboard_json, args.account_id)

    mutation = """
      mutation($accountId: Int!, $dashboard: DashboardInput!) {
        dashboardCreate(accountId: $accountId, dashboard: $dashboard) {
          entityResult { guid name }
          errors { description type }
        }
      }
    """

    payload = {"query": mutation, "variables": {"accountId": args.account_id, "dashboard": dashboard}}

    if args.dry_run or not args.api_key or not args.account_id:
        if (not args.api_key or not args.account_id) and not args.dry_run:
            print("Missing NEW_RELIC_API_KEY or NEW_RELIC_ACCOUNT_ID; printing GraphQL payload.", file=sys.stderr)
        print(json.dumps(payload, indent=2))
        return

    resp = gql_request(args.api_key, payload)
    print(json.dumps(resp, indent=2))


if __name__ == "__main__":
    main()

