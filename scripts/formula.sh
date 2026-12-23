#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
    cat >&2 <<'USAGE'
usage: scripts/formula.sh <tag> <checksums.txt>

Prints the Homebrew formula for a release: the archive URLs of <tag> with
their SHA-256 from the release's checksums.txt.
USAGE
    exit 64
fi

tag="$1"
checksums="$2"

sum() {
    local s
    s="$(awk -v f="squeeze_$1.tar.gz" '$2 == f { print $1 }' "$checksums")"
    if ! [[ "$s" =~ ^[0-9a-f]{64}$ ]]; then
        echo "$checksums has no SHA-256 for squeeze_$1.tar.gz" >&2
        return 1
    fi
    echo "$s"
}

darwin_arm64="$(sum darwin_arm64)"
darwin_amd64="$(sum darwin_amd64)"
linux_arm64="$(sum linux_arm64)"
linux_amd64="$(sum linux_amd64)"
url="https://github.com/cauebraz/squeeze/releases/download/$tag"

cat <<FORMULA
class Squeeze < Formula
  desc "Compact tool output for coding agents"
  homepage "https://github.com/cauebraz/squeeze"
  version "${tag#v}"
  license "MIT"

  on_macos do
    on_arm do
      url "$url/squeeze_darwin_arm64.tar.gz"
      sha256 "$darwin_arm64"
    end
    on_intel do
      url "$url/squeeze_darwin_amd64.tar.gz"
      sha256 "$darwin_amd64"
    end
  end

  on_linux do
    on_arm do
      url "$url/squeeze_linux_arm64.tar.gz"
      sha256 "$linux_arm64"
    end
    on_intel do
      url "$url/squeeze_linux_amd64.tar.gz"
      sha256 "$linux_amd64"
    end
  end

  def install
    bin.install "squeeze"
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/squeeze --version")
    assert_match "error: boom", pipe_output(bin/"squeeze", "error: boom\n", 0)
  end
end
FORMULA
