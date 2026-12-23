#!/usr/bin/env bash
# 文档检查：相对 Markdown 链接目标存在；可选检查 REQUIRED_DOCS 是否都被 docs/README.md 索引。
# 用法：bash scripts/check-docs.sh
# 环境变量：
#   DOCS_ROOT      项目根目录（默认脚本上一级）
#   REQUIRED_DOCS  空格分隔的文档路径，需在 docs/README.md 出现文件名（可留空）
# 不检查代码块里的示例链接；不启动容器、不联网。
set -euo pipefail

ROOT="${DOCS_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
cd "$ROOT"

python3 - <<'PY'
import glob, os, re, sys

root = os.getcwd()
files = ["README.md", "deploy/README.md"] + sorted(glob.glob("docs/**/*.md", recursive=True))
files = [f for f in files if os.path.exists(f)]
link_re = re.compile(r"\[[^\]]*\]\(([^)]+)\)")

checked = 0
bad = []
for f in sorted(set(files)):
    in_fence = False
    base = os.path.dirname(f)
    for lineno, line in enumerate(open(f, encoding="utf-8"), 1):
        if line.lstrip().startswith("```"):
            in_fence = not in_fence
            continue
        if in_fence:
            continue
        for m in link_re.finditer(line):
            target = m.group(1).strip()
            if target.startswith(("http://", "https://", "mailto:", "#")):
                continue
            path = target.split("#", 1)[0]
            if not path:
                continue
            checked += 1
            full = os.path.normpath(os.path.join(base, path))
            if not os.path.exists(full):
                bad.append(f"{f}:{lineno}: 链接不存在 -> {target}")

required = [p for p in os.environ.get("REQUIRED_DOCS", "").split() if p]
missing = [p for p in required if not os.path.exists(p)]
index_file = "docs/README.md"
index_text = open(index_file, encoding="utf-8").read() if os.path.exists(index_file) else ""
not_indexed = [p for p in required if os.path.basename(p) not in index_text]

for line in bad:
    print(f"BROKEN {line}", file=sys.stderr)
for p in missing:
    print(f"MISSING {p}", file=sys.stderr)
for p in not_indexed:
    print(f"NOT_INDEXED {p}（需在 {index_file} 登记）", file=sys.stderr)

if bad or missing or not_indexed:
    print(
        f"docs-check 失败：{checked} 个链接，{len(bad)} 个失效，{len(missing)} 篇缺失，{len(not_indexed)} 篇未索引",
        file=sys.stderr,
    )
    sys.exit(1)

print(f"docs-check 通过：{checked} 个链接全部有效")
PY
