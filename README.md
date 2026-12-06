# claude-statusline

A Claude Code status line that shows the model, the reasoning effort, how much of the context window is used and the Node version:

```text
Opus 5.5 · high · 142k/1M (14%) · ⬢ v24.21.0
```

The model and effort are blue. The context figure shifts from green at 0% through yellow at 50% to red at 100%. The effort only shows when the model reports one.

The Node version, after a green hexagon, shows when `node` is on the PATH. It runs from the session's directory. When the nearest `.nvmrc` or `.node-version` asks for a different version, the segment turns red and names the wanted one, for example `⬢ v20.10.0 ≠ 24.21.0`. That happens when nvm doesn't switch versions in the non-interactive shell Claude Code uses.

## Install

Needs `jq`.

```sh
git clone https://github.com/ericreinheart/claude-statusline.git
./claude-statusline/install.sh
```

The script copies `statusline.sh` to `~/.claude` (or `$CLAUDE_CONFIG_DIR`) and sets `statusLine` in `settings.json`, keeping a backup as `settings.json.bak`. Restart Claude Code afterwards.

## When another tool already owns the status line

If `settings.json` already has a `statusLine` command, `install.sh` leaves it alone. To keep that command and add this line, save stdin and send it to both:

```sh
input=$(cat); printf '%s' "$input" | ( <existing command> ); printf '%s' "$input" | /bin/bash "$HOME/.claude/statusline.sh"
```

The existing command runs in a subshell, so an `exit` inside it can't stop the second part. A tool that manages its own status line, such as Orca, may rewrite this setting; re-apply the wrapper if the line disappears.

## Check it

```sh
echo '{"model":{"display_name":"Opus 5.5"},"effort":{"level":"high"},"context_window":{"total_input_tokens":142000,"context_window_size":1000000,"used_percentage":14.2}}' | ~/.claude/statusline.sh
```

The colours are 24-bit. A terminal limited to 16 colours shows the nearest match.

## License

MIT. See [LICENSE](LICENSE).
