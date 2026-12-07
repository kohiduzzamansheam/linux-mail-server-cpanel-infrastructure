# cPanel and WHM Installation

## 1. Introduction

This document describes the transition from a manually configured Linux mail server to a hosting environment managed through cPanel and WHM.

cPanel and WHM provide a graphical interface for managing hosting accounts, domains, email services, and server-level configuration.

The project explored both the initial manual Linux service configuration and the later control-panel-based administration model.

## 2. Objectives

The objectives of this phase were to:

- Understand the relationship between cPanel and WHM.
- Explore hosting account management.
- Install and access the control panel.
- Understand the cPanel service architecture.
- Explore email account management.
- Investigate the transition from Postfix to Exim.
- Understand service certificate management.

## 3. What Are cPanel and WHM?

### cPanel

cPanel is a hosting account management interface.

It allows an account user to manage supported hosting features, such as:

- Domains.
- Email accounts.
- Email routing.
- File management.
- Databases.
- SSL/TLS settings.
- Web applications.

### WHM

WHM (WebHost Manager) is the server-level administration interface.

It provides functionality for:

- Creating hosting accounts.
- Managing account resources.
- Configuring server services.
- Managing service certificates.
- Reviewing server status.
- Managing hosting-level settings.

### Comparison

| Feature | cPanel | WHM |
|---|---|---|
| Primary user | Hosting account user | Server administrator |
| Email account management | Yes | Administrative oversight |
| Hosting account creation | No, generally managed through WHM | Yes |
| Server-level configuration | Limited | Yes |
| Service certificate management | Account/domain-level features | Server service certificates |
| Account resource management | Limited | Yes |

## 4. Installation Environment

The project used an existing VPS environment.

The server had:

- Ubuntu Server.
- x86_64 architecture.
- 8 virtual CPUs.
- Approximately 8 GB RAM.
- 32 GB reported storage.
- SSH administrative access.

The system already contained a manually configured mail-server environment before cPanel installation.

## 5. Important Installation Considerations

cPanel installation is a major server-level operation.

A standard cPanel deployment should follow the vendor's current system requirements and installation guidance.

Important considerations include:

- Supported operating system and version.
- Fresh installation requirements.
- Sufficient disk space.
- Network connectivity.
- Hostname configuration.
- DNS configuration.
- Required firewall access.
- License availability.
- Existing service conflicts.

**Important project-specific note:** This project involved installing cPanel on a server that had already been configured for manual email services. This is not the same as a clean, newly provisioned cPanel server. Existing Postfix, Dovecot, Rspamd, DNS, and mail data may be affected by such a transition.

For production deployments, use a supported clean installation or a properly planned migration. Always check the current cPanel installation documentation before attempting an installation.

## 6. cPanel and WHM Access

The standard secure access ports are:

| Interface | Port | Purpose |
|---|---:|---|
| WHM | 2087 | Server administration |
| cPanel | 2083 | Hosting account management |
| Webmail | 2096 | Web-based email access |

Access is typically provided through HTTPS.

Example URL patterns:

```text
https://<server-hostname>:2087
https://<server-hostname>:2083
https://<server-hostname>:2096
```

The actual hostname is intentionally omitted from this documentation.

## 7. Initial WHM Configuration

After installation, the administrator accesses WHM and completes the initial setup process.

Typical configuration areas include:

1. License validation.
2. Administrator contact information.
3. Hostname.
4. Networking configuration.
5. Nameserver configuration.
6. Service and security settings.
7. Hosting account setup.

The exact steps depend on the installed cPanel version and the hosting provider's network configuration.

## 8. Hostname Configuration

A server hostname identifies the server.

A suitable hostname should:

- Be a fully qualified domain name.
- Resolve to the server's public IP address.
- Be configured consistently in the server environment.
- Have a valid TLS certificate.

The hostname should be selected carefully because it is used by several cPanel services.

Do not change the server hostname merely to resolve a mail-client certificate issue. Instead, configure the required service certificate for the mail hostname.

## 9. Hosting Account Management

WHM can create and manage hosting accounts.

A typical account contains:

- Account username.
- Primary domain.
- Resource limits.
- Hosting features.
- Email account management.
- Web hosting configuration.

The account username and mailbox username are separate credentials.

For example:

| Credential | Used for |
|---|---|
| WHM administrator account | Server administration |
| cPanel account username | Hosting account access |
| Mailbox email address | IMAP and SMTP authentication |

Do not assume that the root password, cPanel password, and mailbox password are interchangeable.

## 10. Mail Service Architecture After cPanel

The cPanel mail architecture differs from the original manual implementation.

The later environment used:

- Exim for SMTP mail transfer.
- Dovecot for IMAP and POP3 access.
- cPanel interfaces for email account management.

Conceptual architecture:

```mermaid
flowchart TD
    Admin["Server Administrator"]
    WHM["WHM"]
    AccountUser["Hosting Account User"]
    CP["cPanel"]
    Exim["Exim SMTP"]
    Dovecot["Dovecot IMAP/POP3"]
    Mailbox["Mailbox Storage"]
    External["External Mail Servers"]
    Client["Email Client"]

    Admin --> WHM
    AccountUser --> CP

    CP --> Exim
    CP --> Dovecot

    External <-->|"SMTP"| Exim
    Exim --> Mailbox
    Mailbox --> Dovecot
    Client <-->|"IMAP / POP3"| Dovecot
```

## 11. Service Verification

Check the cPanel service:

```bash
sudo systemctl status cpanel
```

Check mail services:

```bash
sudo systemctl status exim
sudo systemctl status dovecot
```

Check whether services are active:

```bash
sudo systemctl is-active cpanel
sudo systemctl is-active exim
sudo systemctl is-active dovecot
```

Check listening ports:

```bash
sudo ss -lntp
```

Review the relevant service ports:

```bash
sudo ss -lntp | grep -E ':(2083|2087|25|465|587|993)\b'
```

## 12. License Considerations

cPanel requires a valid license.

The availability of features depends on the license type and current vendor licensing terms.

A trial license, if available, is temporary and should not be presented as a permanent production license.

## 13. Project Challenges

During this phase, the project involved:

- Installing cPanel on an existing Linux environment.
- Understanding the difference between WHM and cPanel.
- Configuring and verifying the server hostname.
- Investigating service availability.
- Understanding the change from Postfix to Exim.
- Investigating TLS certificate assignment for mail services.
- Understanding the distinction between hosting accounts and mailbox accounts.

## 14. Security Considerations

- Protect WHM and cPanel credentials.
- Use HTTPS for administrative access.
- Restrict administrative access where possible.
- Keep the operating system and cPanel updated.
- Configure appropriate firewall rules.
- Maintain backups before major changes.
- Never upload credentials, license information, or private keys to GitHub.

## 15. Verification Checklist

| Task | Verification |
|---|---|
| cPanel installed | WHM access |
| WHM accessible | HTTPS on port 2087 |
| cPanel accessible | HTTPS on port 2083 |
| cPanel service active | `systemctl is-active cpanel` |
| Exim active | `systemctl is-active exim` |
| Dovecot active | `systemctl is-active dovecot` |
| Hostname configured | `hostnamectl --static` |
| Service ports available | `ss -lntp` |

