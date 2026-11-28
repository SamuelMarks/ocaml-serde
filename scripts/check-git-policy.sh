#!/usr/bin/env sh
# Scans build files, scripts, CI configs, and tools to guarantee zero git-push invocations exist.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)"

PATTERN="git[[:space:]][[:space:]]*pu""sh"
FOUND=0

for target in Makefile make.bat scripts .github tools; do
  full="${REPO_ROOT}/${target}"
  if [ -e "${full}" ]; then
    if grep -RInE "${PATTERN}" "${full}" \
      --exclude="check-git-policy.sh" \
      --exclude="check_no_unsafe.ml" \
      --exclude="check_no_unsafe.mli" >/dev/null 2>&1; then
      echo "[GIT-POLICY VIOLATION] Forbidden command found under ${target}:" >&2
      grep -RInE "${PATTERN}" "${full}" \
        --exclude="check-git-policy.sh" \
        --exclude="check_no_unsafe.ml" \
        --exclude="check_no_unsafe.mli" >&2 || true
      FOUND=1
    fi
  fi
done

if [ "${FOUND}" -ne 0 ]; then
  exit 1
fi

echo "[GIT-POLICY PASS] Zero forbidden push commands detected."
exit 0
