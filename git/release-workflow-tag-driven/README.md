# Tag-driven Release Workflow

The Git tag is the single source of truth for releases. The CI neither creates tags nor commits
anything to the repository. A release only happens when a maintainer creates a tag.

## How it Works

1. A maintainer creates the tag `vX.Y.Z`.
2. The CI tag pipeline takes the version from the tag, builds and publishes the package and creates
   a release with release notes on the Git hosting service (e.g. GitHub Releases, GitLab Releases).

### Principles

- The repository contains only a placeholder version in the project manifest (`package.json`,
  `pom.xml`, `pyproject.toml`, etc.) and no maintained `CHANGELOG.md`.
- The changelog lives in the releases on the Git hosting service and can be regenerated from tags
  and commits at any time.
- Protected tags (`v*`) ensure that only maintainers can trigger releases.

### Optional Enhancements

- **Version and changelog generation:** The next version and the release notes are calculated from
  [Conventional Commits](https://www.conventionalcommits.org/) (fix → patch, feat → minor, breaking
  → major). This requires:
  - Pull request titles follow Conventional Commits.
  - Squash merging is enabled and uses the pull request title as commit message.

- **Version preview on `main`:** Every pipeline on `main` shows the calculated next version and a
  changelog preview as a suggestion for the maintainer.

- **Tag check:** A warning if the tag differs from the calculated version.

## Tooling

### Set the version from the tag in the project manifest

- Node: `npm version --no-git-tag-version <version>`
- Maven: `${revision}` plus `flatten-maven-plugin`, `mvn versions:set`, `jgitver`
- Gradle: `-Pversion=<version>`, `axion-release`, `gradle-git-version`
- Python: `setuptools-scm`, `hatch-vcs`, `poetry-dynamic-versioning`
- Helm: `helm package --version <version> --app-version <version>`

### Create a release on the Git hosting service

- GitLab: `release:` keyword in GitLab CI, `glab release create`
- GitHub: `gh release create`, `softprops/action-gh-release`

### Calculate the version and generate the changelog

- [git-cliff](https://git-cliff.org/) (language independent)
