#!/usr/bin/env bash
set -uo pipefail

# OCI "Always Free" Ampere A1 capacity sniper.
# Repeatedly attempts to launch two instances (node1 then node2) until OCI has
# capacity. Idempotent: checks for an existing live instance by display name
# before every attempt, so re-runs (including overlapping cron triggers)
# never create duplicates. Records status to STATUS.md and commits it back to
# the repo so progress is visible without email/SMTP setup.

NODE1_NAME="tringly-qa-node1-server"
NODE2_NAME="tringly-qa-node2-agent"
SHAPE="VM.Standard.A1.Flex"

BASE_SLEEP=30      # seconds between ordinary "Out of host capacity" retries
RATE_LIMIT_SLEEP=180 # seconds to back off after a TooManyRequests response
MAX_RUNTIME=820    # ~13.5 minutes; stay safely under the 15-minute cron cadence

STATUS_FILE="STATUS.md"

log() {
  echo "[$(date -u +%H:%M:%S)] $*"
}

instance_exists() {
  local name="$1"
  oci compute instance list \
    --compartment-id "$TENANCY_OCID" \
    --display-name "$name" \
    --lifecycle-state RUNNING \
    --query "data[0].id" --raw-output 2>/dev/null
  oci compute instance list \
    --compartment-id "$TENANCY_OCID" \
    --display-name "$name" \
    --lifecycle-state PROVISIONING \
    --query "data[0].id" --raw-output 2>/dev/null
}

write_status() {
  cat > "$STATUS_FILE" <<EOF
# OCI capacity-retry status

Last updated: $(date -u +"%Y-%m-%d %H:%M:%S UTC")

$1
EOF
  git add "$STATUS_FILE"
  git -c user.name="oci-sniper-bot" -c user.email="actions@users.noreply.github.com" \
    commit -m "status: $2" --quiet || true
  git push --quiet || true
}

launch_node() {
  local name="$1"
  oci compute instance launch \
    --compartment-id "$TENANCY_OCID" \
    --availability-domain "$AD" \
    --shape "$SHAPE" \
    --shape-config '{"ocpus":2,"memoryInGBs":12}' \
    --image-id "$IMAGE_ID" \
    --subnet-id "$SUBNET_ID" \
    --assign-public-ip true \
    --display-name "$name" \
    --ssh-authorized-keys-file "$SSH_PUB_KEY_FILE" 2>&1
}

node_live() {
  local id
  id=$(instance_exists "$1" | head -1)
  [ -n "$id" ] && [ "$id" != "null" ]
}

try_until_timeout() {
  local name="$1"
  local start
  start=$(date +%s)
  while true; do
    if node_live "$name"; then
      log "$name already exists and is live — skipping launch."
      return 0
    fi

    log "Attempting to launch $name ..."
    result=$(launch_node "$name")

    if echo "$result" | grep -q '"lifecycle-state"'; then
      log "SUCCESS: $name launched."
      ip=$(echo "$result" | grep -A2 '"public-ip"' | head -1 || true)
      write_status "**$name** launched successfully.

\`\`\`
$(echo "$result" | grep -E '"id"|"lifecycle-state"|"display-name"')
\`\`\`" "$name launched"
      return 0
    fi

    if echo "$result" | grep -qi "TooManyRequests"; then
      log "Rate limited by OCI — backing off ${RATE_LIMIT_SLEEP}s."
      sleep "$RATE_LIMIT_SLEEP"
    elif echo "$result" | grep -qi "Out of host capacity"; then
      log "Out of host capacity — retrying in ${BASE_SLEEP}s."
      sleep "$BASE_SLEEP"
    else
      log "Unexpected response, retrying in ${BASE_SLEEP}s:"
      echo "$result"
      sleep "$BASE_SLEEP"
    fi

    now=$(date +%s)
    if [ $(( now - start )) -ge "$MAX_RUNTIME" ]; then
      log "Timeout for this run reached; next scheduled run will continue."
      return 1
    fi
  done
}

main() {
  write_status "Run in progress — attempting node1, then node2." "run started"

  if try_until_timeout "$NODE1_NAME"; then
    if node_live "$NODE1_NAME"; then
      if try_until_timeout "$NODE2_NAME"; then
        if node_live "$NODE2_NAME"; then
          write_status "Both **$NODE1_NAME** and **$NODE2_NAME** are live. Capacity sniping complete — you can disable this workflow now." "both nodes live"
          log "Both nodes live. Done."
          exit 0
        fi
      fi
    fi
  fi

  log "Run ended without both nodes live yet; next scheduled run will retry."
}

main
