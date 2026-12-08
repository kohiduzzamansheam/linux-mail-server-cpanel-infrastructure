# Mail Server Migration Notes

## 1. Overview

This project involved two distinct stages of mail-server implementation:

1. An initial Linux mail-server setup using Postfix, Dovecot, and Rspamd.
2. A later cPanel/WHM-based setup using Exim and Dovecot.

These stages should be documented separately. They represent different configurations and should not be presented as simultaneously active services.

## 2. Initial Mail Server Architecture

The initial deployment used:

| Component | Purpose |
|---|---|
| Ubuntu Server | Operating system |
| Postfix | SMTP server |
| Dovecot | IMAP and mailbox access |
| Rspamd | Spam filtering and DKIM signing |
| Maildir | Mailbox storage |
| Let's Encrypt | TLS certificates |

The initial setup included virtual mailbox management and SMTP submission.

## 3. cPanel/WHM Migration

The server was subsequently configured with cPanel/WHM.

The cPanel deployment used:

| Component | Purpose |
|---|---|
| Ubuntu Server | Operating system |
| cPanel/WHM | Hosting and server administration |
| Exim | SMTP and mail transfer |
| Dovecot | IMAP and mailbox access |
| Let's Encrypt | TLS certificates |
| cPanel Email Accounts | Mailbox management |

cPanel manages important mail-service configuration. Its generated service configuration should be managed through WHM and supported cPanel tools.

## 4. Migration Considerations

Before migrating an existing mail server, consider the following:

### 4.1 Mailbox data

- Identify the existing mailbox storage location.
- Determine whether mailboxes are stored in Maildir or another format.
- Back up mailbox contents before migration.
- Preserve folder structure and message metadata where possible.
- Verify migrated messages through IMAP or webmail.

### 4.2 User accounts

- Record existing mailbox addresses.
- Document mailbox quotas.
- Plan how users will receive new credentials.
- Do not assume password hashes are directly compatible between different platforms.

### 4.3 DNS records

Review and update:

- A records
- MX records
- SPF
- DKIM
- DMARC

Keep DNS pointing to the intended active mail server throughout the migration process.

### 4.4 TLS certificates

- Identify all hostnames used by email clients.
- Confirm certificate coverage for each hostname.
- Verify SMTP and IMAP certificates after migration.
- Check certificate renewal configuration.

### 4.5 Firewall and network access

Review the ports required by the new deployment.

Common mail ports include:

| Port | Service |
|---|---|
| 25 | SMTP |
| 465 | SMTP over implicit TLS |
| 587 | SMTP submission |
| 143 | IMAP |
| 993 | IMAP over TLS |

Enable only the services and ports required by the deployment.

## 5. Migration Validation Checklist

### Server

- [ ] Operating system and hostname verified.
- [ ] Required mail services are running.
- [ ] Disk space and mailbox storage checked.
- [ ] Firewall rules reviewed.

### DNS

- [ ] A record verified.
- [ ] MX record verified.
- [ ] SPF record verified.
- [ ] DKIM record verified.
- [ ] DMARC record verified.

### TLS

- [ ] SMTP certificate verified.
- [ ] IMAP certificate verified.
- [ ] Hostname matches certificate SAN.
- [ ] Certificate validity checked.

### Email functionality

- [ ] Mailbox creation tested.
- [ ] IMAP login tested.
- [ ] Outgoing email tested.
- [ ] Incoming email tested.
- [ ] SPF result inspected.
- [ ] DKIM result inspected.
- [ ] DMARC result inspected.

## 6. Lessons Learned

- DNS configuration must be planned before changing mail-server infrastructure.
- Mailbox data and configuration should be backed up before migration.
- TLS certificates must match the hostnames configured in email clients.
- SPF, DKIM, and DMARC must be verified through real message headers.
- cPanel-managed services should be configured through supported WHM interfaces.
- Migration is not complete until both incoming and outgoing email have been tested.

## 7. Project Documentation Scope

This repository documents the architecture, configuration examples, operational checks, troubleshooting procedures, and migration considerations.

It does not imply that every example configuration was used unchanged in the final cPanel deployment.

Sensitive information, including private keys, passwords, real public IP addresses, and production domain names, must not be included in public documentation.