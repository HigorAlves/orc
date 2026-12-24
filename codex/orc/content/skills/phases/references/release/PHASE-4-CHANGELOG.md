<!-- orc-release/P4 -->
_Loaded on demand via orc-phases. Do not run this phase from memory — this file is the phase._

# Phase 4 — Changelog

Skip this phase when `--tag-only`.

1. If the repo has a changelog file (`CHANGELOG.md` or equivalent), prepend the new version section.
2. Group the section as breaking, features and fixes with PR links, in the file's style.
3. Commit it as `chore(release): <next-version>`, per `orc-git-commit`.
4. If the repo has no changelog file, ask with `the available user-question tool (or ask in chat)`: "Create CHANGELOG.md?".
5. Create the file only on explicit consent.
6. In both cases, write the notes for this version to `${ORC_STATE_DIR}/<branch>/files/release-notes.md`.
7. Use the `orc-release-writer` notes from the `orc-release/P3` gate.
8. If the writer returned no notes, use the changelog section.

NOTE: never create a changelog file in silence. The options are *Create it* and *Skip — release notes only*. `orc-release/P5` reads the notes file.
