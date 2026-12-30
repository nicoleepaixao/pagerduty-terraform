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
  description = "People to register. The order of the list is the rotation order. Comes from a secret, never from the repository."
  sensitive   = true
  type = list(object({
    key     = string # short id without personal data, such as eng-1
    name    = string
    email   = string # must use the domain of the PagerDuty account
    on_call = optional(bool, true)
    manager = optional(bool, false)
    phone = optional(object({
      country_code = number # 55 for Brazil
      number       = string # area code and number, digits only
    }))
  }))

  validation {
    condition     = length([for u in var.users : u if u.on_call]) >= 2
    error_message = "At least two people must be on call, so primary and secondary are different."
  }

  validation {
    condition     = length([for u in var.users : u if u.manager]) >= 1
    error_message = "At least one manager is needed for the last escalation level."
  }

  validation {
    condition     = length(distinct([for u in var.users : u.key])) == length(var.users)
    error_message = "Each key must be unique."
  }

  validation {
    condition     = alltrue([for u in var.users : u.phone == null ? true : can(regex("^[0-9]+$", u.phone.number))])
    error_message = "Phone numbers take digits only, without spaces or punctuation."
  }
}

variable "timezone" {
  description = "Timezone for schedules"
  type        = string
  default     = "America/Sao_Paulo"
}

variable "maintenance_window" {
  description = "Optional planned maintenance window in RFC 3339. It must end in the future, or PagerDuty rejects it."
  type = object({
    start_time = string
    end_time   = string
  })
  default = null
}
