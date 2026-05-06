# 🔍 Bash Network Reconnaissance Tool

> **Category:** Offensive Security / Recon Automation  
> **Language:** Bash  
> **Tools:** Nmap, Whois, Dig, Curl  
> **Skills:** Shell scripting, network reconnaissance, DNS enumeration, log analysis, MITRE ATT&CK mapping

---

## Overview

A modular Bash recon script that automates common network reconnaissance tasks used in authorized penetration testing and security assessments. Built to demonstrate practical Bash scripting skills applied to real cybersecurity workflows.

---

## Features

| Module | What it does |
|--------|-------------|
| 🔍 Port Scan | Nmap service detection, flags high-risk ports (FTP, Telnet, SMB, RDP, VNC) |
| 🌐 WHOIS Lookup | Extracts registrar, creation date, name servers, country |
| 🗂 DNS Enumeration | A, MX, NS, TXT records + zone transfer attempt (AXFR) |
| 📍 IP Geolocation | Country, ISP, city via ip-api.com |
| 🚨 Suspicious IP Extractor | Parses auth logs, flags IPs with 5+ failed logins (MITRE T1110) |

---

## Usage

```bash
# Make executable
chmod +x recon.sh

# Run all modules against a target
./recon.sh 192.168.1.1 -a

# Run specific modules
./recon.sh example.com -w -d

# Save output to report file
./recon.sh 10.0.0.1 -a -o report.txt

# Port scan only
./recon.sh 192.168.1.1 -p
```

---

## Options

| Flag | Module |
|------|--------|
| `-p` | Port scan |
| `-w` | WHOIS lookup |
| `-d` | DNS enumeration |
| `-i` | IP geolocation |
| `-a` | Run all modules |
| `-o <file>` | Save output to file |

---

## Sample Output

```
[+] PORT SCAN — 192.168.1.1
─────────────────────────────────────────
[*] Running Nmap quick scan (top 1000 ports)...
[✓] Open ports found:
    → 22/tcp  open  ssh     OpenSSH 7.4
    → 80/tcp  open  http    Apache 2.4.6
    → 445/tcp open  SMB

[⚠]  Port 445 (SMB) is OPEN — high risk service detected

[+] SUSPICIOUS IP EXTRACTOR — Auth Log Analysis
─────────────────────────────────────────
[⚠]  192.168.1.105 — 47 failed login attempts (MITRE T1110: Brute Force)
[⚠]  10.0.0.22 — 13 failed login attempts (MITRE T1110: Brute Force)
```

---

## MITRE ATT&CK Mapping

| Technique | ID | Module |
|-----------|-----|--------|
| Network Service Scanning | T1046 | Port Scan |
| Brute Force Detection | T1110 | IP Extractor |
| DNS enumeration / Zone Transfer | T1590.002 | DNS Module |

---

## Requirements

```bash
sudo apt install nmap whois dnsutils curl
```

---

## Legal Notice

> ⚠️ This tool is for **educational purposes and authorized testing only**. Never run against systems you do not own or have explicit written permission to test. Unauthorized scanning is illegal.

---

*Mohamed Hishamudeen | Diploma in Digital Forensics & Countermeasures — PSB Academy Singapore*
