# CI-driven Release Workflow

The CI owns the release: it updates the version in the code, commits the changes, creates the Git
tag and triggers the release.

## How It Works

1. A release is triggered in the CI (manually or on merge to `main`).
2. The CI determines the release version, for example from an explicit workflow input or by
   calculating it from the changes since the last release.
3. The CI updates the version in the project manifest (`package.json`, `pom.xml`, `pyproject.toml`,
   etc.) and updates `CHANGELOG.md` if the project maintains one.
4. The CI commits the changes and tags the release commit, for example with `vX.Y.Z`.
5. The CI tag pipeline builds and publishes the package and creates a release with release notes on
   the Git hosting service (e.g. GitHub Releases, GitLab Releases).

### Principles

- For every release, the CI pushes a release commit to `main`.
- Pushing to `main` and creating release tags usually requires a dedicated credential with write
  access (GitHub:
  [deploy key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/managing-deploy-keys);
  GitLab:
  [project access token](https://docs.gitlab.com/user/project/settings/project_access_tokens/)).
- Use
  [`[skip ci]`](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/skip-workflow-runs)
  to prevent the release commit from triggering another pipeline.

### Optional Enhancements

- **Changelog from Conventional Commits:** Automatically calculate the version bump and the
  changelog from [Conventional Commits](https://www.conventionalcommits.org/) (fix → patch, feat →
  minor, breaking → major). This requires:
  - Pull request titles follow Conventional Commits.
  - Squash merging is enabled and uses the pull request title as commit message.

- **Changelog from pull request labels:** Automatically generate the changelog from labeled, merged
  pull requests. Group changes by label under headings such as Features and Fixes.

- **Nothing to release:** Check for releasable changes since the last release tag. Stop the workflow
  before it creates a release if there are none.

- **Release pull request:** Keep a pull request open with the proposed version and changelog of the
  next release, as [Release Please](https://github.com/googleapis/release-please) does. Merging it
  approves the proposed changes and lets automation create the tag.

- **Version preview on `main`:** Show the suggested next version and a changelog preview in CI
  without committing changes or creating a tag.

## Tooling

| Ecosystem                    | Tool                                                                                 | Version¹ | Manifest² | Changelog³ | Tag⁴ | Build⁵ | Notes                                                                         |
| ---------------------------- | ------------------------------------------------------------------------------------ | :------: | :-------: | :--------: | :--: | :----: | ----------------------------------------------------------------------------- |
| Node.js                      | [release-it](https://github.com/release-it/release-it)                               |    ✓     |     ✓     |     ✓*     |  ✓   |   —    | Also accepts an explicit version. Conventional Commits support uses a plugin. |
| Node.js                      | [semantic-release](https://github.com/semantic-release/semantic-release)             |    ✓     |     ✓     |     ✓*     |  ✓   |   —    | Committing manifest and changelog updates requires a plugin.                  |
| Java / Maven                 | [Maven Release Plugin](https://maven.apache.org/maven-release/maven-release-plugin/) |    ✓     |     ✓     |     —      |  ✓   |   ✓*   | `release:prepare` prepares and tags; `release:perform` builds and deploys.    |
| Python                       | [Python Semantic Release](https://python-semantic-release.readthedocs.io/)           |    ✓     |    ✓*     |     ✓      |  ✓   |   ✓*   | Supports a configurable build command.                                        |
| Multiple ecosystems (GitHub) | [Release Please](https://github.com/googleapis/release-please)                       |    ✓     |     ✓     |     ✓      |  ✓   |   —    | Preferred on GitHub. Manages a release pull request.                          |
| Language-independent         | [git-cliff](https://git-cliff.org/)                                                  |    ✓     |     —     |     ✓      |  —   |   —    |                                                                               |

**Legend:**

¹ Suggests or calculates the next release version. \
² Updates the version in the project manifest. \
³ Generates a changelog for the release. \
⁴ Creates the Git tag for the release. \
⁵ Builds the release artifact.

**Symbols:**

✓ Supported. \
✓\* Requires an extra plugin or additional configuration. \
— Not supported.
