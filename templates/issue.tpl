<!doctype html>
<html lang="zh-Hans">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>薄雾与轻烟 · Mist &amp; Smoke — @@issue@@</title>
<meta name="description" content="《薄雾与轻烟》@@issue@@。@@intro@@">
<meta name="theme-color" content="#fff0d5">
<meta name="referrer" content="no-referrer">
<link rel="icon" href="@@root@@assets/bird.webp" type="image/webp">
<link rel="stylesheet" href="@@root@@assets/type.css">
<link rel="stylesheet" href="@@root@@assets/journal.css">
</head><body>
<svg xmlns="http://www.w3.org/2000/svg" aria-hidden="true" width="0" height="0" style="position:absolute"><defs>
<symbol id="bookIcon" viewBox="0 0 24 24"><path d="M12 6Q7 3 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14"/></symbol>
<symbol id="inkIcon" viewBox="0 0 24 24"><path d="m3 21 12-12M6 18C5 13 8 3 22 2c-1 5-2 8-4 10l-5 1 3 1c-2 3-6 5-10 4Z"/></symbol>
<symbol id="downIcon" viewBox="0 0 24 24"><path d="M12 3v13m-5-5 5 5 5-5M3 16v5h18v-5"/></symbol>
<symbol id="xIcon" viewBox="0 0 24 24"><path d="m5 5 14 14M5 19 19 5"/></symbol>
<symbol id="menuIcon" viewBox="0 0 24 24"><path d="M2 7h20M2 16h20"/></symbol>
</defs></svg>
<main class="cover">
 <picture><source media="(max-aspect-ratio: 4/5)" srcset="@@root@@assets/ferry.webp"><img src="@@root@@assets/wide.webp" alt="" class="scape"></picture>
 <header class="topbar">
  <a class="brand" href="@@root@@index.html" title="返回最新一期"><img id="swallow" src="@@root@@assets/bird.webp" alt="">薄雾与轻烟</a>
  <nav aria-label="主导航">
   <button data-do="contents">本期目录</button><a class="shelf-link" href="@@root@@archive/index.html">历期诗刊</a><button data-do="about">关于诗刊</button><button data-do="submit">投稿须知</button>
   <button class="pentry" data-do="write" aria-label="试排我的诗"><svg class="icon"><use href="#inkIcon"/></svg><span>试排<span class="shorten">我的诗</span></span></button>
   <button class="menuBtn" aria-label="菜单" data-do="menu"><svg class="icon"><use href="#menuIcon"/></svg></button>
  </nav>
 </header>
 <div class="titlebox">
  <div class="edition"><em lang="en">Nº @@number@@</em><span>·</span>@@label@@</div>
  <h1><img alt="Mist &amp; Smoke" src="@@root@@assets/mark.svg"></h1>
  @@introblock@@
  <button class="action openBook" data-do="open"><svg class="icon"><use href="#bookIcon"/></svg>@@read@@</button>
 </div>
 <footer class="endbar">
  <div class="meta"><div class="metaLabel">独立现代诗刊</div><i></i><div>永久免费<span class="shorten">阅读</span></div></div>
  <div class="footer-links">
   <a class="support" href="@@root@@support.html">支持办刊</a>
   <a class="pdf" href="@@base@@mist-@@id@@.pdf" download="薄雾与轻烟_@@id@@.pdf"><svg class="icon"><use href="#downIcon"/></svg>下载@@qty@@ PDF</a>
  </div>
 </footer>
