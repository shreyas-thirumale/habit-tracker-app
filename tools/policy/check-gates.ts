import { readFileSync, existsSync } from 'fs';
import { join } from 'path';
import { parseStringPromise } from 'xml2js';
import { glob } from 'glob';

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

interface JUnitSuite {
  $: { errors: string; failures: string; name: string; tests: string; time: string };
  testcase: JUnitTestCase[];
}

interface JUnitTestCase {
  $: { classname: string; name: string; time: string };
  failure?: { $: { message: string; type: string }; _: string }[];
}

const ARTIFACTS_DIR = './artifacts';
const METRICS_DIR = join(ARTIFACTS_DIR, 'metrics');
const JUNIT_DIR = join(ARTIFACTS_DIR, 'junit');
const SUMMARY_FILE = join(METRICS_DIR, 'summary.json');

async function getMetrics(): Promise<MetricSummary | null> {
  if (existsSync(SUMMARY_FILE)) {
    return JSON.parse(readFileSync(SUMMARY_FILE, 'utf-8'));
  }
  return null;
}

async function getCriticalTestResultsFromJUnit(): Promise<{ total: number; passed: number; failed: number; passRate: number }> {
  const junitFiles = glob.sync(join(JUNIT_DIR, '*.xml'));
  let totalCriticalTests = 0;
  let passedCriticalTests = 0;
  let failedCriticalTests = 0;

  for (const file of junitFiles) {
    try {
      const xml = readFileSync(file, 'utf-8');
      const result = await parseStringPromise(xml);
      const suites: JUnitSuite[] = result.testsuites ? result.testsuites.testsuite : [result.testsuite];

      suites.forEach(suite => {
        if (suite.testcase) {
          suite.testcase.forEach(testcase => {
            if (testcase.$.name.includes('@critical')) {
              totalCriticalTests++;
              if (testcase.failure) {
                failedCriticalTests++;
              } else {
                passedCriticalTests++;
              }
            }
          });
        }
      });
    } catch (error) {
      console.error(`Error parsing JUnit report ${file}:`, error);
    }
  }

  const passRate = totalCriticalTests > 0 ? (passedCriticalTests / totalCriticalTests) * 100 : 0;
  return { total: totalCriticalTests, passed: passedCriticalTests, failed: failedCriticalTests, passRate };
}

async function checkGates() {
  const isPullRequest = process.env.GITHUB_EVENT_NAME === 'pull_request';
  const isScheduled = process.env.GITHUB_EVENT_NAME === 'schedule';

  let summary: MetricSummary | null = await getMetrics();
  let criticalPassRate = 0;
  let anyCriticalFailed = false;

  if (summary) {
    const criticalTagMetrics = summary.byTag['@critical'];
    if (criticalTagMetrics) {
      criticalPassRate = (criticalTagMetrics.passed / criticalTagMetrics.total) * 100;
      anyCriticalFailed = criticalTagMetrics.failed > 0;
    }
  } else {
    // Fallback to JUnit if summary.json is missing
    console.warn('Metrics summary.json not found, falling back to JUnit reports for critical test status.');
    const junitCriticalResults = await getCriticalTestResultsFromJUnit();
    criticalPassRate = junitCriticalResults.passRate;
    anyCriticalFailed = junitCriticalResults.failed > 0;
  }

  if (isPullRequest) {
    console.log('Running policy checks for a Pull Request.');
    if (anyCriticalFailed) {
      console.error('Policy Gate Failed: One or more @critical tests failed.');
      process.exit(1);
    }
    if (criticalPassRate < 95) {
      console.error(`Policy Gate Failed: @critical test pass rate (${criticalPassRate.toFixed(2)}%) is below 95%.`);
      process.exit(1);
    }
    console.log('Policy Gate Passed: All critical checks passed for this PR.');
  } else if (isScheduled) {
    console.log('Running policy checks for a Scheduled Run (warnings only).');
    if (anyCriticalFailed) {
      console.warn('Policy Warning: One or more @critical tests failed in scheduled run.');
    }
    if (criticalPassRate < 95) {
      console.warn(`Policy Warning: @critical test pass rate (${criticalPassRate.toFixed(2)}%) is below 95% in scheduled run.`);
    }
  } else {
    console.log('Running policy checks for a non-PR/non-scheduled run (no failures enforced).');
    if (anyCriticalFailed) {
      console.warn('Policy Warning: One or more @critical tests failed.');
    }
    if (criticalPassRate < 95) {
      console.warn(`Policy Warning: @critical test pass rate (${criticalPassRate.toFixed(2)}%) is below 95%.`);
    }
  }
}

checkGates();
