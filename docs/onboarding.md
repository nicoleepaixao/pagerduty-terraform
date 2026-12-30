# Adding a person and setting up the phone

## 1. Register (maintainer)

The list of people lives in the repository secret `PAGERDUTY_USERS`, never in a file, because names,
e-mails and phone numbers are personal data. Use the format of
[`users.example.json`](../users.example.json):

```bash
# write the real list outside the repository, send it and delete the file
gh secret set PAGERDUTY_USERS < ~/pagerduty-users.json
rm ~/pagerduty-users.json
```

- `key` is a short id without personal data (`eng-1`).
- The order of the list is the rotation order.
- E-mails must use the domain of the PagerDuty account.
- `number` is the area code plus the number, digits only.

Then run the `pagerduty` workflow and approve the apply.

## 2. Accept and install (new person)

1. Open the invitation e-mail from PagerDuty and set a password.
2. Install **PagerDuty** from the [App Store](https://apps.apple.com/app/pagerduty/id594039512) or
   [Google Play](https://play.google.com/store/apps/details?id=com.pagerduty.android).
3. Sign in and allow notifications, including critical alerts that override silent mode.
4. Save the PagerDuty phone numbers as contacts, so calls are not blocked as spam.
5. In the app, open the profile and send a test notification.

For high urgency incidents: the app rings at once (added at sign in), an SMS follows after 1 minute
and a phone call after 3 minutes. SMS and call availability depends on the PagerDuty plan and country.
