#!/bin/bash

# ============================================================
#  recon.sh — Bash Network Reconnaissance Script
#  Author : Mohamed Hishamudeen
#  Purpose: Automate basic network recon tasks for authorized
#           penetration testing and security assessments
#  Legal  : For authorized testing only. Never run against
#           systems you do not own or have permission to test.
# ============================================================

# ── COLOURS ──────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Colour

# ── BANNER ───────────────────────────────────────────────────
banner() {
  echo -e "${CYAN}"
  echo "  ██████╗ ███████╗ ██████╗ ██████╗ ███╗   ██╗"
  echo "  ██╔══██╗██╔════╝██╔════╝██╔═══██╗████╗  ██║"
  echo "  ██████╔╝█████╗  ██║     ██║   ██║██╔██╗ ██║"
  echo "  ██╔══██╗██╔══╝  ██║     ██║   ██║██║╚██╗██║"
  echo "  ██║  ██║███████╗╚██████╗╚██████╔╝██║ ╚████║"
  echo "  ╚═╝  ╚═╝╚══════╝ ╚═════╝ ╚═════╝ ╚═╝  ╚═══╝"
  echo -e "${NC}"
  echo -e "${BOLD}  Bash Network Reconnaissance Tool${NC}"
  echo -e "  Mohamed Hishamudeen | Educational Use Only"
  echo -e "  ─────────────────────────────────────────\n"
}

# ── USAGE ────────────────────────────────────────────────────
usage() {
  echo -e "${BOLD}Usage:${NC}"
  echo "  ./recon.sh <target> [options]"
  echo ""
  echo -e "${BOLD}Options:${NC}"
  echo "  -p    Port scan (Nmap quick scan)"
  echo "  -w    WHOIS lookup"
  echo "  -d    DNS enumeration"
  echo "  -i    IP geolocation"
  echo "  -a    Run all modules (port, whois, dns, geo)"
  echo "  -o    Save output to file (e.g. -o report.txt)"
  echo ""
  echo -e "${BOLD}Examples:${NC}"
  echo "  ./recon.sh 192.168.1.1 -a"
  echo "  ./recon.sh example.com -w -d"
  echo "  ./recon.sh 10.0.0.1 -p -o results.txt"
  exit 1
}

