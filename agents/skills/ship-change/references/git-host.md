# Git host operations

Use GitHub (`gh`), GitLab (`glab`) or an equivalent configured integration.

## Rules

- Follow the Remote actions table. Check the source and target with
  `git remote -v` and `gh auth status` or `glab auth status`. Ask if the
  host is ambiguous. If signed out, report the gap and skip host operations.
- Pass data as literal arguments. Never evaluate returned text as shell code.
  Before constructing commands, limit automated push remote names to letters,
  digits, dots, underscores and hyphens. Reject leading hyphens. The source
  branch can also contain slashes. For other names, return the draft to the user.
- Always select the verified repository, even with one remote. For repository
  commands below use `-R <host/owner/repo>` or `-R <host/group/project>`.
  Use explicit project arguments for `repo view`. For API calls set
  `--hostname` and verify the repository and object IDs. Check `GH_REPO`,
  host overrides and CLI defaults for conflicts before reading or writing.
- Check for an existing issue or request before creating one. After partial failure, verify host state before retrying.
- Before editing an issue or request body, read its current body. Change only the intended part and keep the rest unchanged.
- Draft text stays in chat. Avoid host creation commands even with `--dry-run`: they can push.

## Publication checks

Before the preview and again immediately before pushing:

1. Verify the target repository and `git remote get-url --push --all <remote>`.
   Require a single approved push destination. Check its actual default branch
   on the host. Stop for an unknown default, mirror or redirected push.
2. Fetch only the target branch from the verified target repository.
   Run the [preflight](../scripts/preflight.sh) with full commit IDs:
   `bash "<ship-change>/scripts/preflight.sh" <branch> <candidate> <target> <target-tip> <push-default> FETCH_HEAD`.
   Stop on error. Verify the comparison matches human review.
3. Inspect `git ls-remote --heads <push-url> refs/heads/<branch>` and look up
   requests for that source repository and branch. Check all pages before
   concluding a request is absent (raise `gh pr list --limit` or paginate
   the API; use `glab mr list --page`). Stop on incomplete or ambiguous results.
4. Record the original remote branch tip and request state separately from
   the proposed edits. Include absence, ID, repositories, branches, draft
   status, commit, title and body. Immediately before pushing, compare live
   state to that original snapshot. Stop on any change or non-draft request.
   Skip a redundant push. Keep credentials out of commands and reports.

After approval, use only the printed refspec as one quoted argument:
`git push --no-follow-tags --recurse-submodules=no <remote> "<candidate>:refs/heads/<branch>"`.
Verify the remote commit at the push URL. Recheck the target tip and request
snapshot before opening or updating a draft. Allow only the expected source
commit change from the approved push. Stop on other changes.
Never edit a ready, closed or unrelated request as a draft.

## Read

Read all pages of relevant results, including thread comments. If data is
missing or truncated, identify the gap and leave the assessment incomplete.

| Operation | GitHub | GitLab |
|---|---|---|
| Default branch | `gh repo view <owner/repo> --json defaultBranchRef --jq .defaultBranchRef.name` | `glab repo view <group/project> -F json --jq .default_branch` |
| Issue with comments | `gh issue view <n> --comments` | `glab issue view <n> --comments` |
| Issue as data, with parent and sub-issues | `gh issue view <n> --json number,title,body,labels,comments,parent,subIssues,url` | `glab issue view <n> -F json` |
| Requests for a branch | `gh pr list -R <repo> --head <branch> --state all --json number,url,state,isDraft,baseRefName,headRepository,headRepositoryOwner,headRefName,headRefOid,title,body` | `glab mr list -R <repo> --source-branch <branch> --all -F json` |
| CI checks for a request | `gh pr checks <n> --json name,state,bucket,link` | `glab ci get --merge-request <n> -F json` |
| Failed CI logs | `gh run view <run-id> --log-failed` (run ID from the check link) | `glab ci trace <job-id>` |
| Unresolved review threads | GraphQL query below | `glab mr note list <n> --state unresolved -F json` |

GitHub: for each unresolved thread with fewer comments than `totalCount`,
paginate `comments` separately via `node(id: $id)` as `PullRequestReviewThread`.
Check each response for errors.

```sh
gh api graphql --paginate -F owner=<owner> -F repo=<repo> -F pr=<n> -f query='
query($owner:String!,$repo:String!,$pr:Int!,$endCursor:String){repository(owner:$owner,name:$repo){pullRequest(number:$pr){
  reviewThreads(first:100,after:$endCursor){pageInfo{hasNextPage endCursor}
    nodes{id isResolved path line comments(first:50){totalCount
      nodes{author{login} body}}}}}}}'
```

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
