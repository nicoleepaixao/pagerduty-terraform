<div align="center">

# pagerduty-terraform

Managing PagerDuty as code — teams, schedules, escalation policies, services, and integrations with Terraform.

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=flat-square&logo=terraform&logoColor=white)
![PagerDuty](https://img.shields.io/badge/PagerDuty-06AC38?style=flat-square&logo=pagerduty&logoColor=white)
![HCL](https://img.shields.io/badge/HCL-5C4EE5?style=flat-square)

</div>

---

## Overview

This project demonstrates how to manage PagerDuty incident management infrastructure entirely as code using Terraform. It includes team setup, on-call schedules with weekly rotations, tiered escalation policies (P1 through P5), service definitions with Prometheus/Alertmanager integrations, maintenance windows, and automated response plays for critical incidents.

The `/docs` folder contains a complete on-call handbook and operational runbooks for common production incidents.

---

## Key Information

| | |
|---|---|
| **Type** | Study / Reference Implementation |
| **Category** | Process Management — Incident Response |
| **Provider** | PagerDuty |
| **IaC Tool** | Terraform |
| **Status** | Complete |

---

## Tech Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| PagerDuty Provider | PagerDuty resource management |
| HCL | Configuration language |

---

## Getting Started

### Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- A PagerDuty account with an API token (Admin access)

### Steps

1. Clone the repository:

```bash
git clone https://github.com/nicoleepaixao/pagerduty-terraform.git
cd pagerduty-terraform/terraform
```

2. Create a `terraform.tfvars` file:

```hcl
pagerduty_token = "your-pagerduty-api-token"

team_name = "Platform Engineering"

users = [
  {
    name  = "Alice Silva"
    email = "alice@company.com"
    role  = "user"
  },
  {
    name  = "Bob Santos"
    email = "bob@company.com"
    role  = "user"
  },
  {
    name  = "Carol Manager"
    email = "carol@company.com"
    role  = "user"
  }
]

timezone      = "America/Sao_Paulo"
slack_channel = "#incident-response"
```

3. Initialize and apply:

```bash
terraform init
terraform plan
terraform apply
```

4. Get the integration keys for Alertmanager:

```bash
terraform output -json critical_integration_key
terraform output -json warning_integration_key
terraform output -json info_integration_key
```

---

## Project Structure

```
pagerduty-terraform/
├── terraform/
│   ├── main.tf            # All PagerDuty resources
│   ├── variables.tf       # Input variables
│   ├── outputs.tf         # Integration keys, schedule/policy IDs
│   └── providers.tf       # PagerDuty provider config
├── docs/
│   ├── oncall-handbook.md # On-call responsibilities, escalation, handoff
│   └── runbooks/
│       ├── high-cpu.md
│       ├── pod-crashloop.md
│       ├── node-not-ready.md
│       ├── certificate-expiring.md
│       └── high-error-rate.md
├── assets/
│   └── screenshots/
└── README.md
```

---

## Features

- Team and user management with role-based membership
- Three on-call schedules: primary (weekly), secondary (offset by 1 day), manager (static)
- Tiered escalation policies: P1-P2 (5/15/30 min), P3 (30 min/2h), P4-P5 (next business day)
- Three services with different urgency levels and timeout configurations
- Prometheus/Alertmanager integration for each service
- Maintenance window resource for planned downtime
- P1 response play with auto-responder mobilization
- Complete on-call handbook with priority definitions and handoff procedures
- Five operational runbooks for common Kubernetes incidents

---

## Documentation

Detailed documentation is available in the [`/docs`](./docs) folder.

| Document | Description |
|---|---|
| [On-Call Handbook](./docs/oncall-handbook.md) | Responsibilities, escalation procedures, priority definitions, handoff process |
| [High CPU](./docs/runbooks/high-cpu.md) | Diagnose and resolve high CPU usage on nodes/pods |
| [Pod CrashLoopBackOff](./docs/runbooks/pod-crashloop.md) | Diagnose crashing containers |
| [Node Not Ready](./docs/runbooks/node-not-ready.md) | Diagnose unresponsive Kubernetes nodes |
| [Certificate Expiring](./docs/runbooks/certificate-expiring.md) | Renew TLS certificates (cert-manager and manual) |
| [High Error Rate](./docs/runbooks/high-error-rate.md) | Investigate elevated HTTP 5xx rates |

---

## Connect

<div align="center">

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/nicoleepaixao/)
[![Medium](https://img.shields.io/badge/Medium-000000?style=for-the-badge&logo=medium&logoColor=white)](https://medium.com/@nicoleepaixao)
[![GitHub](https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/nicoleepaixao)

</div>

---

**Disclaimer:** This project is for study and portfolio purposes. Adjust configurations, tokens, and schedules before using in a real environment.

*Last updated: April 2026*
