# Environment failure and fix (Task 1)

Workspace: Udacity Vocareum cloud workspace (Ubuntu, Python 3.10.14, ANTHROPIC_BASE_URL=https://claude.vocareum.com).

**Failure.** \`python3 -m venv .venv\` failed in every system directory:
\`Error: Command [... .venv/bin/python3, -m, ensurepip, --upgrade, --default-pip] returned non-zero exit status 1.\`
The system Python ships without a working ensurepip, so the venv was created without pip and the following \`pip install -e ".[dev]"\` and \`pytest\` steps could not run (\`pytest: command not found\`).

**Fix.** Installed uv (\`pip install --user uv\`, uv 0.13.10) and created each environment with it, still one isolated venv per system as the setup page requires (System 1 and System 2 pin different anthropic versions):
\`uv venv .venv --python python3.10\` then \`uv pip install --python .venv/bin/python -e ".[dev]"\`.
After the fix all four suites install and pass (see each system's pytest log).

**Second issue and final fix.** Creating the venvs inside the course folder (/voc/work, a network-mounted filesystem) made installs stall for over 10 minutes. Final setup: \`uv venv --seed /tmp/venv_<system> --python python3.10\` on local disk, symlinked as \`.venv\` inside each system directory, then \`python -m pip install -e ".[dev]"\`. Full install of all four systems took 3m13s; all suites passed (30, 28+2 skipped, 35, 33).
