#!/usr/bin/env bash
set -euo pipefail

# Rate-limit-safe initial 0.1.0 publisher for all fl-pi packages on pub.dev.
# Publishes packages in topological dependency order:
#   1. fl_pi_base (no internal deps)
#   2. fl_pi_data_entry + packages depending only on fl_pi_base
#   3. packages depending on fl_pi_base + fl_pi_data_entry
#   4. fl_pi (umbrella package re-exporting all 17 packages)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

PACKAGES=(
  # Tier 1: core base
  fl_pi_base
  # Tier 2: depends only on fl_pi_base (fl_pi_data_entry first for Tier 3)
  fl_pi_data_entry
  fl_pi_navigation
  fl_pi_feedback
  fl_pi_calculator
  fl_pi_calendar
  fl_pi_otp_input
  fl_pi_qr
  fl_pi_rate
  fl_pi_schedule
  fl_pi_tour
  fl_pi_watermark
  # Tier 3: depends on fl_pi_base + fl_pi_data_entry
  fl_pi_data_display
  fl_pi_geo
  fl_pi_command
  fl_pi_editor
  fl_pi_transfer
  # Tier 4: umbrella
  fl_pi
)

SLEEP_BETWEEN_NEW_PACKAGES=130
RATE_LIMIT_RETRY_SLEEP=300

publish_package() {
  local pkg="$1"
  local pkg_dir="${REPO_ROOT}/packages/${pkg}"
  local output=""
  local status=0

  echo "==> Publishing ${pkg}..."
  set +e
  output="$(cd "${pkg_dir}" && dart pub publish --force 2>&1)"
  status=$?
  set -e
  echo "${output}"

  if [[ ${status} -eq 0 ]]; then
    return 0
  fi

  if grep -qi "rate limit has been reached" <<< "${output}"; then
    echo "==> Rate limit reached for ${pkg}. Waiting ${RATE_LIMIT_RETRY_SLEEP}s before retrying once..."
    sleep "${RATE_LIMIT_RETRY_SLEEP}"
    echo "==> Retrying publish for ${pkg}..."
    (cd "${pkg_dir}" && dart pub publish --force)
    return $?
  fi

  return "${status}"
}

total=${#PACKAGES[@]}
for i in "${!PACKAGES[@]}"; do
  pkg="${PACKAGES[$i]}"
  http_status="$(curl -s -o /dev/null -w "%{http_code}" "https://pub.dev/api/packages/${pkg}")"

  if [[ "${http_status}" == "200" ]]; then
    echo "Already published, skipping ${pkg}"
    continue
  fi

  publish_package "${pkg}"

  if (( i + 1 < total )); then
    echo "==> Sleeping ${SLEEP_BETWEEN_NEW_PACKAGES}s before next package to respect pub.dev rate limits..."
    sleep "${SLEEP_BETWEEN_NEW_PACKAGES}"
  fi
done

echo "==> Done! All ${total} packages processed."
