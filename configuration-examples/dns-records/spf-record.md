
# SPF Record

SPF (Sender Policy Framework) identifies which servers
are authorized to send email for a domain.

## Example DNS Record

| Type | Hostname | Value |
|---|---|---|
| TXT | example.com | v=spf1 ip4:YOUR_SERVER_PUBLIC_IP -all |

## Record

```text
v=spf1 ip4:YOUR_SERVER_PUBLIC_IP -all
```

## Explanation

- v=spf1: Identifies the SPF version.
- ip4: Authorizes the specified IPv4 address.
- -all: Rejects other senders under the SPF policy.

## Verification

```bash
dig TXT example.com
```

## Important

Publish only one SPF record for a domain.

If other legitimate services send email for the domain,
include them in the same SPF policy.

Do not publish this example unchanged.
