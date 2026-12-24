# Demo 2

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 4, Continuous Integration, Continuous Delivery, and GitOps<br>
* Exam domains: [3, Continuous Delivery and Platform Engineering](../../resources.md) (GitOps Basics and Workflows, GitOps for Application Environments) and [1, Platform Engineering Core Fundamentals](../../resources.md) (Continuous Delivery and GitOps)<br>
* Slot: 3.5 minutes<br>
* Namespaces: `podinfo-dev`, `podinfo-staging`, `podinfo-prod`, `argocd`<br>
* Terminal tabs: 2<br>
* Documentation: [OpenGitOps principles](https://opengitops.dev/), [Argo CD](https://argo-cd.readthedocs.io/en/stable/), [Kustomize](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/)

</p>
</details>

After the forgotten change in demo 1, the team moves its declaration to Git and lets Argo CD apply it. Someone scales production down by hand again, and this time it is undone within seconds. Later the team releases a new version to staging and then to production, where it causes errors. The team rolls it back with a Git commit.

This demo repeats the imperative scale from demo 1 and gets the opposite result. In demo 1 the source of truth was the object in the Kubernetes API, so the change stayed. Here it is a Git repository, and Argo CD keeps the API object matching it, so the drift corrects itself within seconds. Promotion and rollback then happen entirely through Git commits, which makes `git log` the audit trail for what production is running and why.

> [!NOTE]
> This demo needs a one-time setup of the cluster and a GitOps repository, even if you have already run demo 1. Follow [Setup, once before the course](solution/solution.md#setup-once-before-the-course) in the solution.

1. Start the environment watcher, [`watch.sh`](watch.sh), in the second terminal tab. It shows the image and ready replicas for dev, staging, and prod, plus the sync and health status of each Argo CD Application.
2. Introduce the same drift as demo 1 by scaling the production Deployment down to one replica.
3. Have the room watch production return to three replicas on its own, and name what did it.
4. Promote podinfo `6.15.0` to staging with [`promote.sh`](promote.sh). Show that this is a commit to the staging overlay, not a deployment command.
5. Promote the same version to production once staging looks healthy.
6. Treat the promotion as a bad release and roll it back by reverting the commit with [`rollback.sh`](rollback.sh).
7. Show the Git log and point out that the whole sequence is on it.
