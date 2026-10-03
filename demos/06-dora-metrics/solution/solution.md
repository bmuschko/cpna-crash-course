# Solution

## Run it

```
$ python3 dora.py deployments.csv
130 production deployments, 2026-01-05 to 2026-04-27, platform cutover 2026-03-02

Group                       Deploys/wk   Lead time  Fail rate   Recovery
Adopters, before platform          1.7    4.4 days        19%      9.5 h
Adopters, on platform              5.5      18.9 h        11%      1.3 h
Non-adopters, same period          1.0    3.8 days        38%     10.9 h

Throughput: 3.3x deploys per service, lead time 5.5x shorter
Stability: fail rate 19% to 11%, recovery 7.3x faster
Control group: non-adopters deploy 1.0/wk with a 38% fail rate
```

## What the data is

`deployments.csv` has one row per production deployment with six columns.

```
service,committed_at,deployed_at,failed,restored_at,on_platform
billing,2025-12-28T17:46,2026-01-05T13:50,no,,no
checkout,2026-01-03T17:53,2026-01-08T13:50,no,,no
```

Everything the script prints comes from those columns, and each metric maps to one calculation:

| Metric | Computed as |
|---|---|
| Deployment frequency | Rows divided by weeks, divided by the number of services |
| Lead time for changes | Median of `deployed_at` minus `committed_at` |
| Change failure rate | Rows where `failed` is `yes`, divided by all rows |
| Time to restore service | Median of `restored_at` minus `deployed_at`, over failed rows only |

Say the definitions out loud as you point at each column, because the exam tests the boundaries rather than the direction. Lead time starts at the **commit**, not at the ticket. Deployment frequency counts deploys to **production**, not merges or builds or staging. Change failure rate is a ratio of **deployments**, not a count of incidents per month. Time to restore ends when **service is restored**, not when the root cause is understood.

## Reading the table

Work left to right. The first two columns are throughput and the last two are stability.

Throughput: the adopting services went from 1.7 production deploys per service per week to 5.5, and their median lead time from 4.4 days to under 19 hours. Both of those are what self-service and an automated path to production buy you.

Stability: change failure rate fell from 19% to 11%, and median recovery from 9.5 hours to 1.3. Ask the room why recovery improved so much, and connect it back to demo 2. When a rollback is a Git revert that a controller applies in seconds, recovery stops depending on who is awake.

The headline is that all four moved in the right direction together. That is the finding behind [*Accelerate*](https://itrevolution.com/product/accelerate/): speed and stability are not a tradeoff, they improve together, and teams that are good at one tend to be good at the other.

## The control group is the real argument

The `billing` service never adopted the platform. Over the same period after the cutover, it deployed 1.0 times per week with a 38% failure rate.

This row is the one that makes the demo worth two minutes. Before-and-after on its own is weak evidence, because something else could explain it: a quieter quarter, a reorganization, a team that got more senior. A group that did not adopt, measured over the same window, removes most of those explanations. If you are ever asked to justify a platform investment with data, this is the shape the argument has to have.

## What to say at the end

Measure outcomes for the people using the platform, not output from the platform team. Four DORA metrics say how delivery is going, and they say nothing about whether developers can stand the experience, which is what [SPACE](https://queue.acm.org/detail.cfm?id=3454124) and a regular satisfaction survey are for. A platform that doubles deployment frequency while everyone quietly hates using it is not succeeding, and no DORA number will tell you that.
