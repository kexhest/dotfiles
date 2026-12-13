# dotfiles

> .files, sensible hacker defaults for macOS. Inspired by [Mathias Bynens's dotfiles](https://github.com/mathiasbynens/dotfiles).

Used on two machines: a laptop (`mac`) and a Mac mini homelab server (`server`). Services on the server are configured in the homelab repo, not here.

## Layout

- `home/` is symlinked into `$HOME` by `script/sync`, so edits made in `$HOME` land in this repo.
- `Brewfile` is for both machines; `Brewfile.mac` and `Brewfile.server` are per machine. Language runtimes come from mise (`home/.config/mise/config.toml`), not Homebrew.
- Per-machine settings and secrets stay out of the repo:
  - `~/.gitconfig`: `user.email`, credential helpers, work `includeIf`. Git reads it after `~/.config/git/config`.
  - `~/.zshrc.local`: sourced at the end of `.zshrc`. Prefer Keychain lookups to plaintext: `security add-generic-password -s NAME -a "$USER" -w`, then `$(security find-generic-password -s NAME -a "$USER" -w)`.
  - Project secrets such as `ANTHROPIC_API_KEY` go in that project's `mise.toml`, not the global shell (a global key can make Claude Code bill the API instead of the subscription):

    ```toml
    [env]
    ANTHROPIC_API_KEY = "{{ exec(command='security find-generic-password -s ANTHROPIC_API_KEY -a $USER -w') }}"
    ```

- After adding a file under `home/`, run `./script/sync` again: it links files one by one.

## Installation

Do steps 1–5 at the machine itself: they ask for passwords and macOS permission dialogs. The rest also works over SSH. Steps marked *(server)* are for the Mac mini only.

1. Install Xcode command line tools: `xcode-select --install`
1. Clone the repo: `git clone https://github.com/kexhest/dotfiles ~/Developer/dotfiles && cd ~/Developer/dotfiles`
1. Install [Homebrew](https://brew.sh/), put it on the PATH of this shell with `eval "$(/opt/homebrew/bin/brew shellenv)"`, then install this machine's packages: `./script/brew mac` or `./script/brew server`
1. Set macOS defaults: `./script/macos <computer-name>`
1. *(server)* Configure the server: `./script/server`. It turns on Remote Login, which must be on before FileVault (step 12). If `systemsetup` is refused, give the terminal Full Disk Access and rerun. Also turn on Screen Sharing in System Settings > General > Sharing.
1. Link the dotfiles: `./script/sync`, then create `~/.gitconfig` for this machine:

    ```ini
    [user]
    	email = you@example.com
    ```

1. Create this machine's SSH key and log in to GitHub, uploading the key: `ssh-keygen -t ed25519 -C <computer-name>`, then `gh auth login` (choose SSH).
1. Register the key for commit signing: `gh auth refresh -h github.com -s admin:ssh_signing_key`, then `gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title <computer-name>`
1. Install runtimes: `mise install`
1. Open `nvim` once and wait: it installs its plugins, parsers and language servers on the first normal start.
1. *(server)* Join the tailnet with a `tag:server` auth key, as described in the homelab repo's `docs/mac-mini.md`. Not a plain `sudo tailscale up`: that logs the server in as you, and the login expires.
1. [Turn on FileVault](https://support.apple.com/en-us/HT204837). *(server)* Then test the reboot path before relying on it (see below).
1. Install any remaining software updates: `sudo softwareupdate --install --all`

Don't run `brew bundle cleanup --force`: apps installed outside the Brewfiles would be removed.

## Server: FileVault and reboots

- After a reboot the Mac mini waits for the FileVault unlock. `ssh` in with your password to unlock it, then check whether your user session started with `launchctl print gui/$(id -u)`. OrbStack, Ollama and anything else running as your user only start once you are logged in; if the session didn't start, log in through Screen Sharing.
- Keep SSH password authentication on: the FileVault unlock asks for your password.
- Nothing on the disk runs before the unlock, Tailscale included. To unlock from outside the LAN, SSH to the NAS or Pi over Tailscale and from there to the Mac mini's LAN address.
- Do the first reboot test while you can still reach the machine physically.

## Laptop only

1. Set up settings sync in Visual Studio Code.
1. Disable "Load remote content in messages" in Mail.
1. Turn off Handoff, and set "Recent items" to None in General settings.
1. Keep messages for 30 days in Messages settings.
1. Set up Internet Accounts.
