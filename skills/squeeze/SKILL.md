---
name: squeeze
description: Compacts long command output before you read it. Use whenever you are about to run tests, a Terraform plan or validate, a linter or security scanner, a Docker build, pre-commit or kubectl get -o json, or read a CI log - pipe the command through squeeze, for example `go test -json ./... | squeeze` or `cat ci.log | squeeze`. Reads go test, pytest, Jest, Vitest, JUnit XML, Terraform, TFLint, Trivy, Checkov, npm audit, pre-commit, BuildKit, kubectl and GitHub Actions logs.
license: MIT
compatibility: Requires the squeeze binary (brew install cauebraz/tap/squeeze).
---

# squeeze

squeeze reads a tool's output on stdin, detects the format and prints every change, failure and decision. Read its output instead of the tool's.

If the shell does not find `squeeze`, run the tool without it and tell the user how to install it: `brew install cauebraz/tap/squeeze`.

## Commands

A saved log or report: `squeeze < ci.log`. By format:

- `tfplan`: `terraform show -json plan.out | squeeze`
- `tfstate`: `terraform show -json | squeeze`, `terraform output -json | squeeze`
- `tfvalidate`: `terraform validate -json | squeeze`
- `tflint`: `tflint --format json | squeeze`
- `ghactions`: `gh run view <run-id> --log-failed | squeeze`
- `buildkit`: `docker buildx build --progress=plain . 2>&1 | squeeze`
- `jest`: `npx jest --json 2>/dev/null | squeeze`, `npx vitest run --reporter=json --outputFile=/dev/stdout | squeeze`
- `junit`: `squeeze < report.xml`
- `kubectl`: `kubectl get pods,deploy,jobs -o json | squeeze`
- `npmaudit`: `npm audit --json | squeeze`
- `precommit`: `pre-commit run --all-files 2>&1 | squeeze`
- `checkov`: `checkov -d . -o json | squeeze`
- `trivy`: `trivy fs --format json . | squeeze`
- `pytest`: `pytest 2>&1 | squeeze`
- `tfjson`: `terraform plan -json | squeeze`, `terraform test -json | squeeze`
- `gotest`: `go test -json ./... 2>&1 | squeeze`
- `generic`: any other long text, such as `npm test 2>&1 | squeeze`

## Rules

- After a pipe, `$?` is squeeze's exit code, not the tool's. Start the command with `set -o pipefail;`, or add `--fail-on error,fail` to exit 3 on a failure.
- When squeeze reports cut lines, rerun with the flag it names, such as `--max-attrs 0`, only if what you need is not in the output.
- Skip squeeze when the output is a few lines: it saves nothing there.
- `squeeze <format> -h` lists a format's flags.
