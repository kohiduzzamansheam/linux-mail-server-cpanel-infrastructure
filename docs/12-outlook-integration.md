# Microsoft Outlook Integration

## 1. Introduction

Microsoft Outlook is an email client that can connect to a mail server using standard email protocols.

In this project, Outlook was considered as an external client for accessing hosted mailboxes.

This document explains the required connection settings, the relationship between IMAP and SMTP, and the troubleshooting process.

## 2. Objectives

The objectives were to:

- Understand how Outlook communicates with a mail server.
- Configure an email account using IMAP.
- Configure authenticated SMTP submission.
- Understand TLS requirements.
- Investigate connection and authentication errors.
- Verify the mail server's certificate.

## 3. Outlook Mail Architecture

Outlook uses different protocols for incoming and outgoing messages.

- IMAP retrieves and synchronizes mailbox data.
- SMTP submits outgoing messages.

```mermaid
flowchart TD
    User["Email User"]
    Outlook["Microsoft Outlook"]
    DNS["DNS Resolution"]
    Dovecot["Dovecot IMAP Service"]
    Exim["Exim SMTP Service"]
    Storage["Mailbox Storage"]
    Remote["External Mail Server"]

    User --> Outlook
    Outlook --> DNS
    Outlook -->|"IMAP 993"| Dovecot
    Dovecot --> Storage
    Outlook -->|"Authenticated SMTP 465 / 587"| Exim
    Exim --> Remote
```

## 4. Required Email Account Information

Before configuring Outlook, collect:

- Complete email address.
- Mailbox password.
- Incoming mail server hostname.
- Outgoing mail server hostname.
- Incoming protocol and port.
- Outgoing protocol and port.
- Encryption settings.

The mail server hostname must be verified against the certificate presented by the server.

## 5. Recommended IMAP Settings

| Setting | Configuration |
|---|---|
| Account type | IMAP |
| Incoming server | `<verified-mail-hostname>` |
| Port | 993 |
| Encryption | SSL/TLS |
| Username | Full email address |
| Password | Mailbox password |

IMAP keeps mailbox data synchronized between the mail server and connected clients.

## 6. Recommended SMTP Settings

| Setting | Configuration |
|---|---|
| Outgoing server | `<verified-mail-hostname>` |
| Port | 465 |
| Encryption | SSL/TLS |
| Authentication | Required |
| Username | Full email address |
| Password | Mailbox password |

An alternative configuration may use:

| Setting | Configuration |
|---|---|
| Port | 587 |
| Encryption | STARTTLS |
| Authentication | Required |

Use the encryption mode supported by the mail server.

## 7. Outlook Configuration Workflow

The general configuration process is:

1. Open Microsoft Outlook.
2. Navigate to account settings.
3. Select the option to add an email account.
4. Enter the email address.
5. Select manual or advanced configuration if automatic discovery fails.
6. Choose IMAP.
7. Enter the incoming server details.
8. Enter the outgoing SMTP server details.
9. Enable SMTP authentication.
10. Enter the mailbox credentials.
11. Complete the connection test.

The exact interface may differ between Outlook desktop, new Outlook, and Outlook for macOS.

## 8. Understanding IMAP and SMTP

### IMAP

IMAP allows an email client to access and synchronize mailbox content stored on the mail server.

Common functions include:

- Reading messages.
- Synchronizing folders.
- Marking messages as read.
- Moving messages between folders.
- Maintaining mailbox state across devices.

### SMTP

SMTP is used to submit outgoing messages and transfer email between mail servers.

For an email client, authenticated SMTP submission is normally used.

## 9. TLS Certificate Validation

A secure connection requires more than choosing SSL/TLS in Outlook.

The mail server must present a valid certificate that:

- Is within its validity period.
- Is issued by a trusted certificate authority.
- Covers the hostname used in Outlook.
- Has a valid certificate chain.

A certificate issued for a different hostname can cause Outlook to display a security warning.

### Verify the IMAP certificate

```bash
echo | openssl s_client \
  -connect <mail-hostname>:993 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

### Verify the SMTP certificate

```bash
echo | openssl s_client \
  -connect <mail-hostname>:465 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

The hostname used in the connection should appear in the certificate's Subject Alternative Name list.

## 10. Troubleshooting Outlook

### Outlook cannot connect to the incoming server

Investigate:

- DNS resolution.
- Dovecot service status.
- IMAP port availability.
- Firewall rules.
- Network restrictions.
- TLS negotiation.

### Outlook cannot send email

Investigate:

- Exim service status.
- SMTP port availability.
- SMTP authentication.
- Mailbox credentials.
- TLS configuration.
- Outbound SMTP restrictions imposed by the hosting provider.

### Outlook reports invalid credentials

Check:

- Full email address is used as the username.
- Mailbox exists.
- Mailbox password is correct.
- Saved credentials are current.
- The account is not being confused with the cPanel login.

### Outlook reports a security warning

Check the certificate presented by the incoming and outgoing services.

A certificate hostname mismatch should be fixed on the server. Do not advise users to ignore the warning or disable encryption.

## 11. Project-Specific TLS Investigation

During the cPanel phase, the server presented a certificate for its configured server hostname.

However, testing the mail-service alias on IMAP and SMTP showed that the presented certificate did not include that alias in its Subject Alternative Name list.

This explained why a client using the alias could report a secure-connection warning.

The investigation demonstrated that:

- DNS resolution can succeed while TLS validation fails.
- IMAP and SMTP may present certificates that need separate verification.
- A certificate must cover the exact hostname entered in Outlook.
- Service certificate assignment must be checked after AutoSSL or certificate changes.

**Status:** Do not mark Outlook integration as fully successful until the final hostname, TLS certificate, IMAP login, SMTP submission, and external message delivery have all been tested.

## 12. End-to-End Testing

A complete Outlook test should include:

1. Add the mailbox to Outlook.
2. Confirm successful IMAP authentication.
3. Confirm mailbox folders synchronize.
4. Send a message to an external mailbox.
5. Confirm the message arrives.
6. Reply from the external mailbox.
7. Confirm the reply arrives in Outlook.
8. Inspect authentication results in the received message headers.
9. Verify that no certificate warning appears.

## 13. Verification Checklist

| Test | Expected result |
|---|---|
| DNS resolution | Correct service endpoint |
| IMAP connection | Connection established |
| IMAP authentication | Mailbox login successful |
| Folder synchronization | Mailbox folders accessible |
| SMTP connection | Connection established |
| SMTP authentication | Submission accepted |
| Outgoing email | External recipient receives message |
| Incoming email | Message appears in Outlook |
| TLS validation | Valid hostname-matching certificate |
| Email authentication | SPF, DKIM and DMARC results reviewed |
