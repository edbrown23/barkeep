# Repository guidance

## Development workflow

Work directly on `master`. Don't create feature branches or pull requests.

1. **Plan.** Write a plan before changing any code, and commit it locally on its own.
2. **Wait for plan review.** Don't start implementing until the user approves the plan. Commit revisions to the same file.
3. **Implement.** Make atomic local commits, each a single coherent change. Don't push.
4. **Hand over for local review.** Make sure a local server is running with the change: reuse one that's already up, otherwise build the assets (`npm run build && npm run build:css`) and start `bin/rails server`. Give the user the URL and what to look at, then wait.
5. **Push.** Once the user approves the change, push `master` to `origin`. Approval of the plan is not approval to push.

Pushing to `master` is a production deploy: CI runs the tests, builds an image and publishes it, and the home lab deploys it automatically. A push sends every unpushed commit, so check `git log origin/master..master` first and make sure all of it has been approved.

## Plans and working context

Plans live in [`llm_context/`](llm_context/), which is versioned. Name them with an ISO date prefix: `YYYY-MM-DD-short-description.md`. Keep plan commits separate from implementation commits.
