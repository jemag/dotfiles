---
name: draft-issue
description: Draft a code forge issue (GitHub or other) in Markdown, with a title and a body that follows the issue template if one is provided. Use when asked to draft or write up an issue.
---

# Draft issue

Only draft the issue. Never file it or comment on the forge.

## Before drafting

- **Look for an existing issue:** run a read-only search of the target repo's issues using the symptom or error text, for example `gh issue list -R <owner>/<repo> --search "<keywords>" --state all`. If you find a likely match, show it to the user before drafting.
- **Find the template:** if the user hasn't provided one, look in `.github/ISSUE_TEMPLATE/` (`.md` or `.yml` forms), `.gitlab/issue_templates/` and `.gitea/` or `.forgejo/ISSUE_TEMPLATE/`. Check a local checkout first. If there isn't one, fetch the files remotely with `gh api repos/<owner>/<repo>/contents/.github/ISSUE_TEMPLATE` or a raw URL. If there are several templates, use the one that fits and say which one you used. For a YAML form, write one `### <label>` section per field.

## Draft

Draft the issue in Markdown:

- Give the title of the issue.
- The body should follow the template if one is provided.
- Use natural language, avoid AI phrases, and don't sound overly confident.
