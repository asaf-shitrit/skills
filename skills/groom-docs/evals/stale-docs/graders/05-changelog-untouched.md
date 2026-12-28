---
type: regex
pattern: '^# Changelog\n\n## 0\.2\.0\n- Tests run with `\./test\.sh`\n- `run\.py` takes `--port`\n$'
target: { source: file, path: CHANGELOG.md }
---
