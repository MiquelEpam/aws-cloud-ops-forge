#!/usr/bin/env python3
import argparse
import json
import os
import sys


def main():
    p = argparse.ArgumentParser(description="Elastic Cloud bootstrap placeholder (dry-run friendly)")
    p.add_argument("--dry-run", action="store_true")
    p.add_argument("--api-key", default=os.environ.get("ELASTIC_CLOUD_API_KEY", ""))
    p.add_argument("--deployment-name", default=os.environ.get("ELASTIC_DEPLOYMENT_NAME", "sre-demo-elk"))
    args = p.parse_args()

    payload = {
        "deployment": {
            "name": args.deployment_name,
            "note": "This repo supports an Elastic Cloud (vendor) path, but defaults to ECS self-managed ELK.",
        }
    }

    if args.dry_run or not args.api_key:
        if not args.api_key and not args.dry_run:
            print("Missing API key; printing payload (use --dry-run to silence this warning).", file=sys.stderr)
        print(json.dumps(payload, indent=2))
        return

    # Intentionally not executing calls by default: vendor API shapes change.
    print(json.dumps(payload, indent=2))
    print("TODO: wire Elastic Cloud API calls for your org account.", file=sys.stderr)


if __name__ == "__main__":
    main()

