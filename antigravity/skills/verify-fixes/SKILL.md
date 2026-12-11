---
name: verify-fixes
description: Check with CrawlWise whether fixes deployed to a website actually worked, by scanning again and comparing check statuses with the earlier report. Use after a deploy that was meant to fix CrawlWise findings, or when a user asks whether an issue is still there.
---

# Verify fixes with CrawlWise

Use this skill after the fixes are live on the public site. A scan of a staging or preview
deploy works too if it is publicly reachable.

A report nobody has saved returns a teaser when you are not connected with an account: the
score, the two costliest issues and the names of the others, without passing checks. To compare
every check, ask the user to save the report to a free account or connect CrawlWise with an
account (`https://crawlwise.dev/mcp/account` or a personal API token) first.

## Page scans

1. Get the earlier report: `GET https://crawlwise.dev/r/{token}.json` (or `get_scan_report`
   over MCP). Keep its `url`, extra `pages`, `checkset_version` and each check's `key` and
   `status`.
2. Start a new scan of the same URL and pages: `scan_page` over MCP, or
   `POST https://crawlwise.dev/api/v1/scans` with the same `url` and `pages` (and the same
   `indexnow_key` if one was used). In the browser, the report's Rescan button does the same and
   shows a before-and-after diff.
3. Poll until the status is final, then read `https://crawlwise.dev/r/{new_token}.json`.
4. Compare by check key: fixed (was `warn` or `fail`, now `pass`), still failing, regressed (was
   `pass`, now `warn` or `fail`) and new. Report the score and grade change too.

## Whole-site audits

- Start a new audit of the same domain at <https://crawlwise.dev/seo-audit> with the same skipped
  paths. The free beta has no verification re-scan button; audits with re-scan credits show one
  on the report page, with a diff of the score, broken pages and duplicate titles.
- Compare the new Fix Pack (`https://crawlwise.dev/sa/{new_token}.md`) with the old one by check
  key and by URL. Compare like with like: a 25-page preview covers fewer pages than a 100-page
  audit.

## Reading the comparison

- If the checkset version changed between the two reports, a status change can come from a new
  rule, not from the site. Say so, and check `https://crawlwise.dev/methodology.md`.
- Lab performance (`perf.lcp`, `perf.cls`, `perf.mobile-lab`) varies between visits. Treat a
  small change as noise; only a clear move across a threshold counts.
- `blocked` on the new scan means a firewall or robots.txt now stops CrawlWiseBot. See
  <https://crawlwise.dev/crawlwisebot>.
- Caches and CDNs can serve the old page for a while. If a fix is not visible, check the live
  response headers and purge the cache before scanning again.

## Rules

- Scan only public sites the user is entitled to test, and do not loop: one re-scan per deploy is
  enough. Page scans are rate limited per IP address and per host.
