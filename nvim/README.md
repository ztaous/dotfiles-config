# Neovim

Neovim uses `Space` as the leader key. The main groups are `Space f`
for search, `Space c` for code actions and diagnostics, and `Space g`
for Git.

## Navigation

With a file open, `Space ff` and `Space fg` start [Telescope](lua/plugins/telescope.lua)
at the [project root](lua/config/root.lua). The Git root takes priority
over a nested `package.json` or `go.mod`. Without a project marker,
the search starts in the file's directory.

An unnamed buffer uses the current directory. The file explorer uses
its own root.

| Key | Action |
|---|---|
| `Space e` | Toggle the [file explorer](lua/plugins/nvimtree.lua) |
| `Space ff` | Find files |
| `Space fg` | Search text |
| `Space fr` | Recent files |
| `Space fb` | Search open buffers |
| `Space Ls` | Search file symbols |
| `Space LS` | Search workspace symbols |
| `Space bb` | Alternate buffer |
| `Space bd` | Delete buffer |
| `Space tn` | New tab |
| `Space tc` | Close tab |
| `Esc Esc` | Leave terminal input mode |

## Code

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gri` | Go to implementation |
| `grt` | Go to type definition |
| `grr` | List references |
| `Ctrl-o` / `Ctrl-i` | Go back / forward |
| `K` | Hover documentation |
| `Space rn` | Rename symbol |
| `Space ca` | Code actions |
| `Space cd` | Show current diagnostic |
| `Space cD` | List diagnostics |
| `[d` / `]d` | Previous / next diagnostic |
| `Ctrl-Space` | Trigger completion in insert mode |
| `Ctrl-n` / `Ctrl-p` | Next / previous suggestion |
| `Ctrl-y` | Accept suggestion |
| `Space cf` | Format buffer |

## Git review

`Space gd` opens a diff beside the current file. `Space gD`, `Space gR`
and `Space gP` open a review tab with a file list and two panes labelled
**Before** and **After**.

| Comparison | Changes shown |
|---|---|
| `Space gd` | Current file, with a three-way comparison during conflicts |
| `Space gD` | Uncommitted changes since `HEAD` |
| `Space gR` | Uncommitted changes and unpushed commits, including those inherited from another branch |
| `Space gP` | Uncommitted changes and commits since the branch diverged from the selected target |
| `:Gitsigns diff <base>..<commit>` | Two committed snapshots, excluding local edits |

`Space gP` remembers the last local or remote target selected for each
branch. `Space gR` uses Git's local view of the remotes. If there is no
pushed commit to compare against, it falls back to local `main` or
`master`, then to uncommitted changes alone.

### Review tab

| Key | Action |
|---|---|
| `Enter` or click | Preview a file from the list or toggle a directory |
| `[f` / `]f` | Previous / next changed file |
| `Space e` | Hide or show the changed-file list |
| `q` or `:q` | Close review tab |
| `:close` | Close current pane |

### File changes

| Key | Action |
|---|---|
| `[c` / `]c` | Previous / next hunk |
| `Space gh` | Preview hunk |
| `Space gs` | Stage hunk |
| `Space gS` | Stage file |
| `Space gr` | Reset hunk |
| `Space gB` | Show blame |

## Language support

[Language servers](lua/plugins/lsp.lua) provide navigation, diagnostics and
completion. `Space cf` uses the [configured formatter](lua/plugins/format.lua)
and falls back to the language server when available.

| Language | Language server | Formatter |
|---|---|---|
| Java | jdtls | jdtls |
| Kotlin | kotlin-lsp | ktlint |
| Python | pyright | ruff |
| JavaScript, TypeScript | vtsls | prettier |
| Angular templates | angularls | prettier |
| HTML, CSS, SCSS, JSON, YAML, Markdown | – | prettier |
| C, C++ | clangd | clang-format |
| Rust | rust-analyzer | rustfmt |
| Go | – | gofmt |
| SQL | sqls | sqlfluff |
| Shell | bashls with ShellCheck | shfmt |
| Lua | lua-language-server | stylua |

[Tree-sitter](lua/plugins/treesitter.lua) also highlights Dockerfiles, CMake,
VHDL and assembly. Projects supply their own build tools, such as the Gradle wrapper.

SQLFluff uses the dialect in the project’s `.sqlfluff` file, such as `dialect = postgres` under `[sqlfluff]`.

## Configuration

| Key or command | Action |
|---|---|
| `Space l` | Open Lazy |
| `Space m` | Open Mason |
| `:MasonLog` | Check tool installation errors |
| `:checkhealth vim.lsp` | Check language servers |
| `:colorscheme gruvbox` | Switch themes and save the choice for the next start |

[`init.lua`](init.lua) loads [editor settings](lua/config/) and
[plugins](lua/plugins/). [lazy-lock.json](lazy-lock.json) pins plugin versions.

## Setup

[Core setup](../README.md#setup) supplies Neovim 0.12+, Tree-sitter CLI
0.26.1+, Git, ripgrep, fd, a C compiler, Node.js with npm, Python with venv,
Go, Rust and Java. A Nerd Font provides file icons.

`./run.sh nvim` links the configuration to `~/.config/nvim` without installing
packages. On first launch, Lazy installs plugins, Mason installs language tools
and Tree-sitter installs parsers. Newly installed tools may need a Neovim restart.
