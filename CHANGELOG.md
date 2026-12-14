# Changelog

## Unreleased

- Move hosted validation to Woodpecker: hadolint and build-only runtime and devcontainer image checks join the Python, devenv and policy steps, and new Windows and macOS lanes verify a clean LF checkout. GitHub keeps GHCR publication, Pages and a manual development-environment fallback. The README badge shows Woodpecker status.
- Update pinned tooling: CI builds ImageMagick 7.1.2-38, the newer Python lane moves from 3.14 to 3.15, and the policy step uses Ruff 0.17.7, zizmor 1.33.1 and Node 26 LTS. Refresh the container base digests, CI images, the devenv lock and fleet tooling revisions.

- Reject symlinks hidden by parent-path normalization before reading inputs or publishing outputs.
- Reject symlinked configuration and manifest paths. Use regular files for these inputs; dangling default-config links now report an error.

- Add repeatable `--exclude` globs for batch source selection, tree comparisons, and manifest verification. Folder packing rejects exclusions.

- Add `library-summary` to the CLI and read-only MCP server for file counts, total bytes, empty files, size ranges, and extension totals without reading media contents.

- Verify saved `hash-manifest` responses directly, while retaining support for bare entry arrays. Reject malformed manifests and ambiguous relative paths.
- Skip hashing files with unique byte sizes during duplicate detection.
- Bound queued batch operations to twice the worker count while preserving report order.

## 0.1.0

Initial command suites with source retention, verified output publication, batch processing, JSON reports, read-only MCP, fixture tests, and a searchable GitHub Pages command index with an Archify architecture diagram.
