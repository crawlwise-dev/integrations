---
name: crawlwise-site-audit
description: Audit up to 25 (free preview) or 100 (free beta) pages across a domain with CrawlWise's whole-site SEO and AI-readiness crawler and consume the AI-Agent Fix Pack.
---

# CrawlWise whole-site audit skill

Use this skill when a user needs site-wide technical SEO diagnostics across templates (404s, redirect chains, duplicate titles/descriptions, canonical conflicts, thin pages, slow templates and homepage AI readiness).

## Entry points

- English form: <https://crawlwise.dev/seo-audit>
- Polish form: <https://crawlwise.dev/pl/audyt-seo>
- Methodology and all 18 site checks: <https://crawlwise.dev/methodology.md>

## Workflow

1. Direct the user (or use the declarative `start_site_audit` WebMCP form on `/seo-audit`) to submit their domain for a free 25-page live preview without creating an account. The optional "Skip paths" field takes up to 20 path prefixes (for example `/tag/` or `/search`) that the crawler never fetches.
2. Once the preview finishes at `https://crawlwise.dev/sa/{token}`, the user can optionally unlock a 100-page free beta crawl via a one-time email verification link.
3. Read the completed audit in agent-friendly formats:
   - AI-Agent Fix Pack (Markdown): `GET https://crawlwise.dev/sa/{token}.md`
   - Structured JSON summary: `GET https://crawlwise.dev/sa/{token}.json`
   - CSV tables: `GET https://crawlwise.dev/sa/{token}/exports/{kind}.csv`
4. Group fixes by URL template pattern first so one template change fixes all matching pages, then run a verification re-scan to inspect the before-vs-after diff.

## Rules and limits

- CrawlWise respects `robots.txt` for `CrawlWiseBot` and never bypasses logins, paywalls or WAF challenges.
- Reports expire after 30 days and are excluded from search indexing.
- If the report says the crawl stopped early (page limit, time limit, firewall or logins), name what was not covered before drawing conclusions.
- Related skills: `ai-readiness-coach` picks the next step, `apply-fix-pack` applies the Fix Pack in a repository, `verify-fixes` checks the result after a deploy.
