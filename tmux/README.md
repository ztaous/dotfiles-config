# tmux

The configuration keeps the default `Ctrl-b` prefix. Windows and panes
start at 1, with Vim-style navigation and mouse support.

## Development layout

From a shell prompt, `Ctrl-b W` opens [Neovim](../nvim/README.md) on the
left and [OpenCode](../agents/README.md#setup) on the right, with a shell
below it for builds and tests.

```text
┌───────────────────────┬───────────────┐
│                       │               │
│                       │   OpenCode    │
│        Neovim         │               │
│                       ├───────────────┤
│                       │     Shell     │
└───────────────────────┴───────────────┘
```

All three panes start in the same directory, with focus in Neovim.
The layout assumes both `nvim` and `opencode` are on `PATH`.

## Sessions

| Command | Action |
|---|---|
| `tmux` | Start a session |
| `tmux new -s name` | Start a named session |
| `tmux ls` | List sessions |
| `tmux attach -t name` | Attach to a session |
| `tmux kill-session -t name` | Stop a session |
| `Ctrl-b d` | Detach and leave the session running |

## Windows and panes

New splits inherit the current pane's directory.

| Key | Action |
|---|---|
| `Ctrl-b c` | New window |
| `Ctrl-b n` / `Ctrl-b p` | Next / previous window |
| `Ctrl-b 1-9` | Select window |
| `Ctrl-b ,` | Rename window |
| `Ctrl-b &` | Close window |
| `Ctrl-b \|` | Split left and right |
| `Ctrl-b -` | Split top and bottom |
| `Ctrl-b h/j/k/l` | Move left, down, up or right |
| `Ctrl-b H/J/K/L` | Resize by two cells in the same directions |
| `Ctrl-b z` | Zoom or restore pane |
| `Ctrl-b x` | Close pane |

## Copy mode

| Key | Action |
|---|---|
| `Ctrl-b [` | Enter copy mode |
| `v` | Begin selection |
| `y` | Copy to tmux and the system clipboard when available |
| `Ctrl-b ]` | Paste |

## Configuration

`./run.sh tmux` links [tmux.conf](tmux.conf) to `~/.config/tmux/tmux.conf`.
`Ctrl-b r` reloads the file in a running session.

Clipboard support comes from `pbcopy` on macOS, `wl-copy` on Wayland or
`xclip` on X11. The tmux paste buffer also works without a system clipboard.
