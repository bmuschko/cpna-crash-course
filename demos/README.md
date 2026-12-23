# CNPA Crash Course: instructor demos

Six short demos, all run by the instructor on a screen share. Attendees install
nothing. Each demo has a slide in the deck with the same commands and a
"watch for" list, so you can talk over the terminal or fall back to the slide if
a demo misbehaves.

Each folder holds an `instructions.md` with the tasks to be shown, the
manifests and scripts those tasks use, and a `solution/solution.md` that walks
the steps with expected output.

Run the setup commands on this page from the `demos` directory. Run the commands
in a `solution.md` from that demo's own folder, for example
`demos/01-reconciliation-and-drift`.

| Demo | Section | Slot | Shows |
|---|---|---|---|
| [01-reconciliation-and-drift](01-reconciliation-and-drift/instructions.md) | 3 Declarative management | 3 min | A deleted Pod comes back; an imperative scale is drift that `kubectl diff` exposes and `apply` removes |
| [02-gitops-promotion-and-rollback](02-gitops-promotion-and-rollback/instructions.md) | 4 CI, CD, and GitOps | 3.5 min | Argo CD self-heals the same drift, then promotion and rollback happen only through Git commits |
| [03-platform-api-with-crd](03-platform-api-with-crd/instructions.md) | 5 Platform APIs | 3 min | A CRD stores `Workspace` objects but nothing happens until a short bash controller starts |
| [04-observability-signals](04-observability-signals/instructions.md) | 6 Observability | 2.5 min | Metrics, logs, and events answer different questions about one app |
| [05-policy-audit-and-enforce](05-policy-audit-and-enforce/instructions.md) | 6 Security | 2 min | A Kyverno policy reports violations in Audit mode, then blocks them in Deny mode |
| [06-dora-metrics](06-dora-metrics/instructions.md) | 7 Measuring | 2 min | The five DORA metrics computed from sample deployment data, before and after a platform |

## Tested versions

`setup/versions.env` pins everything: kind v0.33.0 with a Kubernetes v1.36.4
node image, metrics-server v0.9.0, Argo CD v3.5.3, Kyverno v1.19.1, and podinfo
6.14.0 and 6.15.0. Change versions together and rerun the whole sequence.

## One-time setup (about 10 minutes)

Needs Docker (4 CPUs and 8 GB of memory for Docker Desktop), kind, kubectl, git,
curl, and python3. The scripts run on macOS and Linux with bash.

1. Create an empty **public** repository, for example `github.com/<you>/cnpa-gitops`.
   Public means Argo CD can pull it without credentials.
2. Seed it. This copies the `podinfo` base and overlays into `~/cnpa-gitops`
   (override with `GITOPS_DIR`) and pushes it.
   ```bash
   02-gitops-promotion-and-rollback/init-repo.sh https://github.com/<you>/cnpa-gitops.git
   ```
3. Create the cluster and install everything.
   ```bash
   export GITOPS_REPO=https://github.com/<you>/cnpa-gitops.git
   setup/up.sh
   ```

## Before every session

```bash
setup/reset.sh       # removes demo leftovers and resets staging and prod to 6.14.0 in Git
setup/preflight.sh   # ten minutes before start: every line should say PASS
```

Terminal: large font (at least 20 pt), light theme to match the slides, prompt
shortened to `$ `. Open two tabs, and `cd` both into the folder of each demo as you
reach it. Tab 2 is for watchers and the controller. Close everything else that could notify.

## If a demo fails live

Say what should have happened, point at the slide, and move on. Every demo slide
has the expected output. Do not debug on stream; the schedule has no slack for it.

## Teardown

```bash
setup/down.sh
```
