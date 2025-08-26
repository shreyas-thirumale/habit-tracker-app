import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'fs';
import { join } from 'path';
import * as glob from 'glob';
import { parseStringPromise } from 'xml2js'; // Will need to install xml2js

interface JUnitSuite {
  $: { errors: string; failures: string; name: string; tests: string; time: string };
  testcase: JUnitTestCase[];
}

interface JUnitTestCase {
  $: { classname: string; name: string; time: string };
  failure?: { $: { message: string; type: string }; _: string }[];
}

interface PlaywrightTestResult {
  testId: string;
  status: 'passed' | 'failed' | 'skipped';
  annotations: { type: string; payload?: any }[];
}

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
const JUNIT_DIR = join(ARTIFACTS_DIR, 'junit');
const REPORTS_DIR = './reports';
const SUMMARY_FILE = join(METRICS_DIR, 'summary.json');
const HISTORY_FILE = join(METRICS_DIR, 'history.json');
const FLAKE_SUMMARY_MD = join(REPORTS_DIR, 'flake-summary.md');

async function parseJUnitReport(filePath: string): Promise<JUnitSuite[]> {
  try {
    const xml = readFileSync(filePath, 'utf-8');
    const result = await parseStringPromise(xml);
    return result.testsuites ? result.testsuites.testsuite : [result.testsuite];
  } catch (error) {
    console.error(`Error parsing JUnit report ${filePath}:`, error);
    return [];
  }
}

function parsePlaywrightJson(filePath: string): PlaywrightTestResult[] {
  try {
    const content = readFileSync(filePath, 'utf-8');
    // Assuming Playwright outputs a single JSON file per run with an array of test results
    return JSON.parse(content);
  } catch (error) {
    console.error(`Error parsing Playwright JSON report ${filePath}:`, error);
    return [];
  }
}

function computeMetrics(junitReports: JUnitSuite[], playwrightResults: PlaywrightTestResult[]): MetricSummary {
  let totalTests = 0;
  let passedTests = 0;
  let failedTests = 0;
  let skippedTests = 0;
  const bySpec: Record<string, { total: number; passed: number; failed: number; skipped: number; flake: number }> = {};
  const byTag: Record<string, { total: number; passed: number; failed: number; skipped: number; flake: number }> = {};

  // Process JUnit results
  junitReports.forEach(suite => {
    if (suite.testcase) {
      suite.testcase.forEach(testcase => {
        const specName = testcase.$.classname;
        const testName = testcase.$.name;
        const isFlaky = testcase.failure && testcase.failure.some(f => f.$.type === 'flaky'); // Simplified flake detection

        if (!bySpec[specName]) {
          bySpec[specName] = { total: 0, passed: 0, failed: 0, skipped: 0, flake: 0 };
        }
        totalTests++;
        bySpec[specName].total++;

        if (testcase.failure) {
          failedTests++;
          bySpec[specName].failed++;
          if (isFlaky) {
            bySpec[specName].flake++;
          }
        } else {
          passedTests++;
          bySpec[specName].passed++;
        }

        // Basic tag parsing (assuming tags are in the test name, e.g., '@critical should do something')
        const tags = testName.match(/@\w+/g) || [];
        tags.forEach(tag => {
          if (!byTag[tag]) {
            byTag[tag] = { total: 0, passed: 0, failed: 0, skipped: 0, flake: 0 };
          }
          byTag[tag].total++;
          if (testcase.failure) {
            byTag[tag].failed++;
            if (isFlaky) {
              byTag[tag].flake++;
            }
          } else {
            byTag[tag].passed++;
          }
        });
      });
    }
  });

  // Process Playwright JSON results (if available and different)
  // This part would require a more sophisticated merge strategy if both JUnit and Playwright JSON are present
  // For simplicity, we assume JUnit is the primary source or Playwright JSON is for supplementary info.

  const passRate = totalTests > 0 ? (passedTests / totalTests) * 100 : 0;
  // Flake rate calculation needs to be more robust, potentially tracking test history
  // For now, a simplified approach:
  let totalFlaky = Object.values(bySpec).reduce((sum, spec) => sum + spec.flake, 0);
  const flakeRate = totalTests > 0 ? (totalFlaky / totalTests) * 100 : 0;

  return {
    totalTests,
    passedTests,
    failedTests,
    skippedTests,
    passRate,
    flakeRate,
    bySpec,
    byTag,
  };
}

