"""Confirm physical stair continuity, landing elevations and seated lion scene."""
import argparse, csv, json, math, time
from pathlib import Path
from evidence import base,sha,write

def flight(folder,stem,p,q,start,counts,depth,rest,low,rise,half):
    file=folder/(stem+'.jsonl')
    dx,dz=q[0]-p[0],q[1]-p[1]
    length=math.hypot(dx,dz)
    dx,dz=dx/length,dz/length
    steps=[]
    s=start
    for g,count in enumerate(counts):
        for j in range(count):
            tail=0 if j+1<count else .688 if g+1==len(counts) else rest
            end=s+depth+tail
            if stem.startswith('site224') and len(steps) in (25,26):end+=(-.048 if len(steps)==25 else .048)
            steps.append((s,end,low+rise*(len(steps)+1)))
            s=end
    counts=[0]*len(steps)
    errors=[]
    joint=[]
    land=[]
    samples=[]
    blocked=[]
    for line in file.open(encoding='utf8'):
        r=json.loads(line)
        if 'q' not in r:continue
        x,z=r['q']
        s=(x-p[0])*dx+(z-p[1])*dz
        u=(z-p[1])*dx-(x-p[0])*dz
        if s<start or abs(u)>half:continue
        north=stem.startswith('site209')
        if s>end+(.25 if not north else 1.81):continue
        if abs(u)>half-.075 and s<=end:continue
        raw=r['layers'][0]
        if len(raw)<4:
            errors.append((x,z,'missing ground'))
            continue
        _,y,ny,tag=raw
        tag=tag.split('/')[-1]
        if s>end:
            if north and abs(u)<5.959/2:
                at=s-9.831
                if at<1.561:
                    expected=steps[-1][2]+.041*at/1.561
                    land.append(abs(y-expected))
                    if land[-1]>.005:errors.append((x,z,'landing',land[-1],tag))
                else:
                    joint.append(abs(y-steps[-1][2]-.041))
                    if joint[-1]>.028:errors.append((x,z,'transition',joint[-1],tag))
            elif not north and abs(u)<=2.5:
                joint.append(abs(y-steps[-1][2]))
                if joint[-1]>.028:errors.append((x,z,'transition',joint[-1],tag))
            continue
        for i,(a,b,top) in enumerate(steps):
            if a<=s<=b:break
        else:continue
        delta=y-top
        if tag.startswith(('GrandSeat','GrandLip','GrandLion','GrandLedger','GrandPlinth','GrandSign','GrandThreshold','GrandPilaster')):
            blocked.append((x,z,tag))
            continue
        if abs(delta)>.005 or ny<.97:
            errors.append((x,z,tag,round(delta,5),i+1,round(u,4)))
        counts[i]+=1
        samples.append([i+1,round(s,5),round(u,5),x,z,round(y,5),round(delta,5),tag])
    if not all(counts) or not joint:errors.append(('incomplete',counts,len(joint)))
    return dict(raw=sha(file),counts=counts,step_samples=len(samples),blocked=blocked,
        landing_samples=len(land),max_landing_m=max(land,default=None),joint_samples=len(joint),max_joint_m=max(joint,default=None),errors=errors),samples

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('profile',type=int)
    args=parser.parse_args()
    folder=base/'clearance'/str(args.profile)
    manifest=json.loads((folder/'manifest.json').read_bytes())
    out=base/'steps'/str(args.profile)/str(time.time_ns())
    out.mkdir(parents=True)
    records=dict(revision=manifest['revision'],test=sha(Path(__file__)))
    for key,params in {
        '180605867':('site224.0-34.0',(226.047,44.055),(221.839,23.713),1.61,[6,6,5,5,5],.4,1.078,-4.195,.067,3.415),
        '173047168':('site209.0--28.0',(211.841,-19.598),(206.741,-36.838),1.118,[5,5,5],.383,1.142,3.861,.1188,2.996)
    }.items():
        result,rows=flight(folder,*params)
        with (out/(key+'.csv')).open('w',encoding='utf8',newline='') as f:
            writer=csv.writer(f)
            writer.writerow(('number','station','right','x','z','y','error_m','body'))
            writer.writerows(rows)
        print(key,len(result['counts']),len(rows),'max joint',result['max_joint_m'],'errors',len(result['errors']),result['errors'][:3])
        records[key]=result
    good=all(not records[k]['errors'] for k in ('180605867','173047168'))
    records['pass']=good
    write(out/'check.json',records)
    print(out)
    raise SystemExit(0 if good else 1)

if __name__=='__main__':main()
