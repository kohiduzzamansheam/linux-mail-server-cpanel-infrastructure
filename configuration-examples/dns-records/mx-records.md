
# MX Records

MX records specify which mail server receives email
for a domain.

## Example DNS Record

| Type | Hostname | Priority | Destination |
|---|---|---:|---|
| MX | example.com | 10 | mail.example.com |

## DNS Syntax

```text
example.com.    MX    10    mail.example.com.
```

## Explanation

- example.com is the email domain.
- Priority 10 identifies the mail server preference.
- mail.example.com is the destination mail hostname.

## Important

The destination hostname must have a valid A or AAAA record.

The MX destination should not be a CNAME.

Verify the MX record using:

```bash
dig MX example.com
```
