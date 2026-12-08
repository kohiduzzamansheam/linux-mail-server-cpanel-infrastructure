# Email Delivery Troubleshooting

## 1. Overview

Email delivery problems can occur at different stages:

- SMTP connection establishment
- Sender authentication
- Message acceptance
- Queue processing
- Remote server delivery
- Recipient-side filtering

This document provides a systematic approach to diagnosing incoming and outgoing email problems.

## 2. Common Email Delivery Issues

### 2.1 Outgoing email is not delivered

**Symptoms**
- Messages remain in the mail queue.
- The sender receives a bounce message.
- The recipient never receives the message.

**Diagnosis**

For Postfix:

```bash
postqueue -p
mailq
```

Inspect logs:

```bash
tail -f /var/log/mail.log
```

For cPanel/Exim:

```bash
exim -bp
```

Inspect Exim logs:

```bash
tail -f /var/log/exim_mainlog
```

**Resolution**

1. Identify the affected message or queue entry.
2. Read the SMTP error returned by the remote server.
3. Check DNS resolution and MX records.
4. Verify that the server can establish outbound SMTP connections.
5. Check SPF, DKIM, and DMARC authentication.
6. Review the remote provider's rejection reason.
7. Retry delivery only after addressing the underlying issue.

Do not repeatedly retry messages without understanding the failure.

### 2.2 Incoming email is not received

**Symptoms**
- External senders receive bounce messages.
- No incoming message appears in the mailbox.
- The sending server cannot connect to the destination server.

**Diagnosis**

Check MX:

```bash
dig example.com MX
```

Check SMTP connectivity:

```bash
nc -vz mail.example.com 25
```

Check service status.

For Postfix:

```bash
systemctl status postfix
```

For cPanel/Exim:

```bash
systemctl status exim
```

Check Dovecot:

```bash
systemctl status dovecot
```

Inspect relevant logs:

```bash
tail -f /var/log/mail.log
```

For cPanel:

```bash
tail -f /var/log/exim_mainlog
```

**Resolution**

- Verify the domain's MX record.
- Verify that the MX target resolves correctly.
- Confirm that the SMTP service is running.
- Check firewall and hosting-provider restrictions.
- Verify that the recipient mailbox exists.
- Inspect the server logs for the remote SMTP response.

### 2.3 SPF authentication fails

**Symptoms**
- Received message headers show `spf=fail` or `spf=softfail`.
- A receiving provider reports that the sending server is unauthorized.

**Diagnosis**

```bash
dig example.com TXT
```

Inspect the received message's authentication results.

**Resolution**

- Confirm that the public sending IP is authorized by SPF.
- Include legitimate third-party sending services.
- Ensure there is only one SPF record.
- Check whether the message was sent through an unexpected relay.

### 2.4 DKIM authentication fails

**Symptoms**
- Message headers show `dkim=fail`.
- The DKIM signature is missing.
- The public key cannot be retrieved from DNS.

**Diagnosis**

```bash
dig mail2026._domainkey.example.com TXT
```

Inspect the message's `DKIM-Signature` header and receiving provider's authentication results.

**Resolution**

- Verify the DKIM selector.
- Confirm the DNS public key matches the signing configuration.
- Confirm that the sending server is signing outgoing messages.
- Check for message modification after signing.

### 2.5 DMARC authentication fails

**Symptoms**
- Message headers show `dmarc=fail`.
- SPF and/or DKIM may pass, but alignment fails.

**Diagnosis**

```bash
dig _dmarc.example.com TXT
```

Inspect the received message's authentication results.

**Resolution**

- Verify the visible From domain.
- Check SPF alignment.
- Check DKIM signing-domain alignment.
- Ensure at least one aligned authentication mechanism passes.
- Review DMARC reports before enforcing a stricter policy.

### 2.6 Mailbox authentication fails

**Symptoms**
- Email clients cannot log in.
- Webmail or IMAP login fails.
- The server reports invalid credentials or authentication failure.

**Diagnosis**

Check Dovecot logs:

```bash
journalctl -u dovecot -n 100 --no-pager
```

For cPanel, inspect the relevant service logs and account configuration through WHM/cPanel.

**Resolution**

- Verify the full email address is used as the username where required.
- Check the mailbox password.
- Verify that the mailbox exists and is enabled.
- Confirm the IMAP server hostname and port.
- Check TLS configuration.
- Check whether the source IP has been blocked.

## 3. Useful Service and Log Commands

### Postfix-based deployment

```bash
systemctl status postfix
postqueue -p
postfix check
tail -f /var/log/mail.log
```

### cPanel/Exim deployment

```bash
systemctl status exim
exim -bp
exim -bpc
tail -f /var/log/exim_mainlog
```

### Dovecot

```bash
systemctl status dovecot
journalctl -u dovecot -n 100 --no-pager
```

## 4. Troubleshooting Checklist

- [ ] Domain MX record is correct.
- [ ] Mail hostname resolves correctly.
- [ ] SMTP service is running.
- [ ] Required network ports are reachable.
- [ ] Recipient mailbox exists.
- [ ] Sender authentication is configured.
- [ ] SPF authentication has been checked.
- [ ] DKIM authentication has been checked.
- [ ] DMARC alignment has been checked.
- [ ] Mail queue and logs have been reviewed.
- [ ] A real external test email has been delivered successfully.

## 5. Important Notes

A successful SMTP connection does not prove that a message was delivered to the recipient's inbox.

Likewise, a successful SMTP submission does not guarantee SPF, DKIM, or DMARC will pass.

Always inspect the final message headers and server logs before declaring email delivery successful.