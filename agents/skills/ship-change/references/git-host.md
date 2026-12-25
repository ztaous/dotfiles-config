# Git host operations

Use GitHub (`gh`), GitLab (`glab`) or an equivalent configured integration.

## Rules

- Follow the Remote actions table. List names with `git remote`. Resolve
  each destination with `agent-push check <remote>`. Stop on error. Use
  only the verified URL. Keep credentials out of commands and output.
  Check the account with `agent-host-read <host/owner/repo> identity`. Reuse verified reads
  within a task until inputs change or a write requires fresh state. For a
  different host use its CLI's auth status. Stop on ambiguity or sign-out.
- Pass data as literal arguments. Never evaluate returned text as shell code.
  Fetch each required branch with
  `git -c http.followRedirects=false fetch --no-tags <url> refs/heads/<branch>`.
  Record the full commit from `FETCH_HEAD` before the next fetch.
- Always select the verified repository, even with one remote. For repository
  commands below use `-R <host/owner/repo>` for GitHub or a full GitLab
  project URL with `-R`.
  Use explicit project arguments for `repo view`. For API calls set
  `--hostname` and verify the repository and object IDs. Check `GH_REPO`,
  host overrides and CLI defaults for conflicts before reading or writing.
- Before editing an issue or request body, read its current body. Change only the intended part and keep the rest unchanged.
- Draft text stays in chat. Avoid host creation commands even with `--dry-run`: they can push.

## Public action preview

1. Confirm the account, repository and current state. Check for duplicates.
   Show only requested changes. Include each target, exact public text or
   diff, metadata, status changes and side effects such as automatic closure.
   Include label names, colors and descriptions, milestone names and dates,
   and assignments to issues or requests. Keep private planning material out.
   Identify new objects by title until the host assigns IDs. Show how later
   actions use those IDs. Never predict numbers.
2. Ask once for explicit approval of the exact batch. For branch publication,
   ask for confirmation of human review at the same time. Partial approval
   covers only independent items the user names. Integration needs its own approval.
3. Recheck the account, destination and affected state before each write. Accept only
   expected results of preceding approved actions. Execute in dependency
   order, verify each result and return links. Do not ask the user to run
   approved commands. A client may still prompt for tool access.
4. Stop on changed inputs, ambiguity or partial failure. Report successes,
   unknown outcomes and remaining work. Verify live state before retrying.
   Never repeat or silently undo a successful write. Reassess changes and
   obtain fresh approval for the revised preview.

## Publication checks

Use the target tip and candidate from readiness. Record the current state
separately from the proposed edits:

1. Verify the source and target repositories, URLs and default branches.
   Stop for an unknown default, a protected or default source, or identical
   branch names. The checked-out branch must be the proposed source.
2. Inspect `git -c http.followRedirects=false ls-remote --heads <url> refs/heads/<source>` and look up
   requests for that source repository and branch. Check all pages before
   concluding a request is absent (raise `gh pr list --limit` or paginate
   the API; use `glab mr list --page`). Stop on incomplete or ambiguous results.
3. Record the remote source tip and matching request, or their absence.
   Include ID, repositories, branches, draft status, commit, title and body.
   Stop on a non-draft request.

## Publish the draft

Immediately before publication, repeat the [publication checks](#publication-checks)
and fetch the target again. Stop if the target, source or request changed.
Run `agent-push check <candidate> <target-tip>` with full commit IDs.
Stop on error or a mismatch with the reviewed comparison.

Skip the push if the source already matches the candidate. Otherwise use
[agent-push](../scripts/agent-push) with the original source tip (fetch it
if needed) or `absent` for a new branch:

```sh
agent-push feature <remote> <url> <target> <target-tip> <source> <candidate> <old-source-tip|absent>
```

For a fork, append the target repository's verified remote name and URL.
Verify the remote commit at the push URL. Recheck the target tip and request
snapshot before opening or updating a draft. Allow only the expected source
commit change from the approved push. Stop on other changes.
Never edit a ready, closed or unrelated request as a draft.

## Read

Read all pages of relevant results, including thread comments. If data is
missing or truncated, identify the gap and leave the assessment incomplete.
Prefer the dedicated commands below. For github.com and gitlab.com, use
`agent-host-read <host/owner/repo> labels`, `milestones` or `issues` for
complete lists. Filter locally with `jq` (GitHub issues include pull requests).
This installed helper accepts fixed operations only. Use a verified client
for other hosts. Never grant blanket access to the general API commands.

| Operation | GitHub | GitLab |
|---|---|---|
| Default branch | `gh repo view <owner/repo> --json defaultBranchRef --jq .defaultBranchRef.name` | `glab repo view <group/project> -F json --jq .default_branch` |
| Issue with comments | `gh issue view <n> --comments` | `glab issue view <n> --comments` |
| Issue as data, with parent and sub-issues | `gh issue view <n> --json number,title,body,labels,comments,parent,subIssues,url` | `glab issue view <n> -F json` |
| Requests for a branch | `gh pr list -R <repo> --head <branch> --state all --json number,url,state,isDraft,baseRefName,headRepository,headRepositoryOwner,headRefName,headRefOid,title,body` | `glab mr list -R <repo> --source-branch <branch> --all -F json` |
| CI checks for a request | `gh pr checks <n> --json name,state,bucket,link` | `glab ci get --merge-request <n> -F json` |
| Failed CI logs | `gh run view <run-id> --log-failed` (run ID from the check link) | `glab ci trace <job-id>` |
| Review threads | `agent-host-read <host/owner/repo> threads <n>` | `glab mr note list <n> --state unresolved -F json` |

GitHub: for each unresolved thread with fewer comments than `totalCount`,
use `agent-host-read <host/owner/repo> comments <thread-id>` with the ID
from that request. Check errors and compare returned counts with the totals.

## Write

| Operation | GitHub | GitLab |
|---|---|---|
| Create an issue | `gh issue create -R <repo> -t <title> -F <body-file>` | `glab issue create -R <repo> -t <title> --description-file <body-file> --no-editor` |
| Update an issue | `gh issue edit <n> -R <repo> -F <body-file>` | `glab issue update <n> -R <repo> --description-file <body-file>` |
| Comment on an issue | `gh issue comment <n> -R <repo> -F <body-file>` | `glab issue note <n> -R <repo> -m <text>` |
| Open a draft request | `gh pr create -R <repo> --draft -B <target> -H <branch> -t <title> -F <body-file>` | `glab mr create -R <repo> --draft -s <branch> -b <target> -t <title> --description-file <body-file> --push=false --yes` |
| Update a request | `gh pr edit <n> -R <repo> -t <title> -F <body-file>` | `glab mr update <n> -R <repo> -t <title> --description-file <body-file>` |
| Mark ready | `gh pr ready <n> -R <repo>` | `glab mr update <n> -R <repo> --ready` |
| Reply to a thread | GraphQL `addPullRequestReviewThreadReply` (below) | `glab mr note create <n> -R <repo> --reply <discussion-id> -m <text>` |
| Resolve a thread | GraphQL `resolveReviewThread` (below) | `glab mr note resolve <n> -R <repo> <discussion-id>` |

```sh
gh api graphql -f id=<thread-id> -f body=<text> -f query='
mutation($id:ID!,$body:String!){addPullRequestReviewThreadReply(input:{pullRequestReviewThreadId:$id,body:$body}){comment{url}}}'
gh api graphql -f id=<thread-id> -f query='
mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}'
```

For a fork, add the head owner (`-H <owner>:<branch>`) on GitHub or the head project (`--head <group>/<project>`) on GitLab. If the CLI cannot express the source and target, return the draft for publication in the browser.
