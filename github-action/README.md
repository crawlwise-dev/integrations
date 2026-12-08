# CrawlWise AI-readiness check (GitHub Action)

Scans a preview deploy with the CrawlWise API and fails the pull request when its technical SEO
and AI-readiness score is too low, drops against a baseline (usually production), or a check
newly fails. It runs on your GitHub Actions minutes; no account is needed. A personal API token
(account settings, API tokens) is optional and saves the scans to your account.

Reference it as `crawlwise-dev/integrations/github-action@v1`, or copy this directory into your
repository (for example `.github/actions/crawlwise`) to pin your own copy.

```yaml
name: AI readiness
on: pull_request

jobs:
  crawlwise:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      # ... wait for your preview deploy and get its URL ...
      - uses: crawlwise-dev/integrations/github-action@v1
        with:
          url: ${{ steps.preview.outputs.url }}
          baseline-url: https://example.com/
          max-drop: "5"
          api-token: ${{ secrets.CRAWLWISE_TOKEN }}
```

| Input | Default | Meaning |
| --- | --- | --- |
| `url` | required | Preview URL to scan |
| `pages` | empty | Up to 2 extra same-host URLs, one per line |
| `baseline-url` | empty | URL to compare with |
| `min-score` | `0` | Fail below this score |
| `max-drop` | `5` | Fail when the preview is this many points below the baseline |
| `fail-on-new-failures` | `true` | Fail when a check fails on the preview but not on the baseline |
| `api-token` | empty | Optional personal API token, from a secret |
| `base-url` | `https://crawlwise.dev` | CrawlWise address |
| `timeout-seconds` | `600` | How long to wait for the scans |

Outputs: `score`, `grade`, `report-url`, `baseline-score`. The job summary shows both scans and
the private report link.

The preview must be publicly reachable: a deploy behind a login, password or firewall ends as
`blocked`, which fails the check. Scores come from one browser visit (lab diagnostics), so allow
a few points of noise with `max-drop`.
