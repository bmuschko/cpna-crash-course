# Demo 1

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 3, Declarative Resource Management and Application Environments<br>
* Exam domains: [1, Platform Engineering Core Fundamentals](../../resources.md) (Declarative Resource Management) and [4, Platform APIs and Provisioning Infrastructure](../../resources.md) (Kubernetes Reconciliation Loop)<br>
* Slot: 3 minutes<br>
* Namespace: `demo-reconcile`<br>
* Terminal tabs: 2<br>
* Documentation: [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/), [ReplicaSet](https://kubernetes.io/docs/concepts/workloads/controllers/replicaset/), [Declarative object management](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/declarative-config/)

</p>
</details>

A team runs its app with three replicas, as declared in a file. When a Pod dies, Kubernetes replaces it and nobody has to do anything. Then someone scales the app down to one replica by hand and forgets to undo it. Kubernetes does not step in, and the team only finds out by comparing the cluster with the file.

This demo shows what Kubernetes corrects on its own and what it does not. A deleted Pod comes back, because a controller compares the desired state in the API with what is running. An imperative `kubectl scale` is not corrected, because it changes that desired state itself, and Kubernetes knows nothing about the file on your laptop. Only a diff against the declared file reveals this kind of drift. Demo 2 closes that gap with GitOps.

> [!NOTE]
> Run [`../setup/up.sh`](../setup/up.sh) once. Before every session, run [`../setup/reset.sh`](../setup/reset.sh) and then [`../setup/preflight.sh`](../setup/preflight.sh), and check that every line says `PASS`. See [demos/README.md](../README.md) for the full setup.

1. Apply the declared desired state in [`podinfo.yaml`](podinfo.yaml): a namespace and a Deployment of three `podinfo` replicas.
2. In the second terminal tab, watch the Pods in the `demo-reconcile` namespace.
3. Delete one of the Pods and have the room watch a replacement appear.
4. Ask which component created the replacement, before answering it.
5. Scale the Deployment down to one replica with an imperative command.
6. Point out that nothing corrects this, because the object in the API now says one replica.
7. Show the difference between the live cluster and the declared file.
8. Reapply the file and show that the diff is now empty.
