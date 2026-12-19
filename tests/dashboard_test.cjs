// Run with Playwright installed: node tests/dashboard_test.cjs
const {chromium}=require('playwright');
const path=require('path');
(async()=>{
 const browser=await chromium.launch({headless:true,executablePath:process.env.CHROMIUM_PATH||undefined,args:['--no-sandbox']});
 const page=await browser.newPage({viewport:{width:1440,height:1000},acceptDownloads:true});
 const errors=[];page.on('pageerror',e=>errors.push(e.message));
 await page.goto('file://'+path.resolve(__dirname,'../dashboard.html'));
 const assert=(c,m)=>{if(!c)throw Error(m)};
 assert(await page.locator('#coverage').innerText()==='27 / 27','initial coverage');
 assert(await page.locator('#sum').innerText()==='58,360','asparagus area');
 await page.selectOption('#crop','F3300');
 assert(await page.locator('#change').innerText()==='+26.6%','blueberry matched change');
 await page.selectOption('#crop','P9100');
 assert(await page.locator('#coverage').innerText()==='0 / 27','lentil missing');
 assert(await page.locator('#sum').innerText()==='—','missing is not zero');
 assert(await page.locator('#rank').innerText()==='No reported observations.','empty chart state');
 await page.selectOption('#crop','V2600');
 await page.selectOption('#measure','production');
 assert((await page.locator('#sumsub').innerText()).startsWith('tonnes'),'measure change');
 await page.selectOption('#year','2015');
 assert(await page.locator('#rows tr').count()===27,'country table');
 await page.selectOption('#country','DE');await page.selectOption('#category','I');
 assert(await page.locator('#sales svg').count()===1,'sales trend');
 const download=page.waitForEvent('download');await page.click('#export');assert((await download).suggestedFilename()==='crop_selection.csv','download');
 await page.selectOption('#crop','V2600');await page.selectOption('#measure','area');await page.selectOption('#year','2024');
 if(process.env.SCREENSHOT)await page.screenshot({path:process.env.SCREENSHOT,fullPage:true});
 await page.setViewportSize({width:390,height:844});
 assert(await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth+1),'mobile layout overflow');
 assert(errors.length===0,'JS errors: '+errors.join(','));
 console.log('PASS: initial data, crop/measure/year filters, missing state, matched change, sales filters, download, mobile viewport, no JS errors.');
 await browser.close();
})().catch(e=>{console.error(e);process.exit(1)})
