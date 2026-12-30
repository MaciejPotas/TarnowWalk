"""Validate independent headless tour evidence. No game startup or writes."""
import sys
import json
import math
from pathlib import Path


def require(ok, message):
    if not ok:
        raise ValueError(message)


def check_car(run):
    west=run['direction']==1
    # Positions from the survey and aerial, independent of the test driver.
    stops=[(-351.6,25.24),(-438.45,54.85),(-1610.7,-248.1)] if west else [(-445.05,62.05),(-356.13,33.02)]
    trace=[(row[2],row[4]) for row in run['samples']]
    end=run['end']['position']
    require(math.dist(trace[0],(-167.685,56.933) if west else (-1863.,-256.2))<2.1,'wrong start')
    require(math.dist((end[0],end[2]),(-1863.,-262.4) if west else (-204.27,39.37))<1.6,'wrong exit')
    gates=([(-1603.7,-190.),(-1610.,-237.),(-1666.,-252.),(-1754.,-242.),(-1832.,-254.)] if west
           else [(-1832.,-251.),(-1772.,-232.5),(-1694.,-210.),(-411.,51.)])
    index=0
    for target in gates:
        while index<len(trace) and math.dist(trace[index],target)>5.:index+=1
        require(index<len(trace),f'missed gate {target}')
    require(len(run.get('stops',[]))==len(stops),'missing stop')
    previous=0
    for bar,record in zip(stops,run['stops']):
        station,remaining,ticks,speed,x,z=record
        require(all(map(math.isfinite,record)) and previous<station<run['length'] and
                .05<remaining<1.05 and ticks>=60 and abs(speed)<.025,'rolling or missed stop')
        require(math.dist((x,z),bar)<4.4 and any(math.dist(p,(x,z))<.45 for p in trace),'displaced stop')
        previous=station


def check(routes, runs):
    expected={(0, side, direction) for side in (-1, 1) for direction in (-1, 1)}
    expected.update((2, direction, direction) for direction in (-1, 1))
    expected.update((1, 0, direction) for direction in (-1, 1))
    require(len(routes)==3 and {r['offset'] for r in routes}=={-1,0,1},'route set')
    for route in routes:
        require(route['samples']==1822 and route['missing']==0 and not route['issues'],'obstructed route')
    walks={}
    for run in runs:
        mode,side,direction=key=(run['mode'],run['side'],run['direction'])
        require(key in expected,f'bad or duplicate route {key}')
        expected.remove(key)
        require(run['reason']=='end' and run['end']['mode']==mode,f'no finish {key}')
        require(run['contacts']==run['recoveries']==0 and not run['events'],f'impact {key}')
        require(run['length']>((1810 if direction==1 else 1740) if mode==1 else 1780) and
                0<=run['length']-run['distance']<=.26 and 0<=run['max_gap']<1.45,f'route length or drift {key}')
        samples=run['samples']
        require(len(samples)==1+run['ticks']//60 and run['ticks']>9000,f'incomplete trace {key}')
        last=samples[0]
        require(last[1]<.5,f'missing start {key}')
        for index,row in enumerate(samples):
            tick,distance,x,y,z,gap=row
            require(all(map(math.isfinite,row)) and tick==index*60 and 0<=gap<1.45,f'invalid sample {key}')
            limit=(5,10,9)[mode]
            require(math.dist(last[2:5],row[2:5])<=limit and -.5<=distance-last[1]<=limit,f'discontinuity {key}')
            last=row
        end=run['end']['position']
        require(math.dist(last[2:5],end)<=limit and abs(run['distance']-last[1])<=limit,f'missing end {key}')
        if mode==1:check_car(run)
        if mode==0:
            walks[side,direction]=(samples[0][2:5],end)
    require(not expected,'missing controller run')
    for side in [-1,1]:
        for direction in [-1,1]:
            require(math.dist(walks[side,direction][0],walks[side,-direction][1])<.6,'mismatched endpoints')


# Menu anchors, exit targets and lower bounds on the distance travelled.
# The pedestrian and board routes share a pavement. Cars start off it.
DEPARTURES={
    25:(((-217.,51.60),(-242.,42.14),26.),((-226.6,46.15),(-204.27,39.37),32.)),
    26:(((-898.72,88.04),(-882.,88.14),16.),((-908.4,84.72),(-880.,82.70),28.)),
    27:(((-1877.36,-257.14),(-1858.38,-252.19),19.),((-1891.15,-256.55),(-1863.,-258.25),33.))
}


def check_departures(rows):
    expected={(index,mode) for index in DEPARTURES for mode in (0,1,2)}
    for row in rows:
        key=(row['start'],row['mode'])
        require(key in expected,f'bad or duplicate departure {key}')
        expected.remove(key)
        index,mode=key
        begin,end,minimum=DEPARTURES[index][int(mode==1)]
        samples=row['samples']
        require(row['end']['mode']==mode and row['reason']=='end' and not row['events'] and
                row['contacts']==row['recoveries']==0,f'failed departure {key}')
        require(minimum<row['distance']<=row['length']<=minimum+3. and
                row['length']-row['distance']<.26 and 0<=row['max_gap']<1.45,f'bad departure distance {key}')
        require(4<=len(samples)==1+row['ticks']//60,f'incomplete departure {key}')
        require(math.dist(begin,samples[0][2:5:2])<.45 and samples[0][1]<.3,f'wrong spawn {key}')
        last=samples[0]
        limit=(4.,8.,6.)[mode]
        for i,sample in enumerate(samples):
            require(all(map(math.isfinite,sample)) and sample[0]==60*i and 0<=sample[5]<1.45
                    and -.15<=sample[1]-last[1]<=limit and math.dist(last[2:5],sample[2:5])<=limit,
                    f'discontinuous departure {key}')
            last=sample
        p=row['end']['position']
        require(math.dist(end,p[::2])<.56 and math.dist(last[2:5],p)<=limit,f'wrong destination {key}')
    require(not expected,'missing departures')


def departures(folder):
    log=(folder/'departures.log').read_text('utf8')
    require(log.count('TW_MOS departure ')==9 and 'TW_MOS departures 9 failures []' in log,'departure log')
    require(not any(s in log for s in ('ERROR:', 'WARNING:', 'TW_START FAIL')), 'engine diagnostics')
    rows=json.loads((folder/'Startup/mos-departures.json').read_bytes())
    check_departures(rows)
    print('Nine departures, metres',round(sum(r['distance'] for r in rows),2),
          'max drift',round(max(r['max_gap'] for r in rows),3))


def validate(folder):
    log=(folder/'menu.log').read_text('utf8')
    require('TW_MOS tours 8 failures []' in log and log.count('TW_MOS tour ')==8,'incomplete log')
    require(not any(s in log for s in ('ERROR:', 'WARNING:', 'TW_START FAIL')), 'engine diagnostics')
    data=folder/'Startup'
    runs=json.loads((data/'mos-tour.json').read_bytes())
    check(json.loads((data/'mos-route.json').read_bytes()),runs)
    for r in runs:
        print(r['mode'],r['side'],r['direction'],round(r['distance'],2),round(r['max_gap'],3),r['ticks'])


if __name__=='__main__':
    if sys.argv[1:2]==['--departures']:
        departures(Path(sys.argv[2]))
    else:
        validate(Path(sys.argv[1]))
