"""Audit visual backing of vertical wall faces against the surveyed mesh."""
import argparse, csv, json, math, collections, time
from pathlib import Path
from measure_caps import edges,structural_data
from evidence import base,write,sha
from post_clearance import terrain

def run(root,stream):
    floor=terrain(root)
    query=edges(structural_data(stream))
    extended=json.loads((root/'v660'/'extended.json').read_bytes())
    all_rows=[]
    proposal=[]
    for entry in extended:
        k,ring,base_y,top=entry[:4]
        if k in ['D9C6','D888','D647','E0B4','D719','DD1B','E170','D717','D718']:continue
        for edge,(q,p) in enumerate(zip(ring,ring[-1:]+ring[:-1])):
            a,b=complex(*p),complex(*q)
            length=abs(b-a)
            if length<.1:continue
            tris=query(a,b)
            # Associate each boundary interval with the lowest surviving
            # original geometry at both ends. Never bridge unsampled spans.
            axis=(b-a)/length
            candidates=sorted(set([0.,length]+[x for _,vs in tris for x,y in vs if .003<x<length-.003]))
            for u,v in zip(candidates,candidates[1:]):
                L=v-u
                if L<.015:continue
                mid=(v+u)/2.
                ys=[]
                for name,vs in tris:
                    for (g,y),(j,h) in zip(vs,vs[1:]+vs[:1]):
                        if min(g,j)<mid<max(g,j):
                            ys.append((y+(u-g)/(j-g)*(h-y),y+(v-g)/(j-g)*(h-y),name))
                if not ys:
                    all_rows.append([k,edge,u,v,base_y,'','','','','unknown'])
                    continue
                yl,yr,mesh=min(ys,key=lambda z:z[0]+z[1])
                samples=[a+axis*(u+L*i/math.ceil(L*4.)) for i in range(math.ceil(L*4.)+1)]
                ground=min(floor(p.real,p.imag) for p in samples)
                top_y=max(yl,yr)
                state='supported'
                if abs(yl-yr)>.18:state='sloped'
                elif top_y>max(base_y,ground)+.047:
                    state='review'
                    if mesh.startswith('City/Survey backdrop') and top_y<=top+.094:state='gap'
                if state=='gap':
                    p0,p1=samples[0],samples[-1]
                    proposal.append([k,edge,round(p0.real,4),round(p0.imag,4),round(p1.real,4),round(p1.imag,4),round(ground-.37,4),round(yl+.074,4),round(yr+.074,4)])
                all_rows.append([k,edge,round(u,4),round(v,4),round(base_y,4),round(ground,4),round(yl,4),round(yr,4),mesh,state])
    return all_rows,proposal

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--frozen',required=True)
    parser.add_argument('stream',type=Path)
    opt=parser.parse_args()
    src=base/'campaigns'/opt.frozen/'src'
    rows,proposal=run(src,opt.stream)
    out=base/'eaves'/opt.frozen/str(time.time_ns())
    out.mkdir(parents=True)
    with (out/'support.csv').open('w',encoding='utf-8',newline='')as f:
        w=csv.writer(f)
        w.writerow(('id','edge','start','end','legacy_base','ground','left','right','node','state'))
        w.writerows(rows)
    write(out/'proposal.json',dict(stream=sha(opt.stream),script=sha(Path(__file__)),rows=proposal))
    print(out,collections.Counter(r[-1] for r in rows),len({r[0]for r in proposal}))

if __name__=='__main__':main()
