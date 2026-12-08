
# Rspamd Configuration Examples

This directory contains sanitized examples of Rspamd configuration.

## Role of Rspamd

Rspamd is an email filtering system that helps protect a mail
server against spam and unwanted messages.

## Main Responsibilities

- Spam detection.
- Message scoring.
- DKIM signing.
- Email authentication checks.
- Integration with Postfix through Milter.

## DKIM

DKIM allows receiving mail servers to verify that an email
was signed using a private key associated with the sending domain.

The private key stays on the mail server.

The public key is published in DNS.

Example selector:

mail2026

Example DNS hostname:

mail2026._domainkey.example.com

## Milter Integration

The proxy worker can provide a Milter-compatible interface
for Postfix.

The Postfix Milter configuration must use the same socket
or network listener.

## Security

- Keep DKIM private keys confidential.
- Restrict access to key files.
- Use appropriate key ownership and permissions.
- Never commit private keys to GitHub.
- Verify the loaded configuration before deployment.
