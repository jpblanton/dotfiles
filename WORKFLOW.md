# tmux + vim + Claude Code workflow

A quick reference for the setup in this repo. Keep it open in a split until it sticks.

---

## The mental model

```
tmux session  = one project          (prefix f to switch / create)
  window "code"  = vim | claude      (where you live)
  window "shell" = tests, git, servers
  window "cc-*"  = extra Claudes, each in its own git worktree (cw)
```

- **One session per project.** Sessions keep running when you detach or close the terminal.
- **vim on the left, Claude on the right.** Claude edits files and vim reloads them automatically when you move back to it.
- **Parallel work gets a worktree.** Never run two Claudes in the same checkout. Use `cw <branch>`.
- **A yellow window means a Claude is waiting** (it finished, or it needs permission). Go look.

---

## Day to day

| I want to... | Do this |
|---|---|
| Start a brand-new Python project | `project <name>` |
| Open an existing project / cloned repo | `cd` into it, then `dev`, or `prefix f` and pick it |
| Jump to another project | `prefix f`, then type part of the name |
| Hand Claude a side task in parallel | `cw <branch> "what to do"` |
| Jump between Claude worktrees | `cwl` |
| Clean up after a branch is merged | `cwrm <branch>` (or `cwrm` to pick) |
| Commit / stage / push quickly | `prefix g` (lazygit popup) |
| Run a one-off command without touching the layout | ``prefix ` `` (floating shell) |
| Pick up yesterday's Claude conversation | `claude --continue` in that pane |
| Leave everything running | `prefix d` (detach); come back with `prefix f` / `ta <name>` |

---

## Commands (shell)

### Projects and sessions
| Command | What it does |
|---|---|
| `project <name>` | Creates `~/Projects/<name>` (uv init, `.venv`, git, initial commit) then runs `dev`. If it already exists it just opens it. |
| `project` | `cd ~/Projects` |
| `dev [dir]` | Opens or attaches the standard session for a folder (current folder by default). Never rebuilds an existing session. |
| `venv` | Activates the nearest `.venv` (this folder or any parent). Replaces the old `sv` / `activate`. |
| `tmux-sessionizer` | What `prefix f` runs. Also works outside tmux. |
| `t`, `ta <name>`, `tls`, `tn <name>`, `tk <name>` | Your existing tmux aliases: tmux / attach / list / new / kill. |

**What `dev` builds** (session name = folder name, `.` and `:` become `_`):

```
window 0 "code":   [ vim .  (60%) | claude (40%) ]   cursor starts in vim
window 1 "shell":  [ plain shell                 ]
```
If `.venv` exists, every pane activates it first. Panes are ordinary shells, so quitting vim or Claude drops you back to a prompt instead of closing the pane.

### Claude worktrees
| Command | What it does |
|---|---|
| `cw <branch>` | Creates (or reuses) a worktree at `../<repo>.worktrees/<branch>` and opens tmux window `cc-<branch>` with Claude on top and a small shell below. Runs again safely: it jumps to the window if it's already open. |
| `cw <branch> "prompt"` | Same, but Claude starts with that prompt already filled in. |
| `CW_BASE=origin/main cw <branch>` | Branch from something other than the main checkout's current branch. |
| `cwl` | fzf-pick a worktree and jump to (or reopen) its window. |
| `cwrm <branch>` / `cwrm` | Removes the worktree and closes its window. Refuses if there are uncommitted changes (`cwrm -f` to discard). Deletes the branch only if it's merged. |

Notes:
- Slashes become dashes in folder and window names: `feat/login` gives `cc-feat-login`.
- New worktrees get copies of `.env`, `.env.local` and `.claude/settings.local.json`, because gitignored files don't come along otherwise.
- Put an executable `.cw-setup` in a repo root to run setup in each new worktree (e.g. `uv sync`, `npm ci`).
- A worktree needs at least one commit to branch from. `project` makes one for you; in a fresh `git init` repo, commit first.

### Fuzzy finding and jumping (fzf + zoxide)
| Key / command | What it does |
|---|---|
| `Ctrl-R` | Fuzzy search shell history |
| `Ctrl-T` | Fuzzy pick a file and insert its path |
| `Alt-C` | Fuzzy pick a subfolder and cd into it |
| `vim **<Tab>` | Fuzzy completion for any command's path argument |
| `z <part>` | Jump to a folder you've visited before (`z scrap` gives `~/Projects/scraper`) |
| `zi` | Same, with an fzf picker |

zoxide learns as you `cd`, so `z` gets better over the first few days. It also feeds the `prefix f` list.

---

## tmux keys

**Prefix is `Ctrl-F`.** "prefix x" means press Ctrl-F, let go, then press x.

### Your custom keys
| Keys | Action |
|---|---|
| `prefix f` | Session / project picker (popup). Picks an existing session or a folder; a new folder gets the `dev` layout. |
| `prefix g` | lazygit in the current folder (popup) |
| ``prefix ` `` | Floating throwaway shell in the current folder |
| `prefix \|` | Split side by side |
| `prefix -` | Split top / bottom |
| `prefix X` | Kill this session (asks y/n) |
| `prefix r` | Reload `~/.tmux.conf` |
| `prefix P` | Paste tmux's buffer |
| `prefix Ctrl-F` | Send a literal Ctrl-F to the app (e.g. vim page-down) |
| `prefix Ctrl-L` | Send a literal Ctrl-L (clear screen) |
| `prefix I` | Install TPM plugins (once, and after adding a plugin) |

