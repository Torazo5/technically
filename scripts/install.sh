#!/bin/sh
# shellcheck source=scripts/common.sh
. "${0%/*}/common.sh"

[ "$(uname -s 2>/dev/null)" = Darwin ] || fail ERR_OS
[ "$#" -ge 2 ] && [ "$1" = --approved ] || fail ERR_CONSENT
shift
for tool do
  case "$tool" in node|git|gh|vercel|supabase) ;; *) fail ERR_ARGS ;; esac
done
umask 077
prefix="$HOME/.technically/tools"
quiet mkdir -p "$prefix/bin" || fail ERR_NODE_PERMS
tmp=$(mktemp -d "${TMPDIR:-/tmp}/technically-tools.XXXXXX" 2>/dev/null) || fail ERR_NODE_PERMS
trap 'quiet rm -rf "$tmp"' EXIT
trap 'fail ERR_INTERRUPTED' HUP INT TERM
export PATH="$prefix/bin:$PATH"
arch=$(uname -m 2>/dev/null)
case "$arch" in arm64) node_arch=arm64; gh_arch=arm64 ;; x86_64) node_arch=x64; gh_arch=amd64 ;; *) fail ERR_OS ;; esac

download() {
  quiet curl --fail --location --silent --proto '=https' --max-time 120 --output "$2" "$1" ||
    fail ERR_DOWNLOAD
}
checksum() {
  awk -v file="$2" '$2 == file { print $1 "  " file; found=1 } END { if (!found) exit 1 }' \
    "$1" > sums 2>/dev/null || fail ERR_DOWNLOAD
  quiet shasum -a 256 -c sums || fail ERR_DOWNLOAD
}

# Run Git separately while the remaining tools install and logins happen.
for tool do
  case "$tool" in
    git)
      if ! quiet xcode-select -p; then
        quiet xcode-select --install || fail ERR_GIT_INSTALL
        printf '%s\n' 'Approve the Apple Command Line Tools window, then tell me when it finishes.'
      fi ;;
    node)
      (
        cd "$tmp" 2>/dev/null || fail ERR_NODE_PERMS
        base=https://nodejs.org/dist/latest-v24.x
        download "$base/SHASUMS256.txt" node-sums
        archive=$(awk -v suffix="-darwin-$node_arch.tar.gz" '$2 ~ suffix "$" { print $2; exit }' node-sums)
        case "$archive" in node-v24.*-darwin-*.tar.gz) ;; *) fail ERR_DOWNLOAD ;; esac
        download "$base/$archive" "$archive"
        checksum node-sums "$archive"
        quiet tar -xzf "$archive" -C "$prefix" --strip-components 1 || fail ERR_NODE_PERMS
      ) || exit 1 ;;
    gh)
      (
        cd "$tmp" 2>/dev/null || fail ERR_NODE_PERMS
        # Pin the release and check its published SHA-256 manifest.
        version=2.87.3
        base="https://github.com/cli/cli/releases/download/v$version"
        archive="gh_${version}_macOS_${gh_arch}.zip"
        download "$base/$archive" "$archive"
        download "$base/gh_${version}_checksums.txt" gh-sums
        checksum gh-sums "$archive"
        quiet ditto -x -k "$archive" "$tmp" || fail ERR_TOOL_INSTALL
        quiet cp "gh_${version}_macOS_${gh_arch}/bin/gh" "$prefix/bin/" || fail ERR_TOOL_INSTALL
      ) || exit 1 ;;
    vercel|supabase)
      need npm ERR_NODE
      case "$tool" in vercel) package=vercel@69.1.0 ;; supabase) package=supabase@3.6.0 ;; esac
      quiet npm install --prefix "$prefix" --no-fund --no-audit --save-exact "$package" ||
        fail ERR_TOOL_INSTALL
      quiet ln -sf "../node_modules/.bin/$tool" "$prefix/bin/$tool" || fail ERR_TOOL_INSTALL ;;
  esac
done
printf 'Tools directory: %s/bin\n' "$prefix"
