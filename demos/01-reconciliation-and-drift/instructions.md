# Demo 1

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 3, Declarative Resource Management and Application Environments<br>
* Slot: 3 minutes<br>
* Namespace: `demo-reconcile`<br>
* Terminal tabs: 2<br>
* Documentation: [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/), [ReplicaSet](https://kubernetes.io/docs/concepts/workloads/controllers/replicaset/), [Declarative object management](https://kubernetes.io/docs/tasks/manage-kubernetes-objects/declarative-config/)

</p>
</details>

This demo shows the reconciliation loop doing its job, and then shows the one thing it will not do for you. A deleted Pod comes back because a controller compares desired state with observed state. An imperative `kubectl scale` does not come back, because it changed the desired state itself. Only a diff against the declared file reveals that second kind of drift, which is exactly the gap GitOps closes in demo 2.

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
