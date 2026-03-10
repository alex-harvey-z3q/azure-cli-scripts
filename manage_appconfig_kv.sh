#!/usr/bin/env bash

set -euo pipefail

# Azure App Configuration key-value wrapper.
#
# Examples:
#   ./$0 -n my-appconfig -l
#   ./$0 -n my-appconfig -c my.key -s "hello"
#   ./$0 -n my-appconfig -c my.key -s file://value.txt -o
#   ./$0 -n my-appconfig -g my.key
#   ./$0 -n my-appconfig -d my.key
#
# Notes:
# - This is for non-secret config values.
# - "create" and "overwrite" both map to `az appconfig kv set`.
# - Azure App Configuration does not use SSM "tier".

export MSYS_NO_PATHCONV=1

usage() {
  cat <<EOF
Usage: $0 -n STORE_NAME -l
Usage: $0 -n STORE_NAME -c KEY -s VALUE [-o]
Usage: $0 -n STORE_NAME -c KEY -s file://VALUE_FILE [-o]
Usage: $0 -n STORE_NAME -g KEY
Usage: $0 -n STORE_NAME -d KEY
Usage: $0 -h

Lists (-l), creates (-c), gets (-g), or deletes (-d) an App Configuration key-value.

Options:
  -n STORE_NAME   App Configuration store name (required)
  -l              List key-values
  -c KEY          Create/set key
  -g KEY          Get key
  -d KEY          Delete key
  -s VALUE        Value, or file://PATH
  -o              Overwrite if key exists
  -h              Help
EOF
  exit 1
}

read_value() {
  local input="$1"
  if [[ "$input" == file://* ]]; then
    local path="${input#file://}"
    cat "$path"
  else
    printf '%s' "$input"
  fi
}

main() {
  local store_name=""
  local key=""
  local value=""
  local action=""
  local overwrite="false"
  local opt

  [[ $# -eq 0 ]] && usage

  while getopts ":hn:lc:g:d:s:o" opt; do
    case "$opt" in
      h) usage ;;
      n) store_name="$OPTARG" ;;
      l) action="list" ;;
      c) action="create"; key="$OPTARG" ;;
      g) action="get"; key="$OPTARG" ;;
      d) action="delete"; key="$OPTARG" ;;
      s) value="$OPTARG" ;;
      o) overwrite="true" ;;
      \?) echo "ERROR: Invalid option -$OPTARG" >&2; usage ;;
      :) echo "ERROR: Option -$OPTARG requires an argument" >&2; usage ;;
    esac
  done

  [[ -z "$store_name" ]] && { echo "ERROR: -n STORE_NAME is required" >&2; usage; }
  [[ -z "$action" ]] && usage

  case "$action" in
    list)
      set -x
      az appconfig kv list \
        --name "$store_name" \
        --query "[].{key:key,label:label}" \
        -o table
      ;;
    get)
      [[ -z "$key" ]] && usage
      set -x
      az appconfig kv show \
        --name "$store_name" \
        --key "$key" \
        --query "value" \
        -o tsv
      ;;
    create)
      [[ -z "$key" ]] && usage
      [[ -z "$value" ]] && { echo "ERROR: -s VALUE is required" >&2; usage; }
      local resolved_value
      resolved_value="$(read_value "$value")"

      if [[ "$overwrite" == "true" ]]; then
        set -x
        az appconfig kv set \
          --name "$store_name" \
          --key "$key" \
          --value "$resolved_value" \
          --yes \
          -o json
      else
        # Best-effort "create only": fail if key already exists
        if az appconfig kv show --name "$store_name" --key "$key" >/dev/null 2>&1; then
          echo "ERROR: Key '$key' already exists. Re-run with -o to overwrite." >&2
          exit 2
        fi
        set -x
        az appconfig kv set \
          --name "$store_name" \
          --key "$key" \
          --value "$resolved_value" \
          --yes \
          -o json
      fi
      ;;
    delete)
      [[ -z "$key" ]] && usage
      set -x
      az appconfig kv delete \
        --name "$store_name" \
        --key "$key" \
        --yes \
        -o json
      ;;
    *)
      usage
      ;;
  esac
}

main "$@"
