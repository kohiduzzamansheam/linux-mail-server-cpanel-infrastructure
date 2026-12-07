# Infrastructure Design

## 1. Introduction

This document describes the logical infrastructure design of the Linux Mail Server and cPanel Hosting project.

The infrastructure uses a VPS running Ubuntu Server. It was initially configured as a manually managed mail server and later extended with cPanel/WHM.

The design covers the server environment, mail architecture, DNS dependencies, network services, and security components.

## 2. Infrastructure Overview

The infrastructure consists of the following major components:

| Component         | Responsibility                                  |
| ----------------- | ----------------------------------------------- |
| VPS               | Provides compute, memory, and storage resources |
| Ubuntu Server     | Hosts the infrastructure services               |
| Postfix           | Original SMTP mail transfer service             |
| Dovecot           | Mailbox access using IMAP and POP3              |
| Rspamd            | Original spam filtering component               |
| cPanel            | Hosting account and email account management    |
| WHM               | Server-level hosting administration             |
| Exim              | SMTP service in the cPanel environment          |
| DNS provider      | Manages DNS records                             |
| Let's Encrypt     | Provides TLS certificates                       |
| Microsoft Outlook | External email client                           |

## 3. Server Architecture

The project uses a single VPS environment.

### Server specifications

| Resource         | Configuration             |
| ---------------- | ------------------------- |
| Operating System | Ubuntu Server 24.04.5 LTS |
| CPU Architecture | x86_64                    |
| vCPU             | 8                         |
| RAM              | 8gb                       |
| Storage          | 32 GB                     |
| Swap             | 4 GB                      |
| Access           | SSH                       |
| Management       | WHM and cPanel            |

### Server responsibilities

The VPS provides the environment for:

- Mail transport.
- Mailbox access.
- Hosting account management.
- Email account management.
- TLS certificate management.
- Service monitoring and troubleshooting.

## 4. Logical Architecture

The infrastructure can be divided into five logical layers.

### Layer 1 — Client Layer

This layer contains applications used to access and manage the services.

Examples:

- Microsoft Outlook.
- Web browser.
- External email services.

### Layer 2 — DNS Layer

DNS provides name resolution and email routing information.

Important records include:

- A records.
- MX records.
- TXT records.
- SPF records.
- DKIM records.
- DMARC records.

### Layer 3 — Application and Hosting Layer

This layer provides the hosting administration interfaces.

- WHM: server administration.
- cPanel: hosting account management.

### Layer 4 — Mail Service Layer

The mail service layer handles email transmission and mailbox access.

Original implementation:

- Postfix.
- Dovecot.
- Rspamd.

Later cPanel implementation:

- Exim.
- Dovecot.

### Layer 5 — Security Layer

Security mechanisms include:

- TLS encryption.
- Mailbox authentication.
- SPF.
- DKIM.
- DMARC.
- SSH access control.

## 5. Network Architecture Diagram

The following Mermaid diagram represents the logical architecture.

```mermaid
flowchart TB

    Internet((Internet))

    subgraph Clients["Client Layer"]
        Outlook["Microsoft Outlook"]
        Browser["Web Browser"]
        ExternalMail["External Email Services"]
    end

    subgraph DNS["DNS Layer"]
        Records["DNS Records<br/>A / MX / TXT<br/>SPF / DKIM / DMARC"]
    end

    subgraph VPS["Ubuntu VPS"]
        subgraph Management["Hosting Management"]
            WHM["WHM<br/>Port 2087"]
            CP["cPanel<br/>Port 2083"]
        end

        subgraph CurrentMail["cPanel Mail Environment"]
            Exim["Exim<br/>SMTP"]
            Dovecot["Dovecot<br/>IMAP / POP3"]
            Mailbox["Email Mailboxes"]
        end

        TLS["TLS Certificates"]
    end

    subgraph Previous["Original Manual Mail Implementation"]
        Postfix["Postfix<br/>SMTP"]
        OldDovecot["Dovecot<br/>IMAP"]
        Rspamd["Rspamd<br/>Spam Filtering"]
    end

    Internet --> Clients
    Internet --> DNS

    Outlook -->|"IMAP 993"| Dovecot
    Outlook -->|"SMTP 465 / 587"| Exim

    Browser -->|"HTTPS 2087"| WHM
    Browser -->|"HTTPS 2083"| CP

    ExternalMail <-->|"SMTP 25"| Exim

    Records -.->|"Name resolution"| VPS

    Exim --> Mailbox
    Dovecot --> Mailbox

    TLS -.-> Exim
    TLS -.-> Dovecot
    TLS -.-> WHM
    TLS -.-> CP

    Postfix -.->|"Previous implementation"| OldDovecot
    Rspamd -.->|"Previous filtering integration"| Postfix
```

