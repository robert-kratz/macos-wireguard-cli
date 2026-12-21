# Repository instructions

- Keep the CLI, installer output, tests, and public documentation in English.
- Keep the scripts compatible with the Bash 3.2 interpreter shipped with macOS. Use the existing WireGuard tools to manage tunnels and avoid adding package dependencies for profile commands.
- Preserve the command syntax, profile storage conventions, and IPv4 and IPv6 split-tunnel behavior unless the task calls for a change.
- Treat WireGuard configuration files as credentials. Use synthetic configurations in tests and avoid logging, collecting, or publishing real keys and endpoint details.
- Validate changes with `bash -n` on each changed shell script and run `./tests/smoke.sh` on macOS. Run ShellCheck if it is available. Keep live tunnel testing limited to profiles and networks the operator has authorized.
- Keep local project logs in `protokoll/`. That folder is excluded from Git.
- Commit or push only when explicitly instructed to do so.