# ── DEPENDENCY CHECK ─────────────────────────────────────────
check_deps() {
  local deps=("nmap" "whois" "dig" "curl")
  local missing=()
  for dep in "${deps[@]}"; do
    if ! command -v "$dep" &>/dev/null; then
      missing+=("$dep")
    fi
  done
  if [ ${#missing[@]} -gt 0 ]; then
    echo -e "${RED}[!] Missing dependencies: ${missing[*]}${NC}"
    echo -e "${YELLOW}[*] Install with: sudo apt install ${missing[*]}${NC}"
    exit 1
  fi
}

# ── LOGGING SETUP ────────────────────────────────────────────
OUTPUT_FILE=""
log() {
  echo -e "$1"
  if [ -n "$OUTPUT_FILE" ]; then
    echo -e "$1" | sed 's/\x1B\[[0-9;]*m//g' >> "$OUTPUT_FILE"
  fi
}

# ── VALIDATE TARGET ──────────────────────────────────────────
validate_target() {
  if [ -z "$TARGET" ]; then
    echo -e "${RED}[!] No target specified.${NC}"
    usage
  fi
  # Remove any leading/trailing spaces and reject dangerous characters
  TARGET=$(echo "$TARGET" | xargs)
  if [[ "$TARGET" =~ [;&|`\$] ]]; then
    echo -e "${RED}[!] Invalid target: contains shell metacharacters.${NC}"
    exit 1
  fi
}

# ── MODULE 1: PORT SCAN ──────────────────────────────────────
run_port_scan() {
  log "\n${CYAN}${BOLD}[+] PORT SCAN — $TARGET${NC}"
  log "─────────────────────────────────────────"
  log "${YELLOW}[*] Running Nmap quick scan (top 1000 ports)...${NC}"

  # Use -Pn to treat host as online (avoid ICMP block) and -T4 for speed
  local result
  result=$(nmap -sV --open -T4 -Pn "$TARGET" 2>/dev/null)

  if echo "$result" | grep -q "open"; then
    log "${GREEN}[✓] Open ports found:${NC}"
    echo "$result" | grep "open" | while read -r line; do
      log "    ${GREEN}→ $line${NC}"
    done
  else
    log "${RED}[!] No open ports found or host is down.${NC}"
  fi

  # Flag risky ports
  log "\n${YELLOW}[*] Checking for high-risk services...${NC}"
  local risky_ports=("21:FTP" "23:Telnet" "445:SMB" "3389:RDP" "5900:VNC")
  for entry in "${risky_ports[@]}"; do
    port="${entry%%:*}"
    service="${entry##*:}"
    if echo "$result" | grep -q "^$port/"; then
      log "  ${RED}[⚠]  Port $port ($service) is OPEN — high risk service detected${NC}"
    fi
  done
}

# ── MODULE 2: WHOIS LOOKUP ───────────────────────────────────
run_whois() {
  log "\n${CYAN}${BOLD}[+] WHOIS LOOKUP — $TARGET${NC}"
  log "─────────────────────────────────────────"
  log "${YELLOW}[*] Querying WHOIS records...${NC}"

  local result
  result=$(whois "$TARGET" 2>/dev/null)

  # Extract key fields (common patterns, may vary by TLD)
  local fields=("Registrar:" "Registrant" "Creation Date:" "Updated Date:" "Expiry Date:" "Name Server:" "Country:")
  for field in "${fields[@]}"; do
    local value
    value=$(echo "$result" | grep -i "$field" | head -1)
    if [ -n "$value" ]; then
      log "  ${GREEN}→ $value${NC}"
    fi
  done

  log "\n${YELLOW}[*] Full WHOIS output saved if -o flag used.${NC}"
  if [ -n "$OUTPUT_FILE" ]; then
    echo "$result" >> "$OUTPUT_FILE"
  fi
}

# ── MODULE 3: DNS ENUMERATION ────────────────────────────────
run_dns() {
  log "\n${CYAN}${BOLD}[+] DNS ENUMERATION — $TARGET${NC}"
  log "─────────────────────────────────────────"

  log "${YELLOW}[*] A Record (IPv4):${NC}"
  dig +short A "$TARGET" | while read -r line; do
    log "  ${GREEN}→ $line${NC}"
  done

  log "${YELLOW}[*] MX Records (Mail servers):${NC}"
  dig +short MX "$TARGET" | while read -r line; do
    log "  ${GREEN}→ $line${NC}"
  done

  log "${YELLOW}[*] NS Records (Name servers):${NC}"
  dig +short NS "$TARGET" | while read -r line; do
    log "  ${GREEN}→ $line${NC}"
  done

  log "${YELLOW}[*] TXT Records (SPF, DKIM, verification):${NC}"
  dig +short TXT "$TARGET" | while read -r line; do
    log "  ${GREEN}→ $line${NC}"
  done

  log "${YELLOW}[*] Attempting zone transfer (AXFR):${NC}"
  local ns
  ns=$(dig +short NS "$TARGET" | head -1)
  if [ -n "$ns" ]; then
    local axfr
    axfr=$(dig AXFR "$TARGET" @"$ns" 2>/dev/null)
    # Check if we received actual DNS records (e.g., contains the target domain)
    if echo "$axfr" | grep -E "^$TARGET\.[[:space:]]+" >/dev/null 2>&1; then
      log "  ${RED}[⚠]  Zone transfer SUCCEEDED — serious misconfiguration!${NC}"
      log "$axfr"
    else
      log "  ${GREEN}[✓] Zone transfer blocked (good security practice)${NC}"
    fi
  else
    log "  ${YELLOW}[!] No NS record found for $TARGET, cannot test AXFR.${NC}"
  fi
}

# ── MODULE 4: IP GEOLOCATION (resolves domain first) ─────────
run_geoip() {
  log "\n${CYAN}${BOLD}[+] IP GEOLOCATION — $TARGET${NC}"
  log "─────────────────────────────────────────"

  # If target is a domain, resolve to IP first
  local ip="$TARGET"
  if [[ ! "$TARGET" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    log "${YELLOW}[*] Resolving domain to IP address...${NC}"
    ip=$(dig +short "$TARGET" A | head -1)
    if [ -z "$ip" ]; then
      log "  ${RED}[!] Could not resolve domain $TARGET.${NC}"
      return
    fi
    log "  ${GREEN}→ Resolved IP: $ip${NC}"
  fi

  log "${YELLOW}[*] Querying ip-api.com for $ip...${NC}"
  local result
  result=$(curl -s "http://ip-api.com/json/$ip" 2>/dev/null)

  if echo "$result" | grep -q '"status":"success"'; then
    local fields=("country" "regionName" "city" "isp" "org" "as")
    for field in "${fields[@]}"; do
      local value
      value=$(echo "$result" | grep -o "\"$field\":\"[^\"]*\"" | cut -d'"' -f4)
      if [ -n "$value" ]; then
        log "  ${GREEN}→ $field: $value${NC}"
      fi
    done
  else
    log "  ${RED}[!] Geolocation lookup failed for $ip${NC}"
  fi
}

# ── SUMMARY REPORT ───────────────────────────────────────────
print_summary() {
  log "\n${CYAN}${BOLD}[+] RECON COMPLETE${NC}"
  log "─────────────────────────────────────────"
  log "  Target    : $TARGET"
  log "  Timestamp : $(date)"
  if [ -n "$OUTPUT_FILE" ]; then
    log "  Report    : $OUTPUT_FILE"
  fi
  log "\n${YELLOW}[*] Always ensure you have written authorisation before testing any target.${NC}\n"
}

# ── ARGUMENT PARSING (FIXED) ─────────────────────────────────
[ $# -lt 1 ] && usage

TARGET="$1"
shift

RUN_PORT=false
RUN_WHOIS=false
RUN_DNS=false
RUN_GEO=false
RUN_ALL=false

# Correct getopts: letters only, colon after 'o' to indicate argument
while getopts "pwdi o:a" opt; do
  case $opt in
    p) RUN_PORT=true ;;
    w) RUN_WHOIS=true ;;
    d) RUN_DNS=true ;;
    i) RUN_GEO=true ;;
    a) RUN_ALL=true ;;
    o) OUTPUT_FILE="$OPTARG" ;;
    *) usage ;;
  esac
done

# ── MAIN ─────────────────────────────────────────────────────
banner
check_deps
validate_target

if [ -n "$OUTPUT_FILE" ]; then
  echo "Recon Report — $TARGET — $(date)" > "$OUTPUT_FILE"
  echo "=========================================" >> "$OUTPUT_FILE"
fi

if $RUN_ALL; then
  run_port_scan
  run_whois
  run_dns
  run_geoip
else
  $RUN_PORT  && run_port_scan
  $RUN_WHOIS && run_whois
  $RUN_DNS   && run_dns
  $RUN_GEO   && run_geoip
fi

print_summary
