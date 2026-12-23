# Solution

Run the commands from the demo folder, one level above this file.

After the forgotten change in demo 1, the team moves its declaration to Git and lets Argo CD apply it. Someone scales production down by hand again, and this time it is undone within seconds. Later the team releases a new version to staging and then to production, where it causes errors. The team rolls it back with a Git commit.

## Setup, once before the course

Create an empty **public** repository, for example `github.com/<you>/cnpa-gitops`. Public means Argo CD can pull it with no credentials, which keeps the demo short. Seed it with the [`podinfo`](../podinfo) base and the three overlays in the demo folder.

```
$ ./init-repo.sh https://github.com/<you>/cnpa-gitops.git
Seeded /Users/you/cnpa-gitops and pushed to https://github.com/<you>/cnpa-gitops.git
```

Export the same URL and run [`../setup/up.sh`](../../setup/up.sh). It creates the cluster if there is none and reuses it otherwise.

```
$ export GITOPS_REPO=https://github.com/<you>/cnpa-gitops.git
$ ../setup/up.sh
```

The script installs Argo CD and applies [`applications.yaml`](../applications.yaml), which creates one Application per environment. Each one points at its own overlay directory and has `selfHeal: true` and `prune: true` enabled. One branch, one directory per environment, not a branch per environment.

Run [`../setup/preflight.sh`](../../setup/preflight.sh) and check that the three `podinfo` lines and the GitOps clone line say `PASS`. The `demo-reconcile` line fails if demo 1 has already run, which is fine here.

## Watch the environments

In the second tab, start the watcher and leave it running.

```
$ ./watch.sh
ENV        IMAGE                                  READY
dev        ghcr.io/stefanprodan/podinfo:6.15.0    1/1
staging    ghcr.io/stefanprodan/podinfo:6.14.0    2/2
prod       ghcr.io/stefanprodan/podinfo:6.14.0    3/3

APP               SYNC     HEALTH    REVISION
podinfo-dev       Synced   Healthy   a1b2c3d
podinfo-prod      Synced   Healthy   a1b2c3d
podinfo-staging   Synced   Healthy   a1b2c3d
```

## Self-heal

Introduce the drift from demo 1, this time in production.

```
$ kubectl -n podinfo-prod scale deploy/podinfo --replicas=1
deployment.apps/podinfo scaled
```

The watcher briefly shows `1/1` for prod and the Application flipping to `OutOfSync`, then both return on their own.

```
prod       ghcr.io/stefanprodan/podinfo:6.14.0    1/1
...
prod       ghcr.io/stefanprodan/podinfo:6.14.0    3/3
```

Say what happened. In demo 1 the imperative scale stuck, because the cluster's desired state was the only desired state there was. Here the Argo CD controller holds a second, higher desired state from Git, notices the live object no longer matches it, and writes the declared value back. Nobody ran a command against the cluster to fix it.

## Promote to staging

Promotion is a one-line change to the next environment's configuration, committed and pushed.

```
$ ./promote.sh staging 6.15.0
 podinfo/overlays/staging/kustomization.yaml | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
7e4d91f Promote podinfo 6.15.0 to staging
```

The change itself is this, and nothing else.

```diff
 images:
   - name: ghcr.io/stefanprodan/podinfo
-    newTag: 6.14.0
+    newTag: 6.15.0
```

The watcher shows staging picking up `6.15.0` and rolling it out. The script annotates the Argo CD Application with `argocd.argoproj.io/refresh=normal` so the sync happens immediately; without that, Argo CD polls Git every 30 seconds in this setup and the demo stalls.

## Promote to production

Same artifact, same command, next environment. The image was built once, and only the reference moves.

```
$ ./promote.sh prod 6.15.0
 podinfo/overlays/prod/kustomization.yaml | 2 +-
 1 file changed, 1 insertion(+), 1 deletion(-)
b03af52 Promote podinfo 6.15.0 to prod
```

## Roll back

Treat this as an incident: error rates rise right after the promotion. The first goal is restoring service, not understanding the bug. With `selfHeal` on, `kubectl rollout undo` would be undone again within seconds, because Git still declares `6.15.0`. The rollback that sticks is the one that changes Git.

```
$ ./rollback.sh
b03af52 Promote podinfo 6.15.0 to prod
c57e8a1 Revert "Promote podinfo 6.15.0 to prod"
```

The watcher shows production returning to `6.14.0`.

Staging stays on `6.15.0` on purpose. Each environment has its own overlay, so reverting the production commit leaves staging alone, and the team can investigate the bad release there.

## The audit trail

```
$ git -C ~/cnpa-gitops log --oneline -4
c57e8a1 Revert "Promote podinfo 6.15.0 to prod"
b03af52 Promote podinfo 6.15.0 to prod
7e4d91f Promote podinfo 6.15.0 to staging
a1b2c3d Add podinfo base and dev, staging, prod overlays
```

## Key takeaways

Demos 1 and 2 made the same imperative change and got opposite results. The difference is where the desired state lives, and whether something keeps enforcing it.

| | Demo 1: plain Kubernetes | Demo 2: GitOps with Argo CD |
|---|---|---|
| Source of truth | The object in the Kubernetes API | The Git repository |
| After scaling to one replica | Stays at one | Returns to three within seconds |
| Who fixes the drift | You, with `kubectl diff` and `kubectl apply` | Argo CD, because `selfHeal` is on |
| How you make a change | Run `kubectl` against the cluster | Commit to Git |
| Record of changes | None in Git | `git log` |

Everything the room just watched happened through two mechanisms and no third one. A controller inside the cluster pulls desired state from Git and continuously reconciles it, and every intentional change to that desired state is a reviewable commit. That gives you the four [OpenGitOps](https://opengitops.dev/) principles in practice, a smaller blast radius because the CI system never held cluster credentials, and a history that answers "what was running in production on Tuesday, and who decided that" without a separate audit tool.

## Optional: the Argo CD UI

If the room asks to see it, forward the port of the Argo CD server.

```
$ kubectl -n argocd port-forward svc/argocd-server 8080:443
```

The username is `admin`. The password is generated for each cluster, so read it from the Secret in another tab.

```
$ kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

Open `https://localhost:8080`, accept the warning about the self-signed certificate, and sign in. Budget for this only if you are ahead of schedule.
