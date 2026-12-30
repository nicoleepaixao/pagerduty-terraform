# On-call best practices

## Before the shift
- Send yourself a test page and confirm that the phone rings, even on silent.
- Check VPN, cluster and cloud access.
- Read the handoff note and the open incidents.

## During an incident
- Acknowledge first, investigate second.
- One person decides, the others execute. Name the incident commander on P1 and P2.
- Say what you are about to change before changing it.
- Mitigate before looking for the root cause.
- Post an update on a fixed rhythm, even when there is nothing new.
- Escalate early. Asking for help is part of the process.

## Alerts
- Page only when a person must act now.
- Every alert has a runbook and an owner.
- An alert that paged and needed no action is a bug: fix or remove it.

## Health of the rotation
- At least two people, ideally four or more.
- Primary and secondary are never the same person.
- Count pages per shift and out of hours, and review them monthly.
- Time off after a night of pages.

## After
- Blameless post-mortem for every P1 and P2, with owners and dates
  ([templates and example](https://github.com/nicoleepaixao/sre-incident-management/tree/main/postmortem)).
