# DNS Configuration

## 1. Introduction

DNS (Domain Name System) is a fundamental component of email infrastructure.

A mail server depends on DNS to identify service endpoints, locate recipient mail servers, and publish email authentication information.

This document describes the DNS concepts and record types used during the mail-server project.

## 2. Objectives

The objectives of this phase were to:

- Understand DNS records required for email hosting.
- Configure hostname resolution.
- Configure mail-routing records.
- Understand SPF, DKIM, and DMARC DNS records.
- Investigate DNS propagation and resolution problems.
- Verify DNS responses using command-line tools.

## 3. DNS Architecture

The DNS provider manages the public DNS zone.

Mail clients and external mail servers use DNS queries to discover the appropriate service endpoints.

```mermaid
flowchart TD
    Internet["Internet"]
    Resolver["Recursive DNS Resolver"]
    Zone["Authoritative DNS Zone"]
    A["A Record"]
    MX["MX Record"]
    SPF["SPF TXT Record"]
    DKIM["DKIM TXT Record"]
    DMARC["DMARC TXT Record"]
    MailServer["Mail Server"]

    Internet --> Resolver
    Resolver --> Zone

    Zone --> A
    Zone --> MX
    Zone --> SPF
    Zone --> DKIM
    Zone --> DMARC

    A --> MailServer
    MX --> MailServer
```

## 4. Important DNS Record Types

### 4.1 A Record

An A record maps a hostname to an IPv4 address.

Example:

```text
mail-host    A    <server-public-ipv4>
```

Purpose:

- Allows clients to resolve a mail-server hostname.
- Allows other mail servers to resolve the destination host.
- Supports service connectivity.

### 4.2 MX Record

An MX record identifies the mail server responsible for receiving email for a domain.

Example:

```text
<mail-domain>    MX    10    <mail-hostname>
```

The priority value determines the preference when multiple MX records exist. A lower number represents a higher priority.

### 4.3 TXT Record

TXT records store text-based information.

They are commonly used for:

- SPF.
- DKIM.
- DMARC.
- Domain ownership verification.

### 4.4 PTR Record

A PTR record provides reverse DNS resolution.

It maps an IP address back to a hostname.

Reverse DNS is particularly important for email infrastructure because receiving mail systems may examine the sending server's reverse DNS information.

PTR records are generally managed by the organization controlling the IP address allocation, such as the VPS provider.

### 4.5 CNAME Record

A CNAME record creates an alias that points to another hostname.

Example:

```text
mail-alias    CNAME    <canonical-hostname>
```

A CNAME should not be used carelessly at a hostname that also needs other record types. Follow the DNS provider's restrictions and the relevant DNS standards.

## 5. DNS Records Used in the Project

The following table describes the record types relevant to this implementation.

| Record | Purpose |
|---|---|
| A | Resolves service hostnames to IPv4 |
| MX | Directs incoming email |
| SPF TXT | Identifies authorized sending sources |
| DKIM TXT | Publishes the public signing key |
| DMARC TXT | Defines email authentication policy |
| PTR | Supports reverse DNS resolution |

Actual record values are intentionally omitted from this public documentation.

## 6. DNS Configuration Workflow

A typical DNS configuration workflow is:

1. Identify the mail-server hostname.
2. Configure the corresponding A record.
3. Configure the MX record for the receiving domain.
4. Publish the SPF record.
5. Publish the DKIM public key.
6. Publish the DMARC policy.
7. Configure reverse DNS through the IP provider.
8. Verify each record using DNS query tools.

Before changing DNS records, record the existing values so that changes can be reversed if necessary.

## 7. DNS Verification

The `dig` command is useful for querying DNS records.

### Check an A record

```bash
dig A <mail-hostname>
```

### Check an MX record

```bash
dig MX <mail-domain>
```

### Check a TXT record

```bash
dig TXT <mail-domain>
```

### Check a DKIM record

```bash
dig TXT <selector>._domainkey.<mail-domain>
```

### Check a DMARC record

```bash
dig TXT _dmarc.<mail-domain>
```

### Check reverse DNS

```bash
dig -x <server-public-ipv4>
```

### Query a specific resolver

For example, query Cloudflare DNS:

```bash
dig A <mail-hostname> @1.1.1.1
```

Query Google Public DNS:

```bash
dig MX <mail-domain> @8.8.8.8
```

Different recursive resolvers may temporarily return different results because of caching and propagation.

## 8. DNS Propagation

DNS changes are not necessarily visible everywhere immediately.

The time required for updated records to appear depends on:

- Record TTL.
- Resolver caching.
- Previous DNS responses.
- Authoritative DNS server configuration.
- Provider-side update delays.

A successful response from one resolver does not guarantee that every resolver has updated.

For troubleshooting, compare responses from more than one resolver and query the authoritative nameservers when necessary.

## 9. Common DNS Problems

### Incorrect A record

Symptoms:

- Hostname resolves to an unexpected address.
- Clients connect to the wrong server.
- TLS validation may fail if the hostname reaches another endpoint.

Investigation:

```bash
dig A <mail-hostname>
```

### Incorrect MX record

Symptoms:

- Incoming messages reach an unexpected server.
- Mail delivery fails.
- Messages are routed to an old mail server.

Investigation:

```bash
dig MX <mail-domain>
```

### Missing DKIM record

Symptoms:

- Receiving mail providers report DKIM failure.
- The DKIM public key cannot be retrieved.

Investigation:

```bash
dig TXT <selector>._domainkey.<mail-domain>
```

### Missing or incorrect DMARC record

Symptoms:

- DMARC authentication fails.
- Reporting and policy evaluation do not work as expected.

Investigation:

```bash
dig TXT _dmarc.<mail-domain>
```

### Reverse DNS mismatch

Symptoms:

- Receiving mail servers report reputation or reverse DNS problems.
- Outbound delivery may be affected.

Investigation:

```bash
dig -x <server-public-ipv4>
```

If the PTR record is incorrect, contact the IP address provider.

## 10. Security Considerations

- Do not publish private keys in DNS.
- Publish only the DKIM public key.
- Avoid multiple conflicting SPF records for the same domain.
- Review SPF mechanisms before adding new sending services.
- Start with a suitable DMARC policy and increase enforcement only after reviewing legitimate mail sources.
- Keep DNS access credentials private.
- Document changes before modifying production DNS.

## 11. Verification Checklist

| Task | Verification |
|---|---|
| A record | `dig A <mail-hostname>` |
| MX record | `dig MX <mail-domain>` |
| SPF | `dig TXT <mail-domain>` |
| DKIM | `dig TXT <selector>._domainkey.<mail-domain>` |
| DMARC | `dig TXT _dmarc.<mail-domain>` |
| PTR | `dig -x <server-public-ipv4>` |
| Resolver comparison | Query multiple DNS resolvers |

## 12. Conclusion

DNS configuration is essential for reliable email hosting.

This phase demonstrates how host resolution, mail routing, reverse DNS, and email authentication records work together.

The command-line verification process also provides a repeatable method for investigating DNS-related mail problems.