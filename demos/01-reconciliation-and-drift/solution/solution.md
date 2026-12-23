# Solution

Run the commands from the demo folder, one level above this file.

A team runs its app with three replicas, as declared in a file. When a Pod dies, Kubernetes replaces it and nobody has to do anything. Then someone scales the app down to one replica by hand and forgets to undo it. Kubernetes does not step in, and the team only finds out by comparing the cluster with the file.

Apply the manifest in [`podinfo.yaml`](../podinfo.yaml). It declares the namespace and a Deployment with three replicas.

```
$ kubectl apply -f podinfo.yaml
namespace/demo-reconcile created
deployment.apps/podinfo created
```

In the second tab, start watching the Pods. Leave this running for the whole demo so the room sees every change as it happens.

```
$ kubectl -n demo-reconcile get pods -w
NAME                       READY   STATUS    RESTARTS   AGE
podinfo-7d9f8b6c5d-4xk2n   1/1     Running   0          20s
podinfo-7d9f8b6c5d-9vqlt   1/1     Running   0          20s
podinfo-7d9f8b6c5d-mz7rj   1/1     Running   0          20s
```

Back in the first tab, delete one of the Pods.

```
$ kubectl -n demo-reconcile delete $(kubectl -n demo-reconcile get pod -o name | head -1)
pod "podinfo-7d9f8b6c5d-4xk2n" deleted
```

The watch in tab 2 shows the deleted Pod terminating and a new one taking its place within a second or two.

```
podinfo-7d9f8b6c5d-4xk2n   1/1     Terminating         0          45s
podinfo-7d9f8b6c5d-tb8wq   0/1     Pending             0          0s
podinfo-7d9f8b6c5d-tb8wq   0/1     ContainerCreating   0          0s
podinfo-7d9f8b6c5d-tb8wq   1/1     Running             0          2s
```

This is the point to ask the room which component created the replacement. The answer is the ReplicaSet controller inside `kube-controller-manager`. It compares the desired replica count on the ReplicaSet with the Pods it observes and creates the missing one. The scheduler then assigns that Pod to a node and the kubelet runs it. Neither of those two created the Pod object.

Now make an imperative change. The replica count drops to one and stays there.

```
$ kubectl -n demo-reconcile scale deploy/podinfo --replicas=1
deployment.apps/podinfo scaled
```

Nothing restores the other two Pods. That surprises people, and the explanation is the heart of the demo: `kubectl scale` did not damage the cluster, it changed the desired state. The ReplicaSet controller is reconciling correctly against the new desired state of one replica. Kubernetes reconciles to the object in the API, never to a file on your laptop.

The only thing that knows the cluster is wrong is the file. Compare the two.

```
$ kubectl diff -f podinfo.yaml
diff -u -N /tmp/LIVE-.../apps.v1.Deployment.demo-reconcile.podinfo /tmp/MERGED-.../apps.v1.Deployment.demo-reconcile.podinfo
--- /tmp/LIVE-.../apps.v1.Deployment.demo-reconcile.podinfo
+++ /tmp/MERGED-.../apps.v1.Deployment.demo-reconcile.podinfo
@@ -6,7 +6,7 @@
   name: podinfo
   namespace: demo-reconcile
 spec:
-  replicas: 1
+  replicas: 3
```

Reapply the file to remove the drift. Because `apply` is idempotent, running it again changes nothing further.

```
$ kubectl apply -f podinfo.yaml
namespace/demo-reconcile unchanged
deployment.apps/podinfo configured
```

Confirm the drift is gone. `kubectl diff` exits with status 1 when it finds a difference and 0 when it does not, so chaining with `&&` is a compact way to prove the cluster matches the declaration.

```
$ kubectl diff -f podinfo.yaml && echo "no drift"
no drift
```

## Key takeaways

Two different things both got called drift, and only one of them self-corrects. The deleted Pod came back because a controller owns that gap. The replica count did not, because the imperative command rewrote the desired state, so from the cluster's point of view there was no gap at all. Closing that second gap means putting the declaration somewhere the cluster watches, which is what a GitOps controller adds in demo 2.