### Moving around (no prefix needed)
| Keys | Action |
|---|---|
| `Ctrl-H/J/K/L` | Move left/down/up/right, **seamlessly across vim splits and tmux panes** |
| `Alt-Arrow` | Move between tmux panes |
| Mouse | Click a pane to focus it, drag borders to resize, scroll to enter copy mode |

Because `Ctrl-H/J/K/L` move between panes, in a shell or Claude pane use `prefix Ctrl-L` (or type `clear`) to clear the screen.

### Built-in keys worth knowing
| Keys | Action |
|---|---|
| `prefix d` | Detach (everything keeps running) |
| `prefix c` | New window |
| `prefix 0..9` | Go to window N (`0` = code, `1` = shell in a `dev` session) |
| `prefix n` / `prefix p` | Next / previous window |
| `prefix w` | Tree of all sessions and windows |
| `prefix s` | List sessions |
| `prefix z` | Zoom the current pane to full screen and back. Great for reading a long Claude answer. |
| `prefix ,` | Rename window |
| `prefix $` | Rename session |
| `prefix x` | Kill the current pane |
| `prefix Ctrl-S` / `prefix Ctrl-R` | Save / restore the layout (tmux-resurrect). Continuum also auto-saves. |

### Copying text (copy mode, vi keys)
1. `prefix [` (or scroll up with the mouse) to enter copy mode.
2. Move with vim keys, `/` to search.
3. `v` to start selecting (`r` toggles rectangle selection).
4. `y` or `Enter` to copy. **This goes to the Windows clipboard too.**

Mouse-drag selections also copy to the Windows clipboard. Paste anywhere in Windows normally, or in the terminal with `Ctrl+Shift+V`. To use the terminal's own selection instead of tmux's, hold `Shift` while dragging (works in most terminals).

---

## vim keys

Leader is `,`.

