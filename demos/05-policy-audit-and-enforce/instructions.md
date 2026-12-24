# Demo 5

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 6, Platform Observability, Security, and Conformance<br>
* Exam domain: [2, Platform Observability, Security, and Conformance](../../resources.md) (Policy Engines for Platform Governance)<br>
* Slot: 2 minutes<br>
* Namespace: `demo-signals`<br>
* Terminal tabs: 1<br>
* Documentation: [Kyverno](https://kyverno.io/), [Dynamic admission control](https://kubernetes.io/docs/reference/access-authn-authz/extensible-admission-controllers/), [ValidatingAdmissionPolicy](https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/)

</p>
</details>

The security team wants every container image pinned by digest, so that nobody can swap what is behind a tag. Enforcing that today could block deployments across the company, and nobody knows how many running apps break the rule. In this demo, the platform team first measures the impact without blocking anything, and only then turns enforcement on.

The demo applies the same policy twice: once in `Audit` and once in `Deny`. Audit tells the platform team exactly which existing workloads would break, without breaking any of them. Only then does the policy move to enforcement. This two-step rollout is the answer to an exam item, and it is also the only way to introduce a policy to a real organization without an incident.

> [!NOTE]
> This demo needs the running cluster. See [demos/README.md](../README.md) for the full setup.
>
> [`../setup/reset.sh`](../setup/reset.sh) removes the policy between sessions. If a GitOps demo runs after this one, make sure the policy is gone first, or the tag-based podinfo Pods that Argo CD rolls out will be rejected. The `argocd` namespace itself is excluded from the policy.

1. Apply the policy in `Audit` mode from [`policy-audit.yaml`](policy-audit.yaml). It requires every container image to be pinned by digest.
2. Show the policy reports and the `FAIL` counts, and point out that nothing was blocked.
3. Apply the identical policy with `Deny` instead of `Audit` from [`policy-enforce.yaml`](policy-enforce.yaml).
4. Try to run a Pod with a tagged image and show the rejection message.
5. Read the image digest of a Pod that is already running.
6. Run a Pod with that digest and show that it is admitted and running.
7. Delete the policy so later demos and rehearsals are not blocked.
