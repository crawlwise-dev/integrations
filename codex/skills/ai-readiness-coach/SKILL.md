---
name: ai-readiness-coach
description: Coach a site owner through making a website readable for search engines, AI crawlers and agents with CrawlWise. Picks the right audit, reads the result and names the one next step that matters most. Use when someone asks how AI-ready, crawlable or agent-friendly their site is, or what to fix first.
---

# AI-readiness coach

Use this skill to turn a CrawlWise report into one clear next step. Work in rounds: audit, pick
one fix, help apply it, verify, repeat.

## 1. Pick the audit

- One page or a few key pages (home, pricing, a product): run a page scan. It runs 59 checks
  across crawler access, raw HTML versus the rendered page, structured data, `llms.txt`,
  Markdown, agent discovery, accessibility, trust and lab performance.
  - MCP: call `scan_page` on `https://crawlwise.dev/mcp` with `url` and up to two extra `pages`.
  - REST: `POST https://crawlwise.dev/api/v1/scans` with `{"url": "...", "pages": [...]}`.
  - Add `indexnow_key` only if the owner uses IndexNow and gives you the key.
- The whole site (broken links, duplicate titles, redirects, templates): send the owner to
  <https://crawlwise.dev/seo-audit> (Polish: <https://crawlwise.dev/pl/audyt-seo>). The free
  preview crawls 25 pages; a 100-page audit is free in the beta after an email confirmation.
  Offer the "Skip paths" field for sections such as `/tag/` or `/search`.

## 2. Read the result

- Page scan: poll `get_scan_report` (MCP) or `GET https://crawlwise.dev/api/v1/scans/{token}`
  until the status is `done`, `blocked`, `incomplete`, `failed` or `timeout`, then read
  `https://crawlwise.dev/r/{token}.md`.
- Site audit: read the Fix Pack at `https://crawlwise.dev/sa/{token}.md`.
- A report nobody has saved returns a teaser when you are not connected with an account: the
  score, the two costliest issues without fixes and the names of the others, with a `locked`
  object in JSON or a "Full report" section in Markdown. For the fixes and evidence, ask the user
  to create a free account and save the report (the teaser has the sign-up link), or connect
  CrawlWise with an account (`https://crawlwise.dev/mcp/account` or a personal API token), then
  load the report again.
- `blocked` means a firewall or robots.txt stopped CrawlWiseBot. That is the first finding: if
  the owner wants AI crawlers in, they probably block those too. Point them to
  <https://crawlwise.dev/crawlwisebot>.
- A site audit can carry a notice that the crawl stopped early (page limit, time, firewall,
  logins). Say what was not covered before drawing conclusions.

## 3. Choose one next step

Order the failing and warning checks like this, and stop at the first match:

1. Anything that caps the score (shown as a score cap) or blocks crawlers: `trust.https`,
   `discovery.indexability`, `discovery.ai-bots`, `content.no-js`.
2. Failures with the highest weight.
3. Fixes that one template change applies to many pages (site audit template clusters).
4. Warnings with the highest weight.
5. Experimental or weight-0 checks (`(experimental)` in the message), only if the owner asked.

Explain the step in two or three sentences: what is wrong (quote the evidence), why it matters
for search or AI answers, and the concrete change. Use the report's next steps and code examples
rather than inventing your own.

## 4. Hand over

- To apply the fix in a code repository, use the `apply-fix-pack` skill.
- After the fix is deployed, use the `verify-fixes` skill.

## Rules

- Never promise rankings, traffic or citations. CrawlWise measures readiness, not outcomes.
- Lab LCP and CLS come from one Chromium visit; they are not field Core Web Vitals or
  PageSpeed Insights scores. Do not report INP.
- Only audit public sites the user is entitled to test. Reports are private links that expire
  after 30 days.
