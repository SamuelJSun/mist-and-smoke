"""从一个刊期字典生成 PDF 和网页诗页。运行时仅需 Python 3.10+ 与 typst。"""

import json
import re
from datetime import date, datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve().parent
FONTS = HERE / "fonts"
KINDS = ("短诗", "单篇", "组诗")


def _prepare(issue):
    # 本目录 coverage.txt 是所含常规字库 Unicode cmap 的并集，每行一个闭区间。
    # Typst 未必报告缺字，先检查原文，再将所有编译警告视为错误。
    covered = set()
    for span in (FONTS / "coverage.txt").read_text(encoding="ascii").splitlines():
        low, high = [int(x, 16) for x in span.split()]
        covered.update(range(low, high + 1))

    def checked(s, tag, *, lines=False, optional=False):
        if not isinstance(s, str):
            raise ValueError(f"{tag}需要文本。")
        text = s.replace("\r\n", "\n").replace("\r", "\n").replace("\t", "    ")
        if lines:
            text = text.removesuffix("\n")
        elif "\n" in text:
            raise ValueError(f"{tag}仅能排一行。")
        if (text or not optional) and not text.strip():
            raise ValueError(f"{tag}不能为空。")
        for row, line in enumerate(text.split("\n"), 1):
            for ch in line:
                n = ord(ch)
                if n not in covered or n < 32:
                    raise ValueError(f"{tag}第 {row} 行缺少字形 {ch!r}（U+{n:04X}）。请核对原文或更换字库。")
        return text

    number = issue["id"]
    if not isinstance(number, str) or not re.fullmatch(r"[0-9]{1,6}", number):
        raise ValueError("期号应为 1 至 6 位数字文本。")
    trial = number == "000"
    result = dict(id=number, date=issue.get("date") or "", label=checked(issue["label"], "期名"),
                  quote=checked(issue.get("quote", ""), "封面摘句", optional=True),
                  credit=checked(issue.get("credit", ""), "出处", optional=True), poems=[])
    if result["credit"] and not result["quote"]:
        raise ValueError("封面已填出处，仍需摘句。")
    for seq, entry in enumerate(issue["poems"], 1):
        kind = entry["kind"]
        if kind not in KINDS:
            raise ValueError(f"第 {seq} 篇的栏目应为短诗、单篇或组诗。")
        blank = trial and all(entry.get(k, "") == "" for k in ("title", "author", "text"))
        poem = dict(kind=kind)
        for key, tag in (("title", "诗题"), ("author", "署名"), ("text", "正文")):
            poem[key] = checked(entry.get(key, ""), f"第 {seq} 篇{tag}",
                                lines=key == "text", optional=blank)
        result["poems"].append(poem)
    if not result["poems"]:
        raise ValueError("至少需要一篇作品。")
    return result


def render(issue: dict, output: Path) -> None:
    """按版心排版，成功后写入 output 及同目录的 p001.png 等。请每期使用独立目录。"""
    import typst

    prepared = _prepare(issue)
    output = Path(output).resolve()
    total = len(prepared["poems"])
    compiler = typst.Compiler(
        HERE / "issue.typ", root=HERE, font_paths=[str(FONTS)],
        ignore_system_fonts=True, sys_inputs={"issue": json.dumps(prepared, ensure_ascii=False)}
    )

    def make(**options):
        try:
            data, warnings = compiler.compile_with_warnings(**options)
        except typst.TypstError as exc:
            raise ValueError("排版失败。" + str(exc).removeprefix("assertion failed: ")) from exc
        if warnings:
            raise ValueError("排版警告，请先检查。\n" + "\n".join(str(w) for w in warnings))
        return data

    day = date.fromisoformat(prepared["date"]) if prepared["date"] else None
    timestamp = int(datetime(day.year, day.month, day.day, tzinfo=timezone.utc).timestamp()) if day else None
    pdf = make(format="pdf", timestamp=timestamp)
    images = make(format="png", ppi=144)
    if len(images) != 2 + (total + 2) // 3 + total:
        raise ValueError("排版输出的总页数不一致。")
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_bytes(pdf)
    for i, data in enumerate(images, 1):
        (output.parent / f"p{i:03d}.png").write_bytes(data)
