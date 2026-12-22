# Solution

Run the commands from the demo folder, one level above this file.

## Register the custom resource

Apply [`workspace-crd.yaml`](../workspace-crd.yaml). It defines a cluster-scoped `Workspace` type in the `platform.example.com` group, with a schema that constrains `cpu` to `2`, `4`, or `8` and `memory` to `4Gi`, `8Gi`, or `16Gi`, plus printer columns and a status subresource.

```
$ kubectl apply -f workspace-crd.yaml
customresourcedefinition.apiextensions.k8s.io/workspaces.platform.example.com created
```

The new type is served immediately. No restart, no plugin, no redeploy of the API server.

```
$ kubectl api-resources --api-group=platform.example.com
NAME         SHORTNAMES   APIVERSION                        NAMESPACED   KIND
workspaces   ws           platform.example.com/v1alpha1     false        Workspace
```

## Validation comes for free

[`bad-request.yaml`](../bad-request.yaml) asks for 64 CPUs, which the schema does not allow. The API server rejects it during schema validation, loudly, before anything else in the system is involved.

```
$ kubectl apply -f bad-request.yaml
The Workspace "team-b" is invalid: spec.cpu: Unsupported value: "64": supported values: "2", "4", "8"
```

This is worth a sentence out loud. The platform team wrote a schema once and every client, `kubectl`, CI, the portal, an AI assistant, now gets the same validation with the same error message.

## Apply a valid request

[`team-a.yaml`](../team-a.yaml) is what a developer would submit: one small object instead of a ticket.

```yaml
apiVersion: platform.example.com/v1alpha1
kind: Workspace
metadata:
  name: team-a
spec:
  team: team-a
  cpu: "4"
  memory: 8Gi
```

```
$ kubectl apply -f team-a.yaml
workspace.platform.example.com/team-a created
```

## Nothing happened

The object is stored and listable. The `Phase` column is empty and the namespace does not exist.

```
$ kubectl get workspaces
NAME     TEAM     CPU   MEMORY   PHASE
team-a   team-a   4     8Gi

$ kubectl get ns team-a
Error from server (NotFound): namespaces "team-a" not found
```

Pause here. This is the slide's claim made real: a CRD adds a noun to the API, so you get storage, schema, and `kubectl get`, and you get no behavior whatsoever.

## Start the controller

In the second tab, start [`controller.sh`](../controller.sh). It is a loop: list every `Workspace`, declare everything that workspace needs, set status, sleep three seconds, repeat.

```
$ ./controller.sh
workspace-controller started, reconciling every 3 seconds
[team-a] namespace/team-a created
[team-a] resourcequota/compute created
[team-a] limitrange/defaults created
[team-a] rolebinding.rbac.authorization.k8s.io/team-edit created
[team-a] status set to Ready
```

Back in the first tab, show what the request actually produced.

```
$ kubectl get workspaces
NAME     TEAM     CPU   MEMORY   PHASE
team-a   team-a   4     8Gi      Ready

$ kubectl -n team-a get quota,limits,rolebinding
NAME                  AGE   REQUEST                                      LIMIT
resourcequota/compute 8s    requests.cpu: 0/4, requests.memory: 0/8Gi    limits.memory: 0/8Gi

NAME                   CREATED AT
limitrange/defaults    2026-10-03T19:12:41Z

NAME                                            ROLE               AGE
rolebinding.../team-edit                        ClusterRole/edit   8s
```

## The loop is level based

Delete something the controller declared. It does not get an event-driven patch; it simply declares the whole set again on its next pass, so the quota comes back within three seconds.

```
$ kubectl -n team-a delete resourcequota compute
resourcequota "compute" deleted
```

Tab 2 shows it return.

```
[team-a] resourcequota/compute created
```

Say why `apply` is the right verb here. Unchanged objects produce `unchanged` and are filtered out of the output, so the loop is quiet until something actually drifts. That is the same idempotence from demo 1, used as the engine of a controller.

## Deletion cascades

The namespace the controller creates carries an `ownerReferences` entry pointing at the `Workspace`. Deleting the `Workspace` makes Kubernetes garbage collection remove the namespace, and deleting the namespace removes the quota, limit range, and role binding inside it.

```
$ kubectl delete workspace team-a
workspace.platform.example.com "team-a" deleted

$ kubectl get ns team-a
Error from server (NotFound): namespaces "team-a" not found
```

Stop the controller with Ctrl+C.

## What to say at the end

Noun, verb, know-how. The CRD was the noun. The controller was the verb. The forty lines that decide a workspace means a namespace plus a quota plus a limit range plus a role binding are the know-how, and that is what makes something an operator rather than just a controller. Every operator is a controller; not every controller is an operator. The team asked for four CPUs, and the platform decided what that means.
