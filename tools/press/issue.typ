// 《薄雾与轻烟》 3:4 | 540 × 720 pt
// JSON 仅作文字输入，不将诗稿交给 eval 解析。
#let issue = json(bytes(sys.inputs.issue))
#let ink = rgb("#10263b")
#let sea = rgb("#21415c")
#let rust = rgb("#ab3e26")
#let fog = rgb("#e5ebeb")
#let cream = rgb("#f9f4e9")
#let white = rgb("#fff3df")
#let zinc = rgb("#6b808a")
#let gar = "Cormorant Garamond"
#let song = "Noto Serif CJK SC"
#let typefaces = (gar,song)
#let n = issue.poems.len()
#let toc-count = calc.ceil(n / 3)
#let num(i) = if i < 10 { "0"+str(i) } else { str(i) }
#let edition = "Nº " + num(int(issue.id))
#let toc(i) = 2 + calc.floor(i / 3)
#let page-of(i) = 2 + toc-count + i
#let go(i, value) = link((page:i, x:0pt, y:0pt), value)
#set document(title: "薄雾与轻烟 · " + issue.label + " · " + edition)
#set page(width:540pt, height:720pt, margin:0pt, fill:cream)
#set text(font:typefaces, fill:ink, lang:"zh")
#let at(x,y,b) = place(top+left,dx:x*1pt,dy:y*1pt,b)
#let centerat(y,b) = place(top+center,dy:y*1pt,b)
#let endat(x,y,b) = place(top+right,dx:(x - 540)*1pt,dy:y*1pt,b)
#let startpage() = box(width: 0pt, height: 0pt)
#let txt(v,s,c:ink,t:0,f:typefaces,it:false) = text(
   font:f, fill:c, size:s*1pt, tracking:t*1pt, weight:"regular",
   style: if it {"italic"} else {"normal"}, top-edge:"bounds",bottom-edge:"bounds",
   lang:"zh", cjk-latin-spacing:none, v)
