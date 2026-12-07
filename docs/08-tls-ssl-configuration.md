# TLS/SSL Configuration

## 1. Introduction

TLS (Transport Layer Security) protects communication between email clients, mail servers, and supported web-management interfaces.

Without TLS, credentials and message data may be exposed to network interception, depending on the connection and protocol.

This document describes the TLS concepts, certificate management, and verification methods explored during the project.

## 2. Objectives

The objectives were to:

- Understand TLS certificates.
- Secure email client connections.
- Understand SMTP, IMAP and POP3 encryption options.
- Configure and inspect Let's Encrypt certificates.
- Verify certificate validity and hostname matching.
- Troubleshoot TLS certificate problems.

## 3. TLS in Email Infrastructure

TLS is used in several parts of the mail infrastructure.

| Service | Common port | TLS mode |
|---|---:|---|
| SMTP submission | 465 | Implicit TLS |
| SMTP submission | 587 | STARTTLS |
| SMTP server-to-server | 25 | Opportunistic STARTTLS, where supported |
| IMAP | 993 | Implicit TLS |
| IMAP | 143 | STARTTLS, where supported |
| POP3 | 995 | Implicit TLS |
| POP3 | 110 | STARTTLS, where supported |

The exact ports and encryption modes depend on the server configuration.

## 4. TLS Certificate Concepts

A TLS certificate contains information used to establish the identity of a server.

Important certificate fields include:

| Field | Description |
|---|---|
| Subject | Identifies the certificate subject |
| Issuer | Certificate authority that issued the certificate |
| Not Before | Certificate validity start |
| Not After | Certificate expiration |
| Subject Alternative Name | Hostnames covered by the certificate |
| Public Key | Public key associated with the certificate |

A certificate must be valid for the hostname used by the connecting client.

For example, a certificate issued only for `<server-hostname>` does not automatically cover `<mail-hostname>`.

## 5. Let's Encrypt

Let's Encrypt is a certificate authority that provides domain-validated TLS certificates.

Certbot is one tool that can request and renew certificates.

On a compatible manually configured Linux server, Certbot can be used to obtain certificates.

Example installation:

```bash
sudo apt update
sudo apt install certbot
```

An example certificate request using standalone validation:

```bash
sudo certbot certonly --standalone \
  -d <mail-hostname>
```

This is an example for a standalone web-server challenge. The required validation method depends on DNS, firewall, and web-server configuration.

Do not run a new certificate request blindly on a cPanel-managed server. cPanel manages service certificates and AutoSSL through its own mechanisms.

## 6. Certificate File Locations

Let's Encrypt certificates are commonly stored under:

```text
/etc/letsencrypt/live/
```

Typical files include:

| File | Purpose |
|---|---|
| `cert.pem` | Server certificate |
| `chain.pem` | Intermediate certificate chain |
| `fullchain.pem` | Server certificate and chain |
| `privkey.pem` | Private key |

The private key must never be uploaded to GitHub or shared publicly.

## 7. Certificate Verification

Inspect a certificate presented by a remote service:

```bash
echo | openssl s_client \
  -connect <mail-hostname>:993 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout \
      -subject \
      -issuer \
      -dates \
      -ext subjectAltName
```

For SMTP submission over implicit TLS:

```bash
echo | openssl s_client \
  -connect <mail-hostname>:465 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout \
      -subject \
      -issuer \
      -dates \
      -ext subjectAltName
```

For SMTP submission using STARTTLS:

```bash
openssl s_client \
  -connect <mail-hostname>:587 \
  -starttls smtp \
  -servername <mail-hostname>
```

For IMAP using STARTTLS:

```bash
openssl s_client \
  -connect <mail-hostname>:143 \
  -starttls imap \
  -servername <mail-hostname>
```

These tests help identify:

- Certificate subject.
- Certificate issuer.
- Expiration dates.
- Hostnames covered by the certificate.
- TLS negotiation problems.

## 8. cPanel Service Certificates

In a cPanel environment, service certificates can be managed through WHM.

The relevant interface is:

```text
WHM
  → Service Configuration
  → Manage Service SSL Certificates
```

The services may include:

- Exim.
- Dovecot.
- cPanel.
- WHM.
- Webmail.

AutoSSL can also be used to provision and renew eligible certificates for domains and services.

Certificate availability depends on DNS resolution, domain ownership validation, AutoSSL configuration, and the service certificate assignment.

After changing a certificate, verify the certificate actually presented by each service.

## 9. Certificate Hostname Mismatch

A hostname mismatch occurs when a client connects using a hostname that is not included in the certificate's Subject Alternative Name list.

Example:

- Client connects to: `<mail-hostname>`.
- Certificate covers: `<server-hostname>`.
- Result: Hostname verification fails.

This can cause Outlook or another email client to display a security warning.

The correct fix is to configure a valid certificate covering the hostname used by the client and ensure the relevant mail service presents that certificate.

Do not advise users to ignore certificate warnings or disable certificate validation.

## 10. Project Troubleshooting Experience

During the cPanel phase, the hostname certificate was valid for the server hostname.

However, testing the mail-service alias on IMAP and SMTP showed that the service presented the server-hostname certificate rather than a certificate covering the alias.

This demonstrated an important distinction:

- A certificate being installed on the server does not guarantee that every service presents the correct certificate.
- DNS resolution alone does not solve a TLS hostname mismatch.
- The certificate must cover the exact hostname used by the client.

The issue should only be marked resolved after testing the final certificate on the relevant ports.

## 11. Certificate Renewal

Let's Encrypt certificates are short-lived and require renewal.

For a manually managed Certbot installation, check renewal configuration:

```bash
sudo certbot certificates
```

Test renewal:

```bash
sudo certbot renew --dry-run
```

For cPanel-managed certificates, use the AutoSSL system and verify its renewal status.

Do not run conflicting certificate-management processes for the same service without understanding which system controls the certificate.

## 12. Security Considerations

- Never publish private keys.
- Use valid certificates for all client-facing hostnames.
- Prefer secure connection modes.
- Keep certificate renewal operational.
- Avoid disabling certificate verification.
- Verify certificate chains and expiration dates.
- Restrict access to certificate directories.

## 13. Verification Checklist

| Task | Verification |
|---|---|
| Certificate exists | Certificate management interface or Certbot |
| Certificate is valid | OpenSSL certificate inspection |
| Hostname is covered | Subject Alternative Name |
| IMAP presents expected certificate | OpenSSL port 993 test |
| SMTP presents expected certificate | OpenSSL port 465 test |
| STARTTLS works | OpenSSL STARTTLS test |
| Renewal configured | Certbot or AutoSSL status |

