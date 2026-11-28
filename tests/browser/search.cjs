// In-app search and English interface without French leftovers.
// Start the app on port 3839, then: node tests/browser/search.cjs
const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch({headless:true,args:['--no-sandbox']});
const page=await b.newPage({viewport:{width:1440,height:1000}});const errors=[];page.on('pageerror',e=>errors.push(e.message));
await page.goto('http://127.0.0.1:3839');await page.waitForFunction(()=>window.Shiny?.shinyapp?.$socket?.readyState===1);await page.waitForTimeout(1200);
const french=/[éèêàùçôîœ]|\b(Aucun|Aucune|des|les|puits|signaux|une|pour|avec|sur|dans|du|et|ou|la|le)\b/;
async function scan(where){const bad=await page.evaluate(src=>{const re=new RegExp(src,'u');const out=[];
 const w=document.createTreeWalker(document.body,NodeFilter.SHOW_TEXT);let n;
 while(n=w.nextNode()){const p=n.parentElement;if(p.closest('script,style,#section_help,.curver-search-panel'))continue;const s=n.textContent.trim();if(s&&re.test(s))out.push(s)}
 document.querySelectorAll('[placeholder]').forEach(e=>{if(re.test(e.placeholder))out.push('placeholder: '+e.placeholder)});return out},french.source);
 if(bad.length)throw Error(`French text in English interface (${where}):\n`+[...new Set(bad)].join('\n'));}
await scan('start');
await page.locator('#import-demo_single').click();await page.waitForFunction(()=>/15 wells/.test(document.querySelector('#counts').innerText),null,{timeout:30000});
await page.waitForTimeout(1500);await scan('after demo');
for(const tab of ['Conditions','Fenêtres']){await page.locator(`.navbar a[data-value="${tab}"]`).click();await page.waitForTimeout(1500);await scan(tab)}
await page.locator('.navbar a[data-value="Résultats"]').click();await page.locator('#run').click();
await page.waitForFunction(()=>/complete/.test(document.querySelector('#status').innerText),null,{timeout:900000});
await page.evaluate(()=>document.querySelectorAll('details').forEach(d=>d.open=true));
for(const v of ['curves','segments','derivative','stats']){await page.locator(`#plot_type input[value="${v}"]`).check();await page.waitForTimeout(1500);await scan('Results/'+v)}
const alert=await page.locator('#model_alert').innerText();console.log('alert:',alert.split('\n')[0]);
if(/Sigmoid/.test(alert))throw Error('Sigmoid flagged as unsuitable for Richard');
if(!/OD \/ Diauxie/.test(alert))throw Error('Diauxie should be flagged');
const ctx=await page.locator('#stat_context').innerText();console.log('stats context:',ctx);if(!/Signal: OD/.test(ctx))throw Error('Signal missing above statistics');
const opt=await page.evaluate(()=>Object.values(document.querySelector('#stat_param').selectize.options).map(o=>o.label));
if(!opt.includes('Richard · s (min)'))throw Error('Units missing in parameter selector: '+opt.slice(0,4));
// Sticky header in the phases table
const box=page.locator('#phases').locator('xpath=..');await box.evaluate(e=>e.scrollTop=400);await page.waitForTimeout(200);
const sticky=await box.evaluate(e=>{const th=e.querySelector('th');return th.getBoundingClientRect().top-e.getBoundingClientRect().top});
if(Math.abs(sticky)>2)throw Error('Phases header not sticky: '+sticky);
// Search: from the Results tab, a Help-only word opens Help and highlights it
await page.keyboard.press('Control+f');const input=page.locator('.curver-search-panel input');await input.waitFor();
await input.fill('pseudo-réplication');await page.waitForTimeout(500);
const hits=await page.locator('.curver-search-panel li').count();console.log('search hits:',hits);if(!hits)throw Error('No search results');
await page.keyboard.press('Enter');await page.waitForTimeout(800);
if(await page.locator('.navbar a.active').getAttribute('data-value')!=='Aide')throw Error('Search did not open Help');
if(!await page.evaluate(()=>CSS.highlights.has('curver-current')))throw Error('No highlight');
// Accent-insensitive, tooltips included
await input.fill('autofluorescence');await page.waitForTimeout(500);
const where=await page.locator('.curver-search-where').allInnerTexts();console.log('where:',where);
if(!where.some(w=>/tooltip/i.test(w)))throw Error('Tooltips not searched');
await page.keyboard.press('Escape');if(await page.locator('.curver-search-panel').isVisible())throw Error('Esc did not close');
// French interface: search labels follow the language
await page.locator('#language').selectOption('fr');await page.waitForTimeout(400);
await page.locator('#curver-search-button').click();
if(!/Rechercher/.test(await input.getAttribute('placeholder')))throw Error('Search placeholder not translated');
if(errors.length)throw Error(errors.join('\n'));console.log('OK');await b.close();})().catch(e=>{console.error(e);process.exit(1)});
