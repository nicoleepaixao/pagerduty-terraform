locals {
  users = { for u in var.users : u.key => u }
  # Only the keys are used in for_each and in plan output, so names, e-mails and phones stay hidden
  keys     = nonsensitive(toset(keys(local.users)))
  rotation = nonsensitive([for u in var.users : u.key if u.on_call])
  managers = nonsensitive([for u in var.users : u.key if u.manager])
  # secondary is always the next person after the primary
  secondary_rotation = concat(slice(local.rotation, 1, length(local.rotation)), slice(local.rotation, 0, 1))
  with_phone         = nonsensitive(toset([for u in var.users : u.key if u.phone != null]))
}

# --- Team ---

resource "pagerduty_team" "platform" {
  name        = var.team_name
  description = "${var.team_name} on-call team"
}

# --- Users ---

resource "pagerduty_user" "users" {
  for_each = local.keys

  name      = local.users[each.key].name
  email     = local.users[each.key].email
  job_title = local.users[each.key].manager ? "Manager" : "Engineer"
  role      = "user"
}

resource "pagerduty_team_membership" "members" {
  for_each = local.keys

  user_id = pagerduty_user.users[each.key].id
  team_id = pagerduty_team.platform.id
  role    = contains(local.managers, each.key) ? "manager" : "responder"
}

# --- Phone: SMS after 1 minute, call after 3 minutes ---
# Push notifications are added by PagerDuty when the person signs in to the mobile app.

resource "pagerduty_user_contact_method" "sms" {
  for_each = local.with_phone

  user_id      = pagerduty_user.users[each.key].id
  type         = "sms_contact_method"
  label        = "Mobile"
  country_code = local.users[each.key].phone.country_code
  address      = local.users[each.key].phone.number
}

resource "pagerduty_user_contact_method" "call" {
  for_each = local.with_phone

  user_id      = pagerduty_user.users[each.key].id
  type         = "phone_contact_method"
  label        = "Mobile"
  country_code = local.users[each.key].phone.country_code
  address      = local.users[each.key].phone.number
}

resource "pagerduty_user_notification_rule" "sms" {
  for_each = local.with_phone

  user_id                = pagerduty_user.users[each.key].id
  start_delay_in_minutes = 1
  urgency                = "high"
  contact_method = {
    type = "sms_contact_method"
    id   = pagerduty_user_contact_method.sms[each.key].id
  }
}

resource "pagerduty_user_notification_rule" "call" {
  for_each = local.with_phone

  user_id                = pagerduty_user.users[each.key].id
  start_delay_in_minutes = 3
  urgency                = "high"
  contact_method = {
    type = "phone_contact_method"
    id   = pagerduty_user_contact_method.call[each.key].id
  }
}

# --- Schedules ---

resource "pagerduty_schedule" "primary" {
  name      = "primary-oncall"
  time_zone = var.timezone
  teams     = [pagerduty_team.platform.id] # also makes destroy remove the schedules first

  layer {
    name                         = "Primary On-Call"
    start                        = "2025-01-01T00:00:00-03:00"
    rotation_virtual_start       = "2025-01-01T00:00:00-03:00"
    rotation_turn_length_seconds = 604800 # 7 days

    users = [for k in local.rotation : pagerduty_user.users[k].id]
  }
}

resource "pagerduty_schedule" "secondary" {
  name      = "secondary-oncall"
  time_zone = var.timezone
  teams     = [pagerduty_team.platform.id] # also makes destroy remove the schedules first

  layer {
    name                         = "Secondary On-Call"
    start                        = "2025-01-01T00:00:00-03:00"
    rotation_virtual_start       = "2025-01-01T00:00:00-03:00"
    rotation_turn_length_seconds = 604800 # 7 days

    users = [for k in local.secondary_rotation : pagerduty_user.users[k].id]
  }
}

resource "pagerduty_schedule" "manager" {
  name      = "manager-escalation"
  time_zone = var.timezone
  teams     = [pagerduty_team.platform.id] # also makes destroy remove the schedules first

  layer {
    name                         = "Manager Escalation"
    start                        = "2025-01-01T00:00:00-03:00"
    rotation_virtual_start       = "2025-01-01T00:00:00-03:00"
    rotation_turn_length_seconds = 604800 # 7 days

    users = [for k in local.managers : pagerduty_user.users[k].id]
  }
}

