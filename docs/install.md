# Install

squeeze is one static binary with no runtime dependency. Each [release](https://github.com/cauebraz/squeeze/releases) has these files:

| File | Platform |
|---|---|
| `squeeze_linux_amd64.tar.gz` | Linux, x86-64 |
| `squeeze_linux_arm64.tar.gz` | Linux, arm64 |
| `squeeze_darwin_amd64.tar.gz` | macOS, Intel |
| `squeeze_darwin_arm64.tar.gz` | macOS, Apple silicon |
| `checksums.txt` | SHA-256 of every archive |

The file names carry no version, so `releases/latest/download/<file>` is always the newest release and `releases/download/<version>/<file>` is one version.

Windows has no binary: the test suite does not run there yet. `go install` builds one, untested.

## Binary

```
asset="squeeze_$(uname -s | tr A-Z a-z)_$(uname -m | sed 's/x86_64/amd64/; s/aarch64/arm64/').tar.gz"
curl -fsSLO "https://github.com/cauebraz/squeeze/releases/latest/download/$asset"
curl -fsSLO https://github.com/cauebraz/squeeze/releases/latest/download/checksums.txt
shasum -a 256 --ignore-missing -c checksums.txt
tar -xzf "$asset" squeeze
sudo install squeeze /usr/local/bin/squeeze
squeeze --version
```

- Where `shasum` is missing, as on Alpine, use `sha256sum --ignore-missing -c checksums.txt`.
- Without `sudo`: `install -D squeeze ~/.local/bin/squeeze` on Linux, or `mkdir -p ~/.local/bin && install squeeze ~/.local/bin/squeeze` on macOS, with `~/.local/bin` on `PATH`.
- For one version, such as in CI, replace `latest/download` with `download/<version>` in both URLs.
- macOS: a file saved by a browser carries the quarantine attribute and Gatekeeper blocks it, as the binary is not notarized. `curl` sets no such attribute; for a browser download run `xattr -d com.apple.quarantine squeeze`.

With the GitHub CLI:

```
gh release download --repo cauebraz/squeeze --pattern 'squeeze_linux_amd64.tar.gz' --pattern checksums.txt
```

## Provenance

The release workflow signs a build provenance attestation for every archive. To check that an archive was built by this repository's workflow:

```
gh attestation verify "$asset" --repo cauebraz/squeeze
```

## Go

```
go install github.com/cauebraz/squeeze/cmd/squeeze@latest
go install github.com/cauebraz/squeeze/cmd/squeeze@<version>
```

Go 1.27 or newer. The binary goes to `$(go env GOPATH)/bin`.

## From source

```
git clone https://github.com/cauebraz/squeeze
cd squeeze
just build
```

`bin/squeeze` reports the version from `git describe`.

## Upgrade and uninstall

Run the install commands again to upgrade. To uninstall, delete the binary; squeeze writes no other file unless `--raw-dir` names a directory.
