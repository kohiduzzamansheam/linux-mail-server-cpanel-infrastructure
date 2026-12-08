# linux-mail-server-cpanel-infrastructure

# Linux Mail Server & cPanel Hosting Infrastructure

## Project Overview

This project documents the deployment, configuration, administration and troubleshooting of a Linux-based email hosting infrastructure.

The project began with a manually configured Ubuntu mail server using Postfix, Dovecot, and Rspamd. It was subsequently extended with cPanel/WHM to explore centralized hosting and email account management using Exim and Dovecot.

The implementation covers Linux server administration, DNS management, SMTP/IMAP services, email authentication, TLS certificates, hosting control panels, and email client integration.

-All the used IP address & domain is HIDDEN.

## Project Objectives

- Deploy and administer a Linux-based mail server.
- Configure SMTP and IMAP services.
- Implement SPF, DKIM, and DMARC email authentication.
- Configure TLS certificates for secure mail communication.
- Deploy and explore cPanel/WHM hosting management.
- Manage domains and email accounts through cPanel.
- Integrate hosted email accounts with desktop email clients.
- Troubleshoot DNS, authentication, SSL, and mail delivery issues.

## Technology Stack

| Category | Technologies |
|---|---|
| Operating System | Ubuntu Server 24.04 |
| Mail Transfer Agent | Postfix, Exim |
| Mail Delivery / IMAP | Dovecot |
| Spam Filtering | Rspamd |
| Hosting Management | cPanel & WHM |
| DNS | A, MX, TXT, SPF, DKIM, DMARC |
| Security | TLS/SSL, Let's Encrypt, OpenSSL |
| Email Clients | Microsoft Outlook, Gmail |
| Administration | Bash, SSH, systemd |

## Project Phases

### Phase 1: Manual Linux Mail Server

- Installed and configured Postfix.
- Configured Dovecot for IMAP access.
- Integrated Rspamd for mail filtering and DKIM signing.
- Configured virtual mailboxes.
- Managed domain DNS records.
- Implemented SPF, DKIM, and DMARC.
- Configured TLS certificates.
- Investigated email delivery and authentication issues.

### Phase 2: cPanel/WHM Hosting Infrastructure

- Deployed cPanel/WHM on the VPS.
- Configured the server hostname.
- Explored domain and hosting account management.
- Configured the Exim and Dovecot mail services.
- Created email accounts through cPanel.
- Investigated AutoSSL and service certificate configuration.
- Tested Outlook connectivity using IMAP and SMTP.

## Infrastructure

- Server hostname: cp1.agnitel.net
- Mail service alias: mail.sheam.agnitel.net
- Hosting management: WHM and cPanel
- Mail protocols: SMTP, IMAP

Sensitive infrastructure details and credentials are intentionally excluded from this repository.

## Troubleshooting and Lessons Learned

This project also documents practical infrastructure challenges, including:

- DNS propagation and record validation.
- SPF, DKIM, and DMARC authentication.
- TLS certificate hostname mismatches.
- Mail service transitions from Postfix to Exim.
- Dovecot authentication and connection troubleshooting.
- cPanel domain and AutoSSL validation issues.
