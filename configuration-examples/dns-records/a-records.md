
# A Records

A records map hostnames to IPv4 addresses.

## Example DNS Records

| Type | Hostname | Value |
|---|---|---|
| A | mail.example.com | YOUR_SERVER_PUBLIC_IP |
| A | cp1.example.com | YOUR_SERVER_PUBLIC_IP |

## Explanation

### mail.example.com

Points the mail hostname to the mail server's public IPv4 address.

### cp1.example.com

Points the cPanel server hostname to the server's public IPv4 address.

## Example

```text
mail.example.com    A    YOUR_SERVER_PUBLIC_IP
cp1.example.com     A    YOUR_SERVER_PUBLIC_IP
```

## Important

- Use the actual public IPv4 address of the server.
- Create an AAAA record only if the server has working IPv6 connectivity.
- Ensure the mail hostname resolves correctly.
- Ensure the server hostname matches the intended cPanel hostname.
