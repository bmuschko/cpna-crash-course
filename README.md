# Certified Cloud Native Platform Engineering Associate (CNPA) Crash Course

Platform engineering is how organizations turn shared infrastructure into a product their application teams actually want to use. The [Certified Cloud Native Platform Engineering Associate (CNPA)](https://training.linuxfoundation.org/certification/certified-cloud-native-platform-engineering-associate-cnpa/) validates the concepts behind that work: platform architecture and goals, declarative resource management, continuous delivery and GitOps, platform APIs, observability, security and policy, developer experience, and the metrics that show whether a platform is working.

In this course, trainer Benjamin Muschko reviews all six CNPA exam domains and helps you find your gaps before you sit the exam. The quizzes below are the exam-style items used in the course, in the order they are asked.

## Demos

Six instructor demos run on screen during the course. Each lives in its own numbered directory under [demos](./demos), with an `instructions.md` listing the tasks shown, the manifests and scripts those tasks use, and a `solution/solution.md` that walks the steps with expected output. See [demos/README.md](./demos/README.md) for the cluster setup.

* [Reconciliation and drift](./demos/01-reconciliation-and-drift)
* [GitOps promotion and rollback](./demos/02-gitops-promotion-and-rollback)
* [A platform API with a CRD and a controller](./demos/03-platform-api-with-crd)
* [Observability signals: metrics, logs, and events](./demos/04-observability-signals)
* [Policy in audit, then enforce](./demos/05-policy-audit-and-enforce)
* [Comparing DORA metrics before and after a platform, using sample data](./demos/06-dora-metrics)

## Quizzes

### Section 2: Platform Engineering Foundations

**Quiz 1:**

A company funds a platform team. Six months later, which observation is the strongest evidence that the platform is meeting the core goal of platform engineering? (single choice selection)

1. Every workload now runs on Kubernetes.
2. Application teams provision a database and ship a new service without filing tickets or learning the cloud provider's APIs.
3. The platform team reviews every deployment manifest before it reaches production.
4. Application teams no longer need to understand how their services run.

<details><summary>Answer</summary>
<p>
The correct answer is 2. The goal is reduced cognitive load through self-service: teams get capabilities on demand without becoming experts in every layer below them.
</p>
</details>

**Quiz 2:**

Which practice most directly reflects treating the internal platform as a product? (single choice selection)

1. Mandating the platform for every new service through an architecture decision record.
2. Measuring the platform team by the number of tools it operates.
3. Building every capability in-house so the platform team controls the full stack.
4. Interviewing application teams regularly and ordering the roadmap by their pain points and adoption data.

<details><summary>Answer</summary>
<p>
The correct answer is 4. Platform as a product means users, research, a roadmap driven by their problems, and adoption as the signal that it works.
</p>
</details>

**Quiz 3:**

A developer portal, a CLI, and a set of Kubernetes custom resources all let teams request a database from the platform. In the platform architecture of the [CNCF Platforms white paper](https://tag-app-delivery.cncf.io/whitepapers/platforms/), what role do these play? (single choice selection)

1. Platform interfaces.
2. Platform capabilities.
3. Capability providers.
4. Golden paths.

<details><summary>Answer</summary>
<p>
The correct answer is 1. Interfaces are how users reach capabilities: portals, APIs, CLIs, templates, and docs. Several interfaces can front the same capability.
</p>
</details>

**Quiz 4:**

In [Team Topologies](https://teamtopologies.com/book) terms, what should be the default interaction mode between a platform team and the stream-aligned teams it serves? (single choice selection)

1. Collaboration on every feature the stream-aligned teams build.
2. Facilitating, coaching teams until they can work without help.
3. X-as-a-Service.
4. Ticket-based request fulfillment.

<details><summary>Answer</summary>
<p>
The correct answer is 3. Platform teams provide capabilities as a service with a clear interface, so stream-aligned teams consume them with minimal coordination.
</p>
</details>

### Section 3: Declarative Resource Management and Application Environments

**Quiz 5:**

A Deployment declares three replicas. One of its Pods is deleted by accident. Which component notices the gap and creates the replacement Pod? (single choice selection)

1. The ReplicaSet controller in kube-controller-manager.
2. The scheduler.
3. The kubelet on the node that ran the Pod.
4. kubectl, which reapplies the last manifest.

<details><summary>Answer</summary>
<p>
The correct answer is 1. The ReplicaSet controller compares desired replicas with observed Pods and creates the missing one. The scheduler then places it and the kubelet runs it.
</p>
</details>

**Quiz 6:**

Which situation is an example of configuration drift? (single choice selection)

1. A commit changes an image tag in Git, and the reconciler updates the cluster.
2. The staging overlay declares two replicas and production declares six.
3. An engineer edits a ConfigMap directly in production, so the live object no longer matches its declared version.
4. A HorizontalPodAutoscaler raises the replica count during peak traffic.

<details><summary>Answer</summary>
<p>
The correct answer is 3. Drift is the live state diverging from the declared desired state through an out-of-band change. Declared differences and declared automation are not drift.
</p>
</details>

**Quiz 7:**

A team wants the exact artifact tested in staging to be what runs in production. Which practice supports this? (single choice selection)

1. Rebuild the image from the same commit in each environment's pipeline.
2. Use the latest tag in every environment so they stay in sync.
3. Copy the staging namespace into production with a backup and restore tool.
4. Promote the same immutable image digest by changing production's configuration in Git.

<details><summary>Answer</summary>
<p>
The correct answer is 4. Build once, promote the same immutable artifact. Promotion is a change to the next environment's declared configuration, not a new build.
</p>
</details>

### Section 4: Continuous Integration, Continuous Delivery, and GitOps

**Quiz 8:**

Compared with a CI pipeline that runs kubectl apply against production, what is the main security advantage of pull-based GitOps? (single choice selection)

1. The Git repository no longer needs access controls.
2. The CI system no longer holds credentials that can write to the cluster; an agent inside the cluster pulls changes.
3. Pull-based deployments cannot fail, so no rollback path is needed.
4. Container images no longer need scanning because Git is the source of truth.

<details><summary>Answer</summary>
<p>
The correct answer is 2. In pull mode the cluster credentials stay inside the cluster. The pipeline only writes to Git, which shrinks the blast radius of a compromised CI system.
</p>
</details>

**Quiz 9:**

In a mature platform organization, which responsibility usually stays with the application team rather than the platform team? (single choice selection)

1. Writing the service's tests and deciding when a change is ready to promote.
2. Operating the shared CI runners and artifact registry.
3. Maintaining the reusable pipeline templates that encode the paved path.
4. Running the GitOps controller that reconciles every cluster.

<details><summary>Answer</summary>
<p>
The correct answer is 1. The platform owns the paved path and the machinery under it. Application teams own their code, their tests, and the decision to promote their service.
</p>
</details>

**Quiz 10:**

A release promoted through GitOps raises error rates in production. Automated sync with self-heal is enabled. Which rollback restores service and keeps Git as the source of truth? (single choice selection)

1. Run kubectl rollout undo on the production Deployment.
2. Delete the [Argo CD](https://argo-cd.readthedocs.io/en/stable/) Application so the controller stops interfering.
3. Scale the Deployment to zero until a fix is ready.
4. Revert the promotion commit in Git and let the controller sync the previous version.

<details><summary>Answer</summary>
<p>
The correct answer is 4. In GitOps the rollback is a Git operation. Reverting the commit restores the previous desired state and the controller converges to it.
</p>
</details>

### Section 5: Platform APIs and Provisioning Infrastructure

**Quiz 11:**

A team applies a CustomResourceDefinition for Database, then creates a Database object. The API server accepts it, but no database appears. What is the most likely reason? (single choice selection)

1. The API server must be restarted before a new CRD takes effect.
2. Custom resources can only be created in the kube-system namespace.
3. A CRD only defines a new API type; no controller is watching Database objects to act on them.
4. The object's schema validation failed silently.

<details><summary>Answer</summary>
<p>
The correct answer is 3. A CRD adds a noun to the API: storage, schema, and validation. Behavior comes from a controller that watches those objects and reconciles them.
</p>
</details>

**Quiz 12:**

What distinguishes an operator from a generic Kubernetes controller? (single choice selection)

1. Operators run outside the cluster and call its API remotely.
2. An operator pairs custom resources with a controller that encodes domain-specific operational knowledge such as upgrades, backups, and failover.
3. Only operators can watch custom resources.
4. Operators replace the scheduler for the workloads they manage.

<details><summary>Answer</summary>
<p>
The correct answer is 2. Every operator is a controller, but not every controller is an operator. The operator adds custom APIs plus the know-how of a human operator for one system.
</p>
</details>

**Quiz 13:**

Developers should request a managed cloud database by applying a Kubernetes manifest, and the database should be corrected automatically if someone changes it in the cloud console. Which approach fits? (single choice selection)

1. A [Crossplane](https://www.crossplane.io/) composite resource or a cloud provider's Kubernetes controller that manages the database as a Kubernetes resource.
2. A developer runs terraform apply from a laptop when the database is needed.
3. A Kubernetes Job that calls the cloud CLI once when the manifest is created.
4. A ConfigMap listing required databases that the cloud team checks weekly.

<details><summary>Answer</summary>
<p>
The correct answer is 1. Kubernetes-native provisioning puts cloud resources under the same reconciliation loop, so console changes are detected and corrected.
</p>
</details>

### Section 6: Platform Observability, Security, and Conformance

**Quiz 14:**

Users report that checkout is slow, but only for some requests. Which signal best shows which downstream service adds the latency to those requests? (single choice selection)

1. Request duration metrics for each service.
2. Kubernetes events in the checkout namespace.
3. Container logs from the checkout Pods.
4. Distributed traces.

<details><summary>Answer</summary>
<p>
The correct answer is 4. A trace follows one request across services as spans with timings, so it shows exactly where the time went for the slow requests.
</p>
</details>

**Quiz 15:**

A platform team adds a policy that rejects container images not pinned by digest. Before blocking anything, they want to see which running workloads would violate it. What should they do? (single choice selection)

1. Enforce the policy immediately and collect the rejected requests from the API server audit log.
2. Run the policy in audit mode and review the resulting policy reports.
3. Add the check to each team's Dockerfile.
4. Create a [NetworkPolicy](https://kubernetes.io/docs/concepts/services-networking/network-policies/) that blocks unpinned images.

<details><summary>Answer</summary>
<p>
The correct answer is 2. Audit mode evaluates existing and new resources and reports violations without denying requests. Teams fix findings, then the policy moves to enforce.
</p>
</details>

**Quiz 16:**

Which approach adds encryption in transit and verifiable workload identity between services without changing application code? (single choice selection)

1. Store TLS certificates in Kubernetes Secrets and mount them into each Pod.
2. NetworkPolicies that allow only the expected callers.
3. A service mesh with automatic mutual TLS.
4. [RBAC](https://kubernetes.io/docs/reference/access-authn-authz/rbac/) Roles bound to each service account.

<details><summary>Answer</summary>
<p>
The correct answer is 3. A mesh issues workload identities and handles mutual TLS in the data plane, so both sides authenticate and traffic is encrypted without code changes.
</p>
</details>

### Section 7: Developer Experience and Measuring the Platform

**Quiz 17:**

Which measurement matches [DORA](https://dora.dev/guides/dora-metrics/)'s change fail rate? (single choice selection)

1. The percentage of production deployments that cause degraded service and need remediation, such as a rollback or hotfix.
2. The percentage of CI pipeline runs that fail.
3. The number of production incidents per month.
4. The percentage of pull requests rejected in code review.

<details><summary>Answer</summary>
<p>
The correct answer is 1. Change fail rate is failed deployments divided by total production deployments, where failed means users were affected and remediation was needed.
</p>
</details>

**Quiz 18:**

A team reports its lead time as the time from ticket creation to production release. Which definition should it use to match [DORA](https://dora.dev/guides/dora-metrics/)'s change lead time? (single choice selection)

1. From the first commit on a branch to the merge of its pull request.
2. From a change being committed to that change running successfully in production.
3. From the start of a build to its completion.
4. Only the time a change waits for approval.

<details><summary>Answer</summary>
<p>
The correct answer is 2. <a href="https://dora.dev/guides/dora-metrics/">DORA</a> measures from commit to running in production. Ticket-to-release is a broader product lead time that includes work DORA deliberately excludes.
</p>
</details>

**Quiz 19:**

Which capability best demonstrates self-service in an internal developer platform? (single choice selection)

1. A portal form that opens a ticket; the infrastructure team provisions the environment within five days.
2. A wiki page listing every manual step to create a new service.
3. A shared administrator credential so developers can create anything they need.
4. A software template that creates the repository, pipeline, and deployable service with guardrails applied.

<details><summary>Answer</summary>
<p>
The correct answer is 4. Self-service means the user gets a working, compliant result on demand with no human in the loop, and the guardrails come built in.
</p>
</details>

**Quiz 20:**

A platform team adds an AI assistant to its developer portal. A developer asks it for a new staging environment. Which design keeps the platform's guardrails in place? (single choice selection)

1. The assistant opens a pull request adding the environment's custom resource, which the policy engine admits and the GitOps controller reconciles.
2. The assistant holds cluster-admin credentials and applies the manifests to the cluster itself.
3. The assistant returns the kubectl commands and the developer runs them against the cluster.
4. The assistant is tuned on past tickets so its answers match what the infrastructure team would have provisioned.

<details><summary>Answer</summary>
<p>
The correct answer is 1. The request still enters through the platform's own API, review, policy admission, and the reconciliation loop. AI changed the interface, not the control plane.
</p>
</details>
