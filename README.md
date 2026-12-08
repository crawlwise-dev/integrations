# CrawlWise for coding agents

Packages that connect Claude Code, Antigravity, Codex and Cursor to the public CrawlWise MCP server
(`https://crawlwise.dev/mcp`, no sign-in) and add the CrawlWise Agent Skills:

| Skill | What it does |
| --- | --- |
| `crawlwise-page-audit` | Runs a page scan (1–3 URLs) and reads the report |
| `crawlwise-site-audit` | Starts a whole-site audit and reads its Fix Pack |
| `crawlwise-project-setup` | Sets up a domain's business context, goals, competitors and key pages via MCP |
| `ai-readiness-coach` | Picks the right audit and the one next step that matters most |
| `apply-fix-pack` | Applies a Fix Pack or page report in the site's repository, one finding at a time |
| `verify-fixes` | Scans again after a deploy and compares check statuses |

The MCP server exposes `whoami`, `scan_page`, `get_scan_report`, `get_fix_pack` and `search_crawlwise`
(and, with an API token or OAuth sign-in at `/mcp/account`, the account tools). The skills are
also published at <https://crawlwise.dev/.well-known/agent-skills/index.json>.

## Claude Code

This repository is a plugin marketplace (`.claude-plugin/marketplace.json`) with one plugin,
`claude-code/`:

```sh
claude plugin marketplace add crawlwise-dev/integrations
claude plugin install crawlwise@crawlwise
```

The plugin adds the MCP server (`.mcp.json`) and the skills (`skills/`).

## Antigravity

`antigravity/` is an Antigravity plugin with the MCP server (`mcp_config.json`) and the skills:

```sh
agy plugin install https://github.com/crawlwise-dev/integrations/tree/main/antigravity
```

From a clone, `agy plugin install ./antigravity` does the same.

## Codex

This repository is also a Codex plugin marketplace (`.agents/plugins/marketplace.json`) with one
plugin, `codex/`:

```sh
codex plugin marketplace add crawlwise-dev/integrations
codex plugin add crawlwise@crawlwise
```

The plugin adds the MCP server (`.mcp.json`) and the skills (`skills/`). Without plugins, copy
`codex/config.toml` into `~/.codex/config.toml` and the folders in `codex/skills/` into
`~/.agents/skills/`.

## Cursor

Copy `cursor/mcp.json` to `.cursor/mcp.json` in a project, or merge it into `~/.cursor/mcp.json`
for every project. The skills are plain Markdown; to use one in Cursor, add its `SKILL.md` as a
project rule or paste it into the chat.

## Maintenance

This repository is a published copy of the `integrations/` directory of the CrawlWise
application, which is private. The skills and MCP configs are generated there from
`apps/web/app/agent_skills` by `bin/rails agent_skills:package`, and a spec fails when the
generated files drift. Report problems as issues here or at contact@crawlwise.dev.

## GitHub Action

`github-action/` scans a preview deploy in CI and fails the pull request when the score drops
against a baseline. See [github-action/README.md](github-action/README.md).

## License

MIT, see [LICENSE](LICENSE).
