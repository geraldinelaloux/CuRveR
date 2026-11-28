// Demo datasets, bilingual tooltips, user guide and Methods preview.
// Start the app on port 3839, then: node tests/browser/help.cjs [screenshot-dir]
const {chromium}=require('playwright');const path=require('path');const shots=process.argv[2];
(async()=>{const b=await chromium.launch({headless:true,args:['--no-sandbox']});
const page=await b.newPage({viewport:{width:1440,height:1000}});const errors=[];page.on('pageerror',e=>errors.push(e.message));
await page.goto('http://127.0.0.1:3839');await page.waitForFunction(()=>window.Shiny?.shinyapp?.$socket?.readyState===1);await page.waitForTimeout(1200);
// Tooltip in English, then French
const tip=page.locator('#import-multi').locator('xpath=..').locator('.curver-tip');
await tip.hover();await page.locator('.tooltip.show').waitFor();
const en=await page.locator('.tooltip.show').innerText();console.log('tip EN:',en.slice(0,60));
if(!/independent experiment/.test(en))throw Error('English tooltip missing');
if(shots)await page.screenshot({path:path.join(shots,'8_tooltip.png'),clip:{x:0,y:0,width:1000,height:520}});
await page.mouse.move(5,5);await page.locator('#language').selectOption('fr');await page.waitForTimeout(500);
await tip.hover();await page.waitForFunction(()=>/expérience indépendante/.test(document.querySelector('.tooltip.show')?.innerText||''));
console.log('tip FR ok');
// Clicking a "?" inside a checkbox label must not toggle it
await tip.click();if(await page.locator('#import-multi').isChecked())throw Error('Tooltip click toggled the checkbox');
await page.mouse.move(5,5);
// Demo dataset with presets
await page.locator('#import-demo_experiments').click();
await page.waitForFunction(()=>/63/.test(document.querySelector('#counts').innerText),null,{timeout:30000});
console.log('counts:',await page.locator('#counts').innerText());
await page.locator('.navbar a[data-value="Conditions"]').click();
await page.waitForFunction(()=>document.querySelector('#conditions-summary').innerText.includes('gfp_50'));
await page.waitForTimeout(1500);
const mode=await page.locator('#conditions-blank_mode input:checked').getAttribute('value');
const ref=await page.evaluate(()=>document.querySelector('#conditions-reference').selectize.getValue());
const match=await page.locator('#conditions-match').inputValue();
console.log('preset:',mode,ref,match);
if(mode!=='timepoint'||ref.length!==3||match!=='treatment_mM')throw Error('Demo presets not applied');
console.log('correction:',await page.locator('#correction_description').innerText());
await page.locator('.navbar a[data-value="Résultats"]').click();
await page.locator('#run').click();
await page.waitForFunction(()=>/terminée|complete/.test(document.querySelector('#status').innerText),null,{timeout:900000});
await page.locator('#plot_type input[value="stats"]').check();await page.waitForTimeout(800);
const set=(id,v)=>page.evaluate(([id,v])=>{const e=document.querySelector(id);if(e.selectize)e.selectize.setValue(v);else{e.value=v;e.dispatchEvent(new Event('change',{bubbles:true}))}},[id,v]);
await set('#stat_param','Derivative::lag_time');await page.waitForTimeout(1200);
console.log('definition:',await page.locator('#stat_param_help').innerText());
if(shots)await page.screenshot({path:path.join(shots,'9_stats_definition.png'),clip:{x:0,y:150,width:1440,height:700}});
// Methods preview
await page.locator('.navbar a[data-value="Export"]').click();await page.locator('#methods_preview h3').waitFor();
const methods=await page.locator('#methods_preview').innerText();console.log('methods:\n'+methods.slice(0,900));
if(!/Welch/.test(methods)||!/point par point/.test(methods))throw Error('Methods text incomplete');
if(shots)await page.screenshot({path:path.join(shots,'10_methods.png'),fullPage:true});
const dl=page.waitForEvent('download');await page.locator('#methods_md').click();console.log('download:',(await dl).suggestedFilename());
// User guide
await page.locator('.navbar a[data-value="Aide"]').click();await page.locator('#section_help section').first().waitFor();
const n=await page.locator('#section_help section').count();console.log('help sections:',n);
if(n<10)throw Error('Help guide incomplete');
if(shots)await page.screenshot({path:path.join(shots,'11_help.png'),fullPage:false});
await page.locator('#language').selectOption('en');await page.waitForFunction(()=>/Which analysis for which data/.test(document.querySelector('#section_help').innerText));
if(errors.length)throw Error(errors.join('\n'));console.log('OK');await b.close();})().catch(e=>{console.error(e);process.exit(1)});
