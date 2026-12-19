// Dependency-free logic smoke test, not a substitute for browser rendering.
const fs=require('fs'),vm=require('vm'),path=require('path'),assert=require('assert');
const html=fs.readFileSync(path.join(__dirname,'../dashboard.html'),'utf8');
const elements=new Map();
const document={getElementById(id){if(!elements.has(id))elements.set(id,{value:id==='measure'?'area':'',textContent:'',innerHTML:'',listeners:{},addEventListener(type,fn){this.listeners[type]=fn}});return elements.get(id)}};
const context=vm.createContext({document,Intl,Map,console});
vm.runInContext(html.split('<script>')[1].split('</script>')[0],context);
const get=id=>document.getElementById(id),set=(id,value)=>{get(id).value=value;get(id).listeners.change()};
assert.equal(get('sum').textContent,'58,360');assert.equal(get('coverage').textContent,'27 / 27');
set('crop','F3300');assert.equal(get('change').textContent,'+26.6%');
set('crop','P9100');assert.equal(get('sum').textContent,'—');assert.equal(get('coverage').textContent,'0 / 27');
assert(get('rank').innerHTML.includes('No reported observations'));
set('crop','V2600');set('measure','production');assert(get('sumsub').textContent.startsWith('tonnes'));
set('country','DE');set('category','I');assert(get('sales').innerHTML.includes('<svg'));
assert(get('crosswalk').innerHTML.includes('P9100'));
console.log('PASS: data-driven dashboard rendering logic, initial metrics, filters, missing-data state, sales panel, diagnostic table.');
