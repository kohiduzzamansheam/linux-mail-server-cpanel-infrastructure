# Email Authentication: SPF, DKIM and DMARC

## 1. Introduction

Email authentication helps receiving mail systems evaluate whether a message is authorized and whether its sender information can be trusted.

This project explored three important email authentication mechanisms:

- SPF (Sender Policy Framework).
- DKIM (DomainKeys Identified Mail).
- DMARC (Domain-based Message Authentication, Reporting and Conformance).

These mechanisms work together but perform different functions.

## 2. Objectives

The objectives were to:

- Understand email authentication.
- Configure and publish SPF information.
- Configure DKIM signing and DNS publication.
- Publish a DMARC policy.
- Verify authentication results.
- Investigate authentication failures.

## 3. SPF — Sender Policy Framework

SPF allows a domain owner to specify which mail servers are authorized to send email on behalf of the domain.

Receiving mail systems can query the sender domain's SPF record and evaluate whether the sending server is authorized.

### Example SPF record

```text
v=spf1 ip4:<authorized-ipv4> -all
```

This is an illustrative example only. The actual SPF record must include every legitimate sending source for the domain.

### SPF mechanisms

| Mechanism | Purpose |
|---|---|
| `ip4` | Authorizes an IPv4 address or range |
| `ip6` | Authorizes an IPv6 address or range |
| `a` | Uses the domain's A/AAAA records |
| `mx` | Uses the domain's MX hosts |
| `include` | References another domain's SPF policy |
| `all` | Matches all remaining sources |

### SPF verification

```bash
dig TXT <mail-domain>
```

Review the returned TXT records and identify the SPF policy.

SPF authentication should also be checked in the receiving email provider's message headers.

## 4. DKIM — DomainKeys Identified Mail

DKIM adds a cryptographic signature to outgoing messages.

The receiving mail server retrieves the corresponding public key from DNS and uses it to verify the signature.

### DKIM components

| Component | Function |
|---|---|
| Private key | Generates the message signature |
| Public key | Published in DNS |
| Selector | Identifies the key |
| DKIM signature | Added to the message headers |

### DKIM workflow

```mermaid
flowchart TD
    Sender["Outgoing Mail"]
    Signing["Mail Server DKIM Signing"]
    PrivateKey["Private Key"]
    Message["Signed Message"]
    Receiver["Receiving Mail Server"]
    DNS["DKIM DNS Lookup"]
    PublicKey["Public Key"]
    Verify["Signature Verification"]

    Sender --> Signing
    PrivateKey --> Signing
    Signing --> Message
    Message --> Receiver
    Receiver --> DNS
    DNS --> PublicKey
    PublicKey --> Verify
```

### DKIM DNS record

A DKIM record is generally published under:

```text
<selector>._domainkey.<mail-domain>
```

Illustrative TXT value:

```text
v=DKIM1; k=rsa; p=<public-key>
```

The public key must match the private key used by the mail server.

### DKIM verification

Query the DNS record:

```bash
dig TXT <selector>._domainkey.<mail-domain>
```

Then inspect a received message's headers for:

```text
DKIM-Signature:
```

and the authentication results added by the receiving mail provider.

## 5. DMARC — Domain-based Message Authentication, Reporting and Conformance

DMARC builds on SPF and DKIM.

It allows a domain owner to publish a policy that tells receiving systems how to handle messages that fail DMARC evaluation.

DMARC also supports reporting.

### DMARC policy options

| Policy | Meaning |
|---|---|
| `none` | Monitor authentication results without requesting quarantine or rejection |
| `quarantine` | Request suspicious messages be treated as suspicious |
| `reject` | Request rejection of messages failing DMARC |

### Example DMARC record

```text
v=DMARC1; p=none; rua=mailto:<report-address>
```

This is an illustrative monitoring policy. The reporting address must be a valid address configured to receive reports.

### DMARC DNS location

```text
_dmarc.<mail-domain>
```

### DMARC verification

```bash
dig TXT _dmarc.<mail-domain>
```

Review the policy and confirm that the DNS response contains the expected record.

## 6. SPF, DKIM and DMARC Comparison

| Mechanism | Main purpose | Validation method |
|---|---|---|
| SPF | Checks whether the sending source is authorized | SPF DNS policy evaluation |
| DKIM | Verifies a cryptographic message signature | Public-key signature validation |
| DMARC | Applies alignment and policy evaluation using SPF and/or DKIM | DMARC evaluation |

DMARC requires alignment between the visible From domain and an authenticated SPF or DKIM identity.

A message can pass SPF or DKIM individually and still fail DMARC if the required alignment is not satisfied.

## 7. Authentication Testing

A practical testing process:

1. Send a message from the configured mail server to an external mailbox.
2. Open the received message.
3. Locate the full message headers.
4. Find the `Authentication-Results` header.
5. Review SPF, DKIM and DMARC results.
6. Investigate any failures.

Example of an illustrative authentication result:

```text
Authentication-Results:
    spf=pass;
    dkim=pass;
    dmarc=pass
```

Actual results depend on the sending configuration, DNS records, and receiving provider.

## 8. Project Verification Notes

During the original manual mail-server phase, SPF and DKIM were successfully reported as passing by an external receiving provider during testing.

DMARC was configured with a monitoring policy, but DNS visibility was inconsistent during troubleshooting.

After the transition to cPanel, the active sending configuration changed. Authentication results must therefore be tested again against messages sent through the current Exim-based environment.

Do not assume that an earlier SPF or DKIM pass proves that the current cPanel environment is correctly authenticated.

## 9. Common Authentication Problems

### SPF failure

Possible causes:

- Sending IP is not authorized.
- Incorrect SPF syntax.
- Multiple SPF records.
- An included service is not configured correctly.
- SPF DNS lookup limits are exceeded.

Check:

```bash
dig TXT <mail-domain>
```

### DKIM failure

Possible causes:

- Incorrect selector.
- Missing public key.
- Public/private key mismatch.
- Message modified after signing.
- Signing is not enabled in the active mail system.

Check:

```bash
dig TXT <selector>._domainkey.<mail-domain>
```

### DMARC failure

Possible causes:

- SPF and DKIM both fail.
- SPF or DKIM passes without alignment.
- Incorrect DMARC DNS record.
- Missing or invalid policy information.

Check:

```bash
dig TXT _dmarc.<mail-domain>
```

## 10. Security Recommendations

- Keep DKIM private keys outside the Git repository.
- Do not publish mailbox passwords or authentication credentials.
- Avoid strict DMARC enforcement before confirming legitimate sending sources.
- Review aggregate reports where available.
- Re-test authentication after changing mail servers or outbound routes.
- Keep SPF records within the DNS provider's supported limits.

## 11. Verification Checklist

| Check | Evidence |
|---|---|
| SPF record published | DNS TXT response |
| SPF result | Received message headers |
| DKIM public key published | DNS TXT response |
| DKIM signature present | Received message headers |
| DKIM result | Received message headers |
| DMARC record published | DNS TXT response |
| DMARC result | Received message headers |

