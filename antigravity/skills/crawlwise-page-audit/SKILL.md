---
name: crawlwise-page-audit
description: Run a CrawlWise AI-readiness scan (1–3 URLs, 59 checks) via the anonymous REST API and read the Markdown or JSON report.
---

# CrawlWise AI-readiness scan skill

Use this skill when a user asks whether a public web page is reachable, readable and structured for search engines, AI crawlers and browser agents.

## When to use

- Checking `robots.txt` rules and AI policy conflicts for AI bots (`OAI-SearchBot`, `ChatGPT-User`, `PerplexityBot`, `Claude-User`, `GPTBot`, `ClaudeBot`).
- Comparing raw HTTP HTML against Chromium-rendered DOM (`content.no-js`, `content.render-parity`).
- Validating JSON-LD structured data, `llms.txt`, Markdown negotiation, WebMCP, ARD manifests, accessibility-tree names (`a11y.accessible-names`), passive security headers and single-visit lab performance diagnostics (`perf.lcp`, `perf.cls`, `perf.mobile-lab`).

## Steps

1. Start a scan without authentication:

   ```sh
   curl -sS -X POST https://crawlwise.dev/api/v1/scans \
     -H "Content-Type: application/json" \
     -d '{"url":"https://example.com","pages":["https://example.com/pricing"]}'
   ```

   Response (`202 Accepted`) returns `token`, `status_url` (`https://crawlwise.dev/api/v1/scans/{token}`) and `report_url` (`https://crawlwise.dev/r/{token}`). Up to 2 optional same-host extra `pages` may be included. Add `"indexnow_key"` only when the site owner gives their IndexNow key; the scan then checks that `/{key}.txt` publishes it.

2. Poll `status_url` every 3–5 seconds until `status` is one of `done`, `blocked`, `incomplete`, `failed` or `timeout`:

   ```sh
   curl -sS https://crawlwise.dev/api/v1/scans/{token}
   ```

3. Fetch the full report in Markdown (preferred for LLM context) or JSON:

   - Markdown: `GET https://crawlwise.dev/r/{token}.md`
   - JSON: `GET https://crawlwise.dev/r/{token}.json`
   - Human HTML report: `https://crawlwise.dev/r/{token}`

## Rules and limits

- Only submit public `http://` or `https://` URLs; private IPs and localhost are rejected.
- Lab LCP/CLS values come from a single Chromium visit and are not field Core Web Vitals or PageSpeed Insights scores. Do not claim INP.
- Reports are private capability URLs (`noindex`) that expire after 30 days.
- OpenAPI specification: <https://crawlwise.dev/openapi.yaml>
