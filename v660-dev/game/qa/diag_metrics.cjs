// Usage: node qa/diag_metrics.cjs path/to/Diagnostics/benchmark
// Full-resolution 640x360 crop. Patch tracking uses a coarse-to-fine SAD
// search and rejects tracks that don't make the round trip within 1.5 px.
'use strict'
const fs=require('node:fs'),path=require('node:path')
const W=640,H=360,N=W*H
const mean=a=>a.reduce((x,y)=>x+y,0)/a.length
function cost(a,b,k,off) {
 let s=0
 for(let y=-10;y<=10;y+=4)
  for(let x=-10;x<=10;x+=4){
   const i=k+y*W+x
   s+=Math.abs(a[i]-b[i+off])
  }
 return s/36
}
function match(a,b,k){
 let dx=0,dy=0,best=cost(a,b,k,0)
 // Always check the local neighbourhood. Periodic masonry can otherwise
 // beat the small true displacement at the coarse search level.
 for(let y=-3;y<=3&&best>0;y++)for(let x=-3;x<=3;x++){
  const d=cost(a,b,k,x+y*W)
  if(d<best){dx=x;dy=y;best=d}
 }
 if(best===0)return [dx,dy,0]
 for(const step of [4,2,1]){
  const cx=step===4?0:dx,cy=step===4?0:dy,r=step===4?12:step
  for(let y=cy-r;y<=cy+r;y+=step)for(let x=cx-r;x<=cx+r;x+=step){
   const d=cost(a,b,k,x+y*W)
   if(d<best){dx=x;dy=y;best=d}
  }
 }
 if(best===0)return [dx,dy,0]
 const off=dy*W+dx
 function refine(delta){
  const l=cost(a,b,k,off-delta),r=cost(a,b,k,off+delta)
  return Math.min(.5,Math.max(-.5,(l-r)/(2*Math.max(.01,l+r-2*best))))
 }
 return [dx+refine(1),dy+refine(W),best]
}
function interp(a,i,x,y){
 const u=Math.floor(x),v=Math.floor(y),k=i+v*W+u
 x-=u;y-=v
 return (a[k]*(1-x)+a[k+1]*x)*(1-y)+(a[k+W]*(1-x)+a[k+W+1]*x)*y
}
function edge(a,k){return Math.abs(a[k+1]-a[k-1])+Math.abs(a[k-W]-a[k+W])}
function measure(frames,still=false){
 let tracks=0,total=0,n=0,luma=0,instability=0,hf=0,sharp=0,loss=0,dark=0,dn=0,trail=0,tn=0,rev=0,sharpN=0
 for(let f=1;f<frames.length-1;f++){
  const a=frames[f-1],b=frames[f],c=frames[f+1]
  for(let y=48;y<H-46;y+=28)for(let x=48;x<W-46;x+=28){
   const k=y*W+x
   total++
   for(let j=-10;j<=10;j+=2)for(let i=-10;i<=10;i+=2){sharp+=edge(b,k+j*W+i);sharpN++}
   const [u,v,e]=still?[0,0,0]:match(b,a,k)
   const [p,q,h]=still?[0,0,0]:match(b,c,k)
   if(!still){
    const [r,s]=match(a,b,k+Math.round(u)+W*Math.round(v))
    const [t,z]=match(c,b,k+Math.round(p)+W*Math.round(q))
    if(e>22||h>22||Math.hypot(u+r,v+s)>1.5||Math.hypot(p+t,q+z)>1.5)continue
   }
   tracks++
   // Compare on a common half-pixel lattice. The middle sample also
   // gets bilinear filtering, avoiding a raw vs filtered sharpness bias.
   for(let j=-9;j<=9;j+=2)for(let i=-9;i<=9;i+=2){
    const m=k+i+j*W
    const A=interp(a,m,u+.5,v+.5),B=interp(b,m,.5,.5),C=interp(c,m,p+.5,q+.5)
    const err=Math.abs(B-(A+C)/2)
    const gx=interp(b,m+1,.5,.5)-interp(b,m-1,.5,.5)
    const gy=interp(b,m+W,.5,.5)-interp(b,m-W,.5,.5)
    const dx=interp(c,m+1,p+.5,q+.5)-interp(c,m-1,p+.5,q+.5)
    const dy=interp(c,m+W,p+.5,q+.5)-interp(c,m-W,p+.5,q+.5)
    const g=Math.abs(gx)+Math.abs(gy),d=Math.abs(dx)+Math.abs(dy)
    luma+=Math.abs(B-C);rev+=err;instability+=Math.abs(g-d)
    if(B<65){dn++;dark+=err}
    if(g>35 && d<7)loss++
    const lap=(arr,s,t)=>4*interp(arr,m,s,t)-interp(arr,m-W,s,t)-interp(arr,m+W,s,t)-interp(arr,m-1,s,t)-interp(arr,m+1,s,t)
    hf+=Math.abs(lap(b,.5,.5)-lap(c,p+.5,q+.5))
    // Trail candidate: residual points toward the previous screen sample
    // and away from the same feature in the following frame.
    const old=interp(a,m,.5,.5)
    if(Math.abs(old-A)>20 && Math.abs(C-A)<6 && Math.hypot(u,v)>1){
     tn++; if((B-A)/(old-A)>.12 && (B-A)/(old-A)<.85)trail++
    }
    n++
   }
  }
 }
 if(!n)throw Error('No matching patches')
 return {coverage:100*tracks/total,luma:luma/n,temporal:rev/n,edges:instability/n,detail:hf/n,sharp:sharp/sharpN,dark:dn?dark/dn:null,drop:100*loss/n,trail:tn>=50?100*trail/tn:null,tracks,n}
}
function timings(ms){
 const a=ms.slice().sort((x,y)=>x-y),n=a.length
 return {fps:1000/((a[Math.floor(n/2)]+a[Math.floor((n-1)/2)])/2),p95:a[Math.ceil(.95*n)-1],low:1000/mean(a.slice(-Math.ceil(n*.01)))}
}
function series(root,r){
 const raw=fs.readFileSync(path.join(root,r.file+'.rgb'))
 if(raw.length!==r.frames*N*3)throw Error('Partial capture '+r.file)
 const frames=[]
 for(let i=0;i<r.frames;i++){
  const a=new Float32Array(N)
  for(let j=0,k=i*N*3;j<N;j++,k+=3)a[j]=.2126*raw[k]+.7152*raw[k+1]+.0722*raw[k+2]
  frames.push(a)
 }
 return {...measure(frames,r.file.endsWith('-04')),...timings(r.times)}
}
function main(root){
 const rows=fs.readFileSync(path.join(root,'cases.jsonl'),'utf8').trim().split(/\r?\n/).map(x=>JSON.parse(x))
 const cache=path.join(root,'scores.json'),data={}
 for(const r of rows){
  if(data[r.file] || r.state.readback!==r.state.requested_changes)throw Error(r.file)
  data[r.file]=series(root,r)
 }
 const summary=[]
 for(let id=0;id<23;id++){
  const batch=rows.filter(r=>r.id===id)
  if(batch.length!==9)continue
  const group=batch.map(r=>data[r.file]),avg={}
  for(const field of Object.keys(group[0])){
   const vals=group.map(g=>g[field]).filter(Number.isFinite)
   avg[field]=vals.length?mean(vals):null
  }
  summary.push({id,name:batch[0].name,...avg,...timings(batch.flatMap(r=>r.times))})
  console.log(id,avg.temporal.toFixed(3),avg.sharp.toFixed(2),summary.at(-1).fps.toFixed(1))
 }
 fs.writeFileSync(cache,JSON.stringify({summary,data},null,2))
 if(summary.length!==23)process.exitCode=2
}
if(require.main===module)main(process.argv[2])
module.exports={measure,timings}
