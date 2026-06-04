# Contributing Guidelines

Thank you for helping improve `debiasRdata`. This repository is the empirical
data companion for `debiasR`, so changes should preserve clear source
attribution, licensing, provenance, and reproducibility.

## How To Contribute

All changes to `main` must come through pull requests. Direct pushes to `main`
are not part of the project workflow, including for maintainers and automation
agents. Francisco Rowe (`fcorowe`) and Carmen Cabrera (`carmen-cabrera`) can
review and merge accepted pull requests.

1. Create a branch for your change.
2. Make the smallest documented change that resolves the issue.
3. Run the relevant package tests.
4. Open a pull request using `.github/pull_request_template.md`.

A code-owner review is required before changes can be merged into `main`.

## Data Release Checks

For any data-facing change, confirm:

- the source and license are documented in `README.md`, `inst/CITATION`, and
  `inst/metadata/source-metadata.json`
- packaged data contain no individual records, device identifiers, raw
  trajectories, credentials, or private source files
- ignored raw source inputs remain under `data-raw/source/` and are not tracked
- row counts, checksums, and transformation notes are updated when data objects
  change
