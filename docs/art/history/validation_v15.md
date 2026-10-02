# v15.0.0-test1 — testing deferred by user

The user approved a focused position-continuity fix and explicitly requested no tests. This revision was implemented without executing Godot, import/smoke checks, gameplay, animation, regression, balance or device/performance tests. No tests were added or modified. No new captures or video were produced.

## Current change

Only scripts/reaction_battle.gd contains gameplay code changes. Failed-hit hero knockdowns and successful enemy Disrupt use incremental actual world displacement, keep the landing position during rise/recovery, and resume the existing AI/travel movement from that position. Knockdown rendering adds no duplicate offset. Same-team separation excludes these fallen/rising actors during the response lifecycle. Recover revives at the visible body's location without easing to the old combat anchor.

## Historical evidence

The 1,109 passing assertions in docs/qa/v14, that version's import/smoke logs and previews/v14 belong to v14. They were not rerun on v15. Historical root validation and handoff have been retained under docs/art/history/validation_v14.md and handoff_v14.md. Existing response/travel tests still include prior return-to-anchor / visual-only recoil expectations; those expectations must be revised when the user next requests tests.

## Delivery handling

Source and artwork files from the complete v14 archive are retained. The existing packager regenerates MANIFEST.json and checks archive paths, unique entries, CRC, file sizes and SHA-256. These are file-completeness checks only; they are not gameplay test results. The new revision status records testing as not executed. No runtime validation is claimed for v15.
