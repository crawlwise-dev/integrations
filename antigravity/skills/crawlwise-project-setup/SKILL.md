---
name: crawlwise-project-setup
description: Set up and maintain a domain's project context in CrawlWise (what the business does, its goals, up to 5 competitors and up to 10 key pages) through a short interview and the CrawlWise MCP account tools. Use when onboarding a new site in CrawlWise, preparing competitor comparisons, or before prioritizing SEO and AI-readiness fixes.
---

# Set up project context in CrawlWise

Use this skill to populate or refresh the private project context stored on a domain in a
CrawlWise account (`business`, `goals`, `competitors` and `key_pages`).

## 1. Confirm account access and current state

1. Call `whoami` on the CrawlWise MCP server.
   - This workflow requires account mode (`https://crawlwise.dev/mcp/account` over OAuth 2.1, or
     `https://crawlwise.dev/mcp` with a personal API token from `https://crawlwise.dev/account/agents`).
   - If `whoami` reports `mode: "public"`, explain how to connect the account (see
     <https://crawlwise.dev/guides/crawlwise-mcp-server>) and stop. Never ask the user to paste an
     API token into chat.
2. Call `list_audits` to find the target domain on the account. If the domain is not listed yet,
   ask the user to add it at <https://crawlwise.dev/account/domains/new> first.
3. Call `get_project_context` with `host` to read what is already saved so you do not overwrite
   existing notes by accident.

## 2. Draft from evidence, then run a short interview

Before asking open-ended questions, check any local repository files (`README`, homepage copy,
sitemap/routes) or existing CrawlWise data (`get_audit_issues`, `get_search_console`) if relevant
and propose concrete drafts for the user to confirm or edit.

Cover the four project-context fields in one compact round of questions:

1. **Business** (`business`, up to 1,000 characters): what the site sells or publishes, who the
   audience is, and the primary markets or languages.
2. **Goals** (`goals`, up to 1,000 characters): the main SEO, AI-readiness or conversion goals for
   the coming quarter (for example: fix product indexing, improve documentation clarity for AI
   crawlers, grow sign-ups on pricing pages).
3. **Competitors** (`competitors`, up to 5 bare hostnames such as `competitor.com`, no scheme or
   `www.`): direct peers to benchmark in CrawlWise's side-by-side AI-readiness comparison.
4. **Key pages** (`key_pages`, up to 10 absolute `http://` or `https://` URLs on the domain):
   homepage, pricing, flagship product/service pages, or core guides. The first three URLs on the
   same host can be scanned together in one click from the domain settings page.

## 3. Confirm and save

1. Show the exact fields you plan to write and ask the user to confirm.
2. Call `update_project_context` with `host` and only the fields that changed (`update_project_context`
   performs a partial update; pass `""` or `[]` only when the user explicitly wants to clear a
   field).
3. Reply with a short summary of the saved context, the `settings_url` returned by the tool, and
   one concrete next step (such as `start_site_audit`, `scan_page` on the top 3 key pages, or
   switching to `ai-readiness-coach`).

## Rules

- Project context is private to the account owner and does not change CrawlWise audit scores.
- Never invent competitor domains or key page URLs that the user did not confirm or verify on the
  site.
- Respect the field limits: 1,000 characters each for `business` and `goals`, at most 5 competitor
  domains, and at most 10 key page URLs belonging to the domain.
- Never claim that filling in project context guarantees rankings, traffic or AI citations.