</main>
<dialog class="panel" id="panel" aria-labelledby="heading">
 <button class="close" data-do="close" aria-label="关闭"><svg class="icon cross"><use href="#xIcon"/></svg></button>
 <div class="small">Mist &amp; Smoke</div>
 <h2 id="heading">薄雾与轻烟</h2>
 <div id="menu" hidden><nav class="mobnav" aria-label="站内菜单"><button data-do="contents">本期目录</button><a class="shelf-link" href="@@root@@archive/index.html">历期诗刊</a><button data-do="about">关于诗刊</button><button data-do="submit">投稿须知</button><a href="@@root@@support.html">支持办刊</a><button data-do="write">试排我的诗</button><a href="@@base@@mist-@@id@@.pdf" download="薄雾与轻烟_@@id@@.pdf">下载@@qty@@ PDF</a></nav></div>
 <div id="about" hidden>
  <p>《薄雾与轻烟》由@@editor@@编辑，刊登原创现代诗，永久免费发行。</p>
  <button class="action" data-do="submit">投稿须知</button>
 </div>
 <div id="submit" hidden>
  <div class="contact">
   <span>投稿邮箱</span>
   <button type="button" id="copy-email" aria-live="polite" hidden>复制邮箱</button>
   <a id="email" href="mailto:@@email@@">@@email@@</a>
  </div>
  <div id="notice">@@notice@@</div>
 </div>
</dialog>
<dialog class="full" id="reader" aria-label="@@issue@@">
 <header class="utils">
  <div class="mini"><img alt="">薄雾与轻烟</div>
  <div class="views"><button id="textBtn" data-do="plain" hidden>文字</button><button id="gridBtn" data-do="toggleGrid">目录</button><button id="modeBtn" data-do="mode">单页</button>
   <button data-do="write"><svg class="icon"><use href="#inkIcon"/></svg>试排</button>
   <button class="close" data-do="close" aria-label="关闭阅读"><svg class="icon cross"><use href="#xIcon"/></svg></button>
  </div>
 </header>
 <div class="gallery" hidden></div>
 <div id="textview" hidden></div>
 <div class="bookzone"><div class="spread"></div></div>
 <div class="nav-bottom">
  <button id="prev" aria-label="上一页" data-do="prev">←<span> 上一页</span></button><div class="count" aria-live="polite"></div><button id="next" aria-label="下一页" data-do="next"><span>下一页 </span>→</button>
 </div>
</dialog>
<dialog class="full" id="editor" aria-labelledby="compose">
 <header class="utils">
  <div class="mini"><img alt="">薄雾与轻烟</div>
  <div class="views"><button data-do="readBack">返回阅读</button>
   <button class="close" data-do="close" aria-label="关闭试排"><svg class="icon cross"><use href="#xIcon"/></svg></button>
  </div>
 </header>
 <div class="writer">
  <div>
   <h2 id="compose">试排我的诗</h2>
   <p class="note">试排仅保存在当前页面，刷新后清空。<br>投稿请按<a href="#submit">投稿须知</a>发送邮件。</p>
   <div class="inputpair"><input id="poemTitle" placeholder="诗题" aria-label="诗题" autocomplete="off"><input id="author" placeholder="署名" aria-label="署名" autocomplete="off"></div>
   <textarea id="poem" rows="7" placeholder="诗歌正文" wrap="off" aria-label="诗歌正文" autocomplete="off" spellcheck="false"></textarea>
   <div class="flex variant" role="group" aria-label="版式"><button data-kind="0" aria-pressed="true">短诗</button><button data-kind="1" aria-pressed="false">单篇</button><button data-kind="2" aria-pressed="false">组诗</button></div>
   <div class="flex actions"><button id="save" class="action" data-do="save" disabled><svg class="icon"><use href="#downIcon"/></svg>保存诗页</button>
    <button data-do="clear" id="reset">清空</button></div>
   <p role="status" id="feedback"></p>
  </div>
  <canvas width="1080" height="1440" id="paper" aria-label="诗页预览"></canvas>
 </div>
</dialog>
<noscript><a href="@@base@@mist-@@id@@.pdf" class="static-pdf">在浏览器中查看本期 PDF</a></noscript>
<script id="issue" type="application/json">@@manifest@@</script>
<script src="@@root@@assets/submission.js"></script>
<script src="@@root@@assets/pier.js"></script>
<script src="@@root@@assets/reader.js"></script>
</body>
</html>
