"""《薄雾与轻烟》本地制刊。只读本机文件，不登录或推送仓库。Python 3.10+。"""
from __future__ import annotations

import argparse
import datetime as dt
import html
import json
from pathlib import Path
import re
import shutil
import sys
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "templates"
ARCHIVE = ROOT / "archive"
KEYS = {"id", "label", "date", "intro", "quote", "credit", "poems"}
KINDS = ("短诗", "单篇", "组诗")
AUTO = ("index.html", "archive/index.html", "README.md")
esc = html.escape


def load_json(path):
    return json.loads(Path(path).read_text(encoding="utf-8-sig"))


def require(condition, hint):
    if not condition:
        raise ValueError(hint)


def validate(raw):
    """仅接受刊出所需字段，不把附带的投稿记录、作者联系方式等拷进项目。"""
    require(isinstance(raw, dict) and set(raw) == KEYS, "请使用录稿页的 JSON 格式，不能附加其他字段。")
    d = raw
    require(all(isinstance(d[k], str) and "\n" not in d[k] and "\r" not in d[k]
                for k in KEYS - {"poems"}), "刊期信息必须为单行文字。")
    require(re.fullmatch("[0-9]{3}", d["id"]), "期号须为三位数字。")
    require(0 < len(d["label"]) <= 8 and d["label"].strip(), "期名为 1 至 8 个字。")
    require(len(d["intro"]) <= 22, "本期说明最多 22 字，可留空。")
    require(re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", d["date"]), "请以 YYYY-MM-DD 填写日期。")
    dt.date.fromisoformat(d["date"])
    require(bool(d["quote"].strip()) == bool(d["credit"].strip()), "封面摘句和出处需一起填写或一起留空。")
    require(isinstance(d["poems"], list) and d["poems"], "至少需要一篇作品。")
    for i, p in enumerate(d["poems"], 1):
        require(isinstance(p, dict) and set(p) == {"kind", "author", "title", "text"}
                and all(isinstance(v, str) for v in p.values()) and p["kind"] in KINDS,
                f"第 {i} 篇的字段或栏目不正确。")
        if d["id"] != "000":
            require(all(v.strip() for v in p.values()), f"第 {i} 篇的诗题、署名、正文均须填写。")
    if d["id"] == "000":
        require([p["kind"] for p in d["poems"]] == list(KINDS)
                and not any(p[k] for p in d["poems"] for k in ("author","title","text")),
                "000 是留存的空白试刊，请从 001 开始新建。")
    return d


def catalog():
    issues = {}
    for folder in sorted(ARCHIVE.iterdir()):
        if not folder.is_dir() or not re.fullmatch("[0-9]{3}", folder.name):
            continue
        data = validate(load_json(folder / "issue.json"))
        require(data["id"] == folder.name, f"{folder.name} 的期号与路径不一致。")
        issues[folder.name] = data
    require("000" in issues, "找不到第〇期。请在完整项目内运行。")
    return issues


def page_count(d):
    n = len(d["poems"])
    return 2 + (n + 2) // 3 + n


def page_name(id_, i):
    return f'p{i:03d}.' + ('webp' if id_ == '000' else 'png')


def page_list(d, base):
    trial = d["id"] == "000"
    poems = d["poems"]
    toc = (len(poems) + 2) // 3
    pages = [dict(name="封面", description="封面插图为红船和燕群。" + d["quote"])]
    for j in range(toc):
        target = list(range(2+toc+3*j, 2+toc+min(3*j+3, len(poems))))
        pages.append(dict(name="目录" + (f" {j+1}" if toc > 1 else ""),
                          description="选择篇目可跳到对应诗页。", links=target))
    for p in poems:
        caption = p["kind"] if trial else p["title"] + " · " + p["author"]
        detail = "空白" + p["kind"] + "版面。" if trial else p["text"]
        pages.append(dict(name=caption, description=detail, poem=p))
    pages.append(dict(name="封底", description="现代诗刊，永久免费发行。"))
    for i, info in enumerate(pages, 1):
        info["src"] = base + page_name(d["id"], i)
    return pages


def template(filename, **values):
    src = (SOURCE / filename).read_text(encoding="utf-8")
    return re.sub(r"@@([a-z]+)@@", lambda m: str(values[m[1]]), src)


def labels(d):
    key = d["id"]
    no = f'{int(key):02d}'
    intro = esc(d["intro"].strip())
    return dict(id=key, issue="第〇期" if key == "000" else f"第{no}期",
                label=esc(d["label"]), number=no, intro=intro,
                introblock=f'<p class="intro">{intro}</p>' if intro else "")


def reader(d, site, front=False):
    base = f'archive/{d["id"]}/' if front else "./"
    body = json.dumps(dict(pages=page_list(d, base)), ensure_ascii=False, separators=(",", ":"))
    # JSON 内容只作文本读取，转义 < 防止稿件中的 </script> 结束数据区块。
    manifest = body.replace("<", r"\u003c").replace(">", r"\u003e").replace("&", r"\u0026")
    trial = d["id"] == "000"
    return template("issue.tpl", **labels(d), root="" if front else "../../", base=base,
                    manifest=manifest, editor=esc(site["editor"]), email=esc(site["email"]),
                    notice="\n".join(f'<p>{esc(line)}</p>' for line in site["submission"]),
                    read="翻阅试刊" if trial else "翻阅本期", qty="样刊" if trial else "本期")


def card(d):
    key = d["id"]
    first = 2 + (len(d["poems"])+2)//3
    links = []
    for i, p in enumerate(d["poems"], first):
        title = p["kind"] if key == "000" else p["title"] + " · " + p["author"]
        links.append(f'<a href="{key}/index.html#p{i:02d}"><small>{i:02d}</small>{esc(title)}</a>')
    return template("item.tpl", **labels(d), date=d["date"], printdate=d["date"].replace("-", " · "),
                    total=page_count(d), links="".join(links), cover=page_name(key, 1))


def readme(entries, site):
    root = site["url"].rstrip("/") + "/"
    require(re.fullmatch(r"https://[A-Za-z0-9.-]+/(?:[A-Za-z0-9._~-]+/)*", root),
            "site.json 中须设置完整的 HTTPS 站点地址。")
    newest = entries[0]["id"]
    buttons = (("读最新一期", ""), ("历期诗刊","archive/"), ("试排我的诗","#write"), ("投稿须知","#submit"), ("支持办刊","support.html"))
    links = '　·　'.join(f'<a href="{root}{url}"><strong>{text}</strong></a>' for text, url in buttons)
    email = esc(site["email"])
    rows = [f'<p align="center">投稿邮箱　<a href="mailto:{email}">{email}</a></p>', '',
            f'<p align="center">{links}</p>', '', '## 投稿须知', '']
    for line in site["submission"]:
        rows.extend((f'<p>{esc(line)}</p>', ''))
    rows.extend(['## 历期诗刊', '', '| 刊期 | 发行日期 | 阅读 | PDF |','|---|---|---|---|'])
    for d in entries:
        key = d["id"]
        name = labels(d)["issue"] + " · " + esc(d["label"]).replace("|", "&#124;")
        suffix = "（最新）" if key == newest else ""
        rows.append(f'| {name}{suffix} | {d["date"]} | [本期固定链接]({root}archive/{key}/) | [下载](archive/{key}/mist-{key}.pdf) |')
    a, b = "<!-- reading:start -->", "<!-- reading:end -->"
    md = (ROOT / "README.md").read_text(encoding="utf-8")
    require(md.count(a) == md.count(b) == 1 and md.index(a) < md.index(b), "请保留 README.md 的 reading 起止标记。")
    return md.split(a)[0] + a + "\n\n" + "\n".join(rows) + "\n\n" + b + md.split(b)[1]


def generated(issues):
    site = load_json(ROOT / "site.json")
    require(isinstance(site.get("email"), str) and
            re.fullmatch(r"[a-zA-Z0-9._+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}", site["email"]),
            "请在 site.json 中填写有效的投稿邮箱。")
    require(isinstance(site.get("submission"), list) and site["submission"] and
            all(isinstance(line, str) and line.strip() and "\n" not in line and "\r" not in line
                for line in site["submission"]), "请检查 site.json 中的投稿须知。")
    entries = [issues[k] for k in sorted(issues, reverse=True)]
    files = {"index.html":reader(entries[0], site, True),
             "archive/index.html":template("archive.tpl", count=len(issues), editor=esc(site["editor"]),
                                           cards="\n".join(map(card, entries))),
             "README.md":readme(entries, site)}
    for key, d in issues.items():
        files[f"archive/{key}/index.html"] = reader(d, site)
    return files


def check_media(folder, d):
    pdf = folder / ('mist-' + d['id'] + '.pdf')
    with pdf.open('rb') as f:
        require(f.read(5) == b"%PDF-", f"PDF 文件无效 {pdf.name}")
    expected = {page_name(d["id"], i) for i in range(1, page_count(d)+1)}
    actual = {p.name for p in folder.glob("p[0-9]*.*") if p.suffix in ('.webp', '.png')}
    require(actual == expected, f'{folder.name} 的刊页有缺失或多余。')
    for file in [pdf] + [folder / x for x in expected]:
        require(file.is_file() and file.stat().st_size > 100, f"请检查文件 {file.name}")


def check(issues):
    for name, expected in generated(issues).items():
        require((ROOT / name).read_text(encoding='utf-8') == expected,
                f"{name} 与源文件不一致。核对后可用 refresh 重建网页。")
    for key, d in issues.items():
        check_media(ARCHIVE / key, d)
    for asset in 'reader.js submission.js journal.css archive.css type.css mark.svg wide.webp ferry.webp bird.webp pier.js editor.jpg'.split():
        require((ROOT/'assets'/asset).is_file(), '缺少素材 '+asset)
    support = (ROOT / "support.html").read_text(encoding="utf-8")
    readme_text = (ROOT / "README.md").read_text(encoding="utf-8")
    for image in ("alipay.jpg", "monzo.jpg"):
        with (ROOT / image).open("rb") as f:
            require(f.read(3) == b"\xff\xd8\xff", f"收款码图片无效 {image}")
        require(f'src="{image}"' in support and f'src="./{image}"' in readme_text,
                f"请检查支持办刊页及 README 中的 {image} 引用。")
    print(f"检查通过，共 {len(issues)} 期，首页为 {max(issues)}。")


def save_files(folder, files):
    for rel, text in files.items():
        dest = folder / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_text(text, encoding="utf-8", newline="\n")


def new_name(stem, suffix=""):
    guess = ROOT.parent / (stem + suffix)
    i = 1
    while guess.exists():
        i += 1
        guess = ROOT.parent / (f"{stem}-{i}" + suffix)
    return guess


def install(stage, files):
    """将已检查通过的文件放回工作目录。中途出错则恢复被替换的旧文件。"""
    original = stage.parent / "originals"
    written = []
    try:
        for rel in files:
            old, saved = ROOT / rel, original / rel
            old.parent.mkdir(parents=True, exist_ok=True)
            if old.exists():
                saved.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(old, saved)
            (stage / rel).replace(old)
            written.append(rel)
    except BaseException:
        for rel in reversed(written):
            if (original / rel).exists():
                (original / rel).replace(ROOT / rel)
            else:
                (ROOT / rel).unlink(missing_ok=True)
        raise


def publish(issues, draft, proof=False, revise=None):
    d = validate(load_json(draft))
    key = d["id"]
    require(key != "000", "第〇期保留原貌，请从 001 开始。")
    if revise is not None:
        require(revise == key and key in issues, "请显式指定待修订的同一期号。")
        require(len(d["poems"]) == len(issues[key]["poems"]),
                "修订已有期时请保持篇数与页码不变。")
    else:
        require(key not in issues and not (ARCHIVE / key).exists(), f"第 {key} 期已存在，已停止，原刊未被替换。")
        require(key > max(issues), f"新期号应大于 {max(issues)}。")
    check(issues)
    from press.render import render

    with tempfile.TemporaryDirectory(prefix="mist-build-", dir=ROOT.parent) as tmp:
        stage = Path(tmp) / "upload"
        edition = stage / "archive" / key
        render(d, edition / f"mist-{key}.pdf")
        check_media(edition, d)
        if proof:
            path = new_name(f"mist-proof-{key}")
            edition.rename(path)
            print(f"仅生成本地校样，未改动项目。请查看 {path}")
            return
        save_files(edition, {"issue.json":json.dumps(d, ensure_ascii=False, indent=2) + "\n"})
        pages = generated({**issues, key:d})
        save_files(stage, {name:pages[name] for name in (*AUTO, f"archive/{key}/index.html")})
        files = [p.relative_to(stage) for p in sorted(edition.iterdir())] + list(AUTO)
        pack = Path(tmp) / 'changes.zip'
        with ZipFile(pack, 'w', ZIP_DEFLATED, compresslevel=5) as z:
            for rel in files:
                z.write(stage / rel, Path(rel).as_posix())
        with ZipFile(pack) as z:
            require(z.testzip() is None, "打包校验失败。")
        out = new_name("mist-update-" + key, ".zip")
        pack.rename(out)
        try:
            install(stage, files)
        except BaseException:
            if edition.exists() and (ARCHIVE/key).is_dir() and not any((ARCHIVE/key).iterdir()):
                (ARCHIVE/key).rmdir()
            out.unlink(missing_ok=True)
            raise
    print(f"已生成 {key} 期，共 {page_count(d)} 页。请双击首页核对。")
    print(f"上传用的增量包在项目旁边，尚未推送。请先解压，再上传包内所有内容。\n{out}")
    if len(files) > 100 or any((ROOT/p).stat().st_size >= 25*1024**2 for p in files):
        print("本期文件较多或体积较大，建议用 GitHub Desktop 提交本地更新。")


def main():
    args = argparse.ArgumentParser(description="本地生成《薄雾与轻烟》。不会推送 GitHub。")
    args.add_argument("source", nargs="?", default="check", help="新一期的 JSON 路径，或 check、refresh")
    choice = args.add_mutually_exclusive_group()
    choice.add_argument("--proof", action="store_true", help="生成校样，保留现有项目")
    choice.add_argument("--revise", metavar="NNN", help="明确修订同一期的文字，不改变篇数")
    opt = args.parse_args()
    issues = catalog()
    if opt.source in ("refresh", "check"):
        if opt.source == "refresh":
            for key,d in issues.items():
                check_media(ARCHIVE / key, d)
            with tempfile.TemporaryDirectory(prefix="mist-refresh-", dir=ROOT.parent) as tmp:
                files = generated(issues)
                stage = Path(tmp) / "pages"
                save_files(stage, files)
                install(stage, files)
        check(issues)
    else:
        publish(issues, opt.source, opt.proof, opt.revise)


if __name__ == "__main__":
    try:
        main()
    except ModuleNotFoundError as e:
        sys.exit(f"缺少依赖 {e.name}。请按 GUIDE.md 安装排版工具。")
    except (ValueError, OSError, TypeError, KeyError, RuntimeError) as e:
        sys.exit(f"生成已停止。{e}")
