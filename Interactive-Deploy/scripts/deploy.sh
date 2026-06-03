#!/usr/bin/env bash
# Interactive GCP Infrastructure Deployer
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

print_line() {
  tty_out "${CYAN}============================================================${RESET}\n"
}

banner() {
  tty_out "\n${CYAN}${BOLD}🚀 Shasi-Terraform-GCP Interactive Deployer${RESET}\n"
  print_line
}

die() {
  tty_out "${RED}${BOLD}Error:${RESET} $1\n"
  exit 1
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "Required command not found: $1"
}

join_by() {
  local delimiter="$1"
  shift
  local item first=1 output=""
  for item in "$@"; do
    if [[ $first -eq 1 ]]; then
      output="$item"
      first=0
    else
      output+="$delimiter$item"
    fi
  done
  printf '%s' "$output"
}

hcl_escape() {
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

contains_item() {
  local needle="$1"
  shift
  local item
  for item in "$@"; do
    [[ "$item" == "$needle" ]] && return 0
  done
  return 1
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

prompt_yesno() {
  local __var_name="$1"
  local message="$2"
  local default_answer="${3:-n}"
  local answer normalized

  while true; do
    tty_out "${YELLOW}${message}${RESET} "
    tty_in answer
    answer="${answer:-$default_answer}"
    normalized="$(printf '%s' "$answer" | tr '[:upper:]' '[:lower:]' | awk '{$1=$1};1')"
    case "$normalized" in
      y|yes)
        printf -v "$__var_name" '%s' "true"
        return 0
        ;;
      n|no)
        printf -v "$__var_name" '%s' "false"
        return 0
        ;;
      *)
        tty_out "${RED}Please answer y or n.${RESET}\n"
        ;;
    esac
  done
}

