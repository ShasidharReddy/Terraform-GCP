#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
RESET='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_ROOT="$PROJECT_ROOT/environments"
TARGET="${1:-all}"
FAILED=()

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || {
    printf "%b\n" "${RED}${BOLD}Missing dependency:${RESET} $1"
    exit 1
  }
}

check_gcloud_auth() {
  if gcloud auth application-default print-access-token >/dev/null 2>&1; then
    printf "%b\n" "${GREEN}GCP credentials detected via Application Default Credentials.${RESET}"
  else
    printf "%b\n" "${YELLOW}No Application Default Credentials detected. Terraform validate can still run, but deploy/apply will require login.${RESET}"
  fi
}

validate_env() {
  local env_name="$1"
  local dir="$ENV_ROOT/$env_name"
  printf "%b\n" "${YELLOW}Validating ${env_name}${RESET}"
  if (
    cd "$dir"
    terraform init -backend=false -input=false >/dev/null
    terraform validate >/dev/null
  ); then
    printf "%b\n" "${GREEN}PASS${RESET} ${env_name}"
  else
    printf "%b\n" "${RED}FAIL${RESET} ${env_name}"
    FAILED+=("$env_name")
  fi
}

require_cmd terraform
require_cmd gcloud
check_gcloud_auth
printf "%b\n" "${BOLD}Running terraform fmt -check...${RESET}"
terraform fmt -check -recursive "$PROJECT_ROOT" >/dev/null

if [[ "$TARGET" == "all" ]]; then
  for env_name in dev staging prod; do
    validate_env "$env_name"
  done
else
  validate_env "$TARGET"
fi

if (( ${#FAILED[@]} > 0 )); then
  printf "%b\n" "${RED}${BOLD}Validation failed for:${RESET} ${FAILED[*]}"
  exit 1
fi

printf "%b\n" "${GREEN}${BOLD}Validation completed successfully.${RESET}"
