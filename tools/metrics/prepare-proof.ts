import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'fs';
import { join } from 'path';

interface MetricSummary {
  totalTests: number;
  passedTests: number;
  failedTests: number;
  skippedTests: number;
  passRate: number;
  flakeRate: number;
  bySpec: Record<string, { total: number; passed: number; failed: number; skipped: number; flake: number }>;
  byTag: Record<string, { total: number; passed: number; failed: number; skipped: number; flake: number }>;
}

interface HistoryEntry {
  timestamp: string;
  passRate: number;
  flakeRate: number;
  summary: MetricSummary;
}

const ARTIFACTS_DIR = './artifacts';
const METRICS_DIR = join(ARTIFACTS_DIR, 'metrics');
const REPORTS_DIR = './reports';
const SUMMARY_FILE = join(METRICS_DIR, 'summary.json');
const HISTORY_FILE = join(METRICS_DIR, 'history.json');
const KR_PROOF_MD = join(REPORTS_DIR, 'KR-proof.md');

function getHistory(): HistoryEntry[] {
  if (existsSync(HISTORY_FILE)) {
    return JSON.parse(readFileSync(HISTORY_FILE, 'utf-8'));
  }
  return [];
}

function prepareProofDoc() {
  const history = getHistory();

  // Take the last two entries as the two "weekly" runs
  const lastTwoRuns = history.slice(-2);

  let mdContent = `# KR Proof Document\n\n`;

  if (lastTwoRuns.length === 0) {
    mdContent += `No historical run data available to generate proof.\n`;
  } else {
    lastTwoRuns.forEach((run, index) => {
      mdContent += `## Run ${index === 0 ? 'A' : 'B'} (${new Date(run.timestamp).toLocaleString()})\n`;
      mdContent += `- Pass Rate: ${run.passRate.toFixed(2)}%\n`;
      mdContent += `- Flake Rate: ${run.flakeRate.toFixed(2)}%\n`;
      mdContent += `- Artifact Link: TODO: paste run link\n\n`;
    });

    const runA = lastTwoRuns[0];
    const runB = lastTwoRuns[1];

    const krSatisfied = lastTwoRuns.length === 2 &&
                        runA.passRate >= 95 && runA.flakeRate < 2 &&
                        runB.passRate >= 95 && runB.flakeRate < 2;

    if (krSatisfied) {
      mdContent += `### KR Thresholds Status: SATISFIED\n`;
      mdContent += `Both runs have a pass rate of \u2265 95% and a flake rate of < 2%.\n`;
    } else {
      mdContent += `### KR Thresholds Status: NOT YET SATISFIED\n`;
      mdContent += `Review the pass rates and flake rates above. Both runs must have a pass rate of \u2265 95% and a flake rate of < 2% to satisfy the KR.\n`;
    }
  }

  if (!existsSync(REPORTS_DIR)) {
    mkdirSync(REPORTS_DIR, { recursive: true });
  }
  writeFileSync(KR_PROOF_MD, mdContent);
  console.log(`KR Proof document generated at ${KR_PROOF_MD}`);
}

prepareProofDoc();
