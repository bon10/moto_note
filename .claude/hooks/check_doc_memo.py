#!/usr/bin/env python3
"""doc/ の文書に、仕様でない記述の語句が無いかを検査する。

仕様でない記述とは、確認作業の記録・未確認の一覧・進み具合・推測・やり取りへの返答のこと。
何を書かないかの定義は .claude/rules/doc.md にある。この検査は語句で拾えるものだけを見る。

使い方:
  check_doc_memo.py --all [FILE...]        ファイル全体を検査する（FILE 省略時は doc/ の全 .md）
  check_doc_memo.py --diff BASE [FILE...]  BASE（例: develop）から足した・変えた行だけを検査する
  check_doc_memo.py --hook                 Claude Code のフックとして stdin の JSON を読む
      Edit / Write のあと: 編集したファイルが doc/ の .md なら、HEAD から足した・変えた行を検査する
      Bash の前: コマンドが git commit なら、doc/ の全 .md について HEAD から足した・変えた行を検査する

足した・変えた行だけを見るのは、すでにある記述に触れていない編集を差し戻さないため。
見つけたときは 2、見つからなければ 0 で終わる（フックでは 2 のとき stderr が Claude に渡る）。
"""
import json
import os
import re
import subprocess
import sys

ALLOW_MARK = "doc-check: allow"

# (種類, 正規表現)。種類は .claude/rules/doc.md の「doc/ に書かないもの」の項目に対応する
RULES = [
    ("確認作業の記録", r"確かめた|確かめました|確認した(?!」)|確認済み|検証した"),
    ("未確認の一覧", r"確かめていない|確かめられていない|確かめきれ|未確認|未検証|試していない|動かしていない"
                     r"|まだ[、 ]?(して|確かめ|試し|動かし|見て)(い|お)(ない|ません|らず)"
                     r"|まだのこと|\*\*まだ\*\*|^[-・ ]*まだ[：:]"),
    ("進み具合", r"検証中|確認中|調査中|対応中|作業中|実装中|未着手|未実装|残っていること|TODO|あとで(直|書|決)"),
    ("推測", r"かもしれ|たぶん|おそらく|と思われ|気がする|だろう|原因は(確かめ|調べ|分か|わか|不明|未)|調べきれ"),
    ("やり取りへの返答", r"ご指摘|指摘を受け|ご質問|への(答え|回答)として|とのことなので"),
]
COMPILED = [(kind, re.compile(rx)) for kind, rx in RULES]


def repo_root():
    out = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True)
    return out.stdout.strip() or os.getcwd()


def is_target(rel_path):
    return rel_path.startswith("doc/") and rel_path.endswith(".md")


def changed_lines(root, rel_path, base):
    """base から足した・変えた行番号の集合を返す。git が追っていないファイルは None（全行が対象）。"""
    tracked = subprocess.run(["git", "-C", root, "ls-files", "--error-unmatch", rel_path],
                             capture_output=True, text=True).returncode == 0
    if not tracked:
        return None
    diff = subprocess.run(["git", "-C", root, "diff", "-U0", base, "--", rel_path],
                          capture_output=True, text=True).stdout
    lines = set()
    for m in re.finditer(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@", diff, re.M):
        start, count = int(m.group(1)), int(m.group(2) or 1)
        lines.update(range(start, start + count))
    return lines


def check_file(root, rel_path, only_lines):
    found = []
    try:
        with open(os.path.join(root, rel_path), encoding="utf-8") as f:
            text = f.read().splitlines()
    except FileNotFoundError:
        return found
    for no, line in enumerate(text, 1):
        if only_lines is not None and no not in only_lines:
            continue
        if ALLOW_MARK in line:
            continue
        for kind, rx in COMPILED:
            m = rx.search(line)
            if m:
                found.append((rel_path, no, kind, m.group(0), line.strip()))
    return found


def all_docs(root):
    out = subprocess.run(["git", "-C", root, "ls-files", "-co", "--exclude-standard", "doc"],
                         capture_output=True, text=True).stdout.split("\n")
    return [p for p in out if is_target(p)]


def report(found, out):
    for path, no, kind, word, line in found:
        shown = line if len(line) <= 100 else line[:100] + "…"
        print(f"{path}:{no}: [{kind}]「{word}」 {shown}", file=out)


def run_as_hook(root):
    data = json.load(sys.stdin)
    tool_input = data.get("tool_input") or {}
    if data.get("tool_name") == "Bash":
        if not re.search(r"\bgit\b[^|;&]*\bcommit\b", tool_input.get("command") or ""):
            return 0
        found = [x for p in all_docs(root) for x in check_file(root, p, changed_lines(root, p, "HEAD"))]
        lead = "コミットしようとしている変更のうち、doc/ に足した・変えた行に、次の語句がある。直してからコミットする。"
    else:
        path = tool_input.get("file_path") or ""
        rel = os.path.relpath(os.path.realpath(path), os.path.realpath(root)) if path else ""
        if not is_target(rel):
            return 0
        found = check_file(root, rel, changed_lines(root, rel, "HEAD"))
        lead = "いま足した・変えた行に、次の語句がある。"
    if not found:
        return 0
    print("doc/ は仕様・要件を定義する場所で、確認作業の記録・未確認の一覧・進み具合・推測は書かない"
          "（定義は .claude/rules/doc.md）。" + lead, file=sys.stderr)
    report(found, sys.stderr)
    print("語句を言い換えて通すのではなく、doc-maintain スキル（.claude/skills/doc-maintain/SKILL.md）の手順で、"
          "その文が仕様かどうかを点検する。", file=sys.stderr)
    print("直し方：確かめた内容と未確認のことは doc/ から消し、PR の検証項目と利用者への報告に書く。"
          "決まっていないことは書かずに利用者に聞く。画面の文言の引用などで語句そのものが要るときだけ、"
          f"その行に <!-- {ALLOW_MARK}：理由 --> を付ける。", file=sys.stderr)
    return 2


def main(argv):
    root = repo_root()
    mode = argv[1] if len(argv) > 1 else "--all"
    if mode == "--hook":
        return run_as_hook(root)
    if mode == "--diff":
        base, files = argv[2], argv[3:] or all_docs(root)
        found = [x for p in files if is_target(p) for x in check_file(root, p, changed_lines(root, p, base))]
    else:
        files = argv[2:] or all_docs(root)
        found = [x for p in files for x in check_file(root, p, None)]
    report(found, sys.stdout)
    return 2 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
