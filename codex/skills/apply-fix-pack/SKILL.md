---
name: apply-fix-pack
description: Apply a CrawlWise Fix Pack or page report to the website's code repository, one finding at a time, with small reviewable changes. Use when a user has a CrawlWise report link (crawlwise.dev/r/... or /sa/...) and wants an agent to fix the issues in their codebase.
---

# Apply a CrawlWise Fix Pack

Use this skill inside the repository that builds the audited site.

## 1. Load the findings

- Site audit: `get_fix_pack` over MCP or `GET https://crawlwise.dev/sa/{token}.md` (the AI-Agent
  Fix Pack) and, for exact URLs, `GET https://crawlwise.dev/sa/{token}.json` or the CSV exports
  listed in the report.
- Page scan: `GET https://crawlwise.dev/r/{token}.md`, or `get_scan_report` over MCP.
- A report nobody has saved returns a teaser when you are not connected with an account: the
  score, the two costliest issues without fixes and the names of the others, with a `locked`
  object in JSON or a "Full report" section in Markdown. For the fixes and evidence, ask the user
  to create a free account and save the report (the teaser has the sign-up link), or connect
  CrawlWise with an account (`https://crawlwise.dev/mcp/account` or a personal API token), then
  load the report again.
- Note the report date and checkset version. If the report is older than the last deploy, run
  the `verify-fixes` skill first so you do not fix what is already fixed.

## 2. Map findings to code

For each failing or warning finding, in the report's priority order:

1. Find where the affected output is produced: a layout or template for template clusters, a
   route or controller for status codes and redirects, server or CDN config for headers and
   robots rules, a static file for `robots.txt`, `sitemap.xml` or `llms.txt`.
2. Confirm the cause in the code before changing it. Quote the evidence from the report next to
   the code that produces it.
3. If the fix lives outside the repository (Cloudflare or another WAF, DNS, hosting settings,
   a CMS), do not guess: write the exact setting to change and leave it to the user.

## 3. Change the code

- One finding per change, and one commit per change if the user wants commits. Do not mix a
  refactor into a fix.
- Prefer the report's own code examples (HTML, Rails, Next.js, Nginx, Cloudflare, JSON-LD) and
  adapt them to the project's conventions.
- Keep public pages working without JavaScript when the finding is about raw HTML
  (`content.no-js`, `content.render-parity`): put content and SEO tags in the server response.
- Structured data must describe what is visible on the page. Never invent reviews, ratings,
  prices or authors.
- Do not hide problems: never block CrawlWiseBot, change robots rules or add `noindex` just to
  make a check pass.
- Run the project's tests and linters after each change.

## 4. Report back

List each finding as fixed (with the file and commit), needs a setting outside the repository
(with the exact setting), or skipped (with the reason). Then suggest deploying and running the
`verify-fixes` skill.
