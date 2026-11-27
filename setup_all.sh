cd ~/h
declare -A D=( [system1]="Build a Claims Intake Agent with a stop_reason-Driven Loop/exercises/03-dynamic-decomposition/solution" [system2]="Engineer a Long-Conversation Context Strategy for a Retail Support Copilot/04-assemble-and-locate/solution" [system3]="Configure Claude Code for a Multi-Surface Monorepo Team/04-plan-mode-and-explore-decision-doc/solution" [system4]="Build a Multi-Shift Quality Monitoring System with Claude Orchestration/04-fork-scratchpad/solution" )
for s in system1 system2 system3 system4; do
  mkdir -p ~/ev/$s
  cd ~/h/"${D[$s]}" || { echo "MISSING $s" >> ~/ev/status.txt; continue; }
  rm -rf .venv /tmp/venv_$s; ~/.local/bin/uv venv -q --seed /tmp/venv_$s --python python3.10 && ln -s /tmp/venv_$s .venv && . .venv/bin/activate
  python -m pip install -q -e ".[dev]" > ~/ev/$s/pip_install.log 2>&1
  { echo "# $s test log"; echo "# path: $PWD"; date -u; python --version; pytest tests/ -v; } > ~/ev/$s/pytest_initial.log 2>&1
  echo "$s: $(tail -1 ~/ev/$s/pytest_initial.log)" >> ~/ev/status.txt
  deactivate; cd ~/h
done
echo ALLDONE >> ~/ev/status.txt