prompt_number() {
  local __var_name="$1"
  local message="$2"
  local min_value="$3"
  local max_value="$4"
  local default_value="$5"
  local value

  while true; do
    tty_out "${YELLOW}${message}${RESET} [${min_value}-${max_value}, default ${default_value}]: "
    tty_in value
    value="${value:-$default_value}"
    if [[ "$value" =~ ^[0-9]+$ ]] && (( value >= min_value && value <= max_value )); then
      printf -v "$__var_name" '%s' "$value"
      return 0
    fi
    tty_out "${RED}Enter a number between ${min_value} and ${max_value}.${RESET}\n"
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

prompt_secret() {
  local __var_name="$1"
  local message="$2"
  local value

  while true; do
    tty_out "${YELLOW}${message}${RESET}: "
    IFS= read -rs value </dev/tty
    tty_out "\n"
    if [[ -n "$value" ]]; then
      printf -v "$__var_name" '%s' "$value"
      return 0
    fi
    tty_out "${RED}This value is required.${RESET}\n"
  done
}

prompt_multiselect() {
  local __var_name="$1"
  local title="$2"
  shift 2
  local options=("$@")
  local input tokens token index selected=() output="" seen=""

  while true; do
    tty_out "\n${YELLOW}${title}${RESET}\n"
    tty_out "  ${GREEN}[x]${RESET} 1) VPC Network (always included)\n"
    index=2
    for token in "${options[@]}"; do
      tty_out "  [ ] ${index}) ${token}\n"
      index=$((index + 1))
    done
    tty_out "${BOLD}Select optional components with comma-separated numbers (Enter for VPC only): ${RESET}"
    tty_in input
    input="$(printf '%s' "$input" | tr ' ' ',')"

    if [[ -z "${input//,/}" ]]; then
      printf -v "$__var_name" '%s' "vpc"
      return 0
    fi

    IFS=',' read -r -a tokens <<< "$input"
    selected=("vpc")
    seen=",vpc,"

    for token in "${tokens[@]}"; do
      token="$(printf '%s' "$token" | awk '{$1=$1};1')"
      [[ -z "$token" ]] && continue
      if [[ ! "$token" =~ ^[0-9]+$ ]]; then
        selected=()
        break
      fi
      if (( token == 1 )); then
        continue
      fi
      if (( token < 2 || token > ${#options[@]} + 1 )); then
        selected=()
        break
      fi
      index=$((token - 2))
      if [[ "$seen" != *",${options[$index]},"* ]]; then
        selected+=("${options[$index]}")
        seen+="${options[$index]},"
      fi
    done

    if (( ${#selected[@]} > 0 )); then
      output="$(join_by ',' "${selected[@]}")"
      printf -v "$__var_name" '%s' "$output"
      return 0
    fi

    tty_out "${RED}Invalid selection. Use the listed numbers only.${RESET}\n"
  done
}

write_tfvars() {
  local file_path="$1"
  cat > "$file_path" <<EOF
project               = "$(hcl_escape "$PROJECT_NAME")"
environment           = "$(hcl_escape "$ENVIRONMENT")"
project_id            = "$(hcl_escape "$PROJECT_ID")"
region                = "$(hcl_escape "$REGION")"
zone                  = "$(hcl_escape "$ZONE")"
deploy_compute        = ${DEPLOY_COMPUTE}
deploy_gke            = ${DEPLOY_GKE}
deploy_database       = ${DEPLOY_DATABASE}
deploy_storage        = ${DEPLOY_STORAGE}
deploy_bastion        = ${DEPLOY_BASTION}
vm_count              = ${VM_COUNT}
machine_type          = "$(hcl_escape "$MACHINE_TYPE")"
image_os              = "$(hcl_escape "$IMAGE_OS")"
assign_public_ip      = false
node_count            = ${NODE_COUNT}
node_min_count        = ${NODE_MIN_COUNT}
node_max_count        = ${NODE_MAX_COUNT}
node_machine_type     = "$(hcl_escape "$NODE_MACHINE_TYPE")"
kubernetes_version    = "$(hcl_escape "$KUBERNETES_VERSION")"
db_engine             = "$(hcl_escape "$DB_ENGINE")"
db_tier               = "$(hcl_escape "$DB_TIER")"
db_name               = "$(hcl_escape "$DB_NAME")"
db_user               = "$(hcl_escape "$DB_USER")"
db_password           = "$(hcl_escape "$DB_PASSWORD")"
storage_class         = "$(hcl_escape "$STORAGE_CLASS")"
bastion_public_key    = "$(hcl_escape "$BASTION_PUBLIC_KEY")"
ssh_allowed_cidrs     = [$(printf '"%s"' "$(hcl_escape "$SSH_ALLOWED_CIDR")")]
EOF
}

show_summary() {
  print_line
  tty_out "${BOLD}Deployment Summary${RESET}\n"
  printf '%b' "$(printf '  %-20s %s\n' 'Environment' "$ENVIRONMENT")" >/dev/tty
  printf '%b' "$(printf '  %-20s %s\n' 'Workspace' "$ENVIRONMENT")" >/dev/tty
  printf '%b' "$(printf '  %-20s %s\n' 'Project ID' "$PROJECT_ID")" >/dev/tty
  printf '%b' "$(printf '  %-20s %s\n' 'Region / Zone' "$REGION / $ZONE")" >/dev/tty
  printf '%b' "$(printf '  %-20s %s\n' 'Components' "$(join_by ', ' "${SELECTED_COMPONENTS[@]}")")" >/dev/tty
  [[ "$DEPLOY_COMPUTE" == "true" ]] && printf '%b' "$(printf '  %-20s %s x%s (%s)\n' 'Compute' "$IMAGE_OS" "$VM_COUNT" "$MACHINE_TYPE")" >/dev/tty
  [[ "$DEPLOY_GKE" == "true" ]] && printf '%b' "$(printf '  %-20s %s nodes (%s, k8s %s)\n' 'GKE' "$NODE_COUNT" "$NODE_MACHINE_TYPE" "$KUBERNETES_VERSION")" >/dev/tty
  [[ "$DEPLOY_DATABASE" == "true" ]] && printf '%b' "$(printf '  %-20s %s / %s / %s\n' 'Database' "$DB_ENGINE" "$DB_TIER" "$DB_NAME")" >/dev/tty
  [[ "$DEPLOY_STORAGE" == "true" ]] && printf '%b' "$(printf '  %-20s %s\n' 'Storage class' "$STORAGE_CLASS")" >/dev/tty
  [[ "$DEPLOY_BASTION" == "true" ]] && printf '%b' "$(printf '  %-20s %s\n' 'Bastion CIDR' "$SSH_ALLOWED_CIDR")" >/dev/tty
  print_line
}

require_cmd terraform
require_cmd gcloud
banner

ENVIRONMENT=""
prompt_choice ENVIRONMENT "Select Environment" dev staging prod
ENV_DIR="$ENV_ROOT/$ENVIRONMENT"
[[ -d "$ENV_DIR" ]] || die "Environment directory not found: $ENV_DIR"

PROJECT_NAME="shasi-tf-gcp"
PROJECT_ID=""
prompt_text PROJECT_ID "Select GCP Project ID"

REGION=""
prompt_choice REGION "Select Region" us-central1 us-east1 europe-west1 asia-south1 asia-southeast1 australia-southeast1
ZONE="${REGION}-a"

COMPONENT_INPUT=""
prompt_multiselect COMPONENT_INPUT "Select Components to Deploy" "Compute Instances (VMs)" "GKE Kubernetes Cluster" "Cloud SQL Database" "Cloud Storage Bucket" "Bastion Host"
IFS=',' read -r -a SELECTED_COMPONENTS <<< "$COMPONENT_INPUT"

DEPLOY_COMPUTE="false"
DEPLOY_GKE="false"
DEPLOY_DATABASE="false"
DEPLOY_STORAGE="false"
DEPLOY_BASTION="false"

VM_COUNT=1
MACHINE_TYPE="e2-micro"
IMAGE_OS="ubuntu"
NODE_COUNT=1
NODE_MIN_COUNT=1
NODE_MAX_COUNT=2
NODE_MACHINE_TYPE="e2-medium"
KUBERNETES_VERSION="1.29"
DB_ENGINE="postgres"
DB_TIER="db-f1-micro"
DB_NAME="appdb"
DB_USER="appuser"
DB_PASSWORD="ChangeMe123!"
STORAGE_CLASS="STANDARD"
BASTION_PUBLIC_KEY=""
SSH_ALLOWED_CIDR="0.0.0.0/0"

if contains_item "Compute Instances (VMs)" "${SELECTED_COMPONENTS[@]}"; then
  DEPLOY_COMPUTE="true"
  prompt_number VM_COUNT "Compute VM count" 1 10 1
  prompt_choice MACHINE_TYPE "Select VM machine type" e2-micro e2-small e2-medium n1-standard-1 n2-standard-2
  prompt_choice IMAGE_OS "Select OS image" ubuntu rhel debian rocky centos
fi

if contains_item "GKE Kubernetes Cluster" "${SELECTED_COMPONENTS[@]}"; then
  DEPLOY_GKE="true"
  prompt_number NODE_COUNT "GKE node count" 1 5 2
  NODE_MIN_COUNT=1
  NODE_MAX_COUNT="$NODE_COUNT"
  prompt_choice NODE_MACHINE_TYPE "Select GKE node machine type" e2-medium e2-standard-2 n2-standard-2 n2-standard-4
  prompt_text KUBERNETES_VERSION "Kubernetes version" "1.29"
fi

if contains_item "Cloud SQL Database" "${SELECTED_COMPONENTS[@]}"; then
  DEPLOY_DATABASE="true"
  prompt_choice DB_ENGINE "Select database engine" mysql postgres
  prompt_choice DB_TIER "Select database tier" db-f1-micro db-g1-small db-custom-1-3840 db-custom-2-7680
  prompt_text DB_NAME "Database name" "appdb"
  prompt_text DB_USER "Database user" "appuser"
  prompt_secret DB_PASSWORD "Database password"
fi

if contains_item "Cloud Storage Bucket" "${SELECTED_COMPONENTS[@]}"; then
  DEPLOY_STORAGE="true"
  prompt_choice STORAGE_CLASS "Select storage class" STANDARD NEARLINE COLDLINE ARCHIVE
fi

if contains_item "Bastion Host" "${SELECTED_COMPONENTS[@]}"; then
  DEPLOY_BASTION="true"
  prompt_text BASTION_PUBLIC_KEY "Paste SSH public key for bastion access"
  prompt_text SSH_ALLOWED_CIDR "SSH allowed CIDR" "0.0.0.0/0"
fi

show_summary
CONFIRM_DEPLOY="false"
prompt_yesno CONFIRM_DEPLOY "Deploy this infrastructure? [y/N]" n
[[ "$CONFIRM_DEPLOY" == "true" ]] || { tty_out "${YELLOW}Deployment cancelled.${RESET}\n"; exit 0; }

TFVARS_FILE="$ENV_DIR/interactive.auto.tfvars"
write_tfvars "$TFVARS_FILE"

pushd "$ENV_DIR" >/dev/null
terraform init

# --- Terraform Workspace Management ---
tty_out "\n${CYAN}📂 Setting up Terraform workspace: ${BOLD}${ENVIRONMENT}${RESET}\n"
EXISTING_WS="$(terraform workspace list 2>/dev/null | sed 's/^[ *]*//')"
if echo "$EXISTING_WS" | grep -qx "$ENVIRONMENT"; then
  terraform workspace select "$ENVIRONMENT"
  tty_out "${GREEN}  ✔ Switched to workspace '${ENVIRONMENT}'${RESET}\n"
else
  terraform workspace new "$ENVIRONMENT"
  tty_out "${GREEN}  ✔ Created and switched to workspace '${ENVIRONMENT}'${RESET}\n"
fi
tty_out "${CYAN}  Active workspace: $(terraform workspace show)${RESET}\n"
print_line

terraform plan -out=tfplan

CONFIRM_APPLY="false"
prompt_yesno CONFIRM_APPLY "Apply this Terraform plan? [y/N]" n
if [[ "$CONFIRM_APPLY" == "true" ]]; then
  terraform apply tfplan
  tty_out "\n${GREEN}${BOLD}Deployment complete. Outputs:${RESET}\n"
  terraform output
else
  tty_out "${YELLOW}Plan saved to $ENV_DIR/tfplan. Apply skipped.${RESET}\n"
fi
rm -f tfplan
popd >/dev/null
