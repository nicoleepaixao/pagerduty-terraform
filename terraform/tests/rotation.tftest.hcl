mock_provider "pagerduty" {}

variables {
  pagerduty_token = "test"
  users = [
    { key = "eng-1", name = "A", email = "a@example.com", phone = { country_code = 55, number = "11900000001" } },
    { key = "eng-2", name = "B", email = "b@example.com" },
    { key = "lead", name = "C", email = "c@example.com", on_call = false, manager = true },
  ]
}

run "rotation_and_phones" {
  command = apply

  assert {
    condition     = length(pagerduty_schedule.primary.layer[0].users) == 2
    error_message = "only people with on_call enter the rotation"
  }
  assert {
    condition     = pagerduty_schedule.primary.layer[0].users[0] != pagerduty_schedule.secondary.layer[0].users[0]
    error_message = "primary and secondary must differ in the same week"
  }
  assert {
    condition     = length(pagerduty_user_contact_method.call) == 1
    error_message = "contact methods only for people with a phone"
  }
}

run "needs_two_on_call" {
  command = plan

  variables {
    users = [{ key = "lead", name = "C", email = "c@example.com", manager = true }]
  }

  expect_failures = [var.users]
}
