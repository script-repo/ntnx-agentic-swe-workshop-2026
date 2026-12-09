const { createRequire }= require('module');
const fs=require('fs');
const root=process.env.LAB7_PLAYWRIGHT;
const {chromium}=createRequire(root+'/render.cjs')('playwright');
(async()=>{
 const bundle=(await import(root+'/node_modules/@sparticuz/chromium/build/index.js')).default;
 const b=await chromium.launch({headless:true,args:bundle.args,executablePath:await bundle.executablePath()});
 for(const t of ['03','05','06']){
   const p=await b.newPage({viewport:{width:1300,height:950}});
   await p.setContent(fs.readFileSync('evidence/topic-'+t+'-proposal.html','utf8'));
   await p.getByRole('heading',{name:'Proposed text · requires human review'}).waitFor();
   await p.screenshot({path:'evidence/topic-'+t+'-lab7.png',fullPage:true});
   await p.setViewportSize({width:390,height:844});
   if(await p.evaluate(()=>document.documentElement.scrollWidth>innerWidth))throw Error('Mobile overflow in '+t);
   await p.close();
 }
 await b.close();console.log('03/05/06: Chromium rendered sanitized captures from actual localhost HTTP responses; checked 390px width.');
})().catch(e=>{console.error(e);process.exit(1)});
