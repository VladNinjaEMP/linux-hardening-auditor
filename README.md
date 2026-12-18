# 🛡️ Linux Server Hardening Auditor (Pure Bash)

A zero-dependency **Bash** security auditing tool that inspects Linux hosts for critical OS misconfigurations and generates a hardening compliance score.

## 🔍 Security Checks Performed
1. **Credential File Permissions:** Verifies `/etc/shadow` restricts unauthorized read access (`640`/`600`).
2. **Firewall Enforcement:** Checks if `UFW` (Uncomplicated Firewall) is active.
3. **SSH Attack Surface:** Audits `/etc/ssh/sshd_config` to ensure direct `root` login is disabled.
4. **Configuration Integrity:** Scans `/etc` for dangerous world-writable files.

## 🚀 Usage
```bash
chmod +x audit.sh
./audit.sh

[200~```text
EOF~
'''
