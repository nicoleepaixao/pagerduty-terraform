# PagerDuty on-call as code

Team, people, phone notifications, weekly rotation, escalation and services in Terraform, applied by a
GitHub Actions pipeline. The incident process, runbooks and post-mortems live in
[sre-incident-management](https://github.com/nicoleepaixao/sre-incident-management).

**Status:** applied to a PagerDuty trial account on 30 December 2026: 23 resources created, a second plan
without changes, a test alert delivered to the person on call and everything destroyed. SMS and phone call
delivery was not confirmed. The pipeline deploy was not run yet.

![From a failure to a person](docs/diagrams/page-1.png)

![Escalation and rotation](docs/diagrams/page-2.png)

![How the configuration gets there](docs/diagrams/page-3.png)

## Rotation

| Schedule | Who | Turn |
|---|---|---|
| primary-oncall | everyone with `on_call`, in list order | 7 days |
| secondary-oncall | the next person after the primary | 7 days |
| manager-escalation | everyone with `manager` | 7 days |

| Priority | 0 min | Then | Then | Repeats |
|---|---|---|---|---|
| P1, P2 | primary | secondary at 5 min | manager at 20 min | 3 times |
| P3 | primary | manager at 30 min | | 2 times |
| P4, P5 | low urgency, office hours | | | none |

## Documents

- [Implementation guide (PDF)](docs/implementation-guide.pdf)
- [Architecture diagrams (PDF)](docs/architecture-diagrams.pdf)
- [Add a person and set up the app](docs/onboarding.md)
- [On-call handbook](docs/on-call-handbook.md)
- [Incident catalog](docs/incident-catalog.md)
- [Best practices](docs/best-practices.md)

## Pipeline

| When | What runs |
|---|---|
| every pull request and push | format, validate and tests with a simulated PagerDuty |
| `main`, with the variable `PAGERDUTY_DEPLOY=true` | plan and apply, after approval of the `pagerduty` environment |

| Secret | Content |
|---|---|
| `PAGERDUTY_TOKEN` | REST API key |
| `PAGERDUTY_USERS` | list of people in JSON |
| `AWS_ROLE_ARN` | role assumed through GitHub OIDC, with access to the state only |
| `TF_STATE_BUCKET` | private, encrypted and versioned S3 bucket in us-east-1 |

The state holds phone numbers and integration keys, so only the pipeline and the maintainers may read it.

## License

[MIT](LICENSE)
