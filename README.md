# Harness Engineering: Running and Testing Four Claude Agent Systems

How much of a Claude agent's reliability comes from the model, and how much comes from the code and orchestration around it?

## Key findings

- Claims intake agent (`claude-haiku-4-5`): 8 test claims cost an estimated $0.1251. Only 5 of 8 matched the expected outcome. The model ended 3 claims that should have been routed without calling a terminal tool. A code backstop escalated them to human review, so no claim was left without an outcome.
- Context strategy: summarizing resolved threads and keeping the active thread word for word cut a 48-turn support transcript from 38,708 to 16,897 tokens (56.35% less). The compressed context answered 6 of 6 evaluation questions. With the 204-token case-facts block removed, 1 of 2 control questions failed. The automated check only looks for an expected phrase, so 6 of 6 does not prove every answer was fully accurate.
- Multi-shift monitor: an indexed SQL query sent only 17 of 40 stored defects to the model. The state carried between shifts was 965 bytes against a 5,120-byte cap.
- After an environment fix, all four test suites ran without failures: 30, 28 (plus 2 skipped), 35 and 33 tests. Total API spend was about $0.33.
- Limits: one run per system on synthetic fixtures. The monitor ran against a recorded model response. Crash recovery is covered by tests, but my run did not exercise it.

## What I did

- Set up four isolated Python environments in a cloud workspace. The default venv had no working pip and installs on the network drive stalled, so I rebuilt them with uv on local disk. All four installed in 3m13s.
- Ran each system and saved its traces, queues, token budgets, evaluation results and test logs as evidence.
- Compared each claim outcome with its expected result. All 3 mismatches came from the backstop: the model ended its turn without calling a terminal or clarification tool, even on 2 claims that had scripted clarification replies ready.
- Estimated the context system's cost from logged token counts (198,404 input and 1,984 output across 11 calls): about $0.2083 at list rates.
- Checked a Claude Code team configuration (path-scoped rules and a forked, read-only deploy-check skill) with its validator.
- Wrote a reflection brief that cites a run artifact for every answer. It includes how the claims agent maps to transaction-dispute and fraud-alert triage, where the backstop gives the audit trail that no case was dropped.

## Tools

Python 3.10, Anthropic API (`claude-haiku-4-5-20251001`), Claude Code configuration, uv, pytest.

## Files

| File | What it is |
|---|---|
| `reflection-brief.md` | Reflection answers, each citing a run artifact |
| `environment_notes.md` | Environment failure and fix |
| `setup_all.sh`, `run_all.sh` | Setup and run scripts |
| `test_status_summary.txt`, `run_status_summary.txt` | Test and run status for all four systems |
| `system1/` | Claims intake agent: console output, test log, traces, queues and escalations for 8 claims |
| `system2/` | Context strategy: console output, token budget, assembled context, evaluation and control results, test logs |
| `system3/` | Claude Code configuration snapshot, validator output, test log |
| `system4/` | Shift monitor: state file, scratchpad, shift output, test log |
| `NOTICE.md` | Terms of use |
