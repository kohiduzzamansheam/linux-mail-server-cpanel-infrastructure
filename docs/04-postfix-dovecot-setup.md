# Postfix and Dovecot Mail Server Configuration

## 1. Introduction

This document describes the original manual mail-server implementation using Postfix and Dovecot on Ubuntu Server.

The objective was to understand how an email server works at the Linux service level before moving to a centralized hosting management environment.

The implementation involved two primary services:

- Postfix: Mail Transfer Agent (MTA), responsible for SMTP-based email transport.
- Dovecot: Mail Delivery and Access service, providing mailbox access through protocols such as IMAP and POP3.

The original implementation also used virtual mailboxes to separate email storage from individual Linux user accounts.

## 2. Mail Server Architecture

### 2.1 What is an MTA?

A Mail Transfer Agent is responsible for transferring email between mail servers.

Postfix performs this role in the original implementation.

Its responsibilities include:

- Accepting incoming SMTP connections.
- Processing outgoing email.
- Routing messages.
- Delivering messages to the configured mailbox delivery mechanism.
- Maintaining a mail queue.
- Logging mail transport activity.

### 2.2 What is Dovecot?

Dovecot is an email access and delivery platform.

It provides protocols that allow users to access their mailboxes.

Its responsibilities include:

- IMAP access.
- POP3 access, if enabled.
- Mailbox authentication.
- Mailbox storage access.
- Mailbox synchronization.
- Integration with mail delivery components.

### 2.3 How Postfix and Dovecot Work Together

The original architecture can be represented as:

```mermaid
flowchart TB

    Internet["External Mail Servers"]
    Client["Email Client"]

    Postfix["Postfix<br/>SMTP Service"]
    Delivery["Local Mail Delivery"]
    Storage["Virtual Mailboxes"]
    Dovecot["Dovecot<br/>IMAP / POP3"]
    User["Mailbox User"]

    Internet -->|"SMTP"| Postfix
    Postfix --> Delivery
    Delivery --> Storage

    Client -->|"SMTP submission"| Postfix
    Client -->|"IMAP / POP3"| Dovecot
    Dovecot --> Storage
    Storage --> User
```

Postfix handles mail transport, while Dovecot provides access to stored messages.

The two services have different responsibilities but work together to provide an email hosting environment.

## 3. Postfix Configuration

### 3.1 What is Postfix?

Postfix is an open-source Mail Transfer Agent.

It implements SMTP-based message transport and can integrate with other services for authentication, filtering, and local mail delivery.

### 3.2 Installation

The original implementation used Postfix from the Ubuntu package repositories.

Typical installation command:

```bash
apt update
apt install postfix
```

During installation, Postfix may ask for a mail-server configuration type.

The appropriate option depends on the intended architecture. For a directly reachable internet mail server, the configuration generally requires an internet-facing mail-server setup.

### 3.3 Verify Installation

Check the installed version:

```bash
postconf mail_version
```

Check the service:

```bash
systemctl status postfix
```

Check whether it starts automatically:

```bash
systemctl is-enabled postfix
```

### 3.4 Main Configuration File

The main Postfix configuration file is:

```text
/etc/postfix/main.cf
```

Postfix configuration can be inspected using:

```bash
postconf -n
```

This displays non-default configuration values.

### 3.5 Important Configuration Concepts

The following settings are important when designing a Postfix mail server.

| Parameter | Purpose |
|---|---|
| `myhostname` | Defines the mail server's hostname |
| `mydomain` | Defines the mail domain |
| `myorigin` | Controls the origin domain for locally submitted mail |
| `inet_interfaces` | Controls the network interfaces used by Postfix |
| `mydestination` | Defines domains treated as local destinations |
| `mynetworks` | Defines trusted client networks |
| `home_mailbox` | Specifies a relative mailbox location under a user's home directory |
| `smtpd_tls_cert_file` | Specifies the SMTP TLS certificate |
| `smtpd_tls_key_file` | Specifies the SMTP TLS private key |

**Important:** These are configuration concepts, not a ready-to-paste configuration. Their actual values and combinations must match the server's mail architecture.

