// Input: geometry_cache.gd's world-space indexed triangle stream.
'use strict'
const fs=require('node:fs'),path=require('node:path')
const sub=(a,b)=>a.map((x,i)=>x-b[i])
const cross=([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
const dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
function audit(root){
 const buf=fs.readFileSync(path.join(root,'surfaces.bin'))
 const surfaces=JSON.parse(fs.readFileSync(path.join(root,'surfaces.json')))
 let offset=0,triangles=0,eligible=0,duplicates=0,near=0
 const names=new Set(),centers=new Map(),grid=new Map(),examples=[],pairs=new Map()
 function point(start,i){
  const k=start+i*12
  return [buf.readFloatLE(k),buf.readFloatLE(k+4),buf.readFloatLE(k+8)]
 }
 for(const [name,index,material,n,m] of surfaces){
  names.add(name)
  const indices=offset+n*12
  for(let i=0;i<m;i+=3){
   triangles++
   const [a,b,c]=[0,1,2].map(j=>point(offset,buf.readUInt32LE(indices+4*(i+j))))
   const u=sub(b,a),v=sub(c,a),normal=cross(u,v),area=Math.sqrt(dot(normal,normal))*.5
   if(area<.02)continue
   eligible++
   const center=a.map((x,j)=>(x+b[j]+c[j])/3)
   const sig=[a,b,c].map(p=>p.map(x=>Math.round(x*1000)).join(',')).sort().join('|')
   if(centers.has(sig))duplicates++
   centers.set(sig,true)
   const tri={a,u,v,n:normal.map(x=>x/(area*2)),name,index,material,center}
   const bounds=a.map((x,j)=>[Math.floor(Math.min(x,b[j],c[j])/2),Math.floor(Math.max(x,b[j],c[j])/2)])
   // Retain a bounded sample on large ground planes.
   if(bounds.reduce((s,[x,y])=>s*(1+y-x),1)>256)continue
   const [[x,X],[y,Y],[z,Z]]=bounds
   for(let l=x;l<=X;l++)for(let k=y;k<=Y;k++)for(let j=z;j<=Z;j++){
    const key=l+4096*k+16777216*j
    if(!grid.has(key))grid.set(key,[])
    grid.get(key).push(tri)
   }
  }
  offset=indices+m*4
 }
 if(offset!==buf.length)throw Error('cache size')
 // Count directed centroid hits once per source triangle. Require a strict
 // interior point, parallel planes and <=2 mm normal separation.
 for(const [key,cell] of grid){
  for(const s of cell){
   const [x,y,z]=s.center.map(x=>Math.floor(x/2))
   if(key!==x+4096*y+16777216*z)continue
   for(const t of cell){
    if(s===t||Math.abs(dot(s.n,t.n))<.99999)continue
    const w=sub(s.center,t.a),gap=Math.abs(dot(t.n,w))
    if(gap>.002)continue
    const a=dot(t.u,t.u),b=dot(t.v,t.v),c=dot(t.u,t.v),d=dot(t.u,w),e=dot(t.v,w)
    const U=(b*d-c*e)/(a*b-c*c),V=(a*e-c*d)/(a*b-c*c)
    if(Math.min(U,V,1-U-V)<.01)continue
    near++
    const id=[s.name+' #'+s.index,t.name+' #'+t.index].sort().join(' / ')
    if(!pairs.has(id))examples.push({id,gap,point:s.center})
    pairs.set(id,(pairs.get(id)||0)+1)
    break
   }
  }
 }
 const result={nodes:names.size,surfaces:surfaces.length,triangles,eligible,duplicates,near,
  examples:examples.map(e=>({...e,hits:pairs.get(e.id)})).sort((a,b)=>b.hits-a.hits)}
 fs.writeFileSync(path.join(root,'geometry.json'),JSON.stringify(result,null,2))
 console.log({...result,examples:examples.length})
}
if(require.main===module)audit(process.argv[2])
