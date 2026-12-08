
# DMARC Record

DMARC (Domain-based Message Authentication, Reporting
and Conformance) builds on SPF and DKIM.

It tells receiving mail servers how to handle messages
that fail DMARC authentication and alignment.

## Example DNS Record

| Field | Value |
|---|---|
| Type | TXT |
| Hostname | _dmarc.example.com |

## Example DNS Value

```text
v=DMARC1; p=none; rua=mailto:dmarc@example.com
```

## Explanation

- v=DMARC1: Identifies the DMARC version.
- p=none: Monitor authentication results without requesting rejection.
- rua=: Specifies an address for aggregate reports.

## Available Policies

| Policy | Meaning |
|---|---|
| none | Monitoring only |
| quarantine | Request suspicious messages be quarantined |
| reject | Request failing messages be rejected |

## Verification

```bash
dig TXT _dmarc.example.com
```

## Important

Start with a monitoring policy and review authentication
reports before moving to quarantine or reject.

The reporting mailbox should exist and be monitored.
