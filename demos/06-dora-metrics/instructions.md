# Demo 6

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 7, Developer Experience and Measuring the Platform<br>
* Slot: 2 minutes<br>
* Requires: `python3` only, no cluster<br>
* Terminal tabs: 1<br>
* Documentation: [DORA metrics](https://dora.dev/guides/dora-metrics/), [Accelerate](https://itrevolution.com/product/accelerate/), [SPACE framework](https://queue.acm.org/detail.cfm?id=3454124)

</p>
</details>

The five DORA metrics computed from 130 sample production deployments, split three ways: the adopting services before the platform, the same services after, and a control group that never adopted. This is the only demo that needs no cluster, so it also works as a slide if you are short on time. The point is not the numbers, it is the shape of an argument that survives a skeptical finance review.

> [!NOTE]
> The expected output is printed on the slide as well, so this demo still works if the terminal is unavailable.

1. Run [`dora.py`](dora.py) against the sample deployment data in [`deployments.csv`](deployments.csv).
2. Walk the three throughput columns, then the two instability columns, and name each metric's DORA definition as you go.
3. Point out that the adopting services improved on all five at once, which is the finding that makes throughput and stability a false tradeoff.
4. Point out the control group and say why it matters more than the before-and-after comparison.
5. Name the boundaries the exam tests: production not CI, commit not ticket, failed deployments divided by all deployments.
