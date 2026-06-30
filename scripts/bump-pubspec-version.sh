#!/usr/bin/env bash
set -euo pipefail

part="${1:-patch}"
file="${2:-pubspec.yaml}"

version_line="$(grep -E '^version: [0-9]+\.[0-9]+\.[0-9]+\+[0-9]+$' "$file" || true)"
if [[ -z "$version_line" ]]; then
  echo "Could not find a semantic pubspec version like: version: 0.1.0+1"
  exit 1
fi

current="${version_line#version: }"
version_name="${current%%+*}"
build_number="${current#*+}"

IFS='.' read -r major minor patch <<< "$version_name"

case "$part" in
  none)
    new_version="$current"
    ;;
  patch)
    patch=$((patch + 1))
    build_number=$((build_number + 1))
    new_version="${major}.${minor}.${patch}+${build_number}"
    ;;
  minor)
    minor=$((minor + 1))
    patch=0
    build_number=$((build_number + 1))
    new_version="${major}.${minor}.${patch}+${build_number}"
    ;;
  *)
    echo "Unsupported bump type: $part"
    echo "Use: none, patch, or minor"
    exit 1
    ;;
esac

perl -0pi -e "s/^version: \\Q$current\\E$/version: $new_version/m" "$file"
echo "$new_version"
