# Git

[Git](https://git-scm.com/) is a distributed version control system that allows developers to track
changes in source code during software development. It enables multiple users to collaborate on
projects, manage code versions, and revert to previous states if needed, all while maintaining a
complete history of code changes. Git is widely used for its efficiency, flexibility, and support
for branching and merging.

## Git Tutorial

See <https://git-scm.com/docs/gittutorial>.

## Git Commands

```text
Accept my version of a file during merge      git checkout --ours -- <filename>
Accept their version of a file during merge   git checkout --theirs -- <filename>
Delete a file after adding it to .gitignore   git rm --cached */.DS_Store
Show merge conflict resolution stats          git show --remerge-diff --stat <merge-commit-sha>
Show merge conflict resolution diff           git show --remerge-diff <merge-commit-sha>
```

## Git Tooling

- [git-cliff](https://git-cliff.org/docs/) - Generate a changelog file from the Git history.

## Git Config

Git configuration files contain settings that influence the Git commands' behavior.

- The file `.git/config` in a repository is used to store the configuration for that repository.
- The file `$HOME/.gitconfig` is used to store a per-user default configuration.
- The file `/etc/gitconfig` can be used to store a system-wide default configuration.

See [git config](https://git-scm.com/docs/git-config#_configuration_file) for explanations and
available options.

This is a sample user configuration file:

```ini
[user]
  name = John Doe
[core]
  autocrlf = input  # Convert Windows line endings to Unix line endings
[fetch]
  prune = true      # Remove outdated tags and branches on git fetch
[color]
  ui = auto
[branch]
  autoSetupMerge = always
[push]
  default = current # Auto link current branch to corresponding remote branch
                    # (make git push and git pull work without args)
[pager]
  branch = cat      # Use cat as the pager for the git branch command
                    # (on macOS the default is less)
```
