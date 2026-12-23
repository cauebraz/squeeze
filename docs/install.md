# Install

| With | Command |
|---|---|
| Homebrew, macOS or Linux | `brew install cauebraz/tap/squeeze` |
| Script, macOS or Linux | `curl -fsSL https://raw.githubusercontent.com/cauebraz/squeeze/main/scripts/install.sh \| sh` |
| Go 1.27 or newer | `go install github.com/cauebraz/squeeze/cmd/squeeze@latest` |

squeeze is one static binary with no runtime dependency, for amd64 and arm64. `squeeze --version` checks the install.

Windows has no binary: the test suite does not run there yet. `go install` builds one, untested.

## Script

[scripts/install.sh](../scripts/install.sh) downloads the archive for your system, checks its SHA-256 against the release's `checksums.txt` and installs `squeeze` to `~/.local/bin`, without `sudo`. It prints the line to add when that directory is not on `PATH`. `SQUEEZE_INSTALL_DIR` picks another directory:

```
curl -fsSL https://raw.githubusercontent.com/cauebraz/squeeze/main/scripts/install.sh | SQUEEZE_INSTALL_DIR="$HOME/bin" sh
```

## Agent skill

The skill tells a coding agent when to pipe a command through squeeze and which command to run. It needs the binary; without it, the agent runs the tool as is and says how to install squeeze.

| With | Install | Upgrade | Uninstall |
|---|---|---|---|
| [skills](https://github.com/vercel-labs/skills), any agent | `npx skills add cauebraz/squeeze -g` | `npx skills update squeeze -g` | `npx skills remove squeeze -g` |
| Claude Code plugin | `claude plugin install squeeze --marketplace cauebraz/squeeze` | `claude plugin update squeeze@cauebraz` | `claude plugin uninstall squeeze@cauebraz` |

Without `-g`, `npx skills` installs for the current project only. It reads the skill from `main`; the plugin follows the releases.

## One version

For CI and other setups that need the same version every time:

<!-- x-release-please-start-version -->
```
curl -fsSL https://raw.githubusercontent.com/cauebraz/squeeze/main/scripts/install.sh | sh -s -- v0.2.0
go install github.com/cauebraz/squeeze/cmd/squeeze@v0.2.0
```
<!-- x-release-please-end -->

## Upgrade and uninstall

| Installed with | Upgrade | Uninstall |
|---|---|---|
| Homebrew | `brew upgrade squeeze` | `brew uninstall squeeze` |
| Script | run it again | `rm ~/.local/bin/squeeze` |
| Go | `go install` again | `rm "$(go env GOPATH)/bin/squeeze"` |

squeeze writes no other file unless `--raw-dir` names a directory.

## Manual download

Each [release](https://github.com/cauebraz/squeeze/releases) has `squeeze_<os>_<arch>.tar.gz` for `linux` and `darwin`, `amd64` and `arm64`, and `checksums.txt` with their SHA-256. The file names carry no version, so `releases/latest/download/<file>` is always the newest release and `releases/download/<version>/<file>` is one version.

macOS: a file saved by a browser carries the quarantine attribute and Gatekeeper blocks it, as the binary is not notarized. Run `xattr -d com.apple.quarantine squeeze`. Homebrew and the script do not set the attribute.

## Provenance

The release workflow signs a build provenance attestation for every archive. To check that this repository's workflow built one:

```
gh release download --repo cauebraz/squeeze --pattern 'squeeze_linux_amd64.tar.gz'
gh attestation verify squeeze_linux_amd64.tar.gz --repo cauebraz/squeeze
```

## From source

```
git clone https://github.com/cauebraz/squeeze
cd squeeze
just build
```

`bin/squeeze` reports the version from `git describe`.