**Note:** The original manual mail-server components are shown separately because they represent an earlier project phase, not the current cPanel mail-processing architecture.

## 6. Mail Communication Architecture

### 6.1 Outgoing Email Flow

When a user sends an email through an external email client:

1. The email client connects to the SMTP submission service.
2. The mail server authenticates the mailbox user.
3. Exim processes the outgoing message in the cPanel environment.
4. DNS resolution identifies the recipient's mail server.
5. Exim establishes an SMTP connection with the recipient server.
6. The recipient server processes the message.

```mermaid
flowchart LR
    User["Email User"]
    Outlook["Microsoft Outlook"]
    SMTP["Exim SMTP Service"]
    DNS["DNS MX Lookup"]
    Remote["Recipient Mail Server"]

    User --> Outlook
    Outlook -->|"Authenticated SMTP"| SMTP
    SMTP --> DNS
    DNS --> Remote
    SMTP --> Remote
```

### 6.2 Incoming Email Flow

When another mail server sends an email to a hosted mailbox:

1. The sender's mail server queries the recipient domain's MX record.
2. The sender connects to the destination mail server.
3. Exim receives and processes the incoming message.
4. The message is delivered to the appropriate mailbox.
5. The mailbox owner accesses the message using IMAP.

```mermaid
flowchart LR
    Sender["External Sender"]
    Remote["Sender Mail Server"]
    MX["DNS MX Lookup"]
    Exim["Exim SMTP Service"]
    Mailbox["Recipient Mailbox"]
    Dovecot["Dovecot IMAP"]
    Client["Email Client"]

    Sender --> Remote
    Remote --> MX
    MX --> Exim
    Exim --> Mailbox
    Mailbox --> Dovecot
    Dovecot --> Client
```

## 7. Network Ports and Protocols

| Port | Protocol | Service         | Purpose                                      |
| ---: | -------- | --------------- | -------------------------------------------- |
|   22 | TCP      | SSH             | Remote server administration                 |
|   25 | TCP      | SMTP            | Server-to-server email delivery              |
|  465 | TCP      | SMTPS           | SMTP submission using implicit TLS           |
|  587 | TCP      | SMTP Submission | Authenticated email submission with STARTTLS |
|  110 | TCP      | POP3            | Mail retrieval                               |
|  995 | TCP      | POP3S           | Secure POP3                                  |
|  143 | TCP      | IMAP            | Mailbox access                               |
|  993 | TCP      | IMAPS           | Secure mailbox access                        |
| 2083 | TCP      | cPanel          | Hosting account management                   |
| 2087 | TCP      | WHM             | Server administration                        |
|  443 | TCP      | HTTPS           | Secure web access, where configured          |

Port availability should be checked on the actual server rather than assumed from this design document.

## 8. DNS Architecture

DNS is an essential dependency of email infrastructure.

The following record types are relevant:

| Record | Function                                |
| ------ | --------------------------------------- |
| A      | Maps a hostname to an IPv4 address      |
| MX     | Identifies the receiving mail server    |
| TXT    | Stores email authentication information |
| PTR    | Provides reverse DNS lookup             |
| CNAME  | Creates an alias for another hostname   |

DNS responsibilities include:

- Resolving service hostnames.
- Directing incoming email.
- Identifying authorized sending infrastructure.
- Publishing DKIM public keys.
- Publishing DMARC policies.

## 9. Security Architecture

The infrastructure uses several security mechanisms.

### Transport Security

TLS is used to protect supported management and email connections.

### Authentication

Mailbox users authenticate before accessing email or submitting messages.

### Email Authentication

- SPF validates authorized sending infrastructure.
- DKIM provides cryptographic message signatures.
- DMARC defines policy and reporting for authentication failures.

### Administrative Security

- SSH provides remote server access.
- WHM provides server-level administration.
- cPanel provides hosting account administration.
- Credentials and private keys must be kept outside the public repository.

## 10. Design Considerations

The project uses a single VPS, which makes it suitable for a learning and portfolio environment.

However, a single-server architecture introduces limitations:

- A single point of failure.
- Shared CPU, RAM, and storage resources.
- Limited horizontal scalability.
- Greater impact from maintenance and service interruptions.
- Dependence on the VPS provider's network and reverse DNS configuration.

A production environment would require additional planning for redundancy, monitoring, backup retention, disaster recovery, security hardening, and capacity management.

## 11. Conclusion

The infrastructure design demonstrates how DNS, SMTP, IMAP, hosting management, and transport security work together to provide an email hosting environment.

The separation between the original manual implementation and the later cPanel environment also demonstrates the differences between configuring individual Linux services and managing services through a hosting control panel.
