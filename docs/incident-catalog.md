# Incident catalog

What usually pages the team, how to classify it and where to start. Priority follows **impact**
(who is affected) and **urgency** (how fast it gets worse). Runbooks live in
[sre-incident-management](https://github.com/nicoleepaixao/sre-incident-management/tree/main/runbooks).

| Incident | Alert | Priority | PagerDuty service | Runbook |
|---|---|---|---|---|
| Site or API down | `HighErrorRate` above 10% | P1 | production-critical | [High error rate](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/high-error-rate.md) |
| Part of the requests failing | `HighErrorRate` above 5% | P2 | production-critical | [High error rate](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/high-error-rate.md) |
| Errors slightly above normal | `HighErrorRate` above 1% | P3 | production-warning | [High error rate](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/high-error-rate.md) |
| Application restarting in a loop | `PodCrashLoopBackOff` | P2 critical service, P3 otherwise | by service | [CrashLoopBackOff](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/pod-crashloop.md) |
| Cluster node lost | `KubeNodeNotReady` | P2 several nodes, P3 one node with spare capacity | by service | [Node not ready](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/node-not-ready.md) |
| Processor saturated | `HighCpuUsage` | P3, P2 above 95% for 10 minutes | production-warning | [High CPU](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/high-cpu.md) |
| TLS certificate close to expiry | `CertificateExpiringSoon` | P1 under 24 h, P2 under 7 days, P3 otherwise | by deadline | [Certificate expiring](https://github.com/nicoleepaixao/sre-incident-management/blob/main/runbooks/certificate-expiring.md) |
| Data exposed or account compromised | security alert | P1 | production-critical | [Security post-mortem](https://github.com/nicoleepaixao/sre-incident-management/tree/main/postmortem/templates) |
| Log noise, minor drift | informational alert | P4 or P5 | production-info | backlog |

## When in doubt

Choose the higher priority. Lowering it later costs a message; raising it late costs time.

## Adding an entry

Every new alert that pages a person needs a row here and a runbook.
