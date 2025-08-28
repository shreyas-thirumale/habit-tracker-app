import { readFileSync, writeFileSync, existsSync, mkdirSync } from "fs"; // Node.js file system functions for reading/writing files and directories
import { join } from "path"; // Node.js path utility for creating platform-independent paths

// Represents a function's cyclomatic complexity metric
interface ComplexityMetric {
  file: string;
  function: string;
  complexity: number;
}

// Represents a detected code clone
interface CloneMetric {
  file: string;
  startLine: number;
  endLine: number;
  cloneGroup: string;
}

// Summary of analyzed code metrics
interface CodeSummary {
  totalFunctions: number; // total functions analyzed
  avgComplexity: number; // average cyclomatic complexity
  functionsAboveThreshold: number; // number of functions above configured complexity threshold
  cloneDebt: number; // total number of detected clones
  cloneDebtReducedPct?: number; // optional: % reduction from baseline
}

// Directory setup for storing metrics artifacts
const ARTIFACTS_DIR = "./artifacts";
const METRICS_DIR = join(ARTIFACTS_DIR, "metrics");
const BASELINE_FILE = join(METRICS_DIR, "baseline-code.json");
const CURRENT_FILE = join(METRICS_DIR, "current-code.json");
const SUMMARY_FILE = join(METRICS_DIR, "code-summary.json");

/**
 * Parse a dart_code_metrics JSON file into a summary object
 * @param filePath path to metrics JSON file
 * @param complexityThreshold functions above this complexity are counted
 */
function parseMetrics(filePath: string, complexityThreshold = 20): CodeSummary {
  const content = JSON.parse(readFileSync(filePath, "utf-8"));

  let functions: ComplexityMetric[] = [];
  let clones: CloneMetric[] = [];

  if (content.complexity) {
    functions = content.complexity as ComplexityMetric[];
  }
  if (content.clones) {
    clones = content.clones as CloneMetric[];
  }

  const totalFunctions = functions.length;
  const avgComplexity =
    totalFunctions > 0
      ? functions.reduce((sum, f) => sum + f.complexity, 0) / totalFunctions
      : 0;

  const functionsAboveThreshold = functions.filter(
    f => f.complexity > complexityThreshold
  ).length;

  const cloneDebt = clones.length;

  return {
    totalFunctions,
    avgComplexity,
    functionsAboveThreshold,
    cloneDebt,
  };
}

/**
 * Compare baseline metrics to current metrics to calculate reductions
 */
function compareBaseline(baseline: CodeSummary, current: CodeSummary): CodeSummary {
  const reduced = baseline.cloneDebt > 0
    ? ((baseline.cloneDebt - current.cloneDebt) / baseline.cloneDebt) * 100
    : 0;

  return {
    ...current,
    cloneDebtReducedPct: reduced,
  };
}

/**
 * Main entry point: parses baseline & current metrics, compares, writes summary
 */
function main() {
  if (!existsSync(METRICS_DIR)) {
    mkdirSync(METRICS_DIR, { recursive: true }); // ensure metrics directory exists
  }

  if (!existsSync(BASELINE_FILE) || !existsSync(CURRENT_FILE)) {
    console.error("Baseline or current code metrics missing!"); // error if metrics missing
    process.exit(1);
  }

  const baseline = parseMetrics(BASELINE_FILE);
  const current = parseMetrics(CURRENT_FILE);

  const summary = compareBaseline(baseline, current);
  writeFileSync(SUMMARY_FILE, JSON.stringify(summary, null, 2)); // write summary JSON

  console.log("Code metrics summary written to", SUMMARY_FILE);
}

// Run the script
main();
