# Solution

Run the commands from the demo folder, one level above this file.

The security team wants every container image pinned by digest, so that nobody can swap what is behind a tag. Enforcing that today could block deployments across the company, and nobody knows how many running apps break the rule. In this demo, the platform team first measures the impact without blocking anything, and only then turns enforcement on.

## Audit first

[`policy-audit.yaml`](../policy-audit.yaml) is a Kyverno `ValidatingPolicy` with `validationActions: [Audit]`. The rule is one CEL expression: every container image must contain `@sha256:`. Background scanning is enabled, so the policy evaluates workloads that were already running, not only new ones.

```
$ kubectl apply -f policy-audit.yaml
validatingpolicy.policies.kyverno.io/require-pinned-images created
```

Wait for the background scan, which takes up to a minute in this cluster, then show the reports.

```
$ kubectl get policyreports -A
NAMESPACE         NAME                     PASS   FAIL   WARN   ERROR   SKIP   AGE
demo-signals      ...                      0      1      0      0       0      30s
demo-signals      ...                      0      1      0      0       0      30s
podinfo-dev       ...                      0      1      0      0       0      30s
podinfo-prod      ...                      0      1      0      0       0      30s
podinfo-prod      ...                      0      1      0      0       0      30s
podinfo-prod      ...                      0      1      0      0       0      30s
podinfo-staging   ...                      0      1      0      0       0      30s
podinfo-staging   ...                      0      1      0      0       0      30s
```

Kyverno writes one report per resource, so every row is one Pod with a single failure. Add `-o wide` to see which Pod a row belongs to.

This is the whole argument for audit mode in one screen. The platform team now knows exactly which workloads in which namespaces would have been rejected, and not one deploy broke to produce that list. Teams get a ticket with a deadline, not an outage.

If someone asks what the violation actually says, show one report in detail.

```
$ kubectl -n demo-signals describe policyreport | grep -A2 "Message"
Message:  Pin images by digest. Found: ghcr.io/stefanprodan/podinfo:6.15.0
```

## Then enforce

[`policy-enforce.yaml`](../policy-enforce.yaml) is byte-for-byte the same policy with `validationActions: [Deny]`. Applying it updates the existing object rather than creating a second one.

```
$ kubectl apply -f policy-enforce.yaml
validatingpolicy.policies.kyverno.io/require-pinned-images configured
```

Now the same kind of Pod that the report flagged gets rejected at admission.

```
$ kubectl -n demo-signals run tagged --image=ghcr.io/stefanprodan/podinfo:6.15.0
Error from server: admission webhook "validate.kyverno.svc-fail" denied the request:
require-pinned-images: Pin images by digest. Found: ghcr.io/stefanprodan/podinfo:6.15.0
```

Note where the rejection happened. The request never reached etcd, so there is no half-created object to clean up and no controller that has to notice a problem later. Admission is the earliest point in the request path where a platform can say no.

## Prove the policy is right, not just strict

Read the digest of an image the cluster is already running, and start a Pod from it.

```
$ IMG=$(kubectl -n demo-signals get pod -l app=podinfo \
    -o jsonpath='{.items[0].status.containerStatuses[0].imageID}')
$ echo "$IMG"
ghcr.io/stefanprodan/podinfo@sha256:7b9b5a1c...

$ kubectl -n demo-signals run pinned --image="$IMG"
pod/pinned created
```

Being admitted does not mean the Pod runs, so check the namespace.

```
$ kubectl -n demo-signals get pods
NAME                       READY   STATUS    RESTARTS   AGE
pinned                     1/1     Running   0          42s
podinfo-86dbc4c7b5-c59zk   1/1     Running   0          8m4s
podinfo-86dbc4c7b5-z5kq7   1/1     Running   0          8m4s
```

The `pinned` Pod is running and there is no `tagged` Pod. The two `podinfo` Pods use a tag and keep running, because the policy only checks requests to the API server and does not stop Pods that are already there. If one of them were deleted now, its replacement would be rejected.

Same image, same bytes, admitted. The policy is not blocking the workload, it is blocking the ambiguity of a mutable tag.

## Clean up

Delete the policy before moving on. In `Deny` mode it rejects every tagged image in the application namespaces, including the replacement Pods that demo 1 relies on.

```
$ kubectl delete validatingpolicies.policies.kyverno.io require-pinned-images
validatingpolicy.policies.kyverno.io "require-pinned-images" deleted
```

## Key takeaways

Conformance means being able to prove that what is running matches the rules, which includes the things that were already there before the rule existed. Audit mode is how you find those. Two more points worth naming: this is a `ValidatingPolicy` from `policies.kyverno.io/v1`, Kyverno's CEL-based type, and the older `ClusterPolicy` has been deprecated since Kyverno 1.17 and is scheduled for removal in 1.20. And if your rules are simple enough, Kubernetes has [ValidatingAdmissionPolicy](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/) built in, with no webhook to run at all.
