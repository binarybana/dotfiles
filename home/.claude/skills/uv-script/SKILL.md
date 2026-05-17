---
name: uv-script
description: Create self-contained Python scripts with inline PEP 723 dependency declarations using uv. Use when writing Python utility scripts, data analysis scripts, or when the user mentions uv, inline dependencies, or wants scripts that can be run with 'uv run script.py'.
metadata:
  author: binarybana
  version: "1.0"
---

# uv Python Script Dependency Management

## Overview

Use `uv` to create self-sufficient Python scripts with inline dependency declarations. Scripts can be run directly with `uv run <script>.py` without needing separate requirements files or virtual environments.

## Script Metadata Format

Add a PEP 723 inline script metadata block at the top of Python files using TOML syntax:

```python
# /// script
# dependencies = [
#   "requests<3",
#   "rich",
#   "pandas>=2.0",
# ]
# requires-python = ">=3.11"
# ///

import requests
import rich

# Your code here...
```

**Important:**
- The block MUST start with `# /// script` and end with `# ///`
- The `dependencies` field must be present (use empty list `[]` if no dependencies)
- Version constraints follow standard pip syntax

## Adding Dependencies

### Manual Method
Edit the script to add dependencies in the metadata block:

```python
# /// script
# dependencies = [
#   "httpx",
#   "typer[all]",
# ]
# ///
```

### Automatic Method
Use `uv add --script` to automatically insert or update the metadata block:

```bash
uv add --script example.py 'requests<3' 'rich'
```

This command will:
- Create the metadata block if it doesn't exist
- Add the specified dependencies to the block
- Preserve existing dependencies

## Locking Dependencies

For reproducible builds, lock the dependencies:

```bash
uv lock --script example.py
```

This creates `example.py.lock` with exact versions. The lockfile is automatically used by:
- `uv run example.py`
- `uv add --script example.py <package>`
- `uv tree --script example.py`
- `uv export --script example.py`

## Python Version Requirements

Specify required Python version in the metadata:

```python
# /// script
# requires-python = ">=3.12"
# dependencies = []
# ///
```

uv will automatically download and use the correct Python version if needed.

## Running Scripts

Simply run with:

```bash
uv run example.py
```

uv will:
1. Read the inline metadata
2. Create a temporary virtual environment
3. Install dependencies (from lockfile if present)
4. Execute the script

## Reproducibility Options

For deterministic dependency resolution, add `exclude-newer` to limit package distributions by date:

```python
# /// script
# dependencies = ["requests"]
#
# [tool.uv]
# exclude-newer = "2024-01-15T00:00:00Z"
# ///
```

## When to Use This Feature

**Good for:**
- Quick utility scripts
- Data analysis scripts
- Automation scripts
- Scripts shared with others (single file with all dependencies)
- Scripts in blog posts or documentation

**Not ideal for:**
- Large applications (use pyproject.toml instead)
- Scripts with many dependencies (can get verbose)

## Workflow Example

1. Create a new script:
```bash
touch analyze_data.py
```

2. Add dependencies:
```bash
uv add --script analyze_data.py pandas polars matplotlib
```

3. Lock for reproducibility:
```bash
uv lock --script analyze_data.py
```

4. Edit and run:
```bash
# Edit analyze_data.py
uv run analyze_data.py
```

5. Share the script (and optionally the .lock file) - it's fully self-contained!

## Tips

- Include `requires-python` to ensure compatibility
- Lock scripts that need reproducible results
- Use version constraints for critical dependencies
- The metadata block can include comments for documentation
- Scripts remain valid Python and can be edited normally

## Complete Example

```python
# /// script
# dependencies = [
#   "requests>=2.31",
#   "rich",
# ]
# requires-python = ">=3.11"
# ///

import requests
from rich.console import Console

console = Console()

def fetch_data(url: str) -> dict:
    response = requests.get(url)
    response.raise_for_status()
    return response.json()

if __name__ == "__main__":
    console.print("[bold green]Fetching data...[/bold green]")
    data = fetch_data("https://api.example.com/data")
    console.print(data)
```

Run with: `uv run script.py`
