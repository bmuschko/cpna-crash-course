#!/usr/bin/env python3
"""Computes the five DORA metrics from a CSV of production deployments."""
import csv
import statistics
import sys
from datetime import datetime


def ts(value):
    # Parses the ISO timestamps used in the sample data.
    return datetime.fromisoformat(value)


def load(path):
    with open(path, newline="") as f:
        return [dict(r, committed_at=ts(r["committed_at"]), deployed_at=ts(r["deployed_at"]),
                     failed=r["failed"] == "yes",
                     restored_at=ts(r["restored_at"]) if r["restored_at"] else None,
                     on_platform=r["on_platform"] == "yes",
                     rework=r["rework"] == "yes") for r in csv.DictReader(f)]


def hours(delta):
    return delta.total_seconds() / 3600


def span(h):
    # Prints durations in hours below two days and in days above.
    return f"{h:.1f} h" if h < 48 else f"{h / 24:.1f} days"


def metrics(rows, weeks):
    services = len({r["service"] for r in rows})
    failed = [r for r in rows if r["failed"]]
    return {
        "deploys": len(rows),
        "freq": len(rows) / weeks / services,
        "lead": statistics.median(hours(r["deployed_at"] - r["committed_at"]) for r in rows),
        "cfr": len(failed) / len(rows),
        "recovery": statistics.median(hours(r["restored_at"] - r["deployed_at"]) for r in failed) if failed else 0.0,
        "rework": sum(r["rework"] for r in rows) / len(rows),
    }


def main(path):
    rows = load(path)
    adopters = {r["service"] for r in rows if r["on_platform"]}
    cutover = min(r["deployed_at"] for r in rows if r["on_platform"])
    first, last = min(r["deployed_at"] for r in rows), max(r["deployed_at"] for r in rows)
    before_w, after_w = (cutover - first).days / 7, (last - cutover).days / 7
    groups = [
        ("Adopters, before platform", [r for r in rows if r["service"] in adopters and not r["on_platform"]], before_w),
        ("Adopters, on platform", [r for r in rows if r["service"] in adopters and r["on_platform"]], after_w),
        ("Non-adopters, same period", [r for r in rows if r["service"] not in adopters and r["deployed_at"] >= cutover], after_w),
    ]
    print(f"{len(rows)} production deployments, {first:%Y-%m-%d} to {last:%Y-%m-%d}, platform cutover {cutover:%Y-%m-%d}\n")
    print(f"{'Group':<27}{'Deploys/wk':>11}{'Lead time':>12}{'Recovery':>11}{'Fail rate':>11}{'Rework':>9}")
    results = {}
    for name, rs, weeks in groups:
        m = metrics(rs, weeks)
        results[name] = m
        print(f"{name:<27}{m['freq']:>11.1f}{span(m['lead']):>12}{span(m['recovery']):>11}{m['cfr']:>11.0%}{m['rework']:>9.0%}")
    b, a, n = (results[g[0]] for g in groups)
    print(f"\nThroughput: {a['freq'] / b['freq']:.1f}x deploys per service, lead time {b['lead'] / a['lead']:.1f}x shorter, recovery {b['recovery'] / a['recovery']:.1f}x faster")
    print(f"Instability: fail rate {b['cfr']:.0%} to {a['cfr']:.0%}, rework rate {b['rework']:.0%} to {a['rework']:.0%}")
    print(f"Control group: non-adopters deploy {n['freq']:.1f}/wk with a {n['cfr']:.0%} fail rate and a {n['rework']:.0%} rework rate")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "deployments.csv")
