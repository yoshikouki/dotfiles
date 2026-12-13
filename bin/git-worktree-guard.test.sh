#!/bin/bash
set -euo pipefail
shopt -s inherit_errexit
repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d)"
trap 'rm -rf -- "$test_dir"' EXIT

export HOME="$test_dir/home"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
export GIT_CONFIG_NOSYSTEM=1
export PATH="$repo_dir/local-bin:$PATH"
mkdir -p "$HOME/src/github.com/owner"
git config --global ghq.root '~/src'
git config --global user.name test
git config --global user.email test@example.com
git config --global init.defaultBranch main

project="$HOME/src/github.com/owner/project"
git init -q "$project"
git -C "$project" commit -q --allow-empty -m initial
git -C "$project" remote add origin git@github.com:owner/project.git

refused() {
	local output
	if output="$("$@" 2>&1)"; then
		printf 'expected refusal: %s\n' "$*" >&2
		return 1
	fi
	[[ "$output" == *"refusing to create a worktree inside the ghq root"* ]]
	printf '%s\n' "$output"
}

# A sibling of the repository, the usual way worktrees leaked into ghq.
output="$(refused git -C "$project" worktree add ../project-feature -b feat/x)"
[[ "$output" == *'~/.worktrees/github.com/owner/project/feat/x'* ]]
[[ ! -e "$HOME/src/github.com/owner/project-feature" ]]
[[ -z "$(git -C "$project" branch --list feat/x)" ]]

# A path under the repository and a relative path from inside it.
refused git -C "$project" worktree add .wt/inside >/dev/null
(cd "$project" && refused git worktree add --detach ../../elsewhere HEAD >/dev/null)
refused git -C "$project" -c core.quotepath=false worktree add -f -- "$HOME/src/x" >/dev/null

# Outside the ghq root, worktrees and moves work as usual.
outside="$HOME/.worktrees/github.com/owner/project/feat/y"
git -C "$project" worktree add -q "$outside" -b feat/y
[[ -d "$outside" ]]
refused git -C "$project" worktree move "$outside" "$HOME/src/moved" >/dev/null
git -C "$project" worktree move "$outside" "$HOME/.worktrees/moved"
git -C "$project" worktree remove "$HOME/.worktrees/moved"

# A second copy on PATH, like the checkout before the installed one, still
# reaches the real git.
mkdir -p "$test_dir/installed"
cp "$repo_dir/local-bin/git" "$test_dir/installed/git"
[[ "$(PATH="$repo_dir/local-bin:$test_dir/installed:$PATH" timeout 10 git -C "$project" rev-parse --abbrev-ref HEAD)" == main ]]

# Other commands pass through unchanged.
[[ "$(git -C "$project" rev-parse --abbrev-ref HEAD)" == main ]]
git -C "$project" worktree list >/dev/null

printf 'Git worktree guard: ghq root refusal and passthrough passed.\n'