| Keys | Action |
|---|---|
| `y` (any yank) | Also copies to the **Windows clipboard** (deletes and changes don't) |
| `,cp` | Copy `path:line` of the cursor, to paste into Claude as `@path:line` |
| `,cs` (visual) | Paste the selection into the pane on the right (Claude) without submitting it |
| `Ctrl-H/J/K/L` | Move between vim splits and tmux panes |
| `,w` | Save |
| `,h` / `,l` | Previous / next buffer |
| `,tn` / `,tc` | New / close tab |
| `,cd` | cd to the current file's folder |
| `,<Enter>` | Clear search highlight |
| `,ss` | Toggle spell check |

vim reloads files changed on disk when you move back into it, so Claude's edits show up without `:e`.

---

## Claude Code tips in this setup

| Thing | How |
|---|---|
| Reference a file | `@path/to/file` (or `,cp` in vim, then paste) |
| Write a long prompt in vim | `Ctrl-G` opens the current prompt in vim; save and quit to return |
| Newline in the prompt | `\` then Enter (always works); `Shift+Enter` should also work inside tmux |
| Run a shell command from the prompt | Start the line with `!` |
| Stop Claude mid-task | `Esc` |
| Cycle permission modes | `Shift+Tab` |
| Resume the last conversation here | `claude --continue` |
| Pick an older conversation | `claude --resume` |
| See or edit hooks (the yellow-window bell) | `/hooks` |

**The yellow window:** the `Notification` and `Stop` hooks in `~/.claude/settings.json` run `claude-bell`, which rings the bell in Claude's pane. tmux turns that window yellow in the status bar until you visit it.

---

## lazygit basics (`prefix g`)

| Key | Action |
|---|---|
| `space` | Stage / unstage file |
| `a` | Stage all |
| `c` | Commit |
| `P` / `p` | Push / pull |
| `Enter` | Open file / see the diff |
| `?` | Help: every key for the current panel |
| `q` | Quit (closes the popup) |

---

## Example flows

**New idea**
```sh
project scraper           # creates everything, drops you into vim | claude
```

**Morning, back to work**
```
prefix f -> type "scra" -> Enter
claude --continue         # in the right pane, if you want yesterday's thread
```

**Parallel tasks**
```sh
cw feat/search "add full-text search to the /items endpoint"
cw fix/flaky "find out why test_sync is flaky"
# keep working in vim; when a cc-* window turns yellow, prefix <n> or cwl to go there
cwrm feat/search          # after it's merged
```

**Review what Claude changed**
```
prefix g                  # lazygit: browse the diff, stage, commit
```
or `git diff` in the `shell` window (`prefix 1`).

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Plugins (resurrect, etc.) not doing anything | `prefix I` once to install them |
| Changed `.tmux.conf` | `prefix r` |
| Changed `.zshrc` / `.functions` / `.aliases` | Open a new shell (or `source ~/.zshrc`) |
| Shift+Enter doesn't add a newline in Claude | Use `\` then Enter, or set `extended-keys always` in `.tmux.conf` |
| Window doesn't turn yellow when Claude finishes | Open `/hooks` in Claude once, or restart that Claude session |
| `cw` says `invalid reference: HEAD` | The repo has no commits yet. Commit something first. |
| Esc feels laggy | Check `tmux show -s escape-time` (should be 10 or 0) |
| Copy isn't reaching Windows | Test `echo hi \| wsl-copy`, then paste in Windows |

---

## Where things live

| File | What's in it |
|---|---|
| `~/dotfiles/.tmux.conf` | prefix, popups, clipboard, bell style, plugins |
| `~/dotfiles/.vimrc` | Windows-clipboard yank, `,cp` / `,cs` |
| `~/dotfiles/.zshrc` | fzf keybindings (after zsh-vi-mode), zoxide |
| `~/dotfiles/.functions` | `project`, `venv`, `cw` / `cwl` / `cwrm` |
| `~/dotfiles/bin/dev` | the session layout |
| `~/dotfiles/bin/tmux-sessionizer` | `prefix f` picker |
| `~/dotfiles/bin/wsl-copy` | stdin to Windows clipboard (UTF-8 safe) |
| `~/dotfiles/bin/claude-bell` | Claude hook that rings the tmux bell |
| `~/.claude/settings.json` | the Notification / Stop hooks (not in dotfiles) |

The scripts in `~/dotfiles/bin` are symlinked into `~/.local/bin`. On a new machine, re-create those links, install fzf, zoxide and lazygit, and clone TPM to `~/.tmux/plugins/tpm`.
