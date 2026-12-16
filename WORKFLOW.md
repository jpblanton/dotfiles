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
- **vim on the left, Claude on the right.** Claude edits files and vim picks up the changes within about a second, without you doing anything.
- **Parallel work gets a worktree.** Never run two Claudes in the same checkout. Use `cw <branch>`.
- **A yellow window means a Claude needs you** (e.g. a permission prompt). Go look.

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
| Review and merge a PR (e.g. one an agent opened) | `prefix G` (PR picker) |
| Run a one-off command without touching the layout | ``prefix ` `` (floating shell) |
| Ask a general question / about a website or idea | `prefix C` (floating chat) or `chat` |
| One-off chores with full tools (scrape a site, tweak dotfiles, set up a tool) | `prefix f` → `sandbox`. Claude there can also edit `~/dotfiles` and asks before touching anything outside the sandbox |
| Pick up yesterday's Claude conversation | Automatic when `dev` opens a folder; in an already-running Claude, `/resume` |
| Fire off a task without watching it | `claude --bg "what to do"`, check on it with `prefix a` |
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
window 0 "code":   [ $EDITOR . (60%) | claude (40%) ]   cursor starts in the editor
window 1 "shell":  [ plain shell                 ]
```
The editor is `$EDITOR`, set in `.exports` (currently `nvim`; change it there to switch). Neovim shares the Vim setup: `~/.config/nvim/init.vim` (in `~/dotfiles/nvim/`) loads `~/.vimrc`, so plugins and mappings work in both.

Claude starts with `claude --continue || claude`: it resumes the folder's last conversation if there is one, otherwise starts fresh. Want a clean slate? Type `/clear` in it.

If `.venv` exists, every pane activates it first. Panes are ordinary shells, so quitting vim or Claude drops you back to a prompt instead of closing the pane.

### General chat (not a code project)
| Command | What it does |
|---|---|
| `chat` | New conversation in `~/chat` (its own history and `CLAUDE.md`) |
| `chat --continue` | Pick up the last chat |
| `chat "question"` | Start with a question |
| `prefix C` | The same chat as a floating popup over whatever you're doing; it keeps running when hidden |

Chat Claude has **web search and page fetch only**: it can't run commands, touch files, or use MCP servers or claude.ai connectors (no Gmail, Slack, Drive, Jira from chat). Edit `~/chat/CLAUDE.md` to change its tone. If Claude exits, the next `prefix C` starts a fresh chat; use `/resume` or `chat --continue` to get an old one back. The `chat` session also shows in `prefix f`.

### Claude worktrees
| Command | What it does |
|---|---|
| `cw <branch>` | Creates (or reuses) a worktree at `../<repo>.worktrees/<branch>` and opens tmux window `cc-<branch>` with Claude on top and a small shell below. Runs again safely: it jumps to the window if it's already open. |
| `cw <branch> "prompt"` | Same, but Claude starts with that prompt already filled in. |
| `CW_BASE=origin/main cw <branch>` | Branch from something other than the main checkout's current branch. |
| `cwl` | fzf-pick a worktree and jump to (or reopen) its window. |
| `cwrm <branch>` / `cwrm` | Removes the worktree and closes its window. Refuses if there are uncommitted changes (`cwrm -f` to discard). Deletes the branch only if it's merged: in git, or its PR is merged on GitHub (covers squash merges). |

