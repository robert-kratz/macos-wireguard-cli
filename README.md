<img src="assets/wireguard-favicon.png" width="64" height="64" alt="WireGuard">

# macOS WireGuard CLI

Manage WireGuard profiles from the macOS terminal. The CLI runs with the Bash shipped with macOS and uses `wg-quick` and `wireguard-go` to manage tunnels.

## Install from Git

Install the [WireGuard tools](https://www.wireguard.com/install/) with Homebrew, then clone the repository and run the installer as your regular user.

```bash
brew install wireguard-tools
git clone https://github.com/robert-kratz/macos-wireguard-cli.git
cd macos-wireguard-cli
./install.sh
```

The installer copies the executable to `~/.local/bin/wireguard`. If that directory is missing from your `PATH`, add this line to `~/.zshrc` and open a new terminal.

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Run `wireguard --help` to see the available commands. For a different installation directory, pass it to the installer, for example `./install.sh "$HOME/bin"`.

To update, run these commands from your clone.

```bash
git fetch origin
git merge --ff-only origin/main
./install.sh
```

## Enable Tab completion

Add the line for your shell after its `PATH` setup.

| Shell | Startup file | Line to add |
| --- | --- | --- |
| zsh | `~/.zshrc` | `source <(wireguard --completion zsh)` |
| Bash | `~/.bashrc`, or `~/.bash_profile` for macOS login shells | `eval "$(wireguard --completion bash)"` |

Open a new terminal and press **Tab** after `wireguard ` for commands and saved profiles. Completion also works for profile actions, the source profile in `rename` and `delete`, the configuration path in `import`, and the `--routes` flag. Enter new profile names and CIDRs directly.

## Connect to a home network

In a FRITZ!Box, open **Internet → Permit Access → VPN (WireGuard)**, create a connection for a single device, and download the configuration file. Replace `192.168.10.0/24` with your home network's subnet.

```bash
wireguard import home ~/Downloads/wg_config.conf --routes 192.168.10.0/24
wireguard home on
wireguard home status
wireguard home off
```

`--routes` sets the peer's `AllowedIPs` to the supplied IPv4 and IPv6 networks. It removes the profile's DNS and routing-table overrides and configures the tunnel's own addresses as host addresses. This lets macOS keep the current network's DNS and Internet routes while sending traffic for the selected networks through WireGuard. Use the private IP address of each home device to connect. macOS may prompt for your administrator password when turning a tunnel on or off.

`status` reports whether the local tunnel interface is active. Verify reachability by connecting to a service in your home network. For a full subnet test, use another network with a different subnet, such as a phone hotspot. If the subnets overlap, macOS can keep using its local route even while the WireGuard interface is active.

## Manage profiles

| Command | What it does |
| --- | --- |
| `wireguard import work file.conf` | Import a profile with the routes from the file |
| `wireguard list` | List profiles and tunnel status |
| `wireguard rename work office` | Rename an inactive profile |
| `wireguard delete office` | Delete an inactive profile from this Mac |
| `wireguard home routes` | Print the profile's `AllowedIPs` |
| `wireguard home routes 192.168.10.0/24 fd00:10::/64` | Replace the routes of an inactive profile with one peer |

Profile names contain 1–32 characters. Start with a lowercase ASCII letter or digit and use lowercase letters, digits, hyphens, and underscores. Profiles are stored with user-only permissions in `~/.config/wireguard-cli/` or `$XDG_CONFIG_HOME/wireguard-cli/`. The original WireGuard export contains the private key too. Store it privately.

## Test and contribute

Run `./tests/smoke.sh` on macOS to test installation, profile management, split-route configuration, file permissions, concurrent imports, and completion candidates. The smoke test uses temporary profiles and runs without administrator access. See [CONTRIBUTIONS.md](CONTRIBUTIONS.md) for development and reporting guidelines.

## License

The project's code and documentation are available under the [MIT License](LICENSE). The favicon is a third-party asset from the [WireGuard website](https://www.wireguard.com/).
