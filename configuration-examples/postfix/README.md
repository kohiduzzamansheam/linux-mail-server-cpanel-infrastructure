
# Postfix Configuration Examples

This directory contains sanitized examples of Postfix configuration
for a Linux-based virtual mail server.

## Files

| File | Description |
|---|---|
| main.cf.example | Main SMTP, virtual mailbox, SASL and TLS configuration |
| master.cf.example | SMTP and submission service definitions |

## Architecture

Postfix acts as the Mail Transfer Agent (MTA).

Its responsibilities include:

- Receiving incoming SMTP messages.
- Sending outgoing email.
- Enforcing SMTP relay restrictions.
- Authenticating email clients through Dovecot SASL.
- Delivering messages to Dovecot through LMTP.

## Mail Delivery

The example uses:

- Virtual mailbox domains.
- Maildir mailbox storage.
- A dedicated virtual mail user.
- Dovecot LMTP for local delivery.

## Security

Production configurations should:

- Restrict SMTP relay access.
- Require authentication for message submission.
- Use valid TLS certificates.
- Protect mailbox permissions.
- Avoid exposing private credentials.

## Important

These files are reference examples. Verify socket paths, mailbox
maps, UID/GID values and TLS certificate paths before deployment.