Notes:
- Slashes become dashes in folder and window names: `feat/login` gives `cc-feat-login`.
- New worktrees get copies of gitignored files they'd otherwise lack. If the repo has a `.worktreeinclude` (gitignore syntax, e.g. `.env`, `config/dev.json`), `cw` copies what it lists; Claude Code reads the same file for `claude -w` and agent worktrees, so one list covers both. Without one, `cw` copies `.env`, `.env.local` and `.claude/settings.local.json`.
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
| `prefix f` | Session / project picker (popup). Lists open sessions, then folders that don't have a session yet (zoxide history + `~/Projects`); a folder gets the `dev` layout. `~/chat` is never listed: it belongs to `prefix C`. |
| `prefix g` | lazygit in the current folder (popup) |
| `prefix a` | Claude agent view: background agents dashboard (popup) |
| `prefix G` | GitHub PR picker for this pane's repo (popup): preview, approve, merge, check out |
| `prefix C` | Floating general chat (persistent). `prefix d` or `prefix C` again hides it; the chat keeps running |
| ``prefix ` `` | Floating throwaway shell in the current folder |
| `prefix \|` | Split side by side |
| `prefix -` | Split top / bottom |
| `prefix X` | Kill this session (asks y/n) |
| `prefix r` | Reload `~/.tmux.conf` |
| `prefix P` | Paste tmux's buffer (as a real paste, so indentation survives in vim and Claude) |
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
| `prefix Ctrl-S` / `prefix Ctrl-R` | Save now / restore the last save (tmux-resurrect). Continuum auto-saves every 5 minutes and restores automatically when tmux first starts after a reboot. vim comes back; Claude panes come back as `claude --continue`. |

### Copying text (copy mode, vi keys)
1. `prefix [` (or scroll up with the mouse) to enter copy mode.
2. Move with vim keys, `/` to search.
3. `v` to start selecting (`V` whole lines, `r` toggles rectangle). Extend with motions and counts: `5j`, `w`, `$`, `f(`, `}`, `/text`; `o` jumps to the other end. No text objects (`iw`, `ip`) and no `yy`: select first, then `y`.
4. `y` or `Enter` to copy and leave copy mode (you land back at the pane's prompt). **This goes to the Windows clipboard too.**
5. Paste it: in vim normal mode `,tp` (like `p`); in vim insert mode or Claude's prompt `prefix P` or `Ctrl+Shift+V`. Vim's `"+p` doesn't work here (no clipboard access under WSL).

Claude's output in its pane is plain scrollback, so this is how you grab code or text from what Claude said. `prefix z` (zoom) first gives full-width lines and cleaner selections.

Mouse-drag selections also copy to the Windows clipboard. Paste anywhere in Windows normally, or in the terminal with `Ctrl+Shift+V`. To use the terminal's own selection instead of tmux's, hold `Shift` while dragging (works in most terminals).

---

## vim keys

Leader is `,`.

| Keys | Action |
|---|---|
| `y` (any yank) | Also copies to the **Windows clipboard** (deletes and changes don't) |
| `,cp` | Copy `path:line` of the cursor, to paste into Claude as `@path:line` |
| `,cs` (visual) | Paste the selection into the pane on the right (Claude) without submitting it |
| `,tp` | Put the last tmux copy-mode yank below the cursor (like `p`) |
| `,rm` | **Neovim only:** toggle rendered / raw markdown (render-markdown). Rendered is the default; the cursor line and insert mode always show raw text |
| `Ctrl-H/J/K/L` | Move between vim splits and tmux panes |
| `,w` | Save |
| `,h` / `,l` | Previous / next buffer |
| `,tn` / `,tc` | New / close tab |
| `,cd` | cd to the current file's folder |
| `,<Enter>` | Clear search highlight |
| `,ss` | Toggle spell check |

vim checks for files changed on disk about once a second (in normal mode), so Claude's edits show up without `:e`. If you have unsaved edits in a file Claude also changed, vim keeps your version and warns you when you `:w`.

### File tree (NERDTree)

| Keys | Action |
|---|---|
| `Ctrl-N` | Show / hide the tree |
| `,n` | Jump to the tree (opens it if needed) |
| `,f` | Find the current file in the tree |
| `Ctrl-H` / `Ctrl-L` | Move to the tree / back to your file |
| `:NERDTreeToggleVCS` | Show / hide the tree, rooted at the top of the git repo |

Inside the tree:

| Keys | Action |
|---|---|
| `o` or `Enter` | Open file, or expand / collapse folder |
| `go` | Open file but stay in the tree |
| `s` / `i` | Open in a side-by-side / top-bottom split |
| `t` | Open in a new tab |
| `O` / `X` | Expand / collapse everything under a folder |
| `x` | Close the parent folder |
| `p` / `P` | Jump to parent / root |
| `C` / `u` | Make this folder the root / move the root up one |
| `m` | Menu: create, move, copy, delete |
| `R` | Refresh (e.g. after Claude adds or removes files) |
| `I` | Show / hide dotfiles (shown by default here) |
| `A` | Zoom the tree window |
| `q` / `?` | Close / help |

Inside the tree, `Ctrl-J/K` jump between sibling items instead of switching panes.

---

## Claude Code tips in this setup

| Thing | How |
|---|---|
| Reference a file | `@path/to/file` (or `,cp` in vim, then paste) |
| Write a long prompt in vim | `Ctrl-G` opens the current prompt in vim; save and quit to return |
| Newline in the prompt | `\` then Enter. (Shift+Enter doesn't work through tmux here: tmux turns it into a plain Enter.) |
| Run a shell command from the prompt | Start the line with `!` |
| Stop Claude mid-task | `Esc` |
| Cycle permission modes | `Shift+Tab` |
| Resume the last conversation here | `claude --continue` from a shell, or `/resume` inside a running Claude to pick any conversation |
| Pick an older conversation | `claude --resume` |
| Start a background agent | `claude --bg "prompt"` (prints an id) |
| Manage background agents | `prefix a` / `claude agents`; `claude attach <id>`, `claude logs <id>`, `claude stop <id>`, `claude rm <id>` |
| See or edit hooks (the yellow-window bell) | `/hooks` |

**The yellow window:** the `Notification` hook in `~/.claude/settings.json` runs `claude-bell`, which rings the bell in Claude's pane when Claude needs your input. tmux turns that window yellow in the status bar until you visit it. It does not fire just because Claude finished a turn (that was removed so `/loop` and busy agents don't flag constantly), and it can't fire for background agents, which have no tmux pane: check those with `prefix a`.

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

**Merging a PR without the browser** (e.g. one an agent opened). Quickest: **`prefix G`** opens the PR picker for the current pane's repo. It lists open PRs with the description, CI checks and diff in the preview (Shift-Up/Down scrolls it). `Enter` on a PR gives: `m` squash-merge + clean up, `M` choose method, `a` approve, `c` check out here, `d` full diff, `v` description, `q` back. Merges ask for `y` first. Same thing from a shell: `prs`.

From lazygit instead: go to the branches panel (`3`), select the PR's branch, press `X`:

| Key | Action |
|---|---|
| `m` | Squash-merge the PR on GitHub (asks to confirm), then clean up: delete the branch on GitHub and locally, remove its worktree if it has no uncommitted changes, fast-forward the base branch |
| `M` | Same, but pick squash / merge commit / rebase first |
| `a` | Approve the PR |
| `v` | View the PR (description, status) |
| `d` | The PR's diff |
| `c` | The PR's CI checks |

These run the `gh` CLI, so GitHub's rules (required reviews, checks) still apply. `gh` is logged in as `jamesbrts`; for `jpblanton` repos add that account with `gh auth login` and switch with `gh auth switch`. The branch must exist locally: if the agent only pushed it, fetch (`f`), then check it out from the Remotes tab (`]` in the branches panel, open the remote, `space` on the branch). Outside lazygit: `gh pr list`, `gh pr diff <n>`, `gh pr merge <n> --squash --delete-branch`.

---

## Example flows

**New idea**
```sh
project scraper           # creates everything, drops you into vim | claude
```

**Morning, back to work**
```
prefix f -> type "scra" -> Enter
# the right pane already resumed yesterday's Claude conversation
```

**Parallel tasks**
```sh
cw feat/search "add full-text search to the /items endpoint"
cw fix/flaky "find out why test_sync is flaky"
# keep working in vim; when a cc-* window turns yellow (it needs you), prefix <n> or cwl to go there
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
| Plugins (resurrect, etc.) not doing anything | `prefix I` once to install them; `ls ~/.tmux/plugins` should list tmux-resurrect and tmux-continuum |
| Sessions didn't come back after a reboot | Check saves exist: `ls ~/.local/share/tmux/resurrect`. Anything opened less than 5 minutes before shutdown may be missing; `prefix Ctrl-S` before shutting down to be safe |
| Changed `.tmux.conf` | `prefix r` |
| Changed `.zshrc` / `.functions` / `.aliases` | Open a new shell (or `source ~/.zshrc`) |
| Shift+Enter doesn't add a newline in Claude | Expected inside tmux. Use `\` then Enter |
| Window doesn't turn yellow when Claude needs input | Open `/hooks` in Claude once, or restart that Claude session. Background agents never ring; use `prefix a` |
| `cw` says `invalid reference: HEAD` | The repo has no commits yet. Commit something first. |
| Esc feels laggy | Check `tmux show -s escape-time` (should be 10 or 0) |
| Copy isn't reaching Windows | Test `echo hi \| wsl-copy`, then paste in Windows |

---

## Where things live

| File | What's in it |
|---|---|
| `~/dotfiles/.tmux.conf` | prefix, popups (incl. `prefix a` agent view), clipboard, bell style, plugins |
| `~/dotfiles/.vimrc` | Windows-clipboard yank, `,cp` / `,cs` / `,tp`, NERDTree keys (shared with Neovim) |
| `~/dotfiles/nvim/init.vim` | Neovim config: loads `~/.vimrc`; `~/.config/nvim` links here |
| `~/dotfiles/.zshrc` | fzf keybindings (after zsh-vi-mode), zoxide |
| `~/dotfiles/.functions` | `project`, `venv`, `cw` / `cwl` / `cwrm` |
| `~/dotfiles/bin/dev` | the session layout |
| `~/dotfiles/bin/tmux-sessionizer` | `prefix f` picker |
| `~/dotfiles/bin/wsl-copy` | stdin to Windows clipboard (UTF-8 safe) |
| `~/dotfiles/bin/claude-bell` | Claude hook that rings the tmux bell |
| `~/dotfiles/bin/chat` | general chat launcher (web tools only) |
| `~/dotfiles/lazygit/config.yml` | lazygit PR menu (`X`); symlinked to `~/.config/lazygit/config.yml` |
| `~/dotfiles/bin/gh-pr-merge` | merge a PR + clean up branch / worktree / base; used by the menus, also runnable: `gh-pr-merge <branch or PR number>` |
| `~/dotfiles/bin/prs` | the `prefix G` PR picker |
| `~/chat/CLAUDE.md` | chat tone and rules (not in dotfiles) |
| `~/.claude/settings.json` | the Notification hook (not in dotfiles) |

The scripts in `~/dotfiles/bin` are symlinked into `~/.local/bin`. On a new machine, re-create those links, install fzf, zoxide and lazygit, and clone TPM to `~/.tmux/plugins/tpm`.
