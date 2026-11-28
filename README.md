# Git Client: GitLab + GitHub (native Java, no Gradle)

Plain Android framework APIs only (no AndroidX, no libraries). UI is built in code and
styled after MGit: dark toolbar, teal accents, flat grey buttons, underlined fields.

## Features
- Projects list with search, create project
- Files: browse folders, switch branch, view text files (copy all)
- Commits: list, tap for message + coloured diff
- Issues: open/closed/all filter, view, edit (title, description, labels), close/reopen,
  comment, create new issue, open in browser
- Groups: list, create, edit, delete, subgroups, projects, add/remove members
- Settings: instance URL (gitlab.com or self-hosted), light/dark theme, profile, token, sign out

## GitHub mode
Pick GitHub on the Connect screen (use your server URL for GitHub Enterprise). Repositories, files,
commits and issues work as on GitLab (pull requests are hidden from the issue list). "Groups" become
organizations: you can view repos and members, add/remove members and edit the description, but GitHub's
API can't create or delete organizations. Classic token scopes: `repo`, `read:org`, `admin:org` (members).
`gh` calls are translated in `Gh.java`; screens still speak GitLab-style paths.

## Builds tab (pipelines / Actions)
The project screen has a 4th tab: **Pipelines** (GitLab) or **Actions** (GitHub). Tap a run for its jobs,
tap a job for its log; re-run, cancel, open in browser, and "Run pipeline / Run workflow" from the toolbar.
It auto-refreshes every 5 s while a run is active. GitHub workflows need `on: workflow_dispatch` to be started
from the app (the included one has it). Token needs the `workflow` scope on GitHub to dispatch/re-run, `api` on GitLab.

## CI (this project builds itself)
`.github/workflows/build.yml` (GitHub Actions) and `.gitlab-ci.yml` (GitLab CI) both run `build.sh`
and publish `GitLabClient.apk` as an artifact. Pushing a `v*` tag on GitHub also attaches it to a release.
Each CI run makes a fresh debug keystore, so APKs from different runs are signed differently
(uninstall before updating, or commit your own `debug.keystore`).

## Build
    export ANDROID_HOME=~/Android/Sdk    # needs build-tools + a platform
    ./build.sh                           # -> GitLabClient.apk (debug-signed)

## First run
GitLab > Preferences > Access Tokens > create a token with the `api` scope
(`read_api` is enough for browsing only), then paste it on the Connect screen.

## Layout
    AndroidManifest.xml  res/  src/com/example/gitlabclient/  build.sh
