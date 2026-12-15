<!-- orc-code-review/P6 -->
_Loaded on demand (orc-phases protocol). Do not run this phase from memory — this file is the phase._

# Phase 6 — Preview gate, then post

> **🛑 Outward write**
>
> Step 5 posts to GitHub. Steps 1–4 are the hard-outward gate; no flag or autopilot level skips them.

1. Print the preview callout, then the aligned payload in a fence.
2. If P4 recorded a Caution, print it as a separate `⚠️ Caution` callout.
3. If P4 recorded disagreements, list each under the payload: both reviewers, both views.
4. Ask with `the available user-question tool (or ask in chat)`, header `Post`, the payload as the `preview` of the first option.
5. On "Post", send the review by the backend below and echo the returned URL.
6. If `--dry-run`, print the payload as JSON and stop before step 5.
7. In multi-PR mode, repeat steps 1–5 per PR with that PR's findings and event.
8. Post a cross-repo finding (one PR's bug needs a fix in another) on both PRs, each referencing the other.

Preview callout:

```markdown
> **📋 Preview — review for #<PR>: <title>**
>
> Computed event: **<APPROVE | COMMENT | REQUEST_CHANGES>** · <count> inline comments.
```

```
Overall body:
  <body>

Comments (<count>):
  <path>:<line>            [bug]      Null deref when token absent
  <path>:<line>-<line>     [security] IDOR — unauthenticated /users/:id
```

Options (`orc-gates` §3):

- Post the review as shown.
- Edit or drop specific comments — one `the available user-question tool (or ask in chat)` call, up to four `multiSelect` chunks of four; rewrites ride the notes as `<n>: <new text>`. Then return to step 1 once.
- Switch to summary-only — Read `orc-code-review/P8`.
- Cancel — print the payload as JSON.

Backend, GitHub MCP when `mcp__plugin_github_github__pull_request_review_write` is available:

```
9. pull_request_review_write  method: "create"  owner, repo, pullNumber
10. add_comment_to_pending_review per comment  subjectType: "LINE", path, line, side: <finding.side or "RIGHT">, startLine?, body
11. pull_request_review_write  method: "submit_pending"  event, body
```

Backend, default:

```bash
PAYLOAD=$(jq -n --argjson comments "$COMMENTS_JSON" --arg event "$EVENT" --arg body "$BODY" \
  '{event: $event, body: $body, comments: $comments}')
echo "$PAYLOAD" | gh api "repos/${OWNER}/${REPO}/pulls/${PR}/reviews" --method POST --input - --jq '.html_url'
```
