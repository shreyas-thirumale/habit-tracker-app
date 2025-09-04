// Minimal Slack notifier for Playwright CI runs.
// - Reads Playwright JSON report to determine pass/fail and first failure.
// - Posts to Slack only in CI (when SLACK_WEBHOOK_URL is set).
// - Success messages gated by CI_NOTIFY_SUCCESS=1.

/* eslint-disable no-console */

import fs from 'node:fs';

const webhook = process.env.SLACK_WEBHOOK_URL || '';
if (!webhook) {
  console.log('SLACK_WEBHOOK_URL not set; skipping Slack notification.');
  process.exit(0);
}

const notifySuccess = process.env.CI_NOTIFY_SUCCESS === '1';
const reportPath = process.env.PW_REPORT_JSON || 'report.json';

const serverUrl = process.env.GITHUB_SERVER_URL || 'https://github.com';
const repo = process.env.GITHUB_REPOSITORY || '';
const runId = process.env.GITHUB_RUN_ID || '';
const runUrl = `${serverUrl}/${repo}/actions/runs/${runId}`;
const branch = process.env.GITHUB_REF_NAME || process.env.GITHUB_REF || '';
const sha = (process.env.GITHUB_SHA || '').substring(0, 7);

function readReport(p) {
  try {
    const raw = fs.readFileSync(p, 'utf-8');
    return JSON.parse(raw);
  } catch (e) {
    console.log(`Could not read report at ${p}:`, e.message);
    return null;
  }
}

function summarize(json) {
  if (!json) return { total: 0, failed: 0, firstFail: null };
  let total = 0;
  let failed = 0;
  let firstFail = null;

  // Playwright JSON schema: { suites: [...], status } - we walk tests/results
  function walkSuite(suite) {
    if (!suite) return;
    (suite.specs || []).forEach((spec) => {
      (spec.tests || []).forEach((test) => {
        total += 1;
        (test.results || []).forEach((r) => {
          if (r.status === 'failed' || r.status === 'timedOut') {
            failed += 1;
            if (!firstFail) {
              const title = spec.title || test.title || 'Unknown test';
              const error = (r.error && (r.error.message || r.error.value)) || r.error || 'Test failed';
              firstFail = { title, error: String(error).slice(0, 300) };
            }
          }
        });
      });
    });
    (suite.suites || []).forEach(walkSuite);
  }

  (json.suites || []).forEach(walkSuite);
  return { total, failed, firstFail };
}

async function post(text) {
  try {
    const res = await fetch(webhook, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ text }),
    });
    if (!res.ok) {
      console.log('Slack post failed:', res.status, await res.text());
    }
  } catch (e) {
    console.log('Slack post error:', e.message);
  }
}

const report = readReport(reportPath);
const { total, failed, firstFail } = summarize(report);

const repoName = repo || 'repo';
const locationNote = 'Artifacts: monitoring/playwright-report, screenshots/videos under monitoring/test-results';

if (failed > 0) {
  const failTitle = firstFail?.title ? `First failing: ${firstFail.title}` : 'First failing: (unknown)';
  const failMsg = firstFail?.error ? `\nError: ${firstFail.error}` : '';
  const text = `❌ Synthetic failed in ${repoName} (${branch}@${sha})\nRun: ${runUrl}\n${failTitle}${failMsg}\n${locationNote}`;
  await post(text);
  process.exit(0);
}

// All passed
if (notifySuccess) {
  const text = `✅ Synthetic passed in ${repoName} (${branch}@${sha})\nRun: ${runUrl}\n${locationNote}`;
  await post(text);
}

process.exit(0);
