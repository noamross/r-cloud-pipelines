# Releases

Checked at commit 7bfaa13, 2026-12-26. **Every merge, tag, release and push to the registry of r-universe needs the maintainer's yes, each time.**

## What others get

| What | From | New for them when |
|---|---|---|
| Actions, reusable workflows | the tag `v1` of this repository | the tag moves |
| Plugin with the skills | `main` of this repository | the version in `.claude-plugin/` is higher |
| Templates and website | `main` | at once |
| tarchive, crew.gha with `pak` or `rig` | `main` of their repositories | at once |
| tarchive, crew.gha from [r-universe](https://noamross.r-universe.dev) | their newest GitHub release | within some hours |

Skills, templates and website show code with `@v1`. So a change to an action that they describe has to be released soon after its merge.

## This repository

1. On a branch: raise the version in both files of `.claude-plugin/`. Tests, `claude plugin validate .`, and `evals/` if a description changed.
2. After the merge, on `main`:

   ```sh
   git switch main && git pull
   git tag -a v1.0.0 -m "r-cloud-pipelines 1.0.0"
   git push origin v1.0.0
   gh release create v1.0.0 --title "r-cloud-pipelines 1.0.0" --notes-file <file>
   ```

3. `v1` names the newest release that breaks nothing for those who use it. The first time: `git tag v1 'v1.0.0^{}' && git push origin v1`. Later: `git tag -f v1 'v1.1.0^{}' && git push -f origin v1`, a forced push of a tag.

It breaks something if an input disappears or changes its meaning, or if a file that somebody copied from a template stops working. Then the tag is `v2`, and `v1` stays where it is.

## The packages

1. On a branch: version in `DESCRIPTION`, `NEWS.md`, `R CMD check --as-cran` on the built package, and the README followed on a clean machine (a container with R and no packages). crew.gha also needs its live tests on that branch ("Live tests" in its `AGENTS.md`).
2. After the merge, on `main`:

   ```sh
   git switch main && git pull
   git tag -a v0.1.0 -m "tarchive 0.1.0"
   git push origin v0.1.0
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

**Order:** crew.gha writes workflows that use `v1` of this repository, and its own checks use it. A change to an action that they need is released here first. Open the pull request of crew.gha after the tag that it names exists: GitHub cannot start its checks before.
