# DNS Troubleshooting

## 1. Overview

DNS records are essential for mail-server operation. Incorrect or missing DNS records can cause mail delivery failures, authentication failures, or TLS hostname mismatches.

This document describes common DNS problems and the commands used to diagnose them.

## 2. Common DNS Issues

### 2.1 Mail hostname does not resolve

**Symptoms**
- Mail hostname cannot be resolved.
- SMTP or IMAP clients cannot connect using the mail hostname.
- DNS lookup returns `NXDOMAIN` or an unexpected address.

**Diagnosis**

```bash
dig mail.example.com A
dig +short mail.example.com
nslookup mail.example.com
```

**Resolution**

1. Log in to the DNS provider.
2. Verify that the mail hostname has an A record.
3. Confirm that the record points to the correct public server IP.
4. Check for conflicting records.
5. Allow time for DNS propagation.

Example:

```text
Type: A
Name: mail
Value: <PUBLIC_SERVER_IP>
TTL: 3600
```

### 2.2 MX record is missing or incorrect

**Symptoms**
- Incoming email cannot reach the mail server.
- Sending servers cannot identify the destination mail server.
- Messages may be rejected or returned as undeliverable.

**Diagnosis**

```bash
dig example.com MX
dig +short MX example.com
```

**Resolution**

Configure an MX record pointing to the intended mail hostname.

Example:

```text
Type: MX
Name: @
Priority: 10
Value: mail.example.com
```

Verify that the MX target itself resolves to the correct IP address.

### 2.3 SPF record problems

**Symptoms**
- Receiving providers report SPF failures.
- Messages are classified as suspicious or rejected.
- SPF authentication is missing from message headers.

**Diagnosis**

```bash
dig example.com TXT
```

Look for the SPF record beginning with:

```text
v=spf1
```

**Resolution**

Publish one SPF record for the domain. Include only the legitimate sending sources.

Example for a server authorized to send directly:

```text
v=spf1 ip4:<PUBLIC_SERVER_IP> -all
```

Do not blindly copy this example. Include any legitimate third-party sending services before using `-all`.

Avoid publishing multiple SPF records for the same domain.

### 2.4 DKIM record problems

**Symptoms**
- DKIM authentication fails.
- The receiving provider reports that the public key cannot be found.
- The DKIM signature is missing or invalid.

**Diagnosis**

```bash
dig mail2026._domainkey.example.com TXT
```

Replace `mail2026` with the actual DKIM selector.

**Resolution**

1. Identify the selector configured by the mail server.
2. Obtain the corresponding public DKIM key.
3. Publish it as a TXT record under `<selector>._domainkey`.
4. Check that the DNS value has no accidental characters or missing content.
5. Send a test email and inspect its authentication results.

Never publish the private DKIM key.

### 2.5 DMARC record problems

**Symptoms**
- DMARC authentication is missing or failing.
- Receiving providers report alignment failures.
- Domain authentication policy is not being applied.

**Diagnosis**

```bash
dig _dmarc.example.com TXT
```

**Resolution**

Publish a DMARC TXT record under `_dmarc`.

Example monitoring policy:

```text
v=DMARC1; p=none; rua=mailto:dmarc-reports@example.com
```

Start with a monitoring policy if appropriate. Review reports and verify SPF/DKIM alignment before considering a stricter policy.

## 3. Useful DNS Diagnostic Commands

```bash
dig example.com A
dig example.com MX
dig example.com TXT
dig mail.example.com A
dig _dmarc.example.com TXT
dig mail2026._domainkey.example.com TXT

dig +trace example.com
```

## 4. Troubleshooting Checklist

- [ ] Mail hostname resolves correctly.
- [ ] MX record points to the intended mail hostname.
- [ ] MX target resolves to the correct IP.
- [ ] SPF record is present and contains authorized senders.
- [ ] DKIM selector matches the mail server configuration.
- [ ] DKIM public key is published correctly.
- [ ] DMARC record is present.
- [ ] No conflicting or duplicate authentication records exist.
- [ ] Authentication results have been verified using a received test email.

## 5. Important Notes

DNS lookup success does not guarantee successful email delivery. SPF, DKIM, and DMARC must also be verified through actual message authentication results.

Replace all example domains, selectors, and IP addresses with sanitized placeholders before publishing project documentation.