#!/usr/bin/env bash
set -euo pipefail

BOLD='\033[1m'
RESET='\033[0m'
RED='\033[0;31m'
CYAN='\033[0;36m'

prompt()  { read -rp "  $1: " "$2"; }
confirm() { echo -en "  $1 [y/N]: "; read -r _ans; [[ "$_ans" =~ ^[Yy]$ ]]; }

valid_subdomain() {
  if [[ ! "$1" =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]]; then
    echo -e "  ${RED}Error: subdomain must be a single lowercase DNS label (letters, digits, hyphens)${RESET}"; exit 1
  fi
}

echo
echo -e "  ${BOLD}${CYAN}Service Manager${RESET}"
echo
echo "  1) Add a service"
echo "  2) Remove a service"
echo
read -rp "  > " choice
echo

case $choice in
  1)
    prompt "Subdomain" subdomain
    prompt "Service URL (e.g. http://192.168.1.86:8080)" url
    echo

    valid_subdomain "$subdomain"
    if [[ ! "$url" =~ ^https?:// ]]; then
      url="http://${url}"
    fi

    authelia_protected=false
    if confirm "Require Authelia 2FA?"; then
      authelia_protected=true
    fi
    echo

    ansible-playbook add_new_service.yml \
      -e "subdomain=${subdomain}" \
      -e "service_url=${url}" \
      -e "authelia_protected=${authelia_protected}"
    ;;

  2)
    prompt "Subdomain to remove" subdomain
    echo

    valid_subdomain "$subdomain"

    if confirm "Remove ${BOLD}${subdomain}${RESET}?"; then
      echo
      ansible-playbook remove_service.yml -e "subdomain=${subdomain}"
    else
      echo "  Cancelled."
    fi
    ;;

  *)
    echo -e "  ${RED}Invalid choice. Enter 1 or 2.${RESET}"; exit 1
    ;;
esac