### 3.6 Validate Postfix Configuration

Inspect the configuration:

```bash
postconf -n
```

Check the service:

```bash
systemctl status postfix
```

Restart Postfix after configuration changes:

```bash
systemctl restart postfix
```

Inspect logs:

```bash
journalctl -u postfix -n 50
```

On Ubuntu systems using traditional mail logging, the following may also be available:

```bash
tail -f /var/log/mail.log
```

### 3.7 SMTP Connectivity

Inspect the SMTP listening socket:

```bash
ss -lntp | grep ':25'
```

Test an SMTP connection locally:

```bash
nc -vz localhost 25
```

A successful TCP connection confirms that the service is accepting connections on that local port. It does not prove that external mail delivery is working.

## 4. Dovecot Configuration

### 4.1 What is Dovecot?

Dovecot is an open-source mail access server.

It allows email clients to access messages stored on the mail server.

The primary protocols are:

- IMAP: Synchronizes and accesses messages while retaining them on the server.
- POP3: Retrieves messages from the mail server, with behavior depending on client configuration.

### 4.2 Installation

Typical package installation:

```bash
apt update
apt install dovecot-core dovecot-imapd
```

The POP3 package is only needed if POP3 access is required.

### 4.3 Verify Installation

Check the Dovecot version:

```bash
dovecot --version
```

Check service status:

```bash
systemctl status dovecot
```

Inspect the service startup configuration:

```bash
systemctl is-enabled dovecot
```

### 4.4 Dovecot Configuration Directory

Dovecot configuration files are stored under:

```text
/etc/dovecot/
```

Inspect the active configuration:

```bash
doveconf -n
```

This displays the non-default settings currently loaded by Dovecot.

### 4.5 Important Configuration Concepts

| Configuration | Purpose |
|---|---|
| `protocols` | Defines enabled mail access protocols |
| `mail_location` | Defines where messages are stored |
| `mail_uid` | Defines the user identity used for mailbox access |
| `mail_gid` | Defines the group identity used for mailbox access |
| `passdb` | Defines how passwords are verified |
| `userdb` | Defines how mailbox user information is retrieved |
| `ssl` | Controls TLS behavior |
| `auth_mechanisms` | Defines supported authentication mechanisms |

### 4.6 IMAP and POP3

IMAP is particularly useful for modern email clients because it allows multiple devices to synchronize access to the same mailbox.

POP3 is a simpler retrieval protocol and may be appropriate for specific use cases.

The project primarily focused on IMAP access.

### 4.7 Verify Dovecot Configuration

Run the configuration check:

```bash
doveconf -n
```

Check the service:

```bash
systemctl status dovecot
```

Restart after configuration changes:

```bash
systemctl restart dovecot
```

Inspect logs:

```bash
journalctl -u dovecot -n 50
```

## 5. Virtual Mailbox Architecture

### 5.1 What is a Virtual Mailbox?

A virtual mailbox stores email messages without requiring each mailbox to correspond to a separate Linux login account.

This is useful for hosting multiple email accounts under a mail domain.

### 5.2 Original Mailbox Structure

The original implementation used a dedicated mailbox storage directory.

The structure was:

```text
/var/vmail/
└── <mail-domain>/
    ├── sheam/
    └── admin/
```

The actual domain identifier has intentionally been omitted from this public documentation.

### 5.3 Dedicated Mail User

A dedicated system user and group were used for mailbox ownership.

The original configuration used:

| Property | Value |
|---|---|
| User | vmail |
| Group | vmail |
| UID | 5000 |
| GID | 5000 |
| Storage | /var/vmail |

### 5.4 Why Use a Dedicated Mail User?

A dedicated mailbox user provides:

- Separation between system accounts and email accounts.
- Consistent mailbox ownership.
- Easier permission management.
- Better control over mailbox storage.
- A simpler virtual mailbox architecture.

### 5.5 Maildir Storage

The original implementation used Maildir-style mailbox storage.

A Maildir mailbox generally contains:

