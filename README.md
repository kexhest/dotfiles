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

1. Install Xcode command line tools: `xcode-select --install`
1. [Generate an SSH key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent): `ssh-keygen -t ed25519 -C "your_email@example.com"`
1. Install [Homebrew](https://brew.sh/), then the packages for this machine: `./script/brew mac` or `./script/brew server`
1. Set macOS defaults: `./script/macos <computer-name>`
1. Link the dotfiles: `./script/sync`, then create `~/.gitconfig` with `user.email`.
1. Register the SSH key for commit signing: `gh auth refresh -h github.com -s admin:ssh_signing_key`, then `gh ssh-key add ~/.ssh/id_ed25519.pub --type signing --title <computer-name>`
1. Install runtimes: `mise install`
1. [Turn on FileVault](https://support.apple.com/en-us/HT204837).
1. Install any remaining software updates: `sudo softwareupdate --install --all`

Don't run `brew bundle cleanup --force`: apps installed outside the Brewfiles would be removed.

## Server only

1. Configure the server: `./script/server`
1. Turn on Screen Sharing in System Settings > General > Sharing, to log in after a FileVault unlock.
1. Test the reboot path before relying on it: reboot, `ssh` in to unlock FileVault, then check whether your user session started with `launchctl print gui/$(id -u)`. OrbStack, Ollama and anything else running as your user only start once you are logged in.
1. Keep SSH password authentication on until that test passes: the FileVault unlock asks for your password.
1. Nothing on the disk runs before the FileVault unlock, Tailscale included. To unlock from outside the LAN, SSH to the NAS or Pi over Tailscale and from there to the Mac mini's LAN address.
1. Join the tailnet once: `sudo tailscale up`

## Laptop only

1. Install third-party libraries with npm: `./script/npm`
1. Set up settings sync in Visual Studio Code.
1. Disable "Load remote content in messages" in Mail.
1. Turn off Handoff, and set "Recent items" to None in General settings.
1. Keep messages for 30 days in Messages settings.
1. Set up Internet Accounts.
