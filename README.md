# Neovim Is All You Need

## Introduction

This project provides a **minimalist, dependency-free Neovim configuration** for systems programming (C/C++, Zig, Rust), theorem proving (Lean 4), and scripting (Python).

Unlike modern "batteries-included" distributions, this setup **rejects package managers** (like lazy.nvim, packer, or mason) in favor of **Git Submodules** and native `runtimepath` / `vim.lsp.start` management. It is designed to give the user full control over the editor environment with zero third-party language server wrappers.

> ⚠️ **Toolchain Requirement (Systems Programming)**
> C/C++ development in this configuration is strictly optimized for the **LLVM Ecosystem**.
> It enforces `clang` for building and `lldb` for debugging to ensure 100% compatibility with `clangd`.

---

## Setup & Requirements

- **OS**: Linux / macOS
- **Editor**: Neovim 0.11.0+
- **Toolchains & Runtimes**:
  - **C/C++**: LLVM (`clang`, `clang++`, `lldb`)
  - **Rust / Zig**: `rust-analyzer`, `zls`
  - **Lean 4**: `elan` / `lake` (provides built-in `lake serve` LSP & semantic tokens)
  - **Python**: Standard `python3` (Zero external packages; uses built-in `python3complete` & `pdb`)
- **System Utilities**:
  - `git`, `curl`, `tar`, `unzip` (Required for installation script)
  - `treesitter-cli` (Required for syntax parser compilation)
- **Build System (C/C++)**: CMake or Makefiles (with compilation-database generator like `bear` for indexing)

---

## Overview

Workflow:

1. Clone the repository to the config directory
2. Initialize Git submodules (plugins)
3. Run `sh install_codelldb.sh`
4. Configure project toolchains (`compile_commands.json` for C/C++, `lake build` for Lean 4)
5. Develop with native LSP, Semantic Highlighting & DAP/PDB support

---

## 1. Installation

This repository replaces your `~/.config/nvim`.

### Clone & Initialize
Since plugins are managed as submodules, you must clone recursively or initialize them after cloning.

```bash
# Clone to local config
git clone https://github.com/UsQuake/neovim_is_all_you_need ~/.config/nvim

# Initialize and fetch all plugins (submodules)
cd ~/.config/nvim
git submodule update --init --recursive

# Install CodeLLDB Adapter (No sudo required)
sh install_codelldb.sh
```

---

## 2. The Toolchain Philosophy

### Systems Programming: "Build with Clang, Debug with LLDB"
This setup intentionally avoids mixing GCC with `clangd` (which causes header parsing errors, flag mismatches, and broken intellisense).
- **LSP**: `clangd` reads flags intended for `clang` via `compile_commands.json`, ensuring 100% accurate diagnostics.
- **Debugger**: Binaries built with Clang contain DWARF info best understood by `lldb`. This config uses `nvim-dap` configured for `codelldb`/`lldb`.

### Theorem Proving & Scripting: Native & Zero-Dependency
- **Lean 4**: Connects directly to Lean's built-in language server (`lake serve`) via native `vim.lsp.start`—no external Lean plugins or `nvim-lspconfig` required. Compiler-level semantic tokens handle syntax highlighting automatically.
- **Python**: Rejects third-party LSPs (`pyright`, etc.) and virtual environment wrappers. Relies purely on Treesitter highlighting, built-in omni-completion (`python3complete#Complete`), and standard library debugging (`breakpoint()` + `python3 -m pdb`).

---

## 3. Project Configuration

### C/C++: CMake Example
Do not use `gcc`. Explicitly set the compilers to `clang` and `clang++`.

```bash
# Generate build files with Clang
cmake -S . -B build \
    -DCMAKE_C_COMPILER=clang \
    -DCMAKE_CXX_COMPILER=clang++ \
    -DCMAKE_EXPORT_COMPILE_COMMANDS=1

# Link the compilation database to root
ln -sf build/compile_commands.json .
```

### C/C++: Makefile (via Bear)
If you use raw `Makefiles`, use [Bear](https://github.com/rizsotto/Bear) to intercept build commands.

```bash
# 1. Clean previous build
make clean

# 2. Generate compile_commands.json using Bear
# Note: Ensure your Makefile uses clang/clang++ (e.g., CC=clang CXX=clang++)
bear -- make
```

### Lean 4: Lake Project
Ensure your project contains a `lean-toolchain` and `lakefile.toml` (or `lakefile.lean`). Run an initial build so `lake serve` can resolve dependencies and emit semantic tokens cleanly.

```bash
lake build
```

### Python: Native Execution & Debugging
No project configuration file is needed.
- Place `breakpoint()` anywhere in your Python script.
- Run (`<leader>r`) or launch interactive `pdb` (`<leader>d`) directly in a split terminal.

---

## Directory Structure

Plugins are located in the native Neovim pack directory, loaded automatically on startup.

```text
~/.config/nvim/
├── init.lua
├── install_codelldb.sh      # Downloader script
├── codelldb/                # (Generated) Debugger binary (Ignored by Git)
├── ftplugin/
│   └── python.lua           # Native Python settings, omni-complete & pdb mappings
├── lua/
│   ├── appearance.lua       # UI & Colorscheme settings
│   ├── dap_setup.lua        # Debug Adapter (CodeLLDB) setup
│   ├── keymaps.lua          # Global keymappings
│   ├── lsp_setup.lua        # Native LSP (clangd, rust-analyzer, zls, leanls)
│   └── treesitter_setup.lua # Syntax highlighting & parsing
└── pack/plugins/start/
    ├── nvim-treesitter
    ├── nvim-dap
    ├── nvim-dap-ui
    ├── nvim-nio
    └── nvim-dap-virtual-text
```

---

## References

- Neovim Git Submodule Guide
  https://github.com/neovim/neovim
- Clangd Installation & Setup
  https://clangd.llvm.org/
- Bear (Build EAR)
  https://github.com/rizsotto/Bear
- Microsoft Debug Adapter Protocol
  https://microsoft.github.io/debug-adapter-protocol/
- Lean 4 Toolchain (`elan` / `lake`)
  https://github.com/leanprover/elan
