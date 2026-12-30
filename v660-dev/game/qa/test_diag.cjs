'use strict'
// Node-only checks. Test the metric and execute the generated offline report
// against the actual saved JSON, CSV, PNG and F7 timeline.
const assert=require('node:assert/strict')
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm')
const {measure,timings}=require('./diag_metrics.cjs')
const still=new Float32Array(640*360)
for(let i=0;i<still.length;i++)still[i]=Math.round(100+40*Math.sin(i/7)+26*Math.cos(i/25))
const shifted=still.map((_,i)=>still[(i+2)%still.length])
const back=still.map((_,i)=>still[(i+still.length-2)%still.length])
const quiet=measure([still,still,still],true)
const pulse=measure([still,still.map(x=>x+20),still],true)
const motion=measure([back,still,shifted])
assert.equal(quiet.temporal,0)
assert.equal(pulse.temporal,20)
assert(motion.coverage>50 && motion.temporal<1)
assert.deepEqual(timings([10,10,10,20]),{fps:100,p95:20,low:50})
console.log('Synthetic still / pulse / subpixel alignment and timing OK')
if(!process.argv[2])process.exit(0)
const folder=process.argv[2],file=n=>path.join(folder,n)
const read=n=>fs.readFileSync(file(n),'utf8')
const rows=JSON.parse(read('results.json'))
assert.deepEqual(rows.slice(-2).map(x=>[x.id,x.rating]),[[0,1],[5,5]])
assert.equal(read('results.csv').trim().split('\n').length,rows.length+1)
assert.deepEqual(JSON.parse(read('switches.json')).failures,[])
for(const row of rows){
 assert.equal(fs.readFileSync(file(row.shot)).readUInt32BE(),0x89504e47)
 assert(row.camera.length===3&&row.rotation_rad.length===3&&row.settings.gpu)
}
const video=fs.readdirSync(file('recordings')).filter(s=>s.endsWith('.avi')).at(-1)
assert.equal(fs.readFileSync(file('recordings/'+video)).toString('ascii',0,4),'RIFF')
assert.deepEqual(JSON.parse(read('recordings/'+video+'.json')).map(e=>e.id),[0,1])
class Element{
 constructor(){this.children=[]}
 add(x){this.children.push(x)}
 append(...x){this.children.push(...x)}
 replaceChildren(){this.children=[]}
}
const boxes=[new Element(),new Element()]
for(const b of boxes)b.nextElementSibling=new Element()
const document={querySelectorAll:()=>boxes,createElement:()=>new Element()}
vm.runInNewContext(read('report.html').split('<script>')[1].split('</script>')[0],
 {document,Image:Element,Option:Element})
for(const b of boxes)for(let i=0;i<rows.length;i++){
 b.selectedIndex=i;b.onchange()
 const [p,a,details]=b.nextElementSibling.children
 assert.equal(a.href,rows[i].shot)
 assert.equal(a.children[0].src,a.href)
 assert(p.textContent.includes(rows[i].settings.gpu))
 assert.deepEqual(JSON.parse(details.children[1].textContent),rows[i])
}
console.log('Report script, both selectors, JSON, CSV, screenshot references, variants and AVI timeline OK')
