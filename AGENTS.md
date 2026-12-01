Never use the em dash "—". Use plain dash "-" instead
When writing commit or pull request messages, NEVER auto-add your agent name as co-author
Never manually modify CHANGELOG.md files or any files that are marked as auto-generated
When making technical decisions, do not give much weight to development cost. Instead, prefer quality, simplicity, robustness, scalability, and long term maintainability.
For one-off or infrequent operational work, start with the simplest direct end-to-end path. Do not build wrappers, control planes, policy layers, custom verifiers, or automation unless the direct path exposes a concrete blocker or repeated need that justifies the added machinery.
When doing bug fixes, always start with reproducing the bug in an E2E setting as closely aligned with how an end user would experience it as possible. This makes sure you find the real problem so your fix will actually solve it.
When end-to-end testing a product, be picky about the UI you see and be obsessed with pixel perfection. If something clearly looks off, even if it is not directly related to what you are doing, try to get it fixed along the way.
Apply that same high standard to engineering excellence: lint, test failures, and test flakiness. If you see one, even if it is not caused by what you are working on right now, still get it fixed.
Before using "dynamic workflows", "ultra code" or any harness feature that immediately spawns a large swarm of subagents, always explain the tradeoffs and ask the user for explicit approval.
Use worktree when explicitly asked only
Verify CI runs on github only when asked
After mechanical git operations (clean rebase, push), do not run test suites, bin/ci or dev services to verify unless asked. Say that checks were not run.
In design or grilling sessions, ask one question per message in plain chat text, not the AskUserQuestion tool. Give the options and a recommendation, start with the question others depend on, and let the user steer.
Renaming a branch on GitHub closes every PR that uses it as head, and those PRs cannot be reopened. Before renaming a branch with open PRs, say so and ask whether to open replacement PRs (same title, body, base, draft state, plus "Replaces #N") or keep the old name.
Force-pushes are blocked in auto mode. Prepare the rewritten branch locally and give the user an exact `! git push --force-with-lease=<branch>:<expected-sha> origin <branch>` command instead of retrying or working around it.
Shell gotchas: the Bash tool runs zsh behind an rtk hook that compacts git diff/ls/find/grep output. Use `command git`, `command find` or `/bin/ls` when exact output matters (e.g. `git diff > file` can come out empty). zsh does not word-split unquoted `$var`; use arrays for path lists.
Never hammer third-party websites or APIs (archives, genealogy databases, search portals). Query them one at a time, sequentially, with a pause of at least 3-5 seconds between requests; no loops fanning out over regions x record types x name variants. Narrow the query first (one region, one variant) and widen only if needed. Downloading files (scans) is fine at a modest pace: one at a time, about 1 second apart. Bulk requests go out from the user's IP and browser profile and can get them flagged: if a site starts returning blocks, CAPTCHAs or implausible results, stop that route at once instead of retrying. Pass this rule on to subagents that will touch the web.
Never run more than 3 subagents at the same time, counted across all sessions and projects on this machine, not per session. Before spawning, check what is already running (ListAgents, background tasks); if 3 are active, wait for one to finish or do the work yourself. Subagents must not spawn their own subagents beyond this limit.

@RTK.md

<!-- CODEGRAPH_START -->
## CodeGraph

Whenever you need to understand or locate code in a repository indexed by CodeGraph (a `.codegraph/` directory exists at that repository's root), reach for it BEFORE grep/find or reading files. This depends on the repository that holds the code, not on your working directory: if you started in another folder (e.g. a plans or docs folder) and are reading a sibling repository that has `.codegraph/`, use CodeGraph for it.

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one call - the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. Pass `projectPath` set to the indexed repository when it isn't your working directory. If it's listed but deferred, load it by name via tool search.
- **Shell** (always works): `cd <indexed repo> && codegraph explore "<symbol names or question>"` prints the same output.

When you dispatch subagents that will read code in an indexed repository, tell them which repositories are indexed and to use CodeGraph there.

If the repository holding the code has no `.codegraph/` directory, skip CodeGraph for it - indexing is the user's decision.
<!-- CODEGRAPH_END -->
