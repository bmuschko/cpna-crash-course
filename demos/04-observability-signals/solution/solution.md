# Solution

Run the commands from the demo folder, one level above this file.

Users report errors in an app, and the team on call has to find out what is going on. First it needs to know how many requests fail (**metrics**), then what an affected instance logged (**logs**). It rushes out a fix, but the new Pod never starts and has no logs at all, so the team has to find out why (**events**). Each question needs a different signal, and this demo walks through them in that order.

## Metrics: how many, and how much

[`traffic.sh`](../traffic.sh) port-forwards the service, sends 40 requests that return `200` and 10 that return `500`, then reads the app's own Prometheus endpoint.

```
$ ./traffic.sh
Sent 40 requests returning 200 and 10 returning 500.

Request counters from the app's /metrics endpoint:
http_requests_total{status="200"} 43
http_requests_total{status="500"} 10
```

The `200` count is higher than 40 because Kubernetes calls the app's readiness endpoint every ten seconds, and those requests count too. The counters keep growing for as long as the Pod runs, so expect larger numbers if the app has been up for a while or you run the script twice.

Point at the shape of the data. These are counters aggregated across all requests, which is what makes them cheap to keep for a year and what makes them the right signal for "is checkout's error rate above its SLO right now". They are also why **metrics** cannot tell you which request was slow, because the individual requests are gone.

The second kind of metric is resource usage, collected by metrics-server rather than by the app.

```
$ kubectl top pods -n demo-signals
NAME                       CPU(cores)   MEMORY(bytes)
podinfo-6c84f9d7b8-h2nkc   2m           14Mi
podinfo-6c84f9d7b8-rq4sv   1m           14Mi
```

## Logs: what one instance said

Metrics gave the number of failures. The **logs** show the individual requests behind it.

```
$ kubectl -n demo-signals logs -l app=podinfo --prefix --tail=3
[pod/podinfo-6c84f9d7b8-h2nkc/podinfo] {"level":"debug","ts":"...","caller":"http/logging.go:35","msg":"request started","proto":"HTTP/1.1","uri":"/status/500","method":"GET","remote":"...","user-agent":"curl/8.14.1"}
[pod/podinfo-6c84f9d7b8-h2nkc/podinfo] {"level":"debug","ts":"...","caller":"http/logging.go:35","msg":"request started","proto":"HTTP/1.1","uri":"/status/500","method":"GET","remote":"...","user-agent":"curl/8.14.1"}
[pod/podinfo-6c84f9d7b8-h2nkc/podinfo] {"level":"debug","ts":"...","caller":"http/logging.go:35","msg":"request started","proto":"HTTP/1.1","uri":"/status/500","method":"GET","remote":"...","user-agent":"curl/8.14.1"}
[pod/podinfo-6c84f9d7b8-rq4sv/podinfo] {"level":"debug","ts":"...","caller":"http/logging.go:35","msg":"request started","proto":"HTTP/1.1","uri":"/readyz","method":"GET","remote":"...","user-agent":"kube-probe/1.36"}
[pod/podinfo-6c84f9d7b8-rq4sv/podinfo] {"level":"debug","ts":"...","caller":"http/logging.go:35","msg":"request started","proto":"HTTP/1.1","uri":"/readyz","method":"GET","remote":"...","user-agent":"kube-probe/1.36"}
[pod/podinfo-6c84f9d7b8-rq4sv/podinfo] {"level":"debug","ts":"...","caller":"http/logging.go:35","msg":"request started","proto":"HTTP/1.1","uri":"/readyz","method":"GET","remote":"...","user-agent":"kube-probe/1.36"}
```

`traffic.sh` sends its requests through a port-forward, which connects to a single Pod, so the `/status/500` lines all come from one instance. The other Pod logs only the readiness checks from `kube-probe`.

The `--prefix` flag is doing real work here. Without it, two Pods' lines interleave with no way to tell them apart, which is the everyday argument for a log pipeline that attaches Pod and namespace labels centrally rather than leaving each team to do it.

## Events: why a Pod produced nothing

The team rushes out its fix and mistypes the image tag, `6.15` instead of `6.15.0`. That tag does not exist.

```
$ kubectl -n demo-signals run typo --image=ghcr.io/stefanprodan/podinfo:6.15
pod/typo created
```

Ask for its logs. This is the beat worth pausing on.

```
$ kubectl -n demo-signals logs typo
Error from server (BadRequest): container "typo" in pod "typo" is waiting to start: trying and failing to pull image
```

There is nothing to log, because the container never ran. **Events** are the only signal that has anything to say.

```
$ kubectl -n demo-signals events --for pod/typo
LAST SEEN           TYPE      REASON      OBJECT     MESSAGE
26s                 Normal    Scheduled   Pod/typo   Successfully assigned demo-signals/typo to cnpa-worker
25s                 Normal    BackOff     Pod/typo   Back-off pulling image "ghcr.io/stefanprodan/podinfo:6.15"
25s                 Warning   Failed      Pod/typo   Error: ImagePullBackOff
13s (x2 over 25s)   Normal    Pulling     Pod/typo   Pulling image "ghcr.io/stefanprodan/podinfo:6.15"
13s (x2 over 25s)   Warning   Failed      Pod/typo   Failed to pull image "ghcr.io/stefanprodan/podinfo:6.15": ... not found
13s (x2 over 25s)   Warning   Failed      Pod/typo   Error: ErrImagePull
```

## What is missing

Say this out loud rather than skipping it. There are no **traces** in this demo, because a trace is the one signal you cannot get for free. It needs the application instrumented, usually with [OpenTelemetry](https://opentelemetry.io/), and it needs a backend such as Jaeger or Tempo to store and join the spans. This cluster deliberately runs neither, which keeps the demo to two minutes and makes the point that the platform supplying traces by default is a real engineering investment, not a checkbox.

## Key takeaways

Four signals, four questions. How many and how much is **metrics**. What did this instance say is **logs**. Why is this object in this state is **events**. Where did the time go across services is **traces**. On the exam the words in the stem pick the signal, and the most common wrong answer is metrics for a question about one specific slow request.
