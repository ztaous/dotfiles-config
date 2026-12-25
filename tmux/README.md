# tmux

The [tmux configuration](tmux.conf) uses `Ctrl-b` as the prefix, with
Vim-style keys for moving between panes, resizing them and copying text.
Mouse support is enabled.

## Sessions and windows

`tmux new -s project` starts a named session. Detach with `Ctrl-b d` to
leave it running, then return with `tmux attach -t project`. `tmux ls`
lists available sessions.

Windows are numbered from 1 and renumbered when a window closes.

| Key | Action |
|---|---|
| `Ctrl-b c` | New window |
| `Ctrl-b n` / `Ctrl-b p` | Next / previous window |
| `Ctrl-b 1-9` | Select window |
| `Ctrl-b ,` | Rename window |
| `Ctrl-b &` | Close window |

## Panes

New splits inherit the current pane's directory. Movement and resize keys
can be repeated without pressing `Ctrl-b` again between keystrokes.

| Key | Action |
|---|---|
| `Ctrl-b \|` | Split left and right |
| `Ctrl-b -` | Split top and bottom |
| `Ctrl-b h/j/k/l` | Move left, down, up or right |
| `Ctrl-b H/J/K/L` | Resize by two cells in the same directions |
| `Ctrl-b z` | Zoom or restore pane |
| `Ctrl-b x` | Close pane |

## Copy and paste

Press `Ctrl-b [` to enter copy mode. Move to the start of the text, press
`v` to begin a selection, then `y` to copy. Paste with `Ctrl-b ]`.

tmux also sends the selection to the system clipboard through `pbcopy` on
macOS, `wl-copy` on Wayland or `xclip` on X11. The tmux paste buffer works
even when none of these tools is available.

## Development layout

With [Neovim](../nvim/README.md) and [OpenCode](../agents/README.md#setup)
installed, press `Ctrl-b W` at a shell prompt to open three panes in the
current directory:

```text
┌───────────────────────┬───────────────┐
│                       │               │
│                       │   OpenCode    │
│        Neovim         │               │
│                       ├───────────────┤
│                       │     Shell     │
└───────────────────────┴───────────────┘
```

Focus stays in Neovim, with a shell available for builds and tests.

## Configuration

For an existing tmux installation, `./run.sh tmux` links
`~/.config/tmux/tmux.conf` to [tmux.conf](tmux.conf). Press `Ctrl-b r`
to reload it in a running session.
