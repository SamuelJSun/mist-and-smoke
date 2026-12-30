'use strict';
const $=q=>document.querySelector(q), all=q=>Array.from(document.querySelectorAll(q));
const reader=$('#reader'),panel=$('#panel'),editor=$('#editor'),book=$('.spread'),grid=$('.gallery'),zone=$('.bookzone');
// 期号、文章和纸页文件均由生成器提供。用相对路径，可直接双击本地网页。
const issue=JSON.parse($('#issue').textContent);
const pageInfo=issue.pages, total=pageInfo.length;
const pages=pageInfo.map(p=>p.src), names=pageInfo.map(p=>p.name);
const kinds=['短诗','单篇','组诗'];
const textView=$('#textview'), textBtn=$('#textBtn');
let textMode=false;
for(const line of window.SUBMISSION||['投稿安排将另行公布。']){
 const p=document.createElement('p');p.textContent=line;$('#notice').append(p);
}
const two=matchMedia('(min-width:801px)');
let page=2,paired=two.matches,indexing=false,kind=0,slide=null,canUndo=null;
const number=n=>String(n).padStart(2,'0');
all('.mini img').forEach(im=>im.src=$('#swallow').src);
function show(d){
 all('dialog[open]').forEach(other=>{if(other!==d)other.close()});
 if(!d.open)d.showModal();
 d.scrollTop=0
}
function info(id){
 ['about','submit','menu'].forEach(key=>$('#'+key).hidden=key!==id);
 $('#heading').textContent={menu:'薄雾与轻烟',about:'关于诗刊',submit:'投稿须知'}[id];show(panel);remember('#'+id);
}
function pageImage(i,small=false){
 const img=new Image();
 if(small)img.loading='lazy';
 img.src=pages[i-1];
 img.alt=small?'':names[i-1]+'。'+pageInfo[i-1].description;
 img.draggable=false;
 return img;
}
function makeGrid(){
 if(grid.children.length)return;
 pages.forEach((src,i)=>{
  const b=document.createElement('button'),s=document.createElement('span');b.className='tile';
  s.textContent=number(i+1)+'　'+names[i];b.append(pageImage(i+1,true),s);
  b.onclick=()=>{paired=false;textMode=false;read(i+1)};grid.append(b)
 })
}
// 封面和封底单页。奇数总页时，封底前的最后一张独立内页单独显示。
function group(){
 const first=page-page%2;
 return paired&&two.matches&&first>=2&&first+1<total
}
function current(){return group()?[page-page%2,page-page%2+1]:[page]}
function remember(where){
 // 浏览器可能限制 file:// 修改 URL，不影响实际翻阅。
 try{history.replaceState(null,'',location.pathname+location.search+where)}catch{}
}
function showPoem(p){
 const article=document.createElement('article');
 for(const [tag,content] of [['h2',p.title],['p',p.author],['pre',p.text]]){
  const el=document.createElement(tag);el.textContent=content;article.append(el);
 }
 textView.append(article)
}
function read(n,listing=false){
 page=Math.max(1,Math.min(n,total));indexing=listing;
 const visible=current();
 const canRead=visible.some(i=>pageInfo[i-1].poem?.text);
 const inText=textMode&&canRead&&!listing;
 grid.hidden=!listing;zone.hidden=listing||inText;
 textView.hidden=!inText;$('.nav-bottom').hidden=listing;
 $('#gridBtn').textContent=listing?'返回翻阅':'目录';
 $('#modeBtn').hidden=listing||!two.matches||inText;
 $('#modeBtn').textContent=paired?'单页':'双页';
 textBtn.hidden=listing||!canRead;
 textBtn.textContent=inText?'原版':'文字';
 remember(listing?'#contents':'#p'+number(page));
 if(listing){makeGrid();show(reader);return}
 textView.replaceChildren();book.replaceChildren();
 book.classList.toggle('solo',!group());
 visible.forEach(i=>{
  const data=pageInfo[i-1];
  if(inText){if(data.poem?.text)showPoem(data.poem);return}
  const leaf=document.createElement('div');leaf.className='leaf breathe';leaf.append(pageImage(i));
  for(const [k,target] of (data.links||[]).entries()){
   const b=document.createElement('button');
   b.setAttribute('aria-label','翻到'+names[target-1]);
   b.style.top=((451+68*k)/720*100)+'%';
   b.onclick=()=>{paired=false;textMode=false;read(target)};leaf.append(b)
  }
  book.append(leaf)
 });
 const label=document.createElement('span');label.textContent=visible.map(number).join(' – ');
 $('.count').replaceChildren(label,'　/　'+number(total));
 $('#prev').disabled=visible[0]===1;$('#next').disabled=visible.at(-1)===total;
 show(reader)
}
function turn(step){
 if(!reader.open||indexing)return;
 const target=current().at(step===1?-1:0)+step;
 if(target>0&&target<=total)read(target)
}
two.addEventListener('change',()=>{paired=two.matches;if(reader.open)read(page,indexing)});
reader.addEventListener('keydown',e=>{
 if(e.key==='ArrowLeft'||e.key==='ArrowRight'){e.preventDefault();turn(e.key==='ArrowLeft'?-1:1)}
});
zone.addEventListener('touchstart',e=>{slide=e.touches.length===1?[e.touches[0].clientX,e.touches[0].clientY]:null},{passive:true});
zone.addEventListener('touchend',e=>{
 if(!slide||e.touches.length)return;
 let dx=e.changedTouches[0].clientX-slide[0],dy=e.changedTouches[0].clientY-slide[1];slide=null;
 if(Math.abs(dx)>45&&Math.abs(dx)>1.6*Math.abs(dy))turn(dx<0?1:-1)
},{passive:true});
panel.addEventListener('click',e=>{if(e.target===panel){let r=panel.getBoundingClientRect();
 if(e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom)panel.close()}});
