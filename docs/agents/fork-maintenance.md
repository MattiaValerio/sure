# Personal fork maintenance

## Purpose and ownership

Maintain a personal installation of Sure for Mattia and friends, retaining the
ability to integrate updates from `we-promise/sure`. `origin` is
`https://github.com/MattiaValerio/sure.git`; `upstream` is
`https://github.com/we-promise/sure`. Personal issues and PRs target the fork.

## Customizations

- Keep `main` as the tested integration branch of the personal fork. Start focused
  feature branches from it and target the fork's `main` with personal PRs.
- Prefer existing settings, supported provider interfaces and Rails conventions.
  Keep unavoidable core edits small; avoid unrelated formatting and renames.
- Record significant upstream-sensitive decisions in `docs/adr/`, including the
  affected upstream surface and how to verify it after an update.
- Preserve family tenancy, account sharing scopes and authorization when adding
  friends. Resolve the intended family/account access model before changing it.
- Keep runtime secrets and personal financial data outside version control.
- Preserve upstream license and attribution files when customizing the project.

## Integrate an upstream update

1. Start with a clean worktree and fetch `origin` and `upstream`. Verify the remote
   URLs and update local `main` from `origin/main` using `--ff-only`.
2. Select a released upstream tag or an explicit upstream commit. Review release
   notes and migration/configuration changes, and record the selected commit in
   the update PR. Prefer a released version for the shared installation.
3. Create `chore/upstream-<version-or-date>` from the fork's current `main` and
   merge the selected upstream ref into that branch, preserving shared history.
   Resolve conflicts against both upstream behavior and the fork's requirements.
4. Review the merged result, including personal features, authentication and
   family/account access. Run the required checks in
   [development and verification](../llm-guides/development.md#before-opening-a-pull-request).
   Review ADRs for affected customizations and add focused regression coverage
   where behavior changed.
5. Push only after the required full Rails suite passes. Open a PR into
   `MattiaValerio/sure:main` only after all required pre-PR checks pass. Include
   the upstream version/commit, resolved conflicts, validation and deployment notes.
6. Integrate after required CI/review conditions pass. Before deploying to the
   shared installation, back up data and verify restoration; validate the update
   in a separate environment. Review migrations explicitly and follow the
   deployment plan rather than running database operations during skill setup.

Keep published personal history intact. Integrate upstream through tested merges;
avoid replacing the fork's `main` with an upstream snapshot. Deployment uses a
specific tested fork commit/image, so the shared installation changes deliberately.
