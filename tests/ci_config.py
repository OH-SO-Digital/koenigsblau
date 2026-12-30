"""AC-16. The actual private default branch must be covered by both push workflows."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
branch = "feat/signaturfilm"
for name in ("ci", "security"):
    workflow = (root / ".github/workflows" / (name + ".yml")).read_text()
    refs = re.search(r"(?m)^  push:\n    branches: \[([^\n]+)\]", workflow)
    assert refs and branch in [s.strip(' "\'') for s in refs[1].split(",")], f"AC-16: {name} misses {branch}"
    assert "  pull_request:" in workflow and "  contents: read" in workflow
assert ("default_branch: " + branch) in (root / "factory.yaml").read_text()
print("OK – AC-16 private default branch, PRs and read-only CI")
