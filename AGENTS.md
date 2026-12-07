# Notes for agents and contributors

This test runner has two paths that run a solution's tests and write `results.json`. Both paths must stay in feature parity.

## The two paths

`bin/run.sh` is the entry point. It picks the path.

- **Fast path.** `bin/run.sh` starts `ExercismTestHelper.Runner` (`exercism_test_helper/lib/exercism_test_helper/runner.ex`) with `erl`. The runner compiles the solution and runs ExUnit in one Erlang VM, without Mix. It builds `results.json` itself, with `ExercismTestHelper.Preload` (`preload.ex`) loading modules in the background. Most solutions take this path.
- **Slow path.** `bin/run-with-mix.sh` runs the tests with Mix and the escript (`exercism_test_helper/lib/exercism_test_helper/cli.ex` and its commands in `cli/command/`). The transformed test file prints each test's output, and `--log-to-json` and `--combine` build `results.json`.

Both paths share the helpers in `exercism_test_helper/lib/` (`json_formatter.ex`, `meta/`, `test_source/`).

## What sends a solution down the slow path

- `bin/run.sh` goes straight to `bin/run-with-mix.sh` if the solution has a `_build`, `deps`, `config` or `src` directory.
- The runner exits with code 100 if the project isn't the standard shape: a `mix.exs` with more than `project/0`, `application/0` and `deps/0`, any dependency, no `.ex` file in `lib/`, anything in `test/` other than one `*_test.exs` file and `test_helper.exs`, code that refers to `Mix`, Jason or the helper's modules, or a module with the same name as one of those. It also falls back if it crashes.
- If the solution fails to compile (exit code 101), `bin/run.sh` runs `mix compile` to get Mix's error message. If that compiles, the tests run on the slow path.

`how-this-works.md` has the full list under "Falling back to Mix".

## Keeping the paths in parity

Any change to behaviour or output must be made in both paths. This covers the fields and messages in `results.json`, how tests are found, transformed, run, excluded or reported, and how output and errors are captured. For example, a new field in `results.json` needs code in the runner and in the escript commands and `bin/run-with-mix.sh`, so that the same solution gives the same `results.json` whichever path runs it.

Tests must cover both paths. Add or update a fixture in `test/` and its `expected_results.json` so that it runs on the fast path, and check that the slow path gives the same result for it (for example by calling `bin/run-with-mix.sh` directly). Add a fixture that falls back to Mix if the change needs one.

If a change is only possible on one path, find a way to make it possible in both paths. If you still can't find a way, say so in the PR and explain why.
