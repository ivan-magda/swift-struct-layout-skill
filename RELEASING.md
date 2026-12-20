# Releasing Swift Struct Layout

Keep the existing `vX.Y.Z` tags. Set the same version without the prefix in both Claude manifests. Bump the version in the same PR as the plugin changes.

## Before merging

Run these checks from the repository root.

```sh
claude plugin validate --strict .
claude plugin validate --strict --profile directory ./plugin
npx skills add . --list
```

In a clean project, install from the PR branch with `npx skills add https://github.com/ivan-magda/swift-struct-layout-skill/tree/<branch>` and try each skill by name. For upgrades, keep a second project on the prior version. After merging, run `npx skills update -p --source ivan-magda/swift-struct-layout-skill` there and check the paths and commit in `skills-lock.json`.

Run the offline regression check with a Swift 6 toolchain. First check the files in the bundle.

```sh
sh tests/offline-probe.sh plugin/skills/swift-struct-layout-skill
```

Repeat the check with the installed skill directory as the argument for each distribution. For a project install, use `sh tests/offline-probe.sh .agents/skills/swift-struct-layout-skill` from this checkout if you installed here, or supply an absolute path from your disposable project. For Claude Code, use the plugin’s install path from `claude plugin list --json` followed by `/skills/swift-struct-layout-skill`. Check both a fresh install and an upgrade. The test copies the installed skill into an empty directory before compilation so repository files cannot mask a missing example.

Edit the bundled probe and keep the compatibility copy in `examples/` identical except for the first comment pointing to the local guide. The [measurement guide](plugin/skills/swift-struct-layout-skill/references/measurement.md#run-the-supplied-standalone-example) must work from the skill folder without a download.

Install the marketplace from a clean checkout with `claude plugin marketplace add ./`, then run `claude plugin install swift-struct-layout-skill@swift-struct-layout-skill`. Confirm that `claude plugin details swift-struct-layout-skill@swift-struct-layout-skill` lists one skill. Verify manual links point to `plugin/skills/swift-struct-layout-skill/`.

## Publishing

Before future merges, check the tracked branch and Auto-publish setting. Once listed, a passing update on the tracked branch can go live before you tag a GitHub release.

Validate the PR branch in Claude Directory with plugin path `plugin`. After merge, compare the reviewed tree with `main` and inspect any differences. Validate `main` again and confirm the portal shows its current SHA. Increment the plugin version for each release and keep its marketplace entry in sync. Check existing tags and GitHub Releases before tagging. Publish a GitHub Release from the verified tag with upgrade notes. Submit the first version for review as a separate step. Track the security scan and policy decision in Versions.
