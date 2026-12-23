# Demo 4

<details>
<summary><b>Quick Reference</b></summary>
<p>

* Course section: 6, Platform Observability, Security, and Conformance<br>
* Slot: 2.5 minutes<br>
* Namespace: `demo-signals`<br>
* Terminal tabs: 1<br>
* Documentation: [Metrics for Kubernetes objects](https://kubernetes.io/docs/concepts/cluster-administration/system-metrics/), [Logging architecture](https://kubernetes.io/docs/concepts/cluster-administration/logging/), [OpenTelemetry](https://opentelemetry.io/)

</p>
</details>

Users report errors in an app, and the team on call has to find out what is going on. First it needs to know how many requests fail, then what an affected instance logged. It rushes out a fix, but the new Pod never starts and has no logs at all. Each question needs a different signal, and this demo walks through them in that order.

The demo covers three of the four signals, on one application, each answering a question the others cannot. Metrics say how many requests failed. Logs say what one instance saw. Events explain a Pod that never produced a log line at all, which is the moment the room usually remembers. Traces are deliberately absent from this cluster, and saying why is part of the demo.

> [!NOTE]
> This demo needs the running cluster. See [demos/README.md](../README.md) for the full setup.
>
> [`../setup/preflight.sh`](../setup/preflight.sh) applies this app ahead of time so metrics-server has data by the time you reach section 6. If you skipped preflight, apply [`podinfo.yaml`](podinfo.yaml) and wait about a minute before running the demo.

1. Send a mix of successful and failing requests with [`traffic.sh`](traffic.sh), and show the request counters by status code.
2. Show resource usage for the same Pods.
3. Show the most recent log lines from each Pod, prefixed so the room can see which instance said what.
4. Roll out the "fix": create a Pod that references an image tag that does not exist.
5. Ask for that Pod's logs and show that there are none.
6. Show the events for the Pod, which explain exactly why.
7. Say what is missing and why: traces need instrumentation plus a backend.
