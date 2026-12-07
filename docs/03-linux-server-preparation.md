# Linux Server Preparation

## 1. Introduction

Before installing mail-server software or a hosting control panel, the underlying Linux server must be prepared and verified.

This document describes the initial preparation of the Ubuntu Server environment used in this project.

The preparation process includes:

- Connecting to the VPS.
- Inspecting system resources.
- Verifying the operating system.
- Checking storage and memory.
- Inspecting network interfaces.
- Updating installed packages.
- Verifying hostname configuration.
- Checking running services and listening ports.
- Preparing for installation and backup.

## 2. Initial Server Access

The VPS was accessed remotely using SSH.

From a local terminal:

```bash
ssh root@<server-hostname-or-ip>
```

Replace the placeholder with the connection information supplied by the hosting provider.

### Why SSH?

SSH provides an encrypted connection for remote administration.

It allows administrators to:

- Execute commands remotely.
- Manage services.
- Edit configuration files.
- Install software.
- Inspect logs.
- Troubleshoot networking problems.

For routine administration, a non-root administrative account with appropriate privileges is generally preferable.

## 3. Operating System Verification

The first step was identifying the installed operating system.

```bash
cat /etc/os-release
```

Additional system information:

```bash
hostnamectl
```

Check the kernel:

```bash
uname -r
```

Check system architecture:

```bash
uname -m
```

Expected architecture for this project:

```text
x86_64
```

### Why is this important?

Operating system and kernel information help determine:

- Software compatibility.
- Package availability.
- Service management behavior.
- System architecture.
- Installation requirements.

## 4. CPU and Memory Inspection

### CPU Information

```bash
lscpu
```

This command displays:

- CPU architecture.
- Number of logical processors.
- CPU model.
- Virtualization information.
- CPU capabilities.

### Memory Information

```bash
free -h
```

The output displays:

- Total memory.
- Used memory.
- Available memory.
- Swap usage.

### Process and Resource Monitoring

```bash
top
```

Alternatively:

```bash
htop
```

`htop` may need to be installed first.

### Why is resource inspection important?

Mail servers and hosting control panels consume system resources.

Resource inspection helps administrators understand whether the VPS has enough capacity for:

- Mail transport services.
- IMAP connections.
- Spam filtering.
- Database and background services.
- Hosting control panel processes.

## 5. Disk and Storage Inspection

Check available block devices:

```bash
lsblk
```

Check filesystem usage:

```bash
df -h
```

Check disk usage by directory:

```bash
du -sh /var/* 2>/dev/null
```

Inspect mounted filesystems:

```bash
findmnt
```

### Why is storage inspection important?

Mail infrastructure can consume significant storage because email messages and attachments accumulate over time.

Storage monitoring is important for:

- Mailbox capacity.
- Log retention.
- Application installation.
- Backups.
- Temporary files.
- Operating system updates.

A full filesystem can interrupt mail delivery and cause other services to fail.

## 6. Network Interface Inspection

Identify network interfaces:

```bash
ip link show
```

Inspect assigned addresses:

```bash
ip addr show
```

Display routing information:

```bash
ip route
```

Inspect the resolver configuration:

```bash
cat /etc/resolv.conf
```

Test basic network connectivity:

```bash
ping -c 4 1.1.1.1
```

Test DNS resolution:

```bash
getent hosts example.com
```

### Why is this important?

Network verification helps identify:

- Missing network interfaces.
- Incorrect IP configuration.
- Routing problems.
- DNS resolution problems.
- Connectivity issues.

## 7. Hostname Configuration

A server hostname provides a stable identity for system administration and service configuration.

Check the current hostname:

```bash
hostnamectl --static
```

Inspect hostname information:

```bash
hostnamectl
```

The project uses a dedicated server hostname for its cPanel environment.

The hostname should be configured before installing a hosting control panel and should remain consistent with the relevant DNS and TLS configuration.

**Important:** Do not change the established hostname casually after cPanel installation. A hostname change can affect service configuration, certificates, and mail-related settings.

