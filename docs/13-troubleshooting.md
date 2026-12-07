# Mail Server and cPanel Troubleshooting

## 1. Introduction

Troubleshooting is an essential part of administering Linux mail infrastructure.

During this project, several areas required investigation, including:

- Linux service availability.
- DNS resolution.
- Mail routing.
- Email authentication.
- TLS certificates.
- cPanel and WHM access.
- Mailbox authentication.
- SMTP and IMAP connectivity.

This document provides a structured troubleshooting approach and useful commands.

## 2. Troubleshooting Methodology

Use a systematic approach instead of changing multiple configurations at once.

Recommended workflow:

1. Identify the problem.
2. Determine which service or component is affected.
3. Check service status.
4. Inspect logs.
5. Verify DNS and network connectivity.
6. Check configuration.
7. Apply one controlled change.
8. Repeat the relevant test.
9. Document the root cause and resolution.

```mermaid
flowchart TD
    Start["Issue Reported"]
    Identify["Identify Affected Component"]
    Service["Check Service Status"]
    Logs["Inspect Logs"]
    Network["Check DNS and Connectivity"]
    Config["Review Configuration"]
    Fix["Apply Controlled Fix"]
    Test["Retest"]
    Resolved{"Issue Resolved?"}
    Document["Document Resolution"]
    Repeat["Continue Investigation"]

    Start --> Identify
    Identify --> Service
    Service --> Logs
    Logs --> Network
    Network --> Config
    Config --> Fix
    Fix --> Test
    Test --> Resolved
    Resolved -->|"Yes"| Document
    Resolved -->|"No"| Repeat
    Repeat --> Logs
```

## 3. Service Availability Problems

### Symptoms

- Mail services are unavailable.
- Clients cannot connect.
- Service ports are not listening.
- Email delivery is interrupted.

### Check service status

For the cPanel mail environment:

```bash
sudo systemctl status exim
sudo systemctl status dovecot
```

For the original manual mail environment:

```bash
sudo systemctl status postfix
sudo systemctl status dovecot
sudo systemctl status rspamd
```

### Check service state

```bash
sudo systemctl is-active exim
sudo systemctl is-active dovecot
```

### Inspect system logs

```bash
sudo journalctl -xe
```

For a specific service:

```bash
sudo journalctl -u exim -n 100 --no-pager
sudo journalctl -u dovecot -n 100 --no-pager
```

Do not assume both mail architectures are active simultaneously. Check the service architecture currently deployed.

## 4. DNS Resolution Problems

### Symptoms

- Mail hostname does not resolve.
- Incoming email reaches an unexpected server.
- Email clients cannot find the mail server.
- Authentication records are missing.

### Check A records

```bash
dig A <mail-hostname>
```

### Check MX records

```bash
dig MX <mail-domain>
```

### Check SPF

```bash
dig TXT <mail-domain>
```

### Check DKIM

```bash
dig TXT <selector>._domainkey.<mail-domain>
```

### Check DMARC

```bash
dig TXT _dmarc.<mail-domain>
```

### Check reverse DNS

```bash
dig -x <server-public-ipv4>
```

### Troubleshooting steps

1. Check the record name.
2. Check the record type.
3. Verify the configured value.
4. Query multiple recursive resolvers.
5. Check authoritative DNS responses.
6. Review TTL and caching.
7. Contact the DNS or IP provider if the issue is outside the server's control.

## 5. SMTP Connectivity Problems

### Symptoms

- Email cannot be sent.
- SMTP connections time out.
- SMTP authentication fails.
- External mail servers reject messages.

### Check listening ports

```bash
sudo ss -lntp | grep -E ':(25|465|587)\b'
```

### Test SMTP connectivity

```bash
nc -vz <mail-hostname> 25
nc -vz <mail-hostname> 465
nc -vz <mail-hostname> 587
```

### Test SMTP TLS

Implicit TLS:

```bash
openssl s_client \
  -connect <mail-hostname>:465 \
  -servername <mail-hostname>
```

STARTTLS:

```bash
openssl s_client \
  -connect <mail-hostname>:587 \
  -starttls smtp \
  -servername <mail-hostname>
```

### Investigate

- Exim or Postfix service status.
- Firewall rules.
- Provider-level SMTP restrictions.
- DNS resolution.
- SMTP authentication.
- TLS certificate validity.
- Mail queue.
- Remote server rejection messages.

## 6. IMAP Connectivity Problems

### Symptoms

- Outlook cannot connect to the incoming server.
- Mailbox folders do not synchronize.
- IMAP authentication fails.
- Secure connection cannot be established.

### Check IMAP ports

```bash
sudo ss -lntp | grep -E ':(143|993)\b'
```

### Test IMAP connectivity

```bash
nc -vz <mail-hostname> 993
```

### Test IMAP TLS

```bash
openssl s_client \
  -connect <mail-hostname>:993 \
  -servername <mail-hostname>
```

### Investigate

- Dovecot service status.
- DNS resolution.
- Firewall rules.
- Mailbox username.
- Mailbox password.
- Certificate hostname.
- Authentication logs.

## 7. Mailbox Authentication Problems

### Symptoms

- Email client reports invalid credentials.
- IMAP login is rejected.
- SMTP authentication fails.

### Investigation

Confirm:

- The mailbox exists.
- The complete email address is used as the username.
- The correct mailbox password is supplied.
- The password has not been changed.
- The client is not using the cPanel account password accidentally.

### Inspect Dovecot logs

```bash
sudo journalctl -u dovecot -n 100 --no-pager
```

