<!-- orc:release/P5 -->
_Loaded on demand via orc:phases. Do not run this phase from memory — this file is the phase._

# Phase 5 — Tag + publish

1. Create the annotated tag and push it (tag block below).
2. If `orc:release/P4` committed a changelog, push that commit too.
3. Unless `--tag-only`, create the GitHub release with the notes file (release block below).
4. If the notes file is missing, use `--generate-notes` instead of `--notes-file`.
5. Set the checkpoint to `status: done` with the version and the URLs.
6. Print the Released block below.

Tag block:

```bash
git tag -a "<next-version>" -m "<next-version>"
git push origin "<next-version>"
```

Release block:

```bash
gh release create "<next-version>" --title "<next-version>" \
  --notes-file "${ORC_STATE_DIR}/<branch>/files/release-notes.md"
```

Released block:

```markdown
> **➡️ Released**
>
> Tag: `<next-version>` · Release: <gh release URL> · Compare: <repo>/compare/<last-tag>...<next-version>
```
