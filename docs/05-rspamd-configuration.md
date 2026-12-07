# Rspamd Configuration

## 1. Introduction

This document describes the Rspamd spam-filtering component used during the original manual mail-server implementation.

Rspamd is an open-source email filtering system. It analyses incoming messages and assigns scores based on different characteristics, helping a mail server identify spam and suspicious email.

In this project, Rspamd was part of the original Postfix-based mail architecture. The later cPanel implementation uses a different mail-processing architecture, with Exim handling SMTP.

## 2. Objectives

The objectives of this phase were to:

- Introduce spam analysis into the mail-server environment.
- Understand how a mail transfer agent communicates with a filtering service.
- Explore message scoring and filtering.
- Configure DKIM signing functionality.
- Learn how to inspect Rspamd service status and logs.

## 3. How Rspamd Works

Rspamd analyses email messages using multiple checks, including:

- Message headers.
- Sender information.
- Message content.
- DNS-based reputation checks.
- Authentication results.
- Spam-related patterns.

It generates a score and symbols describing the results of its analysis.

A mail transfer agent can use these results to decide how to process a message.

## 4. Original Mail Architecture

The original architecture consisted of:

- Postfix: SMTP mail transfer.
- Rspamd: Message filtering and analysis.
- Dovecot: Mailbox access.

Conceptual message flow:

```mermaid
flowchart TD
    Sender["External Sender"]
    Postfix["Postfix SMTP Service"]
    Rspamd["Rspamd Filtering"]
    Decision{"Filtering Result"}
    Mailbox["Mail Delivery"]
    Reject["Reject or Handle as Spam"]
    Dovecot["Dovecot IMAP Service"]
    Client["Email Client"]

    Sender --> Postfix
    Postfix --> Rspamd
    Rspamd --> Decision
    Decision -->|"Accepted"| Mailbox
    Decision -->|"Spam or suspicious"| Reject
    Mailbox --> Dovecot
    Dovecot --> Client
```

This diagram represents the intended logical integration. The exact filtering action depends on the Postfix and Rspamd configuration.

## 5. Installation

On a compatible Debian/Ubuntu environment, Rspamd can be installed using its configured package repository.

Example package installation:

```bash
sudo apt update
sudo apt install rspamd
```

Check the installed version:

```bash
rspamd --version
```

Check service status:

```bash
sudo systemctl status rspamd
```

Enable the service at startup:

```bash
sudo systemctl enable rspamd
```

Start or restart the service:

```bash
sudo systemctl restart rspamd
```

The exact installation procedure may vary depending on the operating system release and the Rspamd repository configuration.

## 6. Configuration Structure

Rspamd configuration is commonly maintained under:

```text
/etc/rspamd/
```

Important configuration locations include:

| Location | Purpose |
|---|---|
| `rspamd.conf` | Main configuration |
| `local.d/` | Local module configuration overrides |
| `override.d/` | Configuration overrides |
| `modules.d/` | Module configuration |

Example configuration directory inspection:

```bash
sudo ls -la /etc/rspamd/
sudo ls -la /etc/rspamd/local.d/
```

Before modifying any configuration, create a backup:

```bash
sudo cp -a /etc/rspamd \
  /etc/rspamd.backup
```

Avoid copying private keys, passwords, or other secrets into a public GitHub repository.

## 7. Postfix Integration Concept

Postfix can communicate with Rspamd through a supported integration mechanism such as the Milter protocol.

The logical process is:

1. Postfix receives an email.
2. Postfix passes the message to the filtering service.
3. Rspamd analyses the message.
4. Rspamd returns its filtering result.
5. Postfix applies the configured handling policy.

The exact socket address, port, and Postfix integration parameters must match the actual local configuration.

Do not publish an example socket or port as the actual project configuration unless it has been verified on the server.

## 8. DKIM Signing

Rspamd can provide DKIM signing functionality for outgoing messages.

DKIM uses a private key to generate a cryptographic signature. The corresponding public key is published through DNS.

Important concepts:

- Selector: Identifies the DKIM key.
- Private key: Used for signing messages.
- Public key: Published in DNS.
- Signature: Added to the email headers.

The private key must remain on the server and must never be committed to GitHub.

A public DNS record can be documented using a placeholder:

```text
<selector>._domainkey.<mail-domain>
```

The actual selector and public key should only be published after verifying the active configuration.

## 9. Service Management

Useful commands:

Check service status:

```bash
sudo systemctl status rspamd
```

Restart the service:

```bash
sudo systemctl restart rspamd
```

Check whether it starts automatically:

```bash
sudo systemctl is-enabled rspamd
```

Inspect recent logs:

```bash
sudo journalctl -u rspamd -n 100 --no-pager
```

Follow logs in real time:

```bash
sudo journalctl -u rspamd -f
```

Validate configuration:

```bash
sudo rspamadm configtest
```

## 10. Troubleshooting

### Rspamd service is inactive

Check:

```bash
sudo systemctl status rspamd
sudo journalctl -u rspamd -n 100 --no-pager
```

Review the reported error before restarting the service.

### Configuration errors

Run:

```bash
sudo rspamadm configtest
```

Check the configuration files for syntax errors and invalid settings.

### Postfix does not communicate with Rspamd

Investigate:

- Whether Rspamd is running.
- Whether the configured filtering socket is available.
- Whether Postfix uses the correct socket address.
- Whether local permissions allow communication.
- Whether the relevant logs contain connection errors.

### DKIM verification fails

Check:

- Whether the correct selector is used.
- Whether the public key is published correctly.
- Whether the private key matches the public key.
- Whether outgoing messages contain a DKIM signature.
- Whether the receiving mail provider reports a DKIM failure.

## 11. Verification Checklist

| Check | Verification method |
|---|---|
| Rspamd installed | `rspamd --version` |
| Service active | `systemctl is-active rspamd` |
| Configuration valid | `rspamadm configtest` |
| Logs available | `journalctl -u rspamd` |
| Postfix integration | Inspect Postfix configuration and logs |
| DKIM signing | Inspect a received message's authentication results |

Only mark a check as successful after performing it on the relevant server.

## 12. Project Phase Transition

Rspamd belongs to the original manually configured mail-server phase.

After cPanel was installed, the mail-processing architecture changed to use Exim and Dovecot.

Therefore, this document describes the earlier implementation and should not imply that Rspamd is currently processing messages in the cPanel environment.

## 13. Conclusion

This phase demonstrates the role of a dedicated filtering service in a Linux mail-server architecture.

It also provides practical experience with service management, configuration validation, message filtering, and the relationship between a mail transfer agent and an email security component.