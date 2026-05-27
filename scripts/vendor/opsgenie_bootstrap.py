#!/usr/bin/env python3
import argparse
import json
import os
import sys
import urllib.request


def api_host(region: str) -> str:
    return "api.eu.opsgenie.com" if region.lower() == "eu" else "api.opsgenie.com"


def request(method: str, url: str, api_key: str, payload=None):
    data = None if payload is None else json.dumps(payload).encode("utf-8")
    req = urllib.request.Request(
        url=url,
        data=data,
        headers={
            "Content-Type": "application/json",
            "Authorization": f"GenieKey {api_key}",
        },
        method=method,
    )
    with urllib.request.urlopen(req, timeout=20) as resp:
        return resp.status, resp.read().decode("utf-8")


def main():
    p = argparse.ArgumentParser(description="Opsgenie bootstrap (teams/schedules/escalations) - dry-run friendly")
    p.add_argument("--region", default=os.environ.get("OPSGENIE_REGION", "us"))
    p.add_argument("--api-key", default=os.environ.get("OPSGENIE_API_KEY", ""))
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--team-name", default=os.environ.get("OPSGENIE_TEAM", "sre-demo"))
    args = p.parse_args()

    if not args.api_key and not args.dry_run:
        print("Missing --api-key (or OPSGENIE_API_KEY). Use --dry-run to just print payloads.", file=sys.stderr)
        sys.exit(2)

    host = api_host(args.region)

    team_payload = {
        "name": args.team_name,
        "description": "SRE demo team created by bootstrap script",
    }

    if args.dry_run:
        print(json.dumps({"team_create": team_payload}, indent=2))
        return

    status, body = request("POST", f"https://{host}/v2/teams", args.api_key, team_payload)
    print(f"team_create status={status} body={body}")


if __name__ == "__main__":
    main()

