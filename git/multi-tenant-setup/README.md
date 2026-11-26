# Git Multi Tenant Setup

If you work for different companies or simply want to separate business projects from personal ones,
you can create separate directories for each project and set up individual Git configurations for
each one.

Create the following folder structure in your home directory:

```text
Git
├── PROJECT1
│   └── .gitconfig
└── PROJECT2
    └── .gitconfig
```

Extend your Git user configuration file at `~/.gitconfig`:

```ini
[includeIf "gitdir:~/Git/PROJECT1/"]
  # Include this config if git repo is inside PROJECT1 folder
  path = ~/Git/PROJECT1/.gitconfig

[includeIf "gitdir:~/Git/PROJECT2/"]
  # Include this config if git repo is inside PROJECT2 folder
  path = ~/Git/PROJECT2/.gitconfig
```

Create the `PROJECT1/.gitconfig` file

```ini
[user]
  email = john.doe@company-a.com
[credential "https://github.com"]
  username = john-doe-company-a
```

Create the `PROJECT2/.gitconfig` file

```ini
[user]
  email = john.doe@company-b.com
[credential "https://github.com"]
  username = john-doe-company-b
```

When you now switch to the `PROJECT1` folder and clone a GitHub repository, Git will use the email
and credentials for **company a**. Similarly, for all Git repositories in the `PROJECT2` folder, Git
will use the email and credentials for **company b**.
