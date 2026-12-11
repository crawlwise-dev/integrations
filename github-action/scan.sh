#!/usr/bin/env bash
# Scans a preview URL (and optionally a baseline URL) with the CrawlWise API, waits for the
# reports and fails when the score is too low, dropped too far or a check newly fails.
# Needs bash, curl and jq. Inputs come from CW_* environment variables (see action.yml).
set -euo pipefail

base="${CW_BASE_URL:-https://crawlwise.dev}"
base="${base%/}"
timeout="${CW_TIMEOUT_SECONDS:-600}"
poll="${CW_POLL_SECONDS:-10}"
min_score="${CW_MIN_SCORE:-0}"
max_drop="${CW_MAX_DROP:-5}"
fail_on_new="${CW_FAIL_ON_NEW_FAILURES:-true}"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

[ -n "${CW_URL:-}" ] || { echo "::error::The url input is required."; exit 2; }

# http METHOD URL [BODY] -> body in $work/body, HTTP code on stdout.
http() {
  local args=(-sS -o "$work/body" -w '%{http_code}' -X "$1" -H 'accept: application/json'
              -H 'user-agent: crawlwise-github-action/1')
  [ -n "${CW_API_TOKEN:-}" ] && args+=(-H "authorization: Bearer ${CW_API_TOKEN}")
  [ -n "${3:-}" ] && args+=(-H 'content-type: application/json' --data "$3")
  curl "${args[@]}" "$2"
}

start_scan() {
  local url="$1" pages="${2:-}" body code
  body="$(jq -cn --arg url "$url" --arg pages "$pages" \
    '{url: $url} + (if ($pages | length) > 0 then {pages: ($pages | split("\n") | map(select(length > 0)))} else {} end)')"
  code="$(http POST "$base/api/v1/scans" "$body")"
  if [ "$code" != "202" ] && [ "$code" != "200" ]; then
    echo "::error::CrawlWise refused the scan of $url (HTTP $code): $(jq -r '.detail // .title // .' "$work/body" 2>/dev/null)"
    exit 2
  fi
  jq -r '.token' "$work/body"
}

# wait_scan TOKEN FILE: polls until the scan ends and saves its JSON summary.
wait_scan() {
  local token="$1" out="$2" deadline status
  deadline=$(( $(date +%s) + timeout ))
  while :; do
    code="$(http GET "$base/api/v1/scans/$token")"
    [ "$code" = "200" ] || { echo "::error::CrawlWise answered HTTP $code for scan $token."; exit 2; }
    status="$(jq -r '.status' "$work/body")"
    case "$status" in
      done|blocked|incomplete|failed|timeout) cp "$work/body" "$out"; return 0 ;;
    esac
    [ "$(date +%s)" -lt "$deadline" ] || { echo "::error::The scan $token did not finish in ${timeout}s."; exit 2; }
    sleep "$poll"
  done
}

preview_token="$(start_scan "$CW_URL" "${CW_PAGES:-}")"
baseline_token=""
[ -n "${CW_BASELINE_URL:-}" ] && baseline_token="$(start_scan "$CW_BASELINE_URL")"

wait_scan "$preview_token" "$work/preview.json"
[ -n "$baseline_token" ] && wait_scan "$baseline_token" "$work/baseline.json"

status="$(jq -r '.status' "$work/preview.json")"
score="$(jq -r '.score // empty' "$work/preview.json")"
grade="$(jq -r '.grade // empty' "$work/preview.json")"
report="$(jq -r '.report_url' "$work/preview.json")"
problems=()

if [ "$status" != "done" ]; then
  problems+=("The preview scan ended as $status ($(jq -r '.error_code // "no detail"' "$work/preview.json")). A preview behind a login or a firewall cannot be scanned.")
elif awk -v s="$score" -v m="$min_score" 'BEGIN { exit !(s < m) }'; then
  problems+=("Score $score is below the minimum $min_score.")
fi

baseline_score=""
new_failures=""
if [ -n "$baseline_token" ] && [ "$status" = "done" ]; then
  if [ "$(jq -r '.status' "$work/baseline.json")" = "done" ]; then
    baseline_score="$(jq -r '.score // empty' "$work/baseline.json")"
    if [ -n "$baseline_score" ] && awk -v s="$score" -v b="$baseline_score" -v d="$max_drop" 'BEGIN { exit !(s < b - d) }'; then
      problems+=("Score $score is more than $max_drop points below the baseline $baseline_score.")
    fi
    new_failures="$(jq -rn --slurpfile p "$work/preview.json" --slurpfile b "$work/baseline.json" \
      '([($b[0].checks // [])[] | select(.status == "fail") | .key]) as $old
       | [($p[0].checks // [])[] | select(.status == "fail") | .key | select(. as $k | $old | index($k) | not)] | unique | join(" ")')"
    if [ -n "$new_failures" ] && [ "$fail_on_new" = "true" ]; then
      problems+=("Checks that fail on the preview but not on the baseline: $new_failures.")
    fi
  else
    echo "::warning::The baseline scan did not finish; only the preview score was checked."
  fi
fi

if [ -n "${GITHUB_OUTPUT:-}" ]; then
  { echo "score=$score"; echo "grade=$grade"; echo "report-url=$report"; echo "baseline-score=$baseline_score"; } >> "$GITHUB_OUTPUT"
fi
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    echo "### CrawlWise AI-readiness check"
    echo
    echo "| Page | Status | Score | Grade |"
    echo "| --- | --- | --- | --- |"
    echo "| $CW_URL | $status | ${score:--} | ${grade:--} |"
    [ -n "$baseline_token" ] && echo "| $CW_BASELINE_URL (baseline) | $(jq -r '.status' "$work/baseline.json") | ${baseline_score:--} | $(jq -r '.grade // "-"' "$work/baseline.json") |"
    echo
    echo "[Preview report]($report) (private link, expires after 30 days)"
    for problem in "${problems[@]}"; do echo "- $problem"; done
  } >> "$GITHUB_STEP_SUMMARY"
fi

echo "CrawlWise: $CW_URL $status, score ${score:--} ${grade}${baseline_score:+, baseline $baseline_score}. Report: $report"
if [ "${#problems[@]}" -gt 0 ]; then
  for problem in "${problems[@]}"; do echo "::error::$problem"; done
  exit 1
fi
