
# DKIM Record

DKIM (DomainKeys Identified Mail) adds a cryptographic
signature to outgoing email.

Receiving mail servers can use the public key published
in DNS to verify the signature.

## Example DNS Record

| Field | Value |
|---|---|
| Type | TXT |
| Hostname | mail2026._domainkey.example.com |
| Selector | mail2026 |

## Example DNS Value

```text
v=DKIM1; k=rsa; p=YOUR_PUBLIC_DKIM_KEY
```

## Explanation

- v=DKIM1: DKIM version.
- k=rsa: Public-key algorithm.
- p=: Public key used for signature verification.

## Verification

```bash
dig TXT mail2026._domainkey.example.com
```

## Important

- Publish the public DKIM key only.
- Never publish the private DKIM key.
- The selector in DNS must match the selector used by the signing system.
- Verify that outgoing messages contain a valid DKIM-Signature header.
