# TLS Certificate Troubleshooting

## 1. Overview

TLS certificates protect SMTP, IMAP, and webmail connections. Incorrect certificates can cause email clients to display security warnings or refuse secure connections.

This document covers common certificate problems and diagnostic procedures.

## 2. Common TLS Issues

### 2.1 Certificate hostname mismatch

**Symptoms**
- Email clients display a certificate-name warning.
- The certificate is valid but does not match the hostname used by the client.
- OpenSSL displays an unexpected certificate subject.

**Diagnosis**

For IMAPS:

```bash
openssl s_client \
  -connect mail.example.com:993 \
  -servername mail.example.com \
  -verify_hostname mail.example.com
```

For SMTP submission:

```bash
openssl s_client \
  -connect mail.example.com:587 \
  -starttls smtp \
  -servername mail.example.com \
  -verify_hostname mail.example.com
```

Inspect the certificate:

```bash
openssl s_client \
  -connect mail.example.com:993 \
  -servername mail.example.com \
  </dev/null 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

**Resolution**

1. Identify the hostname configured in the email client.
2. Check the certificate's Subject Alternative Name (SAN).
3. Ensure the certificate covers the hostname clients use.
4. Install or assign the correct certificate to the relevant mail services.
5. Restart or reload services if required by the platform.
6. Repeat the TLS verification.

A valid certificate for `cp1.example.com` does not automatically cover `mail.example.com`.

### 2.2 Expired certificate

**Symptoms**
- Email clients report an expired certificate.
- TLS verification fails because the certificate is outside its validity period.

**Diagnosis**

```bash
openssl s_client \
  -connect mail.example.com:993 \
  -servername mail.example.com \
  </dev/null 2>/dev/null \
  | openssl x509 -noout -dates
```

**Resolution**

1. Check certificate expiration.
2. Verify that automatic renewal is configured.
3. Check the ACME/Let's Encrypt renewal logs.
4. Renew the certificate using the platform's supported process.
5. Verify the certificate served by the mail service after renewal.

For cPanel, use WHM's SSL/TLS tools rather than manually replacing generated service configuration.

### 2.3 Incomplete certificate chain

**Symptoms**
- Some email clients trust the certificate while others reject it.
- TLS verification reports an issuer or chain error.

**Diagnosis**

```bash
openssl s_client \
  -connect mail.example.com:993 \
  -servername mail.example.com \
  -showcerts
```

Check the verification result near the end of the output.

**Resolution**

- Ensure the service presents the correct certificate chain.
- Use the appropriate full-chain certificate where required.
- Verify that the service is using the intended certificate.
- Test again with OpenSSL.

### 2.4 TLS connection fails

**Symptoms**
- Email clients cannot establish secure connections.
- SMTP or IMAP connections fail during TLS negotiation.

**Diagnosis**

Check listening ports:

```bash
ss -tulpen | grep -E ':(25|465|587|993)\b'
```

Test IMAPS:

```bash
openssl s_client -connect mail.example.com:993
```

Test SMTP STARTTLS:

```bash
openssl s_client \
  -connect mail.example.com:587 \
  -starttls smtp
```

**Resolution**

- Confirm that the relevant mail service is running.
- Verify that the required port is listening.
- Check firewall and provider-level network rules.
- Review service logs.
- Verify the TLS configuration through the platform's supported management interface.

## 3. Useful Certificate Commands

```bash
# Show certificate details
openssl x509 -in certificate.pem -noout -text

# Show certificate validity dates
openssl x509 -in certificate.pem -noout -dates

# Show certificate subject and issuer
openssl x509 -in certificate.pem -noout -subject -issuer

# Check a remote IMAPS certificate
openssl s_client \
  -connect mail.example.com:993 \
  -servername mail.example.com \
  </dev/null
```

## 4. Troubleshooting Checklist

- [ ] The mail hostname resolves to the correct server.
- [ ] The certificate covers the hostname used by clients.
- [ ] The certificate has not expired.
- [ ] The certificate chain verifies successfully.
- [ ] SMTP and IMAP services present the expected certificate.
- [ ] Required ports are reachable.
- [ ] Email client security settings match the server configuration.

## 5. cPanel-Specific Note

cPanel manages service certificates for services such as Exim and Dovecot.

Use WHM's SSL/TLS interfaces and service certificate management tools to inspect and assign certificates. Avoid manually editing generated Exim or Dovecot configuration files unless following documented cPanel procedures.

A certificate installed for the server hostname may not cover a separate mail hostname. Verify each hostname independently.