
# Dovecot Configuration Examples

This directory contains reference configurations for Dovecot.

## Role of Dovecot

Dovecot is responsible for:

- IMAP email access.
- User authentication.
- Mailbox management.
- LMTP-based local mail delivery.

## Supported Protocols

| Protocol | Purpose | Common Port |
|---|---|---|
| IMAP | Email retrieval and synchronization | 143 |
| IMAPS | Secure IMAP | 993 |
| LMTP | Internal mail delivery | Unix socket |

## Mail Storage

The example uses Maildir storage.

Each mailbox is stored in a directory structure:

/var/vmail/domain/user/Maildir/

Maildir stores messages in separate files instead of a single
mailbox file.

## Authentication

The example demonstrates a passwd-file authentication backend.

Production deployments may use SQL or another authentication
backend.

## Postfix Integration

Dovecot provides:

- An authentication socket for Postfix SASL.
- An LMTP socket for Postfix mail delivery.

Socket ownership and permissions must allow Postfix to access
the relevant sockets.

## Security

- Require TLS for remote IMAP access.
- Use secure password hashes.
- Restrict mailbox permissions.
- Protect authentication files.
- Do not publish real password hashes or credentials.
