# Email Account Management

## 1. Introduction

Email account management is one of the main features of a hosting control panel.

In this project, cPanel was used to explore mailbox creation, account configuration, mailbox credentials, and email client connectivity.

This document describes the account-management workflow and the distinction between hosting accounts and individual email accounts.

## 2. Objectives

The objectives were to:

- Understand cPanel email account management.
- Create and manage mailbox accounts.
- Understand mailbox authentication.
- Configure mailbox storage limits.
- Understand IMAP and SMTP credentials.
- Investigate email account login problems.

## 3. Hosting Account vs Email Account

A cPanel hosting account and an email account are different.

| Account type | Purpose |
|---|---|
| WHM administrator | Manages the hosting server |
| cPanel account | Manages a hosting account |
| Email account | Sends and receives email |

An email account normally uses its complete email address as the login username.

For example:

```text
username: <mailbox>@<mail-domain>
password: <mailbox-password>
```

The mailbox password is not necessarily the same as the cPanel account password.

## 4. Creating an Email Account

A mailbox can be created through the cPanel interface.

General workflow:

1. Log in to cPanel.
2. Open **Email Accounts**.
3. Select the option to create an email account.
4. Choose the local mailbox name.
5. Select the associated domain.
6. Set a strong password.
7. Configure the mailbox storage limit.
8. Create the account.

The exact interface labels may vary by cPanel version.

## 5. Managing Email Accounts

The Email Accounts interface provides management options for existing mailboxes.

Depending on the account and cPanel configuration, available actions may include:

- Changing mailbox passwords.
- Adjusting storage limits.
- Reviewing mailbox usage.
- Managing email client configuration.
- Accessing webmail.
- Removing an email account.

Deleting a mailbox can permanently remove its stored email. Verify backups and account ownership before performing destructive operations.

## 6. Mailbox Storage

Mailbox storage limits control how much disk space an account can consume.

A hosting administrator should consider:

- Available server storage.
- Expected mailbox usage.
- User requirements.
- Backup retention.
- Monitoring and capacity planning.

A mailbox reaching its quota may be unable to receive additional messages.

## 7. Email Client Configuration

cPanel provides email client configuration details for supported mailboxes.

Typical secure settings include:

| Setting | Value |
|---|---|
| Incoming protocol | IMAP |
| Incoming port | 993 |
| Incoming encryption | SSL/TLS |
| Outgoing protocol | SMTP |
| Outgoing port | 465 |
| Outgoing encryption | SSL/TLS |
| Alternative SMTP port | 587 |
| Alternative encryption | STARTTLS |
| Username | Full email address |
| Password | Mailbox password |

These are common settings. Confirm the actual server hostname, supported ports, encryption modes, and certificate before publishing or using them.

## 8. Understanding Mailbox Authentication

When an email client connects to the mail server:

1. The client establishes a network connection.
2. TLS encryption is negotiated when configured.
3. The client submits the mailbox username and password.
4. The server validates the credentials.
5. The user receives access if authentication succeeds.

For IMAP, the client accesses the mailbox.

For SMTP submission, the client authenticates before submitting outgoing messages when authentication is required.

## 9. Troubleshooting Account Login Problems

### Incorrect password

Possible causes:

- Typing errors.
- Incorrect saved credentials.
- Password changed in cPanel.
- Using the cPanel password instead of the mailbox password.

Resolution:

1. Confirm the full email address.
2. Verify the mailbox exists.
3. Reset the mailbox password if necessary.
4. Update the saved password in the email client.

### Incorrect username

Use the complete email address as the mailbox username unless the server documentation specifies otherwise.

### Connection failure

Investigate:

- DNS resolution.
- Mail service status.
- Network connectivity.
- Firewall rules.
- Port availability.
- TLS certificate validity.

### TLS warning

A certificate warning may indicate that the server is presenting a certificate that does not cover the hostname entered in the email client.

Do not bypass certificate validation. Correct the certificate or use a verified hostname covered by the certificate.

## 10. Account Security

Recommended practices:

- Use strong, unique mailbox passwords.
- Do not share mailbox credentials.
- Use encrypted IMAP and SMTP connections.
- Remove unused mailboxes.
- Monitor mailbox storage.
- Review authentication logs.
- Protect administrative credentials.
- Maintain backups of important mail data.

## 11. Project Verification Checklist

| Task | Verification |
|---|---|
| cPanel account access | Successful cPanel login |
| Email Accounts interface | Interface accessible |
| Mailbox creation | Mailbox visible in account |
| Mailbox password | Authentication test |
| IMAP connectivity | External IMAP client test |
| SMTP submission | Authenticated SMTP test |
| TLS | Certificate inspection |
| Mail delivery | External send/receive test |

Only record a task as successful when the relevant test has actually been completed.