function updateHistory(currentSummary: MetricSummary): HistoryEntry[] {
  const historyPath = HISTORY_FILE;
  let history: HistoryEntry[] = [];
  if (existsSync(historyPath)) {
    history = JSON.parse(readFileSync(historyPath, 'utf-8'));
  }

  const newEntry: HistoryEntry = {
    timestamp: new Date().toISOString(),
    passRate: currentSummary.passRate,
    flakeRate: currentSummary.flakeRate,
    summary: currentSummary,
  };
  history.push(newEntry);

  // Keep rolling 14 days of history (simplified: last 14 entries)
  // In a real scenario, compare timestamps to filter for 14 days
  const fourteenDaysAgo = new Date();
  fourteenDaysAgo.setDate(fourteenDaysAgo.getDate() - 14);
  history = history.filter(entry => new Date(entry.timestamp) > fourteenDaysAgo);

  writeFileSync(historyPath, JSON.stringify(history, null, 2));
  return history;
}

function renderFlakeSummary(currentSummary: MetricSummary, history: HistoryEntry[]) {
  const reportsDir = REPORTS_DIR;
  if (!existsSync(reportsDir)) {
    mkdirSync(reportsDir, { recursive: true });
  }

  let mdContent = `# E2E Test Flake Summary\n\n`;
  mdContent += `## Current Run\n`;
  mdContent += `- Pass Rate: ${currentSummary.passRate.toFixed(2)}%\n`;
  mdContent += `- Flake Rate: ${currentSummary.flakeRate.toFixed(2)}%\n\n`;

  mdContent += `## Recent Scheduled Runs (Last 2)\n`;
  const scheduledRuns = history.filter((_, index) => (history.length - 1 - index) % 2 === 0).slice(-2);
  if (scheduledRuns.length > 0) {
    scheduledRuns.forEach((run, index) => {
      mdContent += `- Run ${index + 1} (${new Date(run.timestamp).toLocaleString()}): Pass Rate ${run.passRate.toFixed(2)}%\n`;
    });
  } else {
    mdContent += `No recent scheduled runs found.\n`;
  }
  mdContent += `\n`;

  mdContent += `## Top Flaky Tests (Last 14 Days)\n`;
  const allFlakyTests: Record<string, number> = {};
  history.forEach(entry => {
    for (const specName in entry.summary.bySpec) {
      if (entry.summary.bySpec[specName].flake > 0) {
        allFlakyTests[specName] = (allFlakyTests[specName] || 0) + entry.summary.bySpec[specName].flake;
      }
    }
  });

  const sortedFlakyTests = Object.entries(allFlakyTests).sort(([, countA], [, countB]) => countB - countA);
  if (sortedFlakyTests.length > 0) {
    sortedFlakyTests.slice(0, 5).forEach(([specName, count]) => {
      mdContent += `- ${specName}: ${count} flakes\n`;
    });
  } else {
    mdContent += `No flaky tests detected in the last 14 days.\n`;
  }

  writeFileSync(FLAKE_SUMMARY_MD, mdContent);
}

async function main() {
  if (!existsSync(METRICS_DIR)) {
    mkdirSync(METRICS_DIR, { recursive: true });
  }

  const junitFiles = glob.sync(join(JUNIT_DIR, '*.xml'));
  let allJUnitSuites: JUnitSuite[] = [];
  for (const file of junitFiles) {
    allJUnitSuites = allJUnitSuites.concat(await parseJUnitReport(file));
  }

  // For now, assuming Playwright JSON report is not directly consumed for metrics beyond JUnit
  // If Playwright JSON provides more granular data, this would need to be integrated.
  const playwrightJsonFiles: PlaywrightTestResult[] = []; // Placeholder, if Playwright generates a single JSON report

  const summary = computeMetrics(allJUnitSuites, playwrightJsonFiles);
  writeFileSync(SUMMARY_FILE, JSON.stringify(summary, null, 2));

  const history = updateHistory(summary);
  renderFlakeSummary(summary, history);
}

main();