#let ital(v,s,c:ink,t:0) = txt(v,s,c:c,t:t,it:true,f:gar)
#let hairline(x,y,w,c:ink,s:0.6) = at(x,y,line(length:w*1pt,stroke:c+s*1pt))
#let plate(path,desc) = at(0,0,image("art/"+path+".jpg",width:540pt,height:720pt,fit:"cover",alt:desc))
#let paper(color)=at(0,0,rect(width:540pt,height:720pt,fill:color,stroke:none))
#let header(i) = {
  at(39,35,txt(issue.poems.at(i).kind,14.4,c:rust,t:3.6))
  endat(501,34,ital("Mist & Smoke",19,t:0.25))
  centerat(35,go(toc(i),txt(num(page-of(i)),18.2,f:gar)))
}
// 以水平间隔保留连续空格。每个全角空格宽 1 字，半角空格宽 0.35 字。
// 一行放不下时直接报错，禁止自动折行和裁掉文字。
#let line-of(s,sz,w,where,color:ink,t:0) = {
  let data = box({
    for q in s.matches(regex("[^ \u{3000}]+|[ \u{3000}]+")) {
      if q.text.starts-with(" ") or q.text.starts-with("\u{3000}") {
        let ems = q.text.clusters().map(c => if c==" " {0.35} else {1.0}).sum()
        h(ems*sz*1pt,weak:false)
      } else {
        text(font:(song,gar),size:sz*1pt,tracking:t*1pt,fill:color,top-edge:0.86em,
             bottom-edge:0.14em,cjk-latin-spacing:none,q.text)
      }
    }
  })
  context {
    let m = measure(data)
    assert(m.width <= w*1pt and m.height < sz*1.4pt,
      message:where+"超出版心。请调整版式或与作者核对分行。")
    data
  }
}
#let pos(i) = "第"+str(i+1)+"篇"
#let title(x,y,i) = {
  let p = issue.poems.at(i)
  if p.title == "" {
    at(x - 2,y,txt("《　　 》",32,t:2))
  } else {
    at(x,y,line-of(p.title,31,485-x,pos(i)+"诗题",t:1.5))
  }
  if p.author == "" {
    hairline(x+1,y+64,33,c:rust,s:1.25)
  } else {
    at(x,y+52,line-of(p.author,16,485-x,pos(i)+"署名",color:rust,t:2.3))
  }
}
// 每个中文字位以一个轻印点表示，0 为空行，数组中第二个数是留白字数
#let ghostline(x,y,n,step:17,tone:zinc) = {
  for k in range(n) {
    at(x + step*(k + .46),y, circle(radius:1.45pt,fill:tone,stroke:none))
  }
}
#let ghost(x,y,pattern,step:17,lead:31,tone:zinc) = {
  for (row, desc) in pattern.enumerate() {
    if type(desc)==int { ghostline(x,y+lead*row,desc,step:step,tone:tone) } else {
      let pos=x
      for (j,n) in desc.enumerate() {
        if calc.even(j) { ghostline(pos,y+lead*row,n,step:step,tone:tone) }
        pos+=step*n
      }
    }
  }
}
#let body(i,x,y,step,lead,lower) = {
  let p = issue.poems.at(i)
  let rows = p.text.split("\n")
  assert(y+(rows.len()-1)*lead+step*0.63 < lower,
    message:pos(i)+"排至页底外，请将长诗拆成多页，或调整正文字号与行距。")
  let section = 0
  let new-section = true
  for (j,row) in rows.enumerate() {
    if row.trim()=="" {
      new-section = true
    } else {
      let top = y - step*0.5+j*lead
      if p.kind=="组诗" and new-section {
        section += 1
        at(73,top - 3,ital(numbering("I",section),23,c:rust))
      }
      new-section = false
      at(x,top,line-of(row,step,487-x,pos(i)+"正文第"+str(j+1)+"行"))
    }
  }
}
#let cover() = {
  startpage()
  plate("ferry","红色渡船行过雾中的海面，烟羽在空中变成燕群。")
  at(35,33,txt("现代诗刊",13.2,t:2.6))
  endat(505,33,line-of(issue.label,13.2,177,"封面期名",t:2.6))
  centerat(30,ital(edition,20,c:rust,t:.45))
  hairline(35,61,470,s:.56)
  centerat(83,image("art/mark.svg",width:485pt,alt:"Mist & Smoke"))
  centerat(214,txt("薄雾与轻烟",17.8,c:ink,t:7.0))
  at(47,644,txt("“",54,c:white,f:gar))
  endat(493,644,txt("”",54,c:white,f:gar))
  if issue.quote=="" {
    hairline(93,661,354,c:rgb("#b8bfc2"),s:0.6)
  } else {
    centerat(632,line-of(issue.quote,18,383,"封面摘句",color:white))
    if issue.credit!="" {
      centerat(667,line-of(issue.credit,13.6,397,"摘句出处",color:white,t:1.1))
    }
  }
}
#let contents(page-index) = {
  startpage()
  at(43,45,txt("薄雾与轻烟",14,t:2.2))
  endat(497,44,ital(edition,20.5,c:rust,t:.6))
  hairline(43,75,454,s:.7)
  at(259,99,image("art/swallow.jpg",width:238pt,height:317.33pt,alt:"一只燕子俯身掠过水面。"))
  at(42,167,txt("目录",54,t:6))
  at(46,246,ital("Contents",33,c:rust,t:.2))
  if toc-count > 1 {
    at(47,304,txt(num(page-index+1)+" / "+num(toc-count),17,c:sea,f:gar,t:1))
  }
  let start = page-index*3
  let count = calc.min(n - start,3)
  for j in range(count) {
    let i = start+j
    let k = 451 + j*68
    let item = issue.poems.at(i)
    let target = page-of(i)
    hairline(43,k,454,c:rgb("#93a0a3"),s:.52)
    at(43,k+23,go(target,txt(num(target),24,c:rust,f:gar)))
    if item.title=="" {
      at(103,k+22,go(target,txt(item.kind,18,t:2)))
      at(210,k+22,go(target,txt("《　　　》",18,c:sea,t:0)))
    } else {
      at(101,k+23,go(target,line-of(item.title,17.5,267,pos(i)+"目录诗题",t:.5)))
    }
    if item.author=="" {hairline(437,k+36,60,c:rust,s:.75)} else {
      endat(497,k+24,go(target,line-of(item.author,14,115,pos(i)+"目录署名",t:1.6)))
    }
  }
  hairline(43,451+68*count,454,c:rgb("#93a0a3"),s:.52)
}
#let poem-page(i) = {
  startpage()
  let p = issue.poems.at(i)
  if p.kind=="短诗" {
    plate("pier","空码头上，一只燕子栖在木桩顶端。")
    header(i)
    title(92,116,i)
    if p.text=="" {
      ghost(92,244,(8,(4,2,6),6,0,10,(3,3,5),5),step:18.5,lead:34,tone:rgb("#637687"))
    } else { body(i,92,244,18.5,34,510) }
  } else if p.kind=="单篇" {
    header(i)
    title(65,98,i)
    if p.text=="" {
      ghost(65,221,(11,18,(7,3,4),8,0,15,9,(3,2,12),12,0,15,(0,3,9),8,4),step:16.7,lead:29.8,tone:rgb("#6b7c86"))
    } else { body(i,65,221,16.7,29.8,650) }
    centerat(672,txt("薄雾与轻烟",12,t:3.5,c:sea))
  } else {
    paper(fog)
    header(i)
    title(73,97,i)
    if p.text=="" {
      at(73,220,ital("I",25,c:rust))
      ghost(125,231,((6,3,5),10,6,0,15,7),step:16.7,lead:29.8,tone:rgb("#5c7385"))
      at(73,443,ital("II",25,c:rust))
      ghost(125,454,(8,(4,3,8),11,0,7,3),step:16.7,lead:29.8,tone:rgb("#5c7385"))
    } else { body(i,125,231,16.7,29.8,660) }
    centerat(672,txt("薄雾与轻烟",12,t:3.5,c:sea))
  }
}
#let back() = {
  startpage()
  plate("night","夜幕下，驶远的渡船只余一星灯火。")
  centerat(228,image("art/mark-dark.svg",width:325pt,alt:"Mist & Smoke"))
  centerat(328,txt("薄雾与轻烟",16.8,c:white,t:5.0))
  centerat(404,txt("现代诗刊　·　永久免费发行",13.2,c:white,t:1.35))
  if issue.id != "000" and issue.date != "" {
    centerat(454,txt("赛博编辑部　·　"+issue.date.replace("-", "."),12,c:white,t:1))
  }
}
#cover()
#for j in range(toc-count) {
  pagebreak()
  contents(j)
}
#for i in range(n) {
  pagebreak()
  poem-page(i)
}
#pagebreak()
#back()
