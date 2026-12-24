# Demo 3

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 5, Platform APIs and Provisioning Infrastructure<br>
* Exam domain: [4, Platform APIs and Provisioning Infrastructure](../../resources.md) (APIs for Self-Service Platforms, Kubernetes Operator Pattern for Integration)<br>
* Slot: 3 minutes<br>
* Scope: cluster-scoped `Workspace` resources, namespace `team-a`<br>
* Terminal tabs: 2<br>
* Documentation: [Custom resources](https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/custom-resources/), [CustomResourceDefinitions](https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/), [Operator pattern](https://kubernetes.io/docs/concepts/extend-kubernetes/operator/), [Owners and dependents](https://kubernetes.io/docs/concepts/architecture/garbage-collection/)

</p>
</details>

A new team needs a place to run its app on a shared cluster: a namespace with a resource quota, default limits, and access for the team. Normally it files a ticket and an administrator creates all of that by hand. In this demo, the team submits one small `Workspace` object instead, and a controller does the administrator's work.

This demo covers a favorite exam topic: the difference between a custom resource and the controller behind it. A CustomResourceDefinition adds a noun to the Kubernetes API and nothing else. The `Workspace` type gives you an endpoint, storage, schema validation, RBAC, `kubectl`, and audit logs for free. It gives you no behavior at all. Behavior arrives only when a controller starts watching those objects, and the controller in this demo is forty lines of bash, which is the point: the pattern is small, the operator is what you build on top of it.

> [!NOTE]
> This demo needs the running cluster. See [demos/README.md](../README.md) for the full setup.
>
> Stop the controller with Ctrl+C in tab 2 before moving on, or [`../setup/reset.sh`](../setup/reset.sh) will have to do it for you.

1. Register the `Workspace` CustomResourceDefinition in [`workspace-crd.yaml`](workspace-crd.yaml).
2. Apply [`bad-request.yaml`](bad-request.yaml), a request that violates the schema, and show it being rejected before any controller sees it.
3. Apply a valid `Workspace` from [`team-a.yaml`](team-a.yaml). It requests an environment for `team-a`, which should result in a namespace with the same name.
4. Show that the request is stored and listable, but the `team-a` namespace was not created, because nothing acts on the request yet.
5. Start the controller, [`controller.sh`](controller.sh), in the second terminal tab.
6. Show the namespace, resource quota, limit range, and role binding that appeared, and the object's status going to `Ready`.
7. Start a Pod in the `team-a` namespace and show that it counts against the quota.
8. Delete the resource quota and watch the controller put it back on its next pass.
9. Delete the `Workspace` object and show that the namespace goes with it.
