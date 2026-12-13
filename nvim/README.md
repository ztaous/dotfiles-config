# Neovim

Neovim configuration used by this dotfiles repository.

## Requirements

The full setup installs the required command-line tools. When running
`./run.sh nvim` by itself, ensure these are available:

- Neovim 0.12 or newer
- Git
- ripgrep and fd
- A C compiler
- Tree-sitter CLI 0.26.1 or newer

`clangd` is required for C and C++ language support. A Nerd Font is optional
for file icons.

On Linux, package setup uses upstream editor releases when the available
versions fall below these requirements. The repo's Bash config exposes the
fallback binaries from `~/.local/share/dotfiles/editor`.

## Setup

Run `./run.sh nvim` from the root of the dotfiles repository, then open
Neovim. lazy.nvim installs missing plugins on the first start.

## Language support

Language servers are configured for C, C++, Java, Python, Rust, SQL,
JavaScript, TypeScript, and Lua. On the first file open, Mason checks for `jdtls`, `pyright`, `rust-analyzer`, `sqls`, `vtsls`, and `lua-language-server` and installs any that are missing. `clangd` must be available on `PATH`.

For Java language support, make a JDK compatible with the installed `jdtls` version available through `JAVA_HOME` or on `PATH`.

## Keybindings

The leader key is `Space`.

### Files

- `<leader>e`: toggle the file explorer
- `<leader>ff`: find files
- `<leader>fg`: search text
- `<leader>fr`: open recent files
- `<leader>fb`: search open buffers
- `<leader>Ls`: search symbols in the current file
- `<leader>LS`: search symbols in the workspace

### Buffers and tabs

- `<leader>bb`: open the alternate buffer
- `<leader>bd`: delete the current buffer
- `<leader>tn`: create a tab
- `<leader>tc`: close the current tab

### Code

- `gd`: go to definition
- `gr`: list references
- `K`: show information for the item under the cursor
- `<leader>rn`: rename a symbol
- `<leader>ca`: show code actions
- `<leader>cd`: show the diagnostic under the cursor
- `<leader>cD`: list diagnostics
- `[d` / `]d`: previous or next diagnostic
- `<C-Space>`: request completion
- `<C-n>` / `<C-p>`: move through completion results
- `<C-y>`: accept a completion
- `<leader>cf`: format the current buffer

### Git

- `[c` / `]c`: previous or next hunk
- `<leader>gh`: preview a hunk
- `<leader>gs`: stage a hunk
- `<leader>gS`: stage the current file
- `<leader>gr`: reset a hunk
- `<leader>gd`: diff the current file, with a three-way diff for conflicts
- `<leader>gD`: review repository changes against `HEAD` in a side-by-side tab
- `<leader>gB`: show blame

#### Review controls

- `Enter` or a click on a file previews its diff and keeps focus in the file list.
- `]f` and `[f` move to the next or previous changed file.
- `q` or `:q` closes the review tab from any pane.
- `:close` closes the current pane.
- `:Gitsigns diff <base>..<commit>` compares two commits.

### Tools

- `<leader>l`: open Lazy
- `<leader>m`: open Mason

## Formatters

- Java: Eclipse JDT through `jdtls` (four-space indentation)
- C and C++: `clang-format`
- Go: `gofmt`
- Rust: `rustfmt`
- Python: `ruff`
- JavaScript and TypeScript: `prettier`
- Lua: `stylua`
- Bash: `shfmt`
- Kotlin: `ktlint`
- SQL: `sqlfluff`. Set the project dialect in its SQLFluff configuration, such as `dialect = postgres` under `[sqlfluff]` in `.sqlfluff`.

## Appearance

The built-in colorscheme is used by default. A colorscheme selected with
`:colorscheme` is restored on the next start.

## Plugins

| Plugin | Purpose |
|---|---|
| lazy.nvim | Plugin management |
| nightfox.nvim, rose-pine, gruvbox.nvim, melange-nvim, kanagawa.nvim | Colorschemes |
| nvim-tree | File explorer |
| telescope.nvim | File, text, buffer, and symbol search |
| nvim-treesitter | Syntax parsing |
| which-key.nvim | Keybinding hints |
| mason.nvim, mason-lspconfig.nvim, nvim-lspconfig | Language servers and development tools |
| conform.nvim | Formatting |
| gitsigns.nvim | Git changes, staging, and review |
| nvim-autopairs, nvim-surround | Pair and surrounding-text editing |
