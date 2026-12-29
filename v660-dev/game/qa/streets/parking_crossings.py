"""Broad-phase parked vehicle vs crossing alignment, without loading a second renderer."""
import argparse,ast,csv,json,math,time
from pathlib import Path
from evidence import src,base,sha,write

def gaps(survey,point,size,yaw):
    # Project the four corners onto the road and crossing directions.
    angle=float(survey['yaw'])
    d=complex(math.cos(angle),-math.sin(angle))
    pivot=complex(float(survey['x']),float(survey['z']))
    f=complex(-math.sin(yaw),-math.cos(yaw))
    corners=[(point+f*complex(l*size[2]/2,w*size[0]/2)-pivot)/d for l in (-1,1) for w in (-1,1)]
    def nearest(values):return max(min(values),-max(values),0.)
    axis=nearest([v.real for v in corners])
    lateral=nearest([v.imag for v in corners])
    return {'id':survey['id'],'street':survey['street'],'axis_m':axis,'edge_m':lateral-float(survey['road_edge'])}

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--frozen')
    parser.add_argument('--half-width',type=float,default=2.25,help='Conservative longitudinal half-width of surveyed markings, metres.')
    opts=parser.parse_args()
    if opts.frozen and not opts.frozen.isdecimal():raise SystemExit('Expected numeric campaign ID')
    roads=src/'docs'/'v660'/'furniture.csv'
    with roads.open(encoding='utf-8-sig') as source:
        survey=[r for r in csv.DictReader(source) if r['kind']=='crossing' and r['type']!='unmarked' and float(r['dist'])<=.31 and int(r['layer'])>=0]
    root=base/'campaigns'/opts.frozen/'src' if opts.frozen else src
    park=root/'v660'/'start.gd'
    cars=root/'v660'/'models.gd'
    places=ast.literal_eval(park.read_text(encoding='utf8').split('const PARK=')[1].split('\nvar ')[0].strip())
    models=ast.literal_eval(cars.read_text(encoding='utf8').split('const PROFILES = ')[1].split('const SIDES')[0].strip())
    checks=[]
    for i,(x,y,z,yaw,model) in enumerate(places):
        tests=[]
        for r in survey:
            test=gaps(r,complex(x,z),models[model],yaw)
            test['separation_bound_m']=max(test['axis_m']-opts.half_width,test['edge_m'])
            tests.append(test)
        nearest=min(tests,key=lambda t:t['separation_bound_m'])
        print(i,nearest['id'],round(nearest['separation_bound_m'],3))
        checks.append(dict(index=i,x=x,z=z,model=model,nearest=nearest,overlap=nearest['separation_bound_m']<=0.))
    out=base/'posts'
    out.mkdir(exist_ok=True)
    file=out/('parking-'+str(time.time_ns())+'.json')
    write(file,dict(freeze=opts.frozen,roster=sha(park),models=sha(cars),survey=sha(roads),survey_rows=len(survey),
                    assumed_half_width_m=opts.half_width,results=checks))
    print(file)
    raise SystemExit(int(any(r['overlap'] for r in checks)))

if __name__=='__main__':main()