# --- Escalation Policies ---

resource "pagerduty_escalation_policy" "p1_p2" {
  name      = "P1-P2 Escalation"
  num_loops = 3
  teams     = [pagerduty_team.platform.id]
  # on destroy the policies must go before the team members
  depends_on = [pagerduty_team_membership.members]

  rule {
    escalation_delay_in_minutes = 5

    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.primary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 15

    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.secondary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 30

    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.manager.id
    }
  }
}

resource "pagerduty_escalation_policy" "p3" {
  name      = "P3 Escalation"
  num_loops = 2
  teams     = [pagerduty_team.platform.id]
  # on destroy the policies must go before the team members
  depends_on = [pagerduty_team_membership.members]

  rule {
    escalation_delay_in_minutes = 30

    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.primary.id
    }
  }

  rule {
    escalation_delay_in_minutes = 120

    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.manager.id
    }
  }
}

resource "pagerduty_escalation_policy" "p4_p5" {
  name      = "P4-P5 Escalation"
  num_loops = 0
  teams     = [pagerduty_team.platform.id]
  # on destroy the policies must go before the team members
  depends_on = [pagerduty_team_membership.members]

  rule {
    escalation_delay_in_minutes = 1440 # next business day

    target {
      type = "schedule_reference"
      id   = pagerduty_schedule.primary.id
    }
  }
}

# --- Services ---

resource "pagerduty_service" "production_critical" {
  name                    = "production-critical"
  description             = "Critical production services — P1/P2 incidents"
  escalation_policy       = pagerduty_escalation_policy.p1_p2.id
  acknowledgement_timeout = 300    # 5 min
  auto_resolve_timeout    = "null" # never close an incident that may still be happening
  alert_creation          = "create_alerts_and_incidents"

  incident_urgency_rule {
    type    = "constant"
    urgency = "high"
  }
}

resource "pagerduty_service" "production_warning" {
  name                    = "production-warning"
  description             = "Warning-level production alerts — P3 incidents"
  escalation_policy       = pagerduty_escalation_policy.p3.id
  acknowledgement_timeout = 1800 # 30 min
  auto_resolve_timeout    = "null"
  alert_creation          = "create_alerts_and_incidents"

  incident_urgency_rule {
    type    = "constant"
    urgency = "high"
  }
}

resource "pagerduty_service" "production_info" {
  name                    = "production-info"
  description             = "Informational production alerts — P4/P5 incidents"
  escalation_policy       = pagerduty_escalation_policy.p4_p5.id
  acknowledgement_timeout = "null"
  auto_resolve_timeout    = "null"
  alert_creation          = "create_alerts_and_incidents"

  incident_urgency_rule {
    type    = "constant"
    urgency = "low"
  }
}

# --- Service Integrations (Prometheus/Alertmanager) ---

resource "pagerduty_service_integration" "critical_prometheus" {
  name    = "Prometheus/Alertmanager"
  service = pagerduty_service.production_critical.id
  vendor  = data.pagerduty_vendor.prometheus.id
}

resource "pagerduty_service_integration" "warning_prometheus" {
  name    = "Prometheus/Alertmanager"
  service = pagerduty_service.production_warning.id
  vendor  = data.pagerduty_vendor.prometheus.id
}

resource "pagerduty_service_integration" "info_prometheus" {
  name    = "Prometheus/Alertmanager"
  service = pagerduty_service.production_info.id
  vendor  = data.pagerduty_vendor.prometheus.id
}

data "pagerduty_vendor" "prometheus" {
  name = "Prometheus"
}

# --- Maintenance Window ---

resource "pagerduty_maintenance_window" "planned" {
  count = var.maintenance_window == null ? 0 : 1

  description = "Planned infrastructure maintenance"
  start_time  = var.maintenance_window.start_time
  end_time    = var.maintenance_window.end_time

  services = [
    pagerduty_service.production_critical.id,
    pagerduty_service.production_warning.id,
    pagerduty_service.production_info.id,
  ]
}
