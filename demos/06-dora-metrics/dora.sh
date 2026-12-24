#!/usr/bin/env bash
# Computes the five DORA metrics from a CSV of production deployments.
set -euo pipefail

awk -F, '
# Converts a timestamp such as 2026-01-05T13:50 to minutes since a fixed date.
function to_minutes(ts,   p, y, m) {
  split(ts, p, /[-T:]/)
  y = p[1]; m = p[2]
  if (m <= 2) { y--; m += 12 }
  return 1440 * (365 * y + int(y / 4) - int(y / 100) + int(y / 400) + int((153 * m - 457) / 5) + p[3]) + 60 * p[4] + p[5]
}

# Prints durations in hours below two days and in days above.
function span(h) { return h < 48 ? sprintf("%.1f h", h) : sprintf("%.1f days", h / 24) }

function percent(ratio) { return sprintf("%.0f%%", 100 * ratio) }

# Sorts the values for one group and returns the middle one.
function median(values, g, n,   i, j, v) {
  for (i = 2; i <= n; i++) {
    v = values[g, i]
    for (j = i - 1; j > 0 && values[g, j] > v; j--) values[g, j + 1] = values[g, j]
    values[g, j + 1] = v
  }
  if (n == 0) return 0
  return n % 2 ? values[g, (n + 1) / 2] : (values[g, n / 2] + values[g, n / 2 + 1]) / 2
}

function report(g, name, weeks) {
  freq[g] = deploys[g] / weeks / services[g]
  lead[g] = median(lead_times, g, deploys[g])
  recovery[g] = median(recovery_times, g, failed[g])
  fail_rate[g] = percent(failed[g] / deploys[g])
  rework_rate[g] = percent(reworked[g] / deploys[g])
  printf "%-27s%11.1f%12s%11s%11s%9s\n", name, freq[g], span(lead[g]), span(recovery[g]), fail_rate[g], rework_rate[g]
}

# Columns: service, committed_at, deployed_at, failed, restored_at, on_platform, rework
NR > 1 {
  rows++
  service[rows] = $1; deployed[rows] = $3; platform[rows] = $6
  lead_time[rows] = (to_minutes($3) - to_minutes($2)) / 60
  is_failed[rows] = $4 == "yes"; is_rework[rows] = $7 == "yes"
  if (is_failed[rows]) recovery_time[rows] = (to_minutes($5) - to_minutes($3)) / 60
  if (first == "" || $3 < first) first = $3
  if ($3 > last) last = $3
  if ($6 == "yes") {
    adopter[$1] = 1
    if (cutover == "" || $3 < cutover) cutover = $3
  }
}

END {
  for (i = 1; i <= rows; i++) {
    if (service[i] in adopter) g = platform[i] == "yes" ? "after" : "before"
    else if (deployed[i] >= cutover) g = "control"
    else continue
    deploys[g]++; lead_times[g, deploys[g]] = lead_time[i]
    if (is_failed[i]) { failed[g]++; recovery_times[g, failed[g]] = recovery_time[i] }
    reworked[g] += is_rework[i]
    if (!((g, service[i]) in seen)) { seen[g, service[i]] = 1; services[g]++ }
  }
  weeks_before = int((to_minutes(cutover) - to_minutes(first)) / 1440) / 7
  weeks_after = int((to_minutes(last) - to_minutes(cutover)) / 1440) / 7

  printf "%d production deployments, %s to %s, platform cutover %s\n\n", rows, substr(first, 1, 10), substr(last, 1, 10), substr(cutover, 1, 10)
  printf "%-27s%11s%12s%11s%11s%9s\n", "Group", "Deploys/wk", "Lead time", "Recovery", "Fail rate", "Rework"
  report("before", "Adopters, before platform", weeks_before)
  report("after", "Adopters, on platform", weeks_after)
  report("control", "Non-adopters, same period", weeks_after)

  printf "\nThroughput: %.1fx deploys per service, lead time %.1fx shorter, recovery %.1fx faster\n", freq["after"] / freq["before"], lead["before"] / lead["after"], recovery["before"] / recovery["after"]
  printf "Instability: fail rate %s to %s, rework rate %s to %s\n", fail_rate["before"], fail_rate["after"], rework_rate["before"], rework_rate["after"]
  printf "Control group: non-adopters deploy %.1f/wk with a %s fail rate and a %s rework rate\n", freq["control"], fail_rate["control"], rework_rate["control"]
}' "${1:-deployments.csv}"
