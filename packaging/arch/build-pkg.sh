#!/usr/bin/env bash
# Build the Arch package from the current checkout (HEAD) instead of a release tag.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
version="$(sed -n 's/^pkgver=//p' "${repo_root}/packaging/arch/PKGBUILD")"
work_dir="$(mktemp -d)"
trap 'rm -rf "${work_dir}"' EXIT

for command in makepkg git; do
  command -v "${command}" >/dev/null || { echo "missing required command: ${command}" >&2; exit 1; }
done

cp "${repo_root}/packaging/arch/PKGBUILD" "${work_dir}/"
git -C "${repo_root}" archive --prefix="mv7-linux-support-${version}/" \
  -o "${work_dir}/shure-mv7-${version}.tar.gz" HEAD

mkdir -p "${repo_root}/dist/ARCH"
(cd "${work_dir}" && PKGDEST="${repo_root}/dist/ARCH" makepkg -f --skipchecksums "$@")
