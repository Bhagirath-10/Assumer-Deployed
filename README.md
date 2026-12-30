# Assumer: builds and releases

This repository only holds the instructions that build, check and publish [Assumer](https://assumer.in). It contains no
source code, and its logs are written so that none appears in them.

## Setup, once

1. **Settings → Environments → New environment → `production`**. Under *Deployment branches and tags* allow only `main`.
2. Add these **environment secrets** there:

   | Secret | What it is |
   | --- | --- |
   | `SOURCE_TOKEN` | GitHub fine-grained token, only `4BornGithub/Assumer`, *Contents: read* |
   | `RELEASES_TOKEN` | GitHub fine-grained token, only `4BornGithub/assumer-releases`, *Contents: read and write* |
   | `NPM_TOKEN` | npm granular token that may publish `assumer-ai`, `@4born-solutions/assumer` and the 12 `assumer-<platform>` packages without a one-time code |

3. The Assumer server needs its own `DOWNLOADS_GITHUB_TOKEN` (`4BornGithub/assumer-releases`, *Contents: read*). A
   publish is refused without it, because nobody could download the release.

Never put a token in a file, an issue or a log.

## Release

**Rehearse first:** Actions → Release → Run workflow → branch `main`, the version (one above `npm view assumer-ai version`),
both boxes empty. It checks, builds and tries everything and publishes nothing.

**Publish:** the same with **publish** ticked. It uploads the files, publishes to npm, marks the release as latest and then
asks the download server and npm for it as a user's computer would.

**When it stops:** open that run and choose *Re-run failed jobs*. It keeps the same files and does only what is missing.

## Changing `prepare`

The workflow uses `prepare` at one fixed commit, so that nothing else can take its place. After a change there, put the
full id of the new commit in every `uses: Bhagirath-10/Assumer-Deployed/prepare@…` line. Merge without squashing: the
commit has to stay in the history.
