# Jason Dotfiles

## New machine

1. Install 1Password, then turn on its SSH agent and CLI integration
   (Settings → Developer).
2. Run `./install.sh`, then `mise install`.
3. Clone the private dotfiles with homeshick and follow the checklist there.

## Package cooldowns

Most malicious releases are caught within days, so package managers here ignore
anything published in the last 7 days.

| Tool  | File                         | Needs       |
|-------|------------------------------|-------------|
| npm   | `.npmrc`                     | npm 11.10+  |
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
use `op://` references. `npm login` writes a token to `~/.npmrc`, which is linked
here, so use a project-level `.npmrc` or an env var instead. Before pushing:

```
mise x gitleaks -- gitleaks git
```

## Optional

```
# Rustup
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```
