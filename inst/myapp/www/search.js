// In-app search (button at the top right, Ctrl/⌘+F or Ctrl/⌘+K).
// Searches every tab, including hidden tabs, collapsed sections and the "?" tooltips,
// ignoring case and accents. Matches are highlighted with the CSS Custom Highlight API,
// so the page text (and its FR/EN translation) is never modified.
(()=>{
 const lang=()=>document.getElementById('language')?.value||'en';
 const T={
  en:{ph:'Search the app (Help, options, results)…',none:'No match',hits:n=>n+(n>1?' matches':' match'),tip:'Tooltip',hint:'↑↓ to move · Enter to open · Esc to close · Ctrl+F again for the browser search',title:'Search (Ctrl+F)'},
  fr:{ph:'Rechercher dans l’application (Aide, options, résultats)…',none:'Aucun résultat',hits:n=>n+(n>1?' résultats':' résultat'),tip:'Infobulle',hint:'↑↓ pour naviguer · Entrée pour ouvrir · Échap pour fermer · Ctrl+F à nouveau pour la recherche du navigateur',title:'Rechercher (Ctrl+F)'}};
 const t=()=>T[lang()]||T.en;
 const fold=s=>{let out='';const map=[];for(let i=0;i<s.length;i++){const c=s[i].normalize('NFD').replace(/\p{M}/gu,'').toLowerCase();for(const ch of c){out+=ch;map.push(i)}}return {out,map}};
 const supportsHighlight=!!(window.CSS&&CSS.highlights&&window.Highlight);
 let panel,input,list,count,results=[],active=-1,timer;

 function hiddenByApp(el){
  // Content hidden by a conditional panel or by the app itself cannot be shown by navigating.
  for(let e=el;e&&!e.classList?.contains('tab-pane');e=e.parentElement){
   if(e.classList?.contains('shiny-panel-conditional')&&e.style.display==='none')return true;
   if(e.classList?.contains('curver-search-panel')||e.classList?.contains('selectize-dropdown')||e.id==='shiny-notification-panel')return true;
  }
  return false;
 }
 function paneOf(el){return el.closest('.tab-pane')}
 function tabLabel(pane){const v=pane.getAttribute('data-value');const a=document.querySelector(`.navbar a[data-value="${CSS.escape(v)}"]`);return (a?.innerText||v).trim()}
 function snippet(text,start,len){const a=Math.max(0,start-50),b=Math.min(text.length,start+len+70);
  return {pre:(a>0?'…':'')+text.slice(a,start),hit:text.slice(start,start+len),post:text.slice(start+len,b)+(b<text.length?'…':'')}}

 function search(q){
  results=[];const fq=fold(q.trim()).out;if(fq.length<2)return;
  const root=document.querySelector('.tab-content')||document.body;
  const walker=document.createTreeWalker(root,NodeFilter.SHOW_TEXT);let node;
  while(node=walker.nextNode()){
   const p=node.parentElement;if(!p||p.closest('script,style,select,option'))continue;
   const pane=paneOf(p);if(!pane||hiddenByApp(p))continue;
   const text=node.textContent;const f=fold(text);let i=f.out.indexOf(fq);
   while(i>=0){const s=f.map[i],e=f.map[i+fq.length-1]+1;results.push({node,start:s,end:e,pane,text});i=f.out.indexOf(fq,i+fq.length)}
  }
  // Tooltips: their text lives in attributes, not in the page.
  document.querySelectorAll('.tab-content .curver-tip').forEach(el=>{
   const text=el.getAttribute('data-tip-'+lang())||'';const f=fold(text);const i=f.out.indexOf(fq);
   if(i>=0&&!hiddenByApp(el)){const s=f.map[i];results.push({tip:el,pane:paneOf(el),text,start:s,end:f.map[i+fq.length-1]+1})}
  });
 }
 function render(){
  list.innerHTML='';const q=input.value.trim();
  if(fold(q).out.length<2){count.textContent='';clearHighlight();return}
  count.textContent=results.length?t().hits(results.length):t().none;
  results.slice(0,80).forEach((r,k)=>{
   const li=document.createElement('li');li.setAttribute('role','option');li.id='curver-search-'+k;
   const where=document.createElement('span');where.className='curver-search-where';
   where.textContent=tabLabel(r.pane)+(r.tip?' · '+t().tip:'');
   const sn=snippet(r.text,r.start,r.end-r.start);const body=document.createElement('span');body.className='curver-search-snippet';
   body.append(document.createTextNode(sn.pre));const m=document.createElement('mark');m.textContent=sn.hit;body.append(m,document.createTextNode(sn.post));
   li.append(where,body);li.addEventListener('mousedown',e=>{e.preventDefault();go(k)});list.append(li);
  });
  highlightAll();
 }
 function clearHighlight(){if(supportsHighlight){CSS.highlights.delete('curver-search');CSS.highlights.delete('curver-current')}document.querySelectorAll('.curver-tip-hit').forEach(e=>e.classList.remove('curver-tip-hit'))}
 function rangeOf(r){if(!r.node||!r.node.isConnected)return null;const range=document.createRange();
  try{range.setStart(r.node,r.start);range.setEnd(r.node,Math.min(r.end,r.node.length))}catch(e){return null}return range}
 function highlightAll(){
  clearHighlight();if(!supportsHighlight)return;
  const all=new Highlight();results.forEach(r=>{const g=rangeOf(r);if(g)all.add(g)});CSS.highlights.set('curver-search',all);
 }
 function setActive(k){
  active=k;list.querySelectorAll('li').forEach((li,i)=>li.classList.toggle('active',i===k));
  const li=list.children[k];if(li){li.scrollIntoView({block:'nearest'});input.setAttribute('aria-activedescendant',li.id)}
 }
 function go(k){
  const r=results[k];if(!r)return;setActive(k);
  const v=r.pane.getAttribute('data-value');const link=document.querySelector(`.navbar a[data-value="${CSS.escape(v)}"]`);
  if(link&&!r.pane.classList.contains('active'))link.click();
  setTimeout(()=>{
   const target=r.tip||r.node.parentElement;
   for(let e=target;e;e=e.parentElement)if(e.tagName==='DETAILS')e.open=true;
   target.scrollIntoView({block:'center',behavior:'smooth'});
   highlightAll();
   if(r.tip){r.tip.classList.add('curver-tip-hit');r.tip.focus({preventScroll:true});}
   else if(supportsHighlight){const g=rangeOf(r);if(g)CSS.highlights.set('curver-current',new Highlight(g))}
   else{target.classList.add('curver-search-flash');setTimeout(()=>target.classList.remove('curver-search-flash'),1600)}
  },r.pane.classList.contains('active')?0:250);
 }
 function open(){
  panel.hidden=false;input.placeholder=t().ph;panel.querySelector('.curver-search-hint').textContent=t().hint;
  input.focus();input.select();if(input.value){search(input.value);render()}
 }
 function close(){panel.hidden=true;clearHighlight();document.getElementById('curver-search-button')?.focus()}
 function build(){
  const button=document.getElementById('curver-search-button');if(!button||panel)return;
  panel=document.createElement('div');panel.className='curver-search-panel';panel.hidden=true;panel.setAttribute('role','dialog');
  panel.innerHTML='<div class="curver-search-row"><input type="search" class="form-control" role="combobox" aria-autocomplete="list" aria-controls="curver-search-results" aria-expanded="true" autocomplete="off"><span class="curver-search-count" aria-live="polite"></span></div><ul id="curver-search-results" role="listbox"></ul><div class="curver-search-hint"></div>';
  document.body.append(panel);input=panel.querySelector('input');list=panel.querySelector('ul');count=panel.querySelector('.curver-search-count');
  input.setAttribute('aria-label',t().title);
  input.addEventListener('input',()=>{clearTimeout(timer);timer=setTimeout(()=>{search(input.value);active=-1;render();if(results.length)setActive(0)},150)});
  input.addEventListener('keydown',e=>{
   if(e.key==='ArrowDown'){e.preventDefault();setActive(Math.min(active+1,Math.min(results.length,80)-1))}
   else if(e.key==='ArrowUp'){e.preventDefault();setActive(Math.max(active-1,0))}
   else if(e.key==='Enter'){e.preventDefault();const k=active<0?0:active;go(k);if(e.shiftKey)return;setTimeout(()=>setActive(Math.min(k+1,results.length-1)),0)}
   else if(e.key==='Escape'){e.preventDefault();close()}
  });
  button.addEventListener('click',()=>panel.hidden?open():close());
  document.addEventListener('mousedown',e=>{if(!panel.hidden&&!panel.contains(e.target)&&!button.contains(e.target))panel.hidden=true});
  document.addEventListener('change',e=>{if(e.target.id==='language'){button.title=t().title;button.setAttribute('aria-label',t().title);input.placeholder=t().ph}});
  button.title=t().title;button.setAttribute('aria-label',t().title);
 }
 document.addEventListener('keydown',e=>{
  const k=e.key.toLowerCase();
  if((e.ctrlKey||e.metaKey)&&(k==='f'||k==='k')){
   build();if(!panel)return;
   // A second Ctrl+F while the app search is open falls through to the browser's own search.
   if(k==='f'&&!panel.hidden&&document.activeElement===input)return;
   e.preventDefault();open();
  }
 });
 if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',build);else build();
 $(document).on('shiny:connected',build);
})();
