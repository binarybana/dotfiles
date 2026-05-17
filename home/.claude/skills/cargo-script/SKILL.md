---
name: cargo-script
description: Create self-contained Rust scripts with inline dependency declarations using cargo script. Use when writing Rust utility scripts, CLI tools, or when the user mentions cargo script, rust scripts, inline dependencies, or wants scripts that can be run directly or with 'cargo +nightly -Zscript script.rs'.
compatibility: Requires nightly Rust toolchain with -Zscript flag
metadata:
  author: binarybana
  version: "1.0"
  rfc: "3424"
---

# Cargo Script - Self-Contained Rust Scripts

## Overview

Cargo Script (RFC 3424) allows creating self-sufficient Rust scripts with inline dependency declarations. Scripts can be run directly with `cargo +nightly -Zscript script.rs` without needing separate `Cargo.toml` files or project directories.

**Status**: Available in nightly Rust as an unstable feature. Use `-Zscript` flag to enable.

## Script Frontmatter Format

Add a TOML frontmatter block at the top of `.rs` files using the `---cargo` fence syntax:

```rust
#!/usr/bin/env -S cargo +nightly-2026-01-31 -Zscript
---cargo
[dependencies]
clap = { version = "4.2", features = ["derive"] }
serde = { version = "1.0", features = ["derive"] }
tokio = { version = "1.0", features = ["full"] }

[package]
edition = "2024"
---

use clap::Parser;

#[derive(Parser, Debug)]
#[clap(version)]
struct Args {
    #[clap(short, long, help = "Path to config")]
    config: Option<std::path::PathBuf>,
}

fn main() {
    let args = Args::parse();
    println!("{:?}", args);
}
```

**Important:**
- The block MUST start with `---cargo` and end with `---`
- Use standard `Cargo.toml` TOML syntax for dependencies
- The shebang line is optional but recommended for direct execution
- Package metadata like `edition` goes under `[package]` section

## Complete Working Example

```rust
#!/usr/bin/env -S cargo +nightly-2026-01-31 -q -Zscript
---cargo
package.edition = "2024"
[dependencies]
clap = { version = "4.2", features = ["derive"] }
---

use clap::Parser;

#[derive(Parser, Debug)]
#[clap(version)]
struct Args {
    #[clap(short, long, help = "Path to config")]
    config: Option<std::path::PathBuf>,
}

fn main() {
    let args = Args::parse();
    println!("{:?}", args);
}
```

## Running Scripts

### Method 1: Direct Execution (Recommended)

Make the script executable and run directly:

```bash
chmod +x script.rs
./script.rs
```

The shebang line handles invoking cargo automatically.

### Method 2: Via Cargo

Run through cargo explicitly:

```bash
cargo +nightly -Zscript script.rs
```

Or with arguments:

```bash
cargo +nightly -Zscript script.rs -- --config config.toml
```

**Important**: Global cargo flags must come BEFORE the script path:
- ✅ Correct: `cargo +nightly -Zscript script.rs`
- ❌ Wrong: `cargo script.rs -Zscript` (flags after script name are passed to the script)

## Configuration Options

### Package Metadata

Specify edition, name, and other package settings:

```rust
---cargo
[package]
edition = "2024"
name = "my-script"
version = "0.1.0"
---
```

Or use inline table syntax:

```rust
---cargo
package.edition = "2024"
[dependencies]
regex = "1.0"
---
```

### Dependencies

Standard Cargo dependency syntax is supported:

```rust
---cargo
[dependencies]
# Simple version
regex = "1.10"

# With features
tokio = { version = "1.0", features = ["full", "macros"] }

# Git dependencies
my-lib = { git = "https://github.com/user/repo" }

# Path dependencies (relative to script)
local-crate = { path = "../local-crate" }
---
```

## Shebang Options

### Pinned Nightly Version (Recommended)

```rust
#!/usr/bin/env -S cargo +nightly-2026-01-31 -Zscript
```

Pinning to a specific nightly version is recommended to avoid pulling in new nightly versions on every script invocation, which would trigger unnecessary recompilations.

### Latest Nightly (Not Recommended)

```rust
#!/usr/bin/env -S cargo +nightly -Zscript
```

Using `+nightly` without a date will check for updates and potentially download new toolchain versions each time the script runs.

### With Quiet Output

```rust
#!/usr/bin/env -S cargo +nightly-2026-01-31 -q -Zscript
```

The `-S` flag allows passing multiple arguments through `env`.

## Important Implementation Notes

### Build Caching

- **Target Directory**: Built from a hash of the literal file path
- Moving or renaming the script triggers a rebuild
- Symlinks are NOT resolved - each symlink path gets its own cache

### Configuration Loading

- Config is loaded ONLY from `CARGO_HOME`, not from current directory
- This differs from regular cargo projects which respect local config

### Known Limitations

As of early 2026, these features are not yet supported:

- `cargo publish` (scripts can't be published to crates.io)
- Workspace support (scripts are standalone only)
- `cargo clippy` integration (in progress)
- Full rust-analyzer support (partial support available)
- Build scripts (`build.rs`)
- Library targets (`[lib]`)
- Proc-macros

For these use cases, use a full Cargo project instead.

## When to Use Cargo Scripts

**Good for:**
- Quick utility tools
- One-off automation tasks
- Data processing scripts
- Examples and demonstrations
- Scripts shared in documentation
- CLI tools you want to distribute as single files

**Not ideal for:**
- Large applications (use proper Cargo projects)
- Projects with multiple modules (use workspaces)
- Libraries to be published on crates.io
- Projects needing proc-macros or build scripts

## Workflow Example

1. **Create a new script:**

```bash
touch analyze.rs
chmod +x analyze.rs
```

2. **Add the shebang and frontmatter:**

```bash
cat > analyze.rs << 'EOF'
#!/usr/bin/env -S cargo +nightly-2026-01-31 -Zscript
---cargo
[dependencies]
serde = { version = "1.0", features = ["derive"] }
serde_json = "1.0"
---

use serde::Deserialize;

#[derive(Deserialize, Debug)]
struct Data {
    name: String,
}

fn main() {
    println!("Script ready!");
}
EOF
```

3. **Run the script:**

```bash
./analyze.rs
```

Cargo will automatically:
- Parse the frontmatter
- Download and compile dependencies
- Cache the build
- Execute your code

4. **Share the script** - It's completely self-contained! Anyone with nightly Rust can run it.

## Pinning Nightly Version

**Always pin a specific nightly version** in the shebang to avoid performance issues:

```rust
#!/usr/bin/env -S cargo +nightly-2026-01-31 -Zscript
```

**Why pin?** Using `+nightly` without a date will check for and potentially download new nightly toolchain versions on every script invocation. This causes:
- Unnecessary network requests
- Toolchain downloads when updates are available
- Full recompilations with the new toolchain version
- Slower script startup times

Pinning to a specific nightly avoids these issues and keeps your script fast. As a side benefit, it also ensures reproducible builds across different machines and time periods.

## Syntax Evolution Note

**Historical Context**: Earlier versions of the RFC (RFC 3424) proposed using doc-comment syntax with `//! ```cargo`. This syntax was removed in favor of the frontmatter approach (`---cargo`). Always use the frontmatter syntax with nightly cargo.
