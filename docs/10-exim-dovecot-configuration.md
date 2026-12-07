# Exim and Dovecot Configuration

## 1. Introduction

After the cPanel/WHM installation, the mail-processing architecture changed from the original manually configured Postfix environment to the cPanel-managed mail environment.

The primary mail services in this phase were:

- Exim for SMTP.
- Dovecot for IMAP and POP3.

This document describes their roles, service verification, mail communication flow, and troubleshooting methods.

## 2. Objectives

The objectives of this phase were to:

- Understand Exim's role in cPanel.
- Understand Dovecot's role in mailbox access.
- Verify mail services.
- Inspect listening ports.
- Review mail logs.
- Understand the relationship between cPanel email accounts and mail services.
- Investigate authentication and TLS problems.

## 3. Exim Overview

Exim is a mail transfer agent (MTA).

Its responsibilities include:

- Accepting incoming SMTP connections.
- Processing outgoing messages.
- Routing email to destination mail servers.
- Applying configured mail policies.
- Delivering messages to local mailboxes.

In the cPanel environment, Exim provides the SMTP functionality.

## 4. Dovecot Overview

Dovecot is a mail delivery and access platform commonly used for IMAP and POP3.

In this project, Dovecot was used for mailbox access.

Its responsibilities include:

- IMAP access.
- POP3 access, where enabled.
- Mailbox authentication.
- Mailbox retrieval.
- Secure client connections.

## 5. Mail Architecture

```mermaid
flowchart TD
    Sender["External Mail Server"]
    Exim["Exim SMTP Service"]
    Storage["Mailbox Storage"]
    Dovecot["Dovecot IMAP / POP3"]
    Client["Microsoft Outlook"]

    Sender -->|"SMTP 25"| Exim
    Exim --> Storage
    Storage --> Dovecot
    Client -->|"IMAP 993"| Dovecot
    Client -->|"SMTP 465 / 587"| Exim
```

The diagram represents the logical mail flow. Actual delivery and authentication depend on the active cPanel configuration.

## 6. Service Management

Check Exim:

```bash
sudo systemctl status exim
```

Check Dovecot:

```bash
sudo systemctl status dovecot
```

Check whether both services are active:

```bash
sudo systemctl is-active exim dovecot
```

Restart Exim:

```bash
sudo systemctl restart exim
```

Restart Dovecot:

```bash
sudo systemctl restart dovecot
```

Avoid restarting production mail services without understanding the impact on active connections and message processing.

## 7. Listening Port Verification

Use `ss` to inspect listening TCP ports:

```bash
sudo ss -lntp
```

Filter common mail ports:

```bash
sudo ss -lntp | grep -E ':(25|465|587|110|995|143|993)\b'
```

Common ports:

| Port | Service | Purpose |
|---:|---|---|
| 25 | SMTP | Server-to-server delivery |
| 465 | SMTPS | Secure SMTP submission |
| 587 | SMTP Submission | Authenticated submission using STARTTLS |
| 110 | POP3 | Mail retrieval |
| 995 | POP3S | Secure POP3 |
| 143 | IMAP | Mailbox access |
| 993 | IMAPS | Secure IMAP |

A listening port does not by itself prove that the service is externally reachable or functioning correctly.

## 8. Exim Configuration Inspection

cPanel manages Exim configuration.

The primary Exim configuration file is commonly:

```text
/etc/exim.conf
```

The effective configuration may also be generated or managed through cPanel's configuration system.

Inspect the Exim version:

```bash
exim -bV
```

Inspect the primary hostname:

```bash
exim -bP primary_hostname
```

Inspect Exim's queue:

```bash
exim -bp
```

Do not edit cPanel-generated configuration files directly unless the cPanel documentation explicitly supports that method. Use WHM's supported configuration interfaces where appropriate.

## 9. Dovecot Configuration Inspection

Dovecot configuration is commonly located under:

```text
/etc/dovecot/
```

Inspect the Dovecot version:

```bash
dovecot --version
```

Display effective configuration:

```bash
sudo doveconf -n
```

This command can expose authentication and service settings. Review its output carefully before sharing it publicly.

Do not publish passwords, authentication secrets, private keys, or sensitive account information.

## 10. Mail Logs

Logs help investigate authentication, delivery, and service problems.

On many cPanel systems, Exim logs include:

```text
/var/log/exim_mainlog
/var/log/exim_rejectlog
/var/log/exim_paniclog
```

Inspect recent Exim activity:

```bash
sudo tail -n 100 /var/log/exim_mainlog
```

Inspect rejected messages:

```bash
sudo tail -n 100 /var/log/exim_rejectlog
```

Inspect panic log:

```bash
sudo tail -n 100 /var/log/exim_paniclog
```

Dovecot messages may be available through the system journal or configured mail log files.

For systemd journal:

```bash
sudo journalctl -u dovecot -n 100 --no-pager
```

Follow logs:

```bash
sudo journalctl -u dovecot -f
```

The exact log locations may vary according to the operating system and cPanel logging configuration.

## 11. Authentication Testing

A successful local mailbox login does not prove that external clients can connect.

A complete test should distinguish:

1. Mailbox credentials are valid.
2. The service is running.
3. The required port is reachable.
4. TLS negotiation succeeds.
5. The certificate matches the hostname.
6. External authentication succeeds.
7. Message submission and delivery work.

Dovecot authentication logs can help identify failed or successful login attempts.

Example log pattern:

```text
imap-login: Login: user=<mailbox-user>
```

Do not publish real mailbox addresses, external client IP addresses, or other personal information in screenshots.

## 12. Troubleshooting

### Exim is inactive

Check:

```bash
sudo systemctl status exim
sudo journalctl -u exim -n 100 --no-pager
```

Review the reported errors before attempting a restart.

### Dovecot is inactive

Check:

```bash
sudo systemctl status dovecot
sudo journalctl -u dovecot -n 100 --no-pager
```

### SMTP connection fails

Investigate:

- Exim service status.
- Firewall rules.
- Listening ports.
- DNS resolution.
- Provider-level SMTP restrictions.
- TLS negotiation.
- Authentication settings.

### IMAP login fails

Investigate:

- Mailbox username format.
- Mailbox password.
- Dovecot status.
- IMAP port accessibility.
- TLS certificate.
- Authentication logs.

### Certificate hostname mismatch

Inspect the certificate presented by the service:

```bash
echo | openssl s_client \
  -connect <mail-hostname>:993 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

A certificate must cover the exact hostname used by the client.

## 13. Verification Checklist

| Task | Verification |
|---|---|
| Exim service | `systemctl is-active exim` |
| Dovecot service | `systemctl is-active dovecot` |
| SMTP ports | `ss -lntp` |
| IMAP ports | `ss -lntp` |
| Exim version | `exim -bV` |
| Dovecot version | `dovecot --version` |
| Dovecot configuration | `doveconf -n` |
| Exim logs | Inspect Exim log files |
| Dovecot logs | `journalctl -u dovecot` |
| External mail access | Test using an external email client |

## 14. Project Status

During the cPanel phase, Exim and Dovecot were observed as active services.

The project also involved checking mail ports, reviewing Dovecot authentication logs, and investigating a TLS hostname mismatch affecting the mail-service alias.

Successful service status and local authentication should not be treated as proof of complete external email delivery.
