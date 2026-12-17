# GrossherzogVI/cursor-plugins

This fork of `cursor/plugins` changes how pstack runs in Claude Code. Claude Code and claude.ai install pstack from `harness/pstack/claude-code` on this fork's `main`. A push to `main` therefore reaches every session: claude.ai syncs it on its own, and the Mac gets it with the update commands below.

## What the fork changes

The fork's changes live in two hand-edited files. The generator applies them to the Claude Code tree:

- `scripts/generate-pstack-harness-trees.mjs`: `MODEL_INVOKED` lists the skills Claude may start on its own. The generator removes their `disable-model-invocation` line. `DESCRIPTIONS` replaces a skill's description, so Claude picks `poteto-mode` for ordinary coding work. It also writes the manifests without `version`, so Claude Code versions the plugin by commit SHA and every push counts as an update.
- `pstack/docs/harness/claude-code.md`, section "Role defaults": the model and effort per pstack role. A `~/.claude/rules/pstack-models.md` file would override it, so keep none.

`harness/pstack/` is generated: change it only by running the generator, and commit its output. `pstack/` stays identical to upstream apart from the adapter file above, so upstream merges stay clean.

## Change a fork setting

1. Edit one of the two files above.
2. Run `node scripts/generate-pstack-harness-trees.mjs`, then the same command with `--check`.
3. Commit the source and `harness/pstack/` together, push to `main` and update the installs.

## Sync with upstream

1. Run `scripts/sync-upstream.sh`. It merges `cursor/plugins` `main` into a new `sync/upstream-*` branch cut from this fork's `main`, regenerates the tree, runs the repository's checks and lists the pstack files that changed.
2. Read those changes with `git diff origin/main -- pstack`. pstack's skills are instructions your agents follow.
3. Publish with `git push origin HEAD:main`, then update the installs.

A conflict outside `harness/pstack/` stops the script. Resolve it so the fork's two changes survive, then run `git add -A && git commit --no-edit && scripts/sync-upstream.sh`. A generator error that names `MODEL_INVOKED` means upstream renamed a listed skill or changed its frontmatter: update the list.

Use the script, not GitHub's "Sync fork" button: its "Discard commits" option deletes the fork's changes.

## Update the installs

- claude.ai (cloud sessions, Projects threads, Cowork): syncs from this repository on its own. To force it, open claude.ai/customize/plugins, then Add › Manage marketplaces › Check for updates on this marketplace.
- Mac, installed at user scope for every project:

```bash
claude plugin marketplace update cursor-plugins
claude plugin update pstack@cursor-plugins --scope user
```

A running session keeps the version it started with. Start a new one.

## Roll back

Revert the commit with `git revert <sha>`, push to `main` and update the installs.
