variable "pagerduty_token" {
  description = "PagerDuty API token"
  type        = string
  sensitive   = true
}

variable "team_name" {
  description = "Name of the engineering team"
  type        = string
  default     = "Platform Engineering"
}

variable "users" {
  description = "List of on-call users"
  type = list(object({
    name  = string
    email = string
    role  = string
  }))
  default = [
    {
      name  = "oncall-primary"
      email = "oncall-primary@example.com"
      role  = "user"
    },
    {
      name  = "oncall-secondary"
      email = "oncall-secondary@example.com"
      role  = "user"
    },
    {
      name  = "oncall-manager"
      email = "oncall-manager@example.com"
      role  = "user"
    }
  ]
}

variable "timezone" {
  description = "Timezone for schedules"
  type        = string
  default     = "America/Sao_Paulo"
}

variable "slack_channel" {
  description = "Slack channel for incident notifications"
  type        = string
  default     = "#incident-response"
}