## 8. Package Management and System Updates

Update the package index:

```bash
apt update
```

Upgrade installed packages:

```bash
apt upgrade
```

Remove unnecessary packages:

```bash
apt autoremove
```

Check available package updates:

```bash
apt list --upgradable
```

### Why update the system?

System updates provide:

- Security fixes.
- Bug fixes.
- Updated package versions.
- Improved compatibility.
- Stability improvements.

Before major updates, take appropriate backups and understand whether service restarts are required.

## 9. Service Management with systemd

Ubuntu uses systemd to manage services.

Check the status of a service:

```bash
systemctl status ssh
```

Check whether a service is active:

```bash
systemctl is-active ssh
```

Start a service:

```bash
systemctl start ssh
```

Stop a service:

```bash
systemctl stop ssh
```

Restart a service:

```bash
systemctl restart ssh
```

Enable a service at boot:

```bash
systemctl enable ssh
```

List running services:

```bash
systemctl list-units --type=service --state=running
```

### Why systemd?

Systemd provides a consistent way to:

- Start and stop services.
- Check service health.
- Configure automatic startup.
- Inspect service failures.
- Review service logs.

## 10. Listening Ports and Network Services

Inspect listening TCP and UDP sockets:

```bash
ss -tulpn
```

Inspect listening TCP sockets:

```bash
ss -lntp
```

Inspect a specific port:

```bash
ss -lntp | grep ':22'
```

### Why is this important?

Listening-port inspection helps identify:

- Services accepting connections.
- Unexpected open ports.
- Port conflicts.
- Services that are not listening as expected.

During the mail-server phase, this is particularly useful for checking SMTP, IMAP, and POP3 services.

## 11. Firewall Inspection

Check UFW status:

```bash
ufw status verbose
```

If UFW is enabled, inspect the configured rules before making changes.

For a mail and hosting environment, required firewall rules depend on which services are enabled.

Do not enable a restrictive firewall configuration without first confirming that SSH and the necessary management and mail ports remain accessible.

## 12. Log Inspection

System logs provide information about service activity and failures.

View recent system logs:

```bash
journalctl -n 50
```

Follow logs in real time:

```bash
journalctl -f
```

Inspect SSH service logs:

```bash
journalctl -u ssh -n 50
```

Show logs from the current boot:

```bash
journalctl -b
```

### Why log inspection matters

Logs are essential for troubleshooting:

- Authentication failures.
- Service startup problems.
- Network errors.
- Package installation failures.
- Mail delivery problems.

## 13. Backup Preparation

Before major infrastructure changes, create a backup of important configuration and data.

The original mail-server implementation was backed up before the transition to cPanel.

Important backup targets may include:

- Mailbox data.
- Mail-server configuration.
- DNS record documentation.
- TLS configuration and certificate metadata.
- Custom scripts.
- Relevant system configuration.

Sensitive files, including private keys and credentials, must be stored securely and must never be committed to a public GitHub repository.

Example: create a protected backup directory.

```bash
mkdir -p /root/server-backups
chmod 700 /root/server-backups
```

The backup directory should be stored on suitable storage and copied to an independent backup location.

## 14. Pre-Installation Verification Checklist

Before installing mail-server components, verify the following:

- [ ] SSH access works.
- [ ] Operating system version is confirmed.
- [ ] CPU architecture is confirmed.
- [ ] Memory availability is checked.
- [ ] Disk capacity is checked.
- [ ] Network interfaces are operational.
- [ ] Default route is present.
- [ ] DNS resolution works.
- [ ] Hostname is configured.
- [ ] Package lists are updated.
- [ ] Existing services are inspected.
- [ ] Listening ports are reviewed.
- [ ] Firewall status is understood.
- [ ] Important data is backed up.

## 15. Conclusion

Preparing the Linux server is an essential step before deploying infrastructure services.

This stage establishes a baseline understanding of the server's operating system, hardware resources, storage, networking, service management, and security configuration.

These checks also provide useful diagnostic information when troubleshooting later installation and configuration problems.