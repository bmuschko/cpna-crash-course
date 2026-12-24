# Solution

Run the commands from the demo folder, one level above this file.

Some teams have been using the platform for eight weeks, and finance asks whether it was worth the money. "Developers like it" is not enough of an answer. In this demo, the platform team compares how those teams deliver software before and after adopting the platform, and checks the result against a service that never adopted it.

## Run it

```
$ ./dora.sh deployments.csv
130 production deployments, 2026-01-05 to 2026-04-27, platform cutover 2026-03-02

Group                       Deploys/wk   Lead time   Recovery  Fail rate   Rework
Adopters, before platform          1.7    4.4 days      9.5 h        19%      15%
Adopters, on platform              5.5      18.9 h      1.3 h        11%       6%
Non-adopters, same period          1.0    3.8 days     10.9 h        38%      25%

Throughput: 3.3x deploys per service, lead time 5.5x shorter, recovery 7.3x faster
Instability: fail rate 19% to 11%, rework rate 15% to 6%
Control group: non-adopters deploy 1.0/wk with a 38% fail rate and a 25% rework rate
```

## What the data is

[`deployments.csv`](../deployments.csv) has one row per production deployment with seven columns. The `rework` column marks an unplanned deployment made in response to a production incident.

```
service,committed_at,deployed_at,failed,restored_at,on_platform,rework
billing,2025-12-28T17:46,2026-01-05T13:50,no,,no,no
checkout,2026-01-03T17:53,2026-01-08T13:50,no,,no,no
```

Everything the script prints comes from those columns, and each metric maps to one calculation:

| Metric | Computed as |
|---|---|
| Deployment frequency | Rows divided by weeks, divided by the number of services |
| Change lead time | Median of `deployed_at` minus `committed_at` |
| Failed deployment recovery time | Median of `restored_at` minus `deployed_at`, over failed rows only |
| Change fail rate | Rows where `failed` is `yes`, divided by all rows |
| Deployment rework rate | Rows where `rework` is `yes`, divided by all rows |

Say the definitions out loud as you point at each column, because the exam tests the boundaries rather than the direction. Lead time starts at the **commit**, not at the ticket. Deployment frequency counts deploys to **production**, not merges or builds or staging. Failed deployment recovery time ends when **service is restored**, not when the root cause is understood. Change fail rate and deployment rework rate are ratios of **deployments**, not counts of incidents per month.

## Reading the table

Work left to right. The first three columns are throughput and the last two are instability.

Throughput: the adopting services went from 1.7 production deploys per service per week to 5.5, and their median lead time from 4.4 days to under 19 hours. Both of those are what self-service and an automated path to production buy you. Median recovery from a failed deployment fell from 9.5 hours to 1.3. Ask the room why recovery improved so much, and connect it back to demo 2. When a rollback is a Git revert that a controller applies in seconds, recovery stops depending on who is awake.

Instability: change fail rate fell from 19% to 11%, and deployment rework rate from 15% to 6%. Fewer deployments go wrong, and fewer deployments exist only to clean up after one that did.

The headline is that all five moved in the right direction together. That is the finding behind [*Accelerate*](https://itrevolution.com/product/accelerate/): speed and stability are not a tradeoff, they improve together, and teams that are good at one tend to be good at the other.

## The control group is the real argument

The `billing` service never adopted the platform. Over the same period after the cutover, it deployed 1.0 times per week with a 38% fail rate and a 25% rework rate.

This row is the one that makes the demo worth two minutes. Before-and-after on its own is weak evidence, because something else could explain it: a quieter quarter, a reorganization, a team that got more senior. A group that did not adopt, measured over the same window, removes most of those explanations. If you are ever asked to justify a platform investment with data, this is the shape the argument has to have.

## Key takeaways

Measure outcomes for the people using the platform, not output from the platform team. Five DORA metrics say how delivery is going, and they say nothing about whether developers can stand the experience, which is what [SPACE](https://queue.acm.org/detail.cfm?id=3454124) and a regular satisfaction survey are for. A platform that doubles deployment frequency while everyone quietly hates using it is not succeeding, and no DORA number will tell you that.

The CSV file stands in for data that a real platform collects automatically. [Apache DevLake](https://devlake.apache.org/) is an open source tool that does this. It installs into a Kubernetes cluster with Helm, reads deployments from tools such as Argo CD, GitHub, and GitLab, combines them with incident data, and shows the results in ready-made [DORA dashboards](https://devlake.apache.org/docs/DORA/).
