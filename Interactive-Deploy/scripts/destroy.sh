#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_ROOT="$PROJECT_ROOT/environments"

tty_out() { printf "%b" "$*" >/dev/tty; }
tty_in() { IFS= read -r "$1" </dev/tty; }

die() {
  tty_out "${RED}${BOLD}Error:${RESET} $1\n"
  exit 1
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

prompt_choice() {
  local __var_name="$1"
  local title="$2"
  shift 2
  local options=("$@")
  local input index option lowered

  while true; do
    tty_out "\n${YELLOW}${title}${RESET}\n"
    index=1
    for option in "${options[@]}"; do
      tty_out "  ${CYAN}${index})${RESET} ${option}\n"
      index=$((index + 1))
    done
    tty_out "${BOLD}> ${RESET}"
    tty_in input
    input="$(printf '%s' "$input" | awk '{$1=$1};1')"

    if [[ "$input" =~ ^[0-9]+$ ]] && (( input >= 1 && input <= ${#options[@]} )); then
      printf -v "$__var_name" '%s' "${options[$((input - 1))]}"
      return 0
    fi

    lowered="$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')"
    for option in "${options[@]}"; do
      if [[ "$lowered" == "$(printf '%s' "$option" | tr '[:upper:]' '[:lower:]')" ]]; then
        printf -v "$__var_name" '%s' "$option"
        return 0
      fi
    done

    tty_out "${RED}Invalid selection. Choose a listed option.${RESET}\n"
  done
}

prompt_text() {
  local __var_name="$1"
  local message="$2"
  local default_value="${3:-}"
  local value

  while true; do
    if [[ -n "$default_value" ]]; then
      tty_out "${YELLOW}${message}${RESET} [default: ${default_value}]: "
    else
      tty_out "${YELLOW}${message}${RESET}: "
    fi
    tty_in value
    value="$(printf '%s' "${value:-$default_value}" | awk '{$1=$1};1')"
    if [[ -n "$value" ]]; then
      printf -v "$__var_name" '%s' "$value"
      return 0
    fi
    tty_out "${RED}This value is required.${RESET}\n"
  done
}

hcl_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

write_minimal_tfvars() {
  local file_path="$1"
  cat > "$file_path" <<EOF
project               = "shasi-tf-gcp"
environment           = "$(hcl_escape "$ENVIRONMENT")"
project_id            = "$(hcl_escape "$PROJECT_ID")"
region                = "$(hcl_escape "$REGION")"
zone                  = "$(hcl_escape "$ZONE")"
deploy_compute        = ${STATE_HAS_COMPUTE}
deploy_gke            = ${STATE_HAS_GKE}
deploy_database       = ${STATE_HAS_DATABASE}
deploy_storage        = ${STATE_HAS_STORAGE}
deploy_bastion        = ${STATE_HAS_BASTION}
vm_count              = 1
machine_type          = "e2-micro"
image_os              = "ubuntu"
assign_public_ip      = false
node_count            = 1
node_min_count        = 1
node_max_count        = 1
node_machine_type     = "e2-medium"
kubernetes_version    = "1.29"
db_engine             = "postgres"
db_tier               = "db-f1-micro"
db_name               = "appdb"
db_user               = "appuser"
db_password           = "ChangeMe123!"
storage_class         = "STANDARD"
bastion_public_key    = "ssh-rsa placeholder-for-destroy"
ssh_allowed_cidrs     = ["0.0.0.0/0"]
EOF
}

require_cmd terraform
require_cmd gcloud

tty_out "\n${CYAN}${BOLD}💥 Shasi-Terraform-GCP Interactive Destroyer${RESET}\n"
ENVIRONMENT=""
prompt_choice ENVIRONMENT "Select environment to destroy" dev staging prod
ENV_DIR="$ENV_ROOT/$ENVIRONMENT"
[[ -d "$ENV_DIR" ]] || die "Environment directory not found: $ENV_DIR"

pushd "$ENV_DIR" >/dev/null
terraform init

# --- Terraform Workspace Management ---
tty_out "\n${CYAN}📂 Selecting Terraform workspace: ${BOLD}${ENVIRONMENT}${RESET}\n"
EXISTING_WS="$(terraform workspace list 2>/dev/null | sed 's/^[ *]*//')"
if echo "$EXISTING_WS" | grep -qx "$ENVIRONMENT"; then
  terraform workspace select "$ENVIRONMENT"
  tty_out "${GREEN}  ✔ Switched to workspace '${ENVIRONMENT}'${RESET}\n"
else
  tty_out "${YELLOW}  ⚠ Workspace '${ENVIRONMENT}' does not exist. Nothing to destroy.${RESET}\n"
  popd >/dev/null
  exit 0
fi

STATE_LIST="$(terraform state list 2>/dev/null || true)"
STATE_HAS_COMPUTE="false"
STATE_HAS_GKE="false"
STATE_HAS_DATABASE="false"
STATE_HAS_STORAGE="false"
STATE_HAS_BASTION="false"

[[ "$STATE_LIST" == *"module.compute"* ]] && STATE_HAS_COMPUTE="true"
[[ "$STATE_LIST" == *"module.gke"* ]] && STATE_HAS_GKE="true"
[[ "$STATE_LIST" == *"module.database"* ]] && STATE_HAS_DATABASE="true"
[[ "$STATE_LIST" == *"module.storage"* ]] && STATE_HAS_STORAGE="true"
[[ "$STATE_LIST" == *"module.bastion"* ]] && STATE_HAS_BASTION="true"

if [[ -n "$STATE_LIST" ]]; then
  tty_out "\n${YELLOW}Current Terraform state:${RESET}\n${STATE_LIST}\n"
else
  tty_out "\n${YELLOW}No resources found in terraform state for ${ENVIRONMENT}.${RESET}\n"
fi

if [[ ! -f interactive.auto.tfvars ]]; then
  tty_out "${YELLOW}interactive.auto.tfvars not found. Collecting minimal provider inputs for destroy.${RESET}\n"
  PROJECT_ID=""
  REGION=""
  prompt_text PROJECT_ID "GCP Project ID"
  prompt_text REGION "GCP Region" "us-central1"
  ZONE="${REGION}-a"
  write_minimal_tfvars "interactive.auto.tfvars"
fi

CONFIRM_TEXT=""
prompt_text CONFIRM_TEXT "Type DESTROY to confirm resource deletion"
[[ "$CONFIRM_TEXT" == "DESTROY" ]] || die "Destroy confirmation did not match DESTROY"

terraform destroy -auto-approve
rm -f tfplan
popd >/dev/null

tty_out "${GREEN}${BOLD}Destroy completed.${RESET}\n"