On systems configured to use a mail log file:

```bash
sudo tail -n 100 /var/log/mail.log
```

Do not share unredacted authentication logs publicly.

## 8. TLS Certificate Problems

### Symptoms

- Email client displays a security warning.
- Certificate hostname does not match.
- Certificate has expired.
- TLS negotiation fails.

### Inspect the IMAP certificate

```bash
echo | openssl s_client \
  -connect <mail-hostname>:993 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

### Inspect the SMTP certificate

```bash
echo | openssl s_client \
  -connect <mail-hostname>:465 \
  -servername <mail-hostname> 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
```

### Common causes

- Certificate does not cover the hostname.
- Incorrect certificate assigned to a service.
- Certificate expired.
- Certificate chain is incomplete.
- DNS points to a different server.
- The service has not loaded the updated certificate.

### Resolution approach

1. Identify the hostname used by the client.
2. Inspect the certificate presented by the service.
3. Confirm that the hostname is listed in the certificate SAN.
4. Check certificate validity and chain.
5. Use the appropriate certificate-management mechanism.
6. Retest IMAP and SMTP independently.

For cPanel, review AutoSSL and WHM's Service SSL Certificate management interface.

Never disable certificate validation as a permanent workaround.

## 9. SPF, DKIM and DMARC Problems

### Symptoms

- Messages are marked as spam.
- Authentication results show failures.
- Receiving providers reject messages.
- DKIM signatures cannot be validated.

### Investigation

Check SPF:

```bash
dig TXT <mail-domain>
```

Check DKIM:

```bash
dig TXT <selector>._domainkey.<mail-domain>
```

Check DMARC:

```bash
dig TXT _dmarc.<mail-domain>
```

Then inspect the received message headers.

Review:

```text
Authentication-Results:
```

Investigate SPF, DKIM and DMARC individually.

Do not assume that a DNS record being present means the corresponding authentication mechanism is working.

## 10. Exim Mail Queue Problems

When using the cPanel mail environment, Exim provides mail queue management.

Inspect the queue:

```bash
exim -bp
```

Display a queue summary:

```bash
exim -bpc
```

Review the Exim main log:

```bash
sudo tail -n 100 /var/log/exim_mainlog
```

Investigate:

- Delivery deferrals.
- Remote server rejection.
- DNS lookup failures.
- Authentication or routing problems.
- Resource limitations.

Do not delete queued messages without understanding why they are queued.

## 11. cPanel and WHM Access Problems

### Symptoms

- WHM login fails.
- cPanel login fails.
- Browser cannot connect.
- Login credentials are rejected.

### Check the cPanel service

```bash
sudo systemctl status cpanel
```

### Check management ports

```bash
sudo ss -lntp | grep -E ':(2083|2087)\b'
```

### Important credential distinction

| Login | Username | Password |
|---|---|---|
| WHM | Administrator account, commonly `root` | Server root password |
| cPanel | Hosting account username | cPanel account password |
| Email | Full mailbox email address | Mailbox password |

A mailbox password cannot be used as a cPanel password unless they happen to be identical.

For account login issues, check the account details in WHM before resetting credentials.

## 12. Resource and Storage Problems

### Symptoms

- Mail delivery slows down.
- Mailbox creation fails.
- Services become unstable.
- Disk space becomes unavailable.

### Check disk usage

```bash
df -h
```

### Check memory

```bash
free -h
```

### Check CPU and processes

```bash
top
```

### Check inode usage

```bash
df -i
```

### Investigate

- Mailbox storage growth.
- Log file growth.
- Backup storage.
- Mail queue size.
- Available disk space.
- Memory and CPU pressure.

Do not delete mail data or logs without first determining whether they are required for troubleshooting or recovery.

## 13. Useful Diagnostic Commands

| Purpose | Command |
|---|---|
| Check active services | `systemctl --type=service --state=running` |
| Check Exim | `systemctl status exim` |
| Check Dovecot | `systemctl status dovecot` |
| Check Postfix | `systemctl status postfix` |
| Check Rspamd | `systemctl status rspamd` |
| Check listening ports | `ss -lntp` |
| Check DNS A record | `dig A <mail-hostname>` |
| Check DNS MX record | `dig MX <mail-domain>` |
| Check DNS TXT record | `dig TXT <mail-domain>` |
| Check reverse DNS | `dig -x <server-public-ipv4>` |
| Inspect TLS | `openssl s_client` |
| Inspect disk usage | `df -h` |
| Inspect memory | `free -h` |
| Inspect system logs | `journalctl -xe` |
| Inspect Exim queue | `exim -bp` |

## 14. Troubleshooting Documentation Template

Use the following structure when recording a new problem:

### Issue title

Short description of the problem.

### Environment

- Operating system:
- Service:
- Software version:
- Project phase:

### Symptoms

Describe what happened and what the user observed.

### Initial investigation

Record the commands and checks performed.

### Root cause

Explain the actual cause if identified.

### Resolution

Record the changes made.

### Verification

Explain how the fix was tested.

### Lessons learned

Document what could prevent the same issue in the future.

## 15. Security Considerations

During troubleshooting:

- Never paste passwords into public issue trackers.
- Redact email addresses and public IP addresses from screenshots where appropriate.
- Never upload private keys.
- Avoid sharing unredacted logs.
- Do not disable TLS validation to bypass certificate problems.
- Back up configuration before modifying it.
- Prefer controlled changes over multiple simultaneous modifications.
- Verify the impact of service restarts.

