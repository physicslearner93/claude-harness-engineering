E=~/ev; H=~/h
S1="$H/Build a Claims Intake Agent with a stop_reason-Driven Loop/exercises/03-dynamic-decomposition/solution"
S2="$H/Engineer a Long-Conversation Context Strategy for a Retail Support Copilot/04-assemble-and-locate/solution"
S3="$H/Configure Claude Code for a Multi-Surface Monorepo Team/04-plan-mode-and-explore-decision-doc/solution"
S4="$H/Build a Multi-Shift Quality Monitoring System with Claude Orchestration/04-fork-scratchpad/solution"
cd "$S1" && . .venv/bin/activate
{ echo "# system1 run: python -m claims_intake.run --all"; date -u; python -m claims_intake.run --all; echo "exit code: $?"; } > $E/system1/run_console.txt 2>&1
R=$(ls -td runs/*/ | head -1); cp -r "$R" $E/system1/run_artifacts; echo "system1 run dir: $R" >> $E/status_runs.txt
deactivate
cd "$S2" && . .venv/bin/activate
{ echo "# system2 run: python -m retail_context.run --all"; date -u; python -m retail_context.run --all; echo "exit code: $?"; } > $E/system2/run_console.txt 2>&1
R=$(ls -td runs/*/ | head -1); cp -r "$R" $E/system2/run_artifacts; echo "system2 run dir: $R" >> $E/status_runs.txt
{ echo "# system2 test log (after run, Task 3)"; echo "# path: $PWD"; date -u; pytest tests/ -v; } > $E/system2/pytest_after_run.log 2>&1
echo "system2 tests after run: $(tail -1 $E/system2/pytest_after_run.log)" >> $E/status_runs.txt
deactivate
cd "$S3" && . .venv/bin/activate
{ echo "# system3 validator: python -m ecommerce_team_config ."; echo "# path: $PWD"; date -u; python -m ecommerce_team_config .; echo "exit code: $?"; } > $E/system3/validator_output.txt 2>&1
{ echo "# CLAUDE.md and .claude/ structure"; find CLAUDE.md .claude -type f | sort; for f in CLAUDE.md $(find .claude -type f | sort); do echo; echo "===== $f ====="; cat "$f"; done; } > $E/system3/claude_structure.txt 2>&1
mkdir -p $E/system3/config_snapshot && cp -r CLAUDE.md .claude $E/system3/config_snapshot/
deactivate
cd "$S4" && . .venv/bin/activate
rm -f data/warm.sqlite
python -c "import json; from pathlib import Path; from shift_monitor.warm import WarmStore; w=WarmStore(Path('data/warm.sqlite')); w.initialize(); w.insert_many(json.load(open('fixtures/defects.json')))" > $E/system4/seed.log 2>&1
python -c "import sqlite3; c=sqlite3.connect('data/warm.sqlite'); print('warm-tier total defects:', c.execute('select count(*) from defects').fetchone()[0])" >> $E/system4/seed.log 2>&1
{ echo "# system4 run-shift (recorded response)"; echo "# path: $PWD"; date -u; python -m shift_monitor run-shift --shift C --warm-db data/warm.sqlite --since 2026-04-01T00:00:00Z --recorded-response fixtures/recorded_responses/shift_C_2026-04-30.json; echo "exit code: $?"; } > $E/system4/shift_output.txt 2>&1
{ echo "hot_state.json size (bytes): $(wc -c < data/hot_state.json)"; echo; cat data/hot_state.json; echo; echo; echo "shift_scratchpad.jsonl last line:"; tail -1 data/shift_scratchpad.jsonl; } > $E/system4/hot_state_size.txt 2>&1
cp data/hot_state.json data/shift_scratchpad.jsonl $E/system4/ 2>/dev/null
deactivate
echo RUNS_DONE >> $E/status_runs.txt
