# Demo 2

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 4, Continuous Integration, Continuous Delivery, and GitOps<br>
* Slot: 3.5 minutes<br>
* Namespaces: `podinfo-dev`, `podinfo-staging`, `podinfo-prod`, `argocd`<br>
* Terminal tabs: 2<br>
* Documentation: [OpenGitOps principles](https://opengitops.dev/), [Argo CD](https://argo-cd.readthedocs.io/en/stable/), [Kustomize](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/)

</p>
</details>

This demo picks up exactly where demo 1 left off. The same imperative scale is applied to production, but this time a GitOps controller is watching, so the drift corrects itself within seconds and nobody touches the cluster. Promotion and rollback then happen entirely through Git commits, which makes `git log` the audit trail for what production is running and why.

> [!NOTE]
> This demo needs a one-time setup, even if the cluster is already running from demo 1.
>
> 1. Create an empty public repository on GitHub, for example `cnpa-gitops`. Seed it by passing its HTTPS URL to [`init-repo.sh`](init-repo.sh), replacing `<you>` with your GitHub user name.
>    ```bash
>    ./init-repo.sh https://github.com/<you>/cnpa-gitops.git
>    ```
> 2. Export the same URL and run [`../setup/up.sh`](../setup/up.sh). It creates the cluster if there is none, reuses it otherwise, and adds the Argo CD Applications.
>    ```bash
>    export GITOPS_REPO=https://github.com/<you>/cnpa-gitops.git
>    ../setup/up.sh
>    ```
> 3. Run [`../setup/preflight.sh`](../setup/preflight.sh) and check that the three `podinfo` lines and the GitOps clone line say `PASS`. The `demo-reconcile` line fails if demo 1 has already run, which is fine here.
>
> See [demos/README.md](../README.md) for the full setup.

1. Start the environment watcher, [`watch.sh`](watch.sh), in the second terminal tab. It shows the image and ready replicas for dev, staging, and prod, plus the sync and health status of each Argo CD Application.
2. Introduce the same drift as demo 1 by scaling the production Deployment down to one replica.
3. Have the room watch production return to three replicas on its own, and name what did it.
4. Promote podinfo `6.15.0` to staging with [`promote.sh`](promote.sh). Show that this is a commit to the staging overlay, not a deployment command.
5. Promote the same version to production once staging looks healthy.
6. Treat the promotion as a bad release and roll it back by reverting the commit with [`rollback.sh`](rollback.sh).
7. Show the Git log and point out that the whole sequence is on it.
