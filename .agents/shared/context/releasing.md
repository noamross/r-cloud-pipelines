# Releases

Checked at commit e0ab512, 2026-12-27. **Every merge, tag, release and push to the registry of r-universe needs the maintainer's yes, each time.**

**All versions stay below 1.0,** here and in both packages, until the maintainer decides otherwise. Everything is still beta.

## What others get

| What | From | New for them when |
|---|---|---|
| Actions, reusable workflows | the tag `v0` of this repository | the tag moves |
| Plugin with the skills | `main` of this repository | the version in `.claude-plugin/` is higher |
| Templates and website | `main` | at once |
| tarchive, crew.gha with `pak` or `rig` | `main` of their repositories | at once |
| tarchive, crew.gha from [r-universe](https://noamross.r-universe.dev) | their newest GitHub release | within some hours |

Skills, templates and website show code with `@v0`. So a change to an action that they describe has to be released soon after its merge.

## Numbers

A release that breaks something raises the second number, for example from 0.9.3 to 0.10.0. Every other release raises the third. It breaks something if an input disappears or changes its meaning, or if a file that somebody copied from a template stops working. Its notes then say first what to change.

`v0` always names the newest release, so such a change reaches everybody who uses `v0`. Avoid it where you can. Whoever needs an action that never changes names the full tag, `v0.9.0`.

## This repository

1. On a branch: raise the version in both files of `.claude-plugin/`. Tests, `claude plugin validate .`, and `evals/` if a description changed.
2. After the merge, write the notes to `notes/v0.9.0.md`, which git ignores. Then:

   ```sh
   git switch main && git pull &&
   git tag -a v0.9.0 -m "r-cloud-pipelines 0.9.0" &&
   git push origin v0.9.0 &&
   gh release create v0.9.0 --title "r-cloud-pipelines 0.9.0" --notes-file notes/v0.9.0.md
   ```

3. Move `v0` to the release. The first time: `git tag v0 'v0.9.0^{}' && git push origin v0`. Later: `git tag -f v0 'v0.10.0^{}' && git push -f origin v0`, a forced push of a tag.

## The packages

1. On a branch: version in `DESCRIPTION`, `NEWS.md`, `R CMD check --as-cran` on the built package, and the README followed on a clean machine (a container with R and no packages). crew.gha also needs its live tests on that branch ("Live tests" in its `AGENTS.md`).
2. After the merge, on `main`:

   ```sh
   git switch main && git pull &&
   git tag -a v0.1.0 -m "tarchive 0.1.0" &&
   git push origin v0.1.0 &&
   gh release create v0.1.0 --title "tarchive 0.1.0" --notes-file NEWS.md
   ```

3. r-universe looks for new releases every hour. The first time, add the package to `packages.json` in [noamross.r-universe.dev](https://github.com/noamross/noamross.r-universe.dev). On 2026-12-26 neither was there. With `*release` it builds the newest GitHub release, not each push to `main`:

   ```json
   {
     "package": "tarchive",
     "url": "https://github.com/noamross/tarchive",
     "branch": "*release"
   }
   ```

4. The next change on `main` raises the version to `0.1.0.9000`.

**Order:** crew.gha writes workflows that use `v0` of this repository, and its own checks use it. A change to an action that they need is released here first. Open the pull request of crew.gha after the tag that it names exists: GitHub cannot start its checks before.
