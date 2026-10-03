# CNPA study resources by domain

The CNPA exam is weighted, so study time should be too. Pick your domains by **weight
times weakness**, not by interest: a domain you half know that carries 36% of the items
is worth more of your evening than a domain you find interesting that carries 8%. A
question you guessed correctly counts as weak.

Read only the rows for the domains you picked. Nobody needs all of this.

| Domain | Weight | Read or review |
|---|---|---|
| D1 Platform engineering core fundamentals | 36% | [CNCF Platforms white paper](https://tag-app-delivery.cncf.io/whitepapers/platforms/), [CNCF Platform Engineering Maturity Model](https://tag-app-delivery.cncf.io/whitepapers/platform-eng-maturity-model/), [*Team Topologies*](https://teamtopologies.com/book), [*Platform Engineering*](https://www.oreilly.com/library/view/platform-engineering/9781098153632/) (Fournier, Nowland) |
| D2 Platform observability, security, and conformance | 20% | [*Observability Engineering*, 2nd ed.](https://www.oreilly.com/library/view/observability-engineering-2nd/9781098179915/), [OpenTelemetry](https://opentelemetry.io/) concepts, Kubernetes docs on [RBAC](https://kubernetes.io/docs/reference/access-authn-authz/rbac/), [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/), and [NetworkPolicy](https://kubernetes.io/docs/concepts/services-networking/network-policies/) |
| D3 Continuous delivery and platform engineering | 16% | [OpenGitOps principles](https://opengitops.dev/), [Argo CD](https://argo-cd.readthedocs.io/en/stable/) or [Flux](https://fluxcd.io/) core concepts, [*Accelerate*](https://itrevolution.com/product/accelerate/) chapters on continuous delivery |
| D4 Platform APIs and provisioning infrastructure | 12% | [*Programming Kubernetes*](https://www.oreilly.com/library/view/programming-kubernetes/9781492047094/) (Hausenblas, Schimanski), Kubernetes docs on [custom resources](https://kubernetes.io/docs/concepts/extend-kubernetes/api-extension/custom-resources/) and the [operator pattern](https://kubernetes.io/docs/concepts/extend-kubernetes/operator/) |
| D5 IDPs and developer experience | 8% | [Backstage docs](https://backstage.io/) on the software catalog and templates, the [CNCF Cloud Native AI white paper](https://www.cncf.io/reports/cloud-native-artificial-intelligence-whitepaper/) for the AI/ML competency |
| D6 Measuring your platform | 8% | [*Accelerate*](https://itrevolution.com/product/accelerate/) (Forsgren, Humble, Kim), [DORA guides at dora.dev](https://dora.dev/guides/dora-metrics/), the [SPACE framework paper](https://queue.acm.org/detail.cfm?id=3454124) |
| Kubernetes basics | not a domain | [*CKA Study Guide*, 2nd ed.](https://www.oreilly.com/library/view/certified-kubernetes-administrator/9798341608399/), if pods, deployments, and services feel shaky |

## If you only have a few hours

* **D1** gives the best return on time. The [CNCF Platforms white paper](https://tag-app-delivery.cncf.io/whitepapers/platforms/)
  is short, and most of the exam's vocabulary comes from it: interfaces, capabilities,
  capability providers, the seven platform attributes, and the goals the exam keeps
  testing against.
* **D6** is nearly closed by [*Accelerate*](https://itrevolution.com/product/accelerate/)
  plus the [DORA guides](https://dora.dev/guides/dora-metrics/). The items test the
  boundaries of each definition, not the direction of the metric.
* The **Kubernetes basics** row is for anyone who found reconciliation, CRDs, or
  admission a stretch. The CNPA assumes them and does not teach them.

## Also worth knowing

* The [CNPA curriculum](https://github.com/cncf/curriculum) is public and open source.
  The domain and competency list in it is the real blueprint for the exam.
* The [candidate handbook](https://training.linuxfoundation.org/certification/certified-cloud-native-platform-engineering-associate-cnpa/)
  is the authority on format, duration, price, and the passing score. Check it the week
  you sit the exam, because these change without notice.
* After the CNPA, the [CNPE](https://training.linuxfoundation.org/certification/certified-cloud-native-platform-engineer-cnpe/)
  tests the same ideas hands-on rather than as multiple choice.