```text
Maildir/
├── cur/
├── new/
└── tmp/
```

| Directory | Purpose |
|---|---|
| `cur` | Messages that have been delivered and are no longer new |
| `new` | Newly delivered messages |
| `tmp` | Temporary files during message delivery |

Maildir stores messages as individual files rather than combining all messages into a single mailbox file.

This can simplify certain storage and mailbox management operations.

## 6. SMTP and IMAP: Understanding the Difference

| Feature | SMTP | IMAP |
|---|---|---|
| Full form | Simple Mail Transfer Protocol | Internet Message Access Protocol |
| Primary purpose | Sending and transferring email | Accessing and synchronizing email |
| Typical role | Mail transport | Mailbox access |
| Used by | Mail clients and mail servers | Mail clients |
| Common ports | 25, 465, 587 | 143, 993 |

A mail server generally requires separate services for message transmission and mailbox access.

## 7. Important Network Ports

| Port | Protocol | Purpose |
|---:|---|---|
| 25 | SMTP | Server-to-server mail transfer |
| 465 | SMTPS | SMTP over implicit TLS |
| 587 | SMTP Submission | Authenticated email submission |
| 143 | IMAP | Mailbox access |
| 993 | IMAPS | Secure mailbox access |
| 110 | POP3 | Mail retrieval |
| 995 | POP3S | Secure POP3 |

Not every port must be enabled. Only the protocols required by the intended design should be exposed.

## 8. Service Logs and Troubleshooting

### Postfix Logs

```bash
journalctl -u postfix -n 100
```

Follow logs:

```bash
journalctl -u postfix -f
```

### Dovecot Logs

```bash
journalctl -u dovecot -n 100
```

Follow logs:

```bash
journalctl -u dovecot -f
```

### Mail Log

On systems where the traditional mail log is enabled:

```bash
tail -f /var/log/mail.log
```

### Listening Ports

```bash
ss -lntp
```

### Service Status

```bash
systemctl is-active postfix dovecot
```

## 9. Common Troubleshooting Areas

| Problem | Possible area to investigate |
|---|---|
| SMTP connection refused | Postfix service, listening interface, firewall |
| IMAP connection refused | Dovecot service, listening interface, firewall |
| Authentication failure | Password database, user database, authentication configuration |
| Mailbox permission denied | Ownership, UID/GID, filesystem permissions |
| Mail not delivered | SMTP logs, DNS, routing, mail queue |
| TLS warning | Certificate validity, hostname, certificate chain |
| Mailbox not synchronized | IMAP configuration, mailbox location, user permissions |

These are investigation areas, not assumed root causes. The actual cause should be confirmed through logs and configuration inspection.

## 10. Original Implementation Verification

The original manual mail-server implementation should be evaluated using the following checks.

- [ ] Postfix installed successfully.
- [ ] Postfix service started successfully.
- [ ] SMTP listener verified.
- [ ] Dovecot installed successfully.
- [ ] Dovecot service started successfully.
- [ ] Dovecot configuration validated.
- [ ] Virtual mailbox storage created.
- [ ] Mailbox ownership and permissions checked.
- [ ] SMTP connectivity tested.
- [ ] IMAP authentication tested.
- [ ] Mail delivery tested.
- [ ] External sending and receiving tested.

Only mark a test complete when you have supporting output or other evidence.

## 11. Transition to cPanel

The original implementation helped establish an understanding of the individual components involved in email hosting.

The project was later extended with cPanel/WHM.

In the cPanel environment:

- Exim became the SMTP mail transport service.
- Dovecot continued to provide mailbox access.
- cPanel provided email account management.
- WHM provided server-level administration.

Postfix and Rspamd are therefore documented as part of the original manual implementation, not as services currently responsible for processing email through cPanel.

## 12. Conclusion

The manual Postfix and Dovecot implementation provided practical experience with Linux mail-server architecture.

It helped demonstrate the separation of responsibilities between SMTP mail transport, mailbox storage, and IMAP-based email access.

Understanding these individual services also provided a foundation for exploring the later cPanel/WHM environment.