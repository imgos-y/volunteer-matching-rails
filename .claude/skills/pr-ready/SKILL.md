---
name: pr-ready
description: Checks you're not on the base branch, verifies behavior changes have tests, runs bin/ci, then pushes the branch and opens a PR. Use when a feature branch is ready for review. Never merges.
disable-model-invocation: true
argument-hint: "[base-branch]"
---
Base branch (`<base>`): `$ARGUMENTS` if given, otherwise `main`.
## Steps
1. Check GitHub access. Run `gh auth status`. If `gh` is not installed or not logged in, stop and tell the user what is missing. Do not try to install or log in yourself.
2. Check the branch. Run `git branch --show-current`. If it is the base branch, stop and ask the user what to name the new branch. Create it with `git switch -c <name>` only after they answer.
3. Check for uncommitted changes. Run `git status --short`. If there are any, list them and ask whether they belong in this PR. If they don't, stop and let the user decide. If they do, propose a commit message, show it to the user, and commit only after they approve it (or give their own). Never stash, reset, or discard changes on your own.
4. Check that behavior changes have tests — report and stop. Run `git fetch origin` and then `git diff origin/<base>...HEAD`. Decide whether app behavior changed (new features, changed logic, bug fixes). If any behavior change has no added or updated test, stop here and report:
    - the file and line of each untested change
    - what behavior a test should cover

   Do not write, change, or commit tests yourself; the user writes them and runs the skill again. If you can't tell whether a change needs a test, ask.
5. Run CI. Run `bin/ci` exactly as written. If it fails, stop and show the user the failing output. Do not push, and do not skip or weaken tests to make it pass.
6. Push and open or update the PR. Run `git push -u origin HEAD`. Then run `gh pr view` to check whether this branch already has a PR.
    - If it does, don't create a new one. The push has already updated it, so move on to step 7 with the existing link.
    - If it doesn't, run `gh pr create --base <base>` with a clear title and a body that covers:
        - what changed and why
        - which tests were added or updated (or why none were needed)
        - that `bin/ci` passed
        - anything the reviewer should look at closely
7. Finish. Give the user the PR link. Do not merge the PR, approve it, or enable auto-merge.
