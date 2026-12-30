terraform {
  required_version = ">= 1.5.0"

  # bucket, key and region are passed with -backend-config
  backend "s3" {
    encrypt = true
  }

  required_providers {
    pagerduty = {
      source  = "PagerDuty/pagerduty"
      version = "~> 3.18.0"
    }
  }
}

provider "pagerduty" {
  token = var.pagerduty_token
}
