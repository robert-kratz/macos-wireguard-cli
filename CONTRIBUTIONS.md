# Contributing

## Set up the project

Clone the repository and run `./tests/smoke.sh` on a Mac. The smoke test installs the CLI into a temporary directory, creates synthetic profiles, and cleans up afterward. For live tunnel tests, install the WireGuard tools described in the [README](README.md) and use a test profile you control.

## Check your changes

Run the following checks before submitting a pull request.

```bash
bash -n bin/wireguard
bash -n install.sh
bash -n tests/smoke.sh
./tests/smoke.sh
```

If ShellCheck is installed, also run `shellcheck bin/wireguard install.sh tests/smoke.sh`. Write user-facing text in English and update the README when a command or installation step changes.

## Report an issue or submit a pull request

Include your macOS version, the WireGuard tools version, the commands you ran, and what you expected to happen. Use a minimal example with synthetic keys and endpoints. Avoid sharing real configuration files, router screenshots with sensitive details, or private network identifiers. In pull requests, summarize the behavior change and list the checks you ran.
