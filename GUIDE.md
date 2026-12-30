# 《薄雾与轻烟》编务与更新指南

**首次上线请看第一节。投稿和支持办刊设置请看第四节。** 整包已生成第〇期，解压后双击根目录的 `index.html` 就能阅读。网站不需要服务器程序或数据库，录稿和排版工具在编辑自己的电脑上运行。

## 一、第一次上传 GitHub

1. 在 [GitHub 创建仓库](https://github.com/new)，按默认设置使用账号 `samueljsun`、仓库名 `mist-and-smoke`，选择 Public。包里已有 README，创建时不必勾选自动添加。若已建好同名仓库，直接进入该仓库。
2. 解压项目包。在文件夹中找到 `index.html` 和 `README.md` 并排出现的那一层。把**这一层的全部文件和文件夹**一起拖到网页的上传区。新仓库可点 `uploading an existing file`，已有仓库可点 `Add file → Upload files`。如果上一版只有一个网页文件，本次用新首页覆盖它即可。保留仓库里的其他文件。
3. 提交到 `main`。提交前检查路径，应该看到 `index.html`、`archive/000/index.html`、`assets/`、`tools/` 等，最前面不应多出一层包名。保留包内的 `.nojekyll` 和 `.gitignore`。不要上传整个 ZIP。
4. 打开仓库的 **Settings → Pages**。选择 **Deploy from a branch → main → / (root) → Save**。本包已生成好静态文件，不用另写工作流或添加令牌。
5. 上线后，检查「历期诗刊」里的「03 短诗」和 PDF 下载。打开「投稿须知」核对邮箱，再从页脚进入「支持办刊」，核对两张收款码。日后更新无须重复设置 Pages。

默认站址与 README 里的阅读链接使用同一个仓库名。自定义账号、仓库名或域名时，把 `site.json` 的 `url` 改成带末尾斜杠的真实站址，再按第五节执行 `refresh`。网站内部使用相对路径，换目录后仍能打开。

| 分享用途 | 默认站址（部署后生效） |
|---|---|
| 永远指向最新一期 | https://samueljsun.github.io/mist-and-smoke/ |
| 过刊目录 | https://samueljsun.github.io/mist-and-smoke/archive/ |
| 第〇期固定链接 | https://samueljsun.github.io/mist-and-smoke/archive/000/ |
| 第〇期第 3 页 | https://samueljsun.github.io/mist-and-smoke/archive/000/#p03 |
| 读者试排 | https://samueljsun.github.io/mist-and-smoke/#write |
| 投稿须知 | https://samueljsun.github.io/mist-and-smoke/#submit |
| 支持办刊 | https://samueljsun.github.io/mist-and-smoke/support.html |

分享具体诗页时，从「历期诗刊」点篇名再复制地址。首页会随着出刊变化，引用旧刊时应保留地址里的期号。

## 二、下一期怎么做

先确认本地项目包含已上线的所有期号。若在不同电脑上编辑，或在 GitHub 上改过 README，可用仓库的 **Code → Download ZIP** 下载最新完整项目，解压后再做下一期。保留一份备份。

### 录稿

双击 `tools/compose.html`，填写期号、期名、发行日期和作品。本期说明可留空，留空后首页和历期目录不显示说明。第一期可用 `001` 和「创刊号」。期号为三位数字，最大期号排在首页，日期只供显示，不会定时上线。诗题一般不加书名号，署名只填准备公开的笔名。封面摘句与出处可以一同留空。

点击「添加一篇」继续录入，按「上移」「下移」调整次序，点「保存本期」下载 `issue-001.json`。请把这个文件保存在**项目文件夹外**。再次打开录稿页，点「打开已有稿」即可继续编辑。录稿页不会自动保存。作者联系方式、未采用的稿件、授权记录和编辑批注一律另存。

### Windows 校样和出刊

仅在本机制作新刊时需要 [Python 3.10 或更新版本](https://www.python.org/downloads/windows/)。首次运行脚本会在本地应用数据目录建立独立环境并联网安装 typst 0.15.2。无需另装 Typst 命令行或字体。若暂时只想录稿，保存好 JSON 即可。

1. 将保存好的 JSON 文件拖到 `tools/proof.cmd` 图标，生成 PDF 与逐页图片，输出到项目文件夹旁的 `mist-proof-001`。反复校样会生成带序号的新目录，项目内容保持不变。
2. 核对诗行、留白、作者署名、目录和封面摘句。长诗排不下时，先在录稿页改版式、分篇或调整排版母版，再重新校样。
3. 作者确认后，将定稿 JSON 拖到 `tools/publish.cmd` 图标。它会更新**本地**项目，在项目文件夹旁生成 `mist-update-001.zip`。这一步不会登录或推送 GitHub。
4. 先在完整项目里打开 `index.html` 检查。然后解压增量包，把里面的 `index.html`、`README.md` 和 `archive` 文件夹一起上传到原仓库根目录，提交一次即可。若使用 GitHub Desktop，也可以直接提交更新后的完整项目中的变化。
5. 在 Pages 检查新刊和旧刊链接。下一次以这份更新后的项目为基础，期号填 `002`，照上面步骤继续。

**增量包只含本次变更，不单独运行。** 它会替换首页、README 和历期目录，加入 `archive/001/`。原有的 `archive/000/` 不动。不要在本地删除整个 archive 后用增量包替换，也不要漏传中间某期。如跳过了增量包，直接合并上传所有缺失刊期和最新的三个入口文件。

## 三、版式和稿件

每期有封面、目录、一篇一页的诗稿和封底。每三篇作品生成一张目录，作品数量可变。正文以原稿的换行符分行，保留全角和半角空格，制表符按四个半角空格排。每篇最后一个文本换行符不另算一行。工具会检查字形、宽度和篇幅，超出范围时停止出刊，保留旧刊。

| 版式 | 一页行数（含空行） | 说明 |
|---|---|---|
| 短诗 | 8 | 码头与飞燕，约 21 个汉字宽 |
| 单篇 | 15 | 米色纸面，约 25 个汉字宽 |
| 组诗 | 15 | 灰蓝纸面，约 21 个汉字宽，空行分节，自动加罗马序号 |

超长作品可分为「题名（上）」「题名（下）」两条，和作者确认分界。组诗若已有自定序号，可用单篇版式避免重复。实际长度以校样为准。读者的「试排我的诗」使用设备字体且会自动调字号，编辑以生成的 PDF 为准。

## 四、投稿与支持办刊

**投稿**　试刊期间投稿、审稿均免费。只收原创现代诗，初审只看作品。作品一经录用，编辑部会联系原作者，确认署名、排版及发布范围。封面摘句另征同意。试排工具不会发送稿件。

**调整投稿须知**　编辑根目录 `site.json` 中的 `email` 和 `submission`，后者每段一行。按第五节运行 `refresh` 和 `check`，将修改过的 `site.json`、`README.md`、`index.html` 以及各期的 `archive/期号/index.html` 一起上传。网站和 README 的投稿信息由同一份配置生成。

**支持办刊**　首页页脚、手机菜单、历期目录、各期固定页和 README 均有入口。根目录的 `support.html` 和 README 共用 `alipay.jpg` 与 `monzo.jpg`，两张原图沿用《铜业观察》的收款码。自愿支持与稿件录用无关。若换码，按原文件名替换对应 JPEG 图片，核对收款人后上传。普通出刊无须重复上传图片。

**公开范围**　投稿邮箱、收款码、各期网页、公开稿件数据、PDF 和页图会随仓库公开。请把来稿邮件、作者私人信息、未刊稿和授权记录另存于项目之外。未发表的稿件请勿提交至公开的 Issues 或 Pull Requests。

## 五、命令行和维护

下面的命令在项目根目录运行。Windows 也可把 `python` 换成 `py -3`，macOS 或 Linux 可换成 `python3`。建议使用独立的 Python 环境。检查与刷新网站只用标准库。

```sh
python tools/publish.py check
python tools/publish.py refresh
```

`check` 检查各期网页、目录及 README 自动生成区与源文件是否一致，并检查 PDF、页图及收款码文件是否齐全。`refresh` 根据当前模板、各期公开数据、站址与投稿设置重建网页、目录和 README 自动生成区，保留 PDF 和页图。更新完模板或站址后，记得上传变更的页面和源文件。README 中 `reading:start` 与 `reading:end` 两个注释之间的内容由脚本维护，其他段落可自行改写。

以下命令演示如何用同一份录稿文件校样和出刊。第一个命令只须安装一次，路径按实际情况调整。

```sh
python -m pip install -r tools/requirements.txt
python tools/publish.py --proof "../issue-001.json"
python tools/publish.py "../issue-001.json"
```

新期号默认不能重复。需要更正往期文字时，先备份，使用录稿页打开该期 `issue.json`，修正并另存。确认期号、顺序和篇数均无变化后，明确指定修订的期号。下例会重排并替换本地第 001 期，并输出该期增量包。

```sh
python tools/publish.py --revise 001 "../issue-001.json"
```

不要只改公开 JSON 文件，PDF 和图片会与网页不一致。试刊 000 保留原版，不支持覆盖。

## 六、项目文件

| 位置 | 用途 |
|---|---|
| `README.md`、`GUIDE.md` | 仓库读者首页、编务说明 |
| `index.html`、`archive/index.html` | 最新一期、全部刊期 |
| `archive/000/` | 第〇期的固定页、公开数据、PDF 和六张 WebP 纸页 |
| `assets/` | 读刊程序、花体刊头、插画、铜燕头像、网站样式及邮箱复制功能 |
| `templates/` | 主页与过刊页模板。长期改版请修改模板再刷新 |
| `tools/compose.html` | 浏览器本地录稿工具 |
| `tools/press/` | Typst 排版母版、原图、字体、授权和排版模块 |
| `tools/publish.py` | 生成网站与增量包，检查本地版本 |
| `site.json` | 网站地址、编辑部署名、投稿邮箱及须知 |
| `support.html`、`alipay.jpg`、`monzo.jpg` | 支持办刊页与两张收款码原图 |

GitHub 网页上传有单文件 25 MiB 和单次 100 个文件的限制。以后若期数多，优先使用增量包或 GitHub Desktop。字体授权见 `tools/press/fonts/`。本项目未设置对诗作的统一转载授权。

官方帮助：[设置 Pages 发布源](https://docs.github.com/zh/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site) · [上传文件与限制](https://docs.github.com/zh/repositories/working-with-files/managing-files/adding-a-file-to-a-repository)
