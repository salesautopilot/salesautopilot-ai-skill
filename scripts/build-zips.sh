#!/usr/bin/env bash
# Builds the downloadable archives into dist/:
#   salesautopilot-plugin.zip  — whole plugin, .claude-plugin/plugin.json at the zip root
#                                (Team/Enterprise admins: claude.ai organization plugin upload)
#   <skill-name>.zip           — one per skill, the skill folder at the zip root
#                                (anyone: claude.ai Settings → Capabilities → Skills → Upload skill)
#
# The feature catalog lives in data/ (outside the plugin folder, which the Claude plugin directory
# scans as text). The feature-catalog skill zip gets it back as references/feature-catalog.md, so the
# uploaded skill still has its offline snapshot; the plugin zip does not contain it.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
dist="$root/dist"
rm -rf "$dist"
mkdir -p "$dist"

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT

(cd "$root/salesautopilot" && zip -qr -X "$dist/salesautopilot-plugin.zip" . -x '*.DS_Store')

for skill in "$root"/salesautopilot/skills/*/; do
  name="$(basename "$skill")"
  cp -R "${skill%/}" "$stage/$name"
  if [ "$name" = "salesautopilot-feature-catalog" ]; then
    mkdir -p "$stage/$name/references"
    cp "$root/data/feature-catalog.md" "$stage/$name/references/feature-catalog.md"
  fi
  (cd "$stage" && zip -qr -X "$dist/$name.zip" "$name" -x '*.DS_Store')
done

ls -1 "$dist"
