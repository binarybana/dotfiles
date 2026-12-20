# Jason Dotfiles

## New machine

1. Install 1Password, then turn on its SSH agent and CLI integration
   (Settings → Developer).
2. Run `./install.sh`, then `mise install`.
3. Pull in the private dotfiles (1Password's SSH agent must be running):

   ```
   export SSH_AUTH_SOCK=~/.1password/agent.sock
   homeshick clone git@github.com:binarybana/dotfiles-private.git
   homeshick link -f dotfiles-private
   ```

   Then follow the checklist in its README.

## Package cooldowns

Most malicious releases are caught within days, so package managers here ignore
anything published in the last 7 days.

| Tool  | File                         | Needs       |
|-------|------------------------------|-------------|
| npm   | `.npmrc` (in dotfiles-private) | npm 11.10+  |
| Bun   | `.bunfig.toml`               |             |
| uv    | `.config/uv/uv.toml`         |             |
| cargo | `.cargo/config.toml`         | cargo 1.100+ |
| mise  | `.config/mise/config.toml`   |             |

- `.default-npm-packages` makes mise install npm 11 with each new Node version.
- `cargo install` ignores the cooldown.
- `.cargo/config.toml` also links with `clang` and `wild` on x86_64 Linux. mise
  installs `wild`; install `clang` from the system package manager.

## Secrets

This repo is public. Never put API keys in env files, shell config or this repo;
use `op://` references. `~/.npmrc` lives in dotfiles-private because `npm login`
writes tokens into it. Before pushing:

```
mise x gitleaks -- gitleaks git
```

## Optional

```
# Rustup
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```