function exportFile(blob,name){
 if(!blob)return;
 const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download=name;document.body.append(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(a.href),45000)
}
const cvs=$('#paper'),ctx=cvs.getContext('2d'),fields=[$('#poemTitle'),$('#author'),$('#poem')],pier=new Image();
const ink='#10283c',accent='#9b361f',song='Georgia,"Songti SC","Noto Serif CJK SC",SimSun,serif',journal='journal, '+song;
function draw(){
 const [title,by,poem]=fields.map(el=>el.value);
 const x=[167,125,137][kind],y=[484,409,418][kind],bottom=[992,1250,1250][kind],right=986;
 const left=x+(kind===2?95:0),empty=!poem.trim();
 ctx.fillStyle=kind===2?'#e6ebec':'#fbf5e9';ctx.fillRect(0,0,cvs.width,cvs.height);
 if(kind===0&&pier.naturalWidth)ctx.drawImage(pier,0,0,1080,1440);
 function font(pt,face=song){ctx.font=pt+'px '+face}
 function write(t,x,y,color=ink,align='left'){ctx.fillStyle=color;ctx.textAlign=align;ctx.fillText(t,x,y)}
 font(32,journal);write(kinds[kind],76,96,accent);write('0'+(kind+3),540,96,ink,'center');
 ctx.font='italic 35px Georgia,serif';write('Mist & Smoke',1003,96,ink,'right');
 if(kind){font(27,journal);write('薄雾与轻烟　·　试排',540,1365,ink,'center')}
 let error='';
 function fit(t,px,min,ax,ay,tag){
   font(px);while(px>min&&ctx.measureText(t).width>right-ax){font(--px)}
   if(ctx.measureText(t).width>right-ax)error=tag+'太长，超出了这页的宽度。';
   else write(t,ax,ay)
 }
 const label=title.trim()?(/^《.*》$/.test(title)?title:'《'+title+'》'):'《　　　》';
 fit(label,62,38,x-28,y-200,'诗题');
 ctx.fillStyle=accent;ctx.fillRect(x,y-123,63,3);
 fit(by,34,28,x+90,y-112,'署名');
 const rows=poem.replace(/\t/g,'    ').split('\n');
 let pt=43,spacing=1.61,widest=0;
 do{
  font(pt);widest=Math.max(...rows.slice(0,60).map(s=>ctx.measureText(s).width));
  if((widest<=right-left&&y+(rows.length-1)*pt*spacing<=bottom)||pt===32)break;
  pt--
 }while(true);
 if(!empty&&!error&&y+(rows.length-1)*pt*spacing>bottom)error=kind===0?'这一页排不下全部诗行，请试试单篇版式。':'超出单页篇幅，请分几次试排。';
 if(!empty&&!error&&widest>right-left)error='有一行超过页宽，已保留原稿。请换版式或调整诗行。';
 if(!error){
  let section=0;
  if(!empty)rows.forEach((line,i)=>{
   const baseline=y+i*pt*spacing;
   if(kind===2&&line.trim()&&(!i||!rows[i-1].trim())){
    section++;ctx.font='italic '+pt+'px Georgia,serif';
    write(['I','II','III','IV','V','VI','VII','VIII','IX'][section-1]||String(section),x,baseline,accent);font(pt);
   }
   write(line,left,baseline)
  });
 }else{font(29,journal);write('诗页待调整',left,y,accent)}
 $('#feedback').textContent=error||(kind===2?'组诗按空行分节，自动加序号。':'');
 $('#save').disabled=empty||!!error||(kind===0&&!pier.naturalWidth);
 $('#reset').textContent=canUndo?'撤销清空':'清空';
 $('#reset').disabled=!canUndo&&!fields.some(el=>el.value)
}
pier.onload=()=>{if(editor.open)draw()};pier.src=window.PIER;
document.fonts.ready.then(()=>{if(editor.open)draw()});
function choose(k){
 kind=k;all('[data-kind]').forEach((b,i)=>b.setAttribute('aria-pressed',String(i===k)));draw()
}
fields.forEach(el=>el.addEventListener('input',()=>{canUndo=null;draw()}));
function clearInputs(){
 if(canUndo){fields.forEach((el,i)=>el.value=canUndo[i]);canUndo=null}
 else{canUndo=fields.map(el=>el.value);fields.forEach(el=>el.value='')}
 draw()
}
const actions={
 menu:()=>info('menu'),about:()=>info('about'),submit:()=>info('submit'),
 open:()=>{paired=two.matches;textMode=false;read(2)},
 contents:()=>read(2,true),plain:()=>{textMode=!textMode;read(page)},
 write:()=>{if(reader.open&&!indexing&&!fields[2].value){
    const i=current().find(n=>pageInfo[n-1].poem);
    if(i)kind=kinds.indexOf(pageInfo[i-1].poem.kind);
   }
   show(editor);remember('#write');choose(kind)},
 close:()=>{const d=$('dialog[open]');if(d)d.close()},
 prev:()=>turn(-1),next:()=>turn(1),toggleGrid:()=>read(page,!indexing),
 mode:()=>{paired=!paired;read(page)},readBack:()=>read(page,indexing),
 save:()=>cvs.toBlob(blob=>exportFile(blob,'薄雾与轻烟_'+kinds[kind]+'试排.png'),'image/png'),
 clear:clearInputs
};
all('[data-do]').forEach(b=>b.addEventListener('click',actions[b.dataset.do]));
all('[data-kind]').forEach(b=>b.addEventListener('click',()=>choose(Number(b.dataset.kind))));

function route(){
 const key=location.hash.slice(1);
 if(/^p[0-9]+$/.test(key)){paired=false;read(Number(key.slice(1)))}
 else if(['about','submit','write','contents'].includes(key))actions[key]();
 else if(!key)actions.close();
}
all('dialog').forEach(d=>d.addEventListener('close',()=>{
 if(!$('dialog[open]'))remember('')
}));
window.addEventListener('hashchange',route);
route();
