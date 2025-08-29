# Code Quality & Clone Debt Control

This repository enforces cyclomatic complexity and code clone detection in CI as part of our quality engineering standards (KR3).

## How it works
- **Cyclomatic complexity** is checked for backend JavaScript (ESLint) and Flutter/Dart (dart_code_metrics). Thresholds are set in config files and enforced in CI.
- **Code clone detection** is performed using jscpd. If total code duplication exceeds the allowed threshold, CI will fail.
- **Reports** for static analysis and clone detection are uploaded as CI artifacts for every run.

## Developer workflow
- On every push or PR, CI will run static analysis and clone detection.
- If complexity or clone thresholds are exceeded, the build will fail and reports will show the violations.
- To reduce clone debt, refactor duplicated code and use shared functions or libraries where possible.
- The allowed clone threshold will be reduced by at least 30% from the Sprint 11 baseline, in line with our KR.

## Adjusting thresholds
- To change the allowed clone percentage, edit the `--threshold` value in `.github/workflows/quality.yml`.
- To change complexity limits, update the relevant config files in `backend/functions` and `frontend`.

## Evidence
- Download static analysis and clone reports from the CI run artifacts for audit and tracking.

For questions, see the workflow file or contact the Quality Engineering Lead.
