# Neovim

Press `Space` and pause to see the available shortcuts. `Space` is the
leader key throughout this configuration, with `f` for search, `c` for
code actions and diagnostics, and `g` for Git.

## First launch

The [default installation](../README.md#setup) supplies Neovim 0.12+,
Tree-sitter CLI 0.26.1+ and the [development tools](../scripts/install/packages.sh).
For an existing installation, `./run.sh nvim` links this directory to
`~/.config/nvim` without installing dependencies. A Nerd Font provides
the file icons.

On first launch, Lazy (`Space l`) installs plugins, Mason (`Space m`)
installs language tools and Tree-sitter installs parsers. Some language
servers need a restart after installation. Check `:MasonLog` for installation
errors and `:checkhealth vim.lsp` for server status.

## Navigation

[Telescope](lua/plugins/telescope.lua) starts file and text searches at
the [project root](lua/config/root.lua). The Git root takes precedence
over a nested `package.json` or `go.mod`, so searches span the repository.
Without a project marker, the search starts in the file's directory.
An unnamed buffer uses the current directory and the explorer uses its own root.

| Key | Action |
|---|---|
| `Space e` | Toggle the [file explorer](lua/plugins/nvimtree.lua) |
| `Space ff` | Find files |
| `Space fg` | Search text |
| `Space fr` | Recent files |
| `Space fb` | Search open buffers |
| `Space Ls` | Search file symbols |
| `Space LS` | Search workspace symbols |
| `Space bb` | Switch to the alternate buffer |
| `Space bd` | Close the current buffer |
| `Space tn` / `Space tc` | Open / close a tab |
| `Esc Esc` | Leave terminal input mode |

## Editing

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gri` | Go to implementation |
| `grt` | Go to type definition |
| `grr` | List references |
| `Ctrl-o` / `Ctrl-i` | Jump back / forward |
| `K` | Hover documentation |
| `Space rn` | Rename symbol |
| `Space ca` | Code actions |
| `Space cd` | Show current diagnostic |
| `Space cD` | List diagnostics |
| `[d` / `]d` | Previous / next diagnostic |
| `Space cf` | Format buffer |

In insert mode, `Ctrl-Space` requests completions. Select a suggestion
with `Ctrl-n` or `Ctrl-p` and accept it with `Ctrl-y`.

## Git review

`Space gd` opens a diff beside the current file, with a three-way view
during a merge conflict. The following shortcuts open a separate review tab:

| Key | Changes shown |
|---|---|
| `Space gD` | Uncommitted changes since `HEAD` |
| `Space gR` | Unpushed commits and uncommitted changes |
| `Space gP` | All changes since the branch diverged from the selected target, including local edits |

For example, if a feature branch has two commits and only the first has
been pushed, `Space gR` shows the second. `Space gP` against the parent
branch shows both. To exclude local edits, compare two commits directly
with `:Gitsigns diff <base>..<commit>`.

`Space gR` uses Git's local view of the remotes and includes unpushed
commits inherited from other branches. Without a pushed commit to compare
against, it tries local `main` or `master`, then shows only uncommitted
changes. `Space gP` remembers the last target selected for each branch.

### Review tab

The file list sits beside two panes, with **Before** above **After**.

| Key | Action |
|---|---|
| `Enter` or click | Preview a file from the list or toggle a directory |
| `[f` / `]f` | Previous / next changed file |
| `Space e` | Hide or show the list |
| `q` or `:q` | Close review tab |
| `:close` | Close current pane |

### Working with hunks

| Key | Action |
|---|---|
| `[c` / `]c` | Previous / next hunk |
| `Space gh` | Preview hunk |
| `Space gs` | Stage hunk |
| `Space gS` | Stage file |
| `Space gr` | Reset hunk |
| `Space gB` | Show blame |

## Language support

[Language servers](lua/plugins/lsp.lua) provide navigation, diagnostics
and completion. `Space cf` uses the [configured formatter](lua/plugins/format.lua)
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

For SQL, set the dialect in the project's `.sqlfluff` file. For example,
`dialect = postgres` under `[sqlfluff]` selects PostgreSQL.

[Tree-sitter](lua/plugins/treesitter.lua) also provides syntax highlighting
for Dockerfiles, CMake, VHDL and assembly.

## Configuration

[`init.lua`](init.lua) loads the [editor options](lua/config/options.lua)
and [general keymaps](lua/config/keymaps.lua). Plugin-specific shortcuts
live alongside their [plugin settings](lua/plugins/). The
[lockfile](lazy-lock.json) pins plugin versions.

The default theme is `rose-pine-main`. Selecting another [theme](lua/plugins/colorscheme.lua)
with `:colorscheme gruvbox`, for example, saves it for future sessions.
