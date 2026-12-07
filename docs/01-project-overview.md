# Linux Mail Server & cPanel Hosting Infrastructure

## 1. Project Overview

This project focuses on building, configuring, and managing a Linux-based email hosting infrastructure using Ubuntu Server and industry-standard mail-server technologies.

The project started with a manually configured mail server using Postfix, Dovecot, and Rspamd. Later, the infrastructure was extended with cPanel/WHM to explore centralized hosting management and cPanel-based email services.

The project demonstrates practical experience with Linux server administration, mail protocols, DNS configuration, email authentication, TLS encryption, hosting control panels, and infrastructure troubleshooting.

## 2. Project Objectives

The primary objectives were:

- Understand the architecture of a Linux-based mail server.
- Configure SMTP services using Postfix.
- Configure IMAP and mailbox access using Dovecot.
- Implement spam filtering using Rspamd.
- Understand and configure DNS records required for email hosting.
- Implement email authentication mechanisms such as SPF, DKIM, and DMARC.
- Configure TLS certificates for secure communication.
- Explore cPanel and WHM for hosting infrastructure management.
- Understand the Exim and Dovecot mail stack used by cPanel.
- Integrate an external email client using IMAP and SMTP.
- Troubleshoot mail authentication, DNS, service, and certificate-related problems.

## 3. Business Scenario

Organizations require reliable email infrastructure for internal and external communication.

A self-managed email hosting environment provides an opportunity to understand how email services operate at the infrastructure level, including:

- Mail transmission between servers.
- Mailbox storage and retrieval.
- User authentication.
- Domain-based email authentication.
- Spam filtering.
- Encrypted communication.
- Centralized hosting administration.

This project simulates the technical responsibilities involved in deploying and maintaining an email hosting environment.

## 4. Technologies and Tools

| Technology | Purpose |
|---|---|
| Ubuntu Server 24.04 LTS | Server operating system |
| Postfix | Original SMTP mail transfer agent |
| Dovecot | IMAP and POP3 mail access |
| Rspamd | Original spam filtering and email authentication support |
| cPanel/WHM | Hosting management and administration |
| Exim | SMTP service in the cPanel environment |
| Let's Encrypt | TLS certificate provisioning |
| OpenSSL | TLS and certificate verification |
| DNS | Mail-server name resolution and email authentication |
| Microsoft Outlook | External email-client integration |
| Bash | Linux administration and troubleshooting |
| SSH | Remote server administration |

## 5. Infrastructure Specifications

The project was implemented on a VPS environment.

| Component | Specification |
|---|---|
| Infrastructure | Virtual Private Server |
| Operating System | Ubuntu Server 24.04.5 LTS |
| Architecture | x86_64 |
| vCPU | 8 |
| RAM | Approximately 7.8 GB |
| Storage | 32 GB |
| Swap | 4 GB |
| Administration | SSH and web-based control panel |
| Email client | Microsoft Outlook |

*These are the reported VPS specifications during the project. Available storage and memory can change as services and applications are installed.*

## 6. Project Implementation Phases

### Phase 1 — Manual Linux Mail Server

The initial implementation focused on understanding and configuring individual mail-server components.

Technologies:

- Postfix
- Dovecot
- Rspamd
- DNS
- SPF, DKIM, and DMARC
- TLS certificates

Activities:

1. Prepared the Ubuntu server environment.
2. Installed and configured Postfix.
3. Configured Dovecot for mailbox access.
4. Implemented virtual mailbox management.
5. Integrated Rspamd for spam filtering.
6. Configured DNS records for mail services.
7. Implemented email authentication mechanisms.
8. Investigated mail delivery and authentication issues.

### Phase 2 — cPanel/WHM Hosting Environment

The second phase focused on understanding centralized hosting administration.

Technologies:

- cPanel
- WHM
- Exim
- Dovecot
- AutoSSL
- Let's Encrypt

Activities:

1. Installed cPanel/WHM on the existing VPS.
2. Configured the server hostname.
3. Explored WHM server administration.
4. Explored cPanel hosting account management.
5. Investigated Exim and Dovecot services.
6. Created and managed email accounts.
7. Investigated service SSL certificates.
8. Worked on external email-client integration.

**Architecture note:** The original Postfix/Rspamd implementation and the later cPanel/Exim environment are separate implementation phases. Postfix and Rspamd should not be considered part of the current cPanel mail-processing path.

## 7. Core Email Concepts Demonstrated

| Concept | Description |
|---|---|
| SMTP | Protocol used to transfer outgoing and server-to-server email |
| IMAP | Protocol used to access and synchronize mailbox messages |
| POP3 | Protocol used to retrieve email messages |
| Maildir | Mailbox storage format |
| SPF | Identifies authorized sending servers |
| DKIM | Provides cryptographic email signatures |
| DMARC | Defines email authentication policies and reporting |
| TLS | Encrypts communication between supported services |
| DNS MX | Identifies the mail server responsible for receiving email |

## 8. Security Considerations

The project explores several important email infrastructure security practices:

- Secure remote administration through SSH.
- Encrypted email access using IMAPS.
- Secure SMTP submission.
- TLS certificate validation.
- Mailbox authentication.
- SPF, DKIM, and DMARC configuration.
- Appropriate mailbox permissions.
- Protection of credentials and private keys.
- Avoiding exposure of sensitive server information in public repositories.

## 9. Learning Outcomes

Through this project, I explored:

- Linux service administration using systemd.
- SMTP and IMAP architecture.
- Mailbox storage and authentication.
- DNS configuration and troubleshooting.
- Email authentication mechanisms.
- TLS certificate management.
- Hosting control panel administration.
- Mail-server logs and troubleshooting.
- Integration of email services with external clients.

## 10. Project Verification Status

The project involved configuration and troubleshooting of the above components. However, configuration alone does not establish that every end-to-end mail function is operational.

The following should be independently verified before being marked as completed:

- External email delivery.
- External email reception.
- SPF, DKIM, and DMARC results in the current configuration.
- Outlook IMAP and SMTP connectivity.
- TLS certificate validity for every hostname used by clients.
