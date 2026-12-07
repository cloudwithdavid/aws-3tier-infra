#!/usr/bin/env bash
set -euo pipefail

usage() {
    printf 'Usage: %s [-p|--plan|-P|--plan-only] {bootstrap|foundation|workload|all}\n' "${0##*/}"
    printf '       %s -h|--help\n' "${0##*/}"
    printf '  -p, --plan        Run configuration checks, then generate and validate a plan for one root.\n'
    printf '  -P, --plan-only   Generate and validate a plan for one root without preliminary checks.\n'
    printf '  -h, --help        Show this help.\n'
}

usage_error() {
    printf 'Error: %s\n' "$1" >&2
    usage >&2
    exit 2
}

stage() {
    printf '\n==> %s\n' "$1"
}

check_tools() {
    local tool
    stage 'Required tools'
    for tool in "$@"; do
        if ! command -v "$tool" >/dev/null; then
            printf 'Error: required tool %s is missing from PATH.\n' "$tool" >&2
            exit 1
        fi
    done
}

scan_root_config() {
    local directory=$1

    trivy --config trivy.yaml config \
        --ignorefile "$directory/.trivyignore.yaml" \
        "$directory"
}

validate_root() {
    local root=$1
    local directory="infra/$root"

    # Terraform can reuse cached backend metadata even with -backend=false.
    local -x TF_DATA_DIR="$temp_dir/terraform/$root"

    stage "$root / Terraform formatting"
    terraform -chdir="$directory" fmt -check -diff -recursive
    stage "$root / Terraform dependency initialization"
    terraform -chdir="$directory" init -backend=false -input=false
    stage "$root / Terraform configuration validation"
    terraform -chdir="$directory" validate
    stage "$root / TFLint plugin initialization"
    tflint --chdir="$directory" --config="$repo_root/.tflint.hcl" --init
    stage "$root / TFLint"
    tflint --chdir="$directory" --config="$repo_root/.tflint.hcl"
    stage "$root / Trivy misconfiguration scan"
    scan_root_config "$directory"
}

validate_repository() {
    stage 'Repository / Trivy secret scan'
    trivy --config trivy.yaml fs --scanners secret .
    stage 'Repository / Rego unit tests'
    conftest verify --policy policy
}

cleanup() {
    local status=$1
    if [[ -n $temp_dir ]] && { (( status != 0 )) || [[ -z $plan_mode ]]; }; then
        if ! rm -rf -- "$temp_dir"; then
            printf 'Error: could not clean up %s\n' "$temp_dir" >&2
            (( status != 0 )) || status=1
        fi
    fi
    exit "$status"
}

validate_plan() {
    local root=$1
    local directory="infra/$root"
    local plan_file plan_json

    plan_file="$temp_dir/$root.tfplan"
    plan_json="$temp_dir/$root.tfplan.json"

    stage "$root / Terraform backend initialization"
    terraform -chdir="$directory" init -input=false
    stage "$root / Terraform plan"
    terraform -chdir="$directory" plan -input=false -out="$plan_file"
    stage "$root / Terraform plan JSON"
    terraform -chdir="$directory" show -json "$plan_file" > "$plan_json"

    stage "$root / Trivy plan scan"
    # Trivy reports root-module plan findings against a synthetic main.tf.
    trivy --config trivy.yaml config --ignorefile "$directory/.trivyignore.yaml" \
        --misconfig-scanners terraformplan-json "$plan_json"

    # The only current Conftest policy protects resources in persistent roots.
    case "$root" in
        bootstrap|foundation)
            stage "$root / Conftest persistent lifecycle policy"
            conftest test --policy policy/persistent --all-namespaces "$plan_json"
            ;;
    esac

    rm -f -- "$plan_json"
    printf '\nValidated binary plan: %s\n' "$plan_file"
}

target=
plan_mode=
help=false
while (( $# > 0 )); do
    case "$1" in
        bootstrap|foundation|workload|all)
            [[ -z $target ]] || usage_error 'specify exactly one Terraform root or all.'
            target=$1
            ;;
        -p|--plan|-P|--plan-only)
            [[ -z $plan_mode ]] || usage_error 'specify only one plan flag.'
            case "$1" in
                -p|--plan) plan_mode=plan ;;
                -P|--plan-only) plan_mode=plan-only ;;
            esac
            ;;
        -h|--help) help=true ;;
        *) usage_error "unknown argument '$1'." ;;
    esac
    shift
done

if [[ $target == all && -n $plan_mode ]]; then
    usage_error 'plan mode requires a single Terraform root.'
fi
if [[ $help == true ]]; then
    usage
    exit 0
fi
[[ -n $target ]] || usage_error 'specify a Terraform root or all.'

required_tools=(terraform trivy dirname mktemp rm)
if [[ $plan_mode != plan-only ]]; then
    required_tools+=(tflint)
fi
if [[ $plan_mode != plan-only || $target != workload ]]; then
    required_tools+=(conftest)
fi
check_tools "${required_tools[@]}"
repo_root=$(CDPATH='' cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
cd -- "$repo_root"

umask 077
temp_dir=
trap 'cleanup "$?"' EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
temp_dir=$(mktemp -d /tmp/3tier-infra-validation.XXXXXXXX)

if [[ $plan_mode != plan-only ]]; then
    roots=("$target")
    if [[ $target == all ]]; then
        roots=(bootstrap foundation workload)
    fi
    for root in "${roots[@]}"; do
        validate_root "$root"
    done
    validate_repository

    if [[ $plan_mode == plan ]]; then
        rm -rf -- "$temp_dir/terraform"
    fi
fi

if [[ -n $plan_mode ]]; then
    validate_plan "$target"
else
    printf '\nConfiguration validation passed.\n'
fi
