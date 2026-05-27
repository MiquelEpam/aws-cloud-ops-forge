#!/usr/bin/env python3
import argparse
import math
import sys
import yaml


def main():
    p = argparse.ArgumentParser(description="Compute SLO error budget from config.")
    p.add_argument("--slo-file", default="monitoring/slo/slo.yaml")
    p.add_argument("--slo", default="availability_30d")
    args = p.parse_args()

    with open(args.slo_file, "r", encoding="utf-8") as f:
        cfg = yaml.safe_load(f)

    slo = cfg["slos"][args.slo]
    objective = float(slo["objective"])

    if objective > 100 or objective <= 0:
        print("Objective must be (0,100].", file=sys.stderr)
        sys.exit(2)

    budget = 100.0 - objective
    print(f"slo={args.slo} objective={objective:.4f}% error_budget={budget:.4f}%")


if __name__ == "__main__":
    main()

