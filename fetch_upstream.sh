#!/usr/bin/env bash
set -euo pipefail

UPSTREAM_URL="https://github.com/w-okada/voice-changer.git"
UPSTREAM_REF="v.3"
WORK_DIR="$(mktemp -d)"
UPSTREAM_DIR="$WORK_DIR/voice-changer"
trap 'rm -rf "$WORK_DIR"' EXIT

for attempt in 1 2 3; do
  rm -rf "$UPSTREAM_DIR"
  if git clone --quiet --depth 1 --filter=blob:none --sparse --single-branch --branch "$UPSTREAM_REF" "$UPSTREAM_URL" "$UPSTREAM_DIR"; then
    break
  fi
  if [[ "$attempt" -eq 3 ]]; then
    echo "::error::Unable to clone w-okada/voice-changer branch $UPSTREAM_REF after 3 attempts." >&2
    exit 1
  fi
  echo "Fetch attempt $attempt failed; retrying in 5 seconds..." >&2
  sleep 5
done

git -C "$UPSTREAM_DIR" sparse-checkout set src/engines/rvc
UPSTREAM_COMMIT="$(git -C "$UPSTREAM_DIR" rev-parse HEAD)"
UPSTREAM_ROOT="$UPSTREAM_DIR/src/engines/rvc"

headers=(
  astraf0.hpp backend_iface.h causal_hubert.hpp conv.hpp core.hpp file_id.hpp
  hubert.hpp index.hpp logmel.hpp model.hpp nn.hpp pipeline.hpp pth.hpp
  resample.hpp rmvpe.hpp rvcn.h simd.hpp sola.hpp
)
sources=(rvcn_c.cpp rvcn_stream.cpp rvcn_internal.hpp)

mkdir -p include/rvcn src
for file in "${headers[@]}"; do
  if [[ ! -f "$UPSTREAM_ROOT/include/rvcn/$file" ]]; then
    echo "::error::Missing upstream header: include/rvcn/$file" >&2
    exit 1
  fi
  cp "$UPSTREAM_ROOT/include/rvcn/$file" "include/rvcn/$file"
done
for file in "${sources[@]}"; do
  if [[ ! -f "$UPSTREAM_ROOT/src/$file" ]]; then
    echo "::error::Missing upstream source: src/$file" >&2
    exit 1
  fi
  cp "$UPSTREAM_ROOT/src/$file" "src/$file"
done

for file in "${headers[@]}"; do test -s "include/rvcn/$file"; done
for file in "${sources[@]}"; do test -s "src/$file"; done

printf 'Fetched w-okada/voice-changer@%s (%s headers, %s source files).\n' "$UPSTREAM_COMMIT" "${#headers[@]}" "${#sources[@]}"
if [[ -n "${GITHUB_ENV:-}" ]]; then
  printf 'RVCN_UPSTREAM_COMMIT=%s\n' "$UPSTREAM_COMMIT" >> "$GITHUB_ENV"
fi
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  printf '\nUpstream: `w-okada/voice-changer@%s` (`%s`)\n' "$UPSTREAM_REF" "$UPSTREAM_COMMIT" >> "$GITHUB_STEP_SUMMARY"
fi
