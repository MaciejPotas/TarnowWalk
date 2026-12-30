"""One immutable campaign, in the same schema as latest.json.
Original negative checks remain negative even when a follow-up drive passed.
The fields current and current_test refer here to the frozen package.
"""
import argparse,csv,json,math,sys,collections,time
from pathlib import Path
from evidence import base,sha,revision,write,rows

def export(key):
    folder=(base/'campaigns'/key).resolve()
    if folder.parent!=(base/'campaigns').resolve():raise ValueError('bad campaign path')
    production=folder/'src'
    frozen=json.loads((folder/'freeze.json').read_bytes())
    version=frozen['revision']
    pilot=frozen['files']['qa/streets/pilot.gd'][:16]
    collected={'routes':[],'parking':[],'menu':[],'passages':[]}
    problems=[]
    issued=folder/'results.json'
    result=json.loads(issued.read_bytes()) if issued.is_file() else {}
    if result and result.get('revision')!=version:raise ValueError('campaign revision changed')
    actual={p.relative_to(production).as_posix():sha(p) for p in production.rglob('*') if p.is_file()}
    if frozen['files']!=actual:raise ValueError('frozen files changed')
    rev,files=revision(production)
    if rev!=version:raise ValueError('runtime hash')
    paths=[p.parent for pattern in ('*/bin/*/campaign.txt','links/*/bin/*/campaign.txt') for p in base.glob(pattern) if p.read_text(encoding='utf8')==key]
    runs=[]
    trace_count=0
    reviewed=0
    reviewed_runs=set()
    for p in sorted(paths):
        run=json.loads((p/'manifest.json').read_bytes())
        kind=run['kind']
        run['current']=run.pop('files')==files and run['revision']==version
        run['current_test']=run['test_revision']==pilot and sha(p/'pilot.gd')==frozen['files']['qa/streets/pilot.gd']
        run.pop('cases',None)
        cases=rows(p/'routes.jsonl')
        run['completed']=len(cases)
        run['engine']='running'
        issue=p/'issues.json'
        if issue.exists() and issue.stat().st_size:
            payload=json.loads(issue.read_bytes())
            run['engine']='complete' if (not payload['errors'] and payload['engine_exit']==int(any(r['status']!='PASS' for r in cases))
                and len(cases)==run['expected']) else 'error'
        run['failed']=sum(c['status']!='PASS' for c in cases)
        if not (run['current'] and run['current_test']) or run['engine']=='error':
            problems.append([run['run'],'revision or engine error'])
        if kind=='parking':
            cases=[dict(row,id='PARK%02d'%row['index'],mode='car',status='FAIL' if row['issue'] else 'PASS',trace='parking.jsonl') for row in rows(p/'parking.jsonl')]
        for c in cases:
            if run['engine']=='error':c.update(status='FAIL',issue='ENGINE_ERROR')
            if kind in ('routes','passages'):
                trace=p/c['trace']
                if not trace.exists() or not trace.stat().st_size:
                    # A blocked departure has both a primary reason and a
                    # zero-length trace. Preserve both, with no change to FAIL.
                    c.update(status='FAIL',issue=c.get('issue') or 'NO_TRACE',trace_reason='NO_TRACE')
                elif c['status']=='PASS' and min(c['furthest_m'],c['distance_m'])<c['length_m']*.9:c.update(status='FAIL',issue='SHORT_TRAVERSAL')
            for k in ('direction','revision','test_revision','run','engine','current','current_test'):c[k]=run[k]
            collected[kind].append(c)
            if c['status']!='PASS':problems.append([run['run'],c.get('id'),c.get('mode'),c.get('issue')])
        runs.append(run)
        if kind in ('routes','passages') and result:
            review=p/'trace_review.json'
            index=p/'trace_review.csv'
            if review.exists() and index.exists():
                summary=json.loads(review.read_bytes())
                with index.open(encoding='utf-8-sig',newline='') as stream:
                    records=list(csv.DictReader(stream))
                if (summary['runtime']!=version or summary['pilot']!=pilot
                        or not (summary['checks']==len(records)==len(cases)==run['expected'])
                        or summary['samples']!=sum(int(row['samples']) for row in records)
                        or any((row['id'],row['mode'],row['run'],row['direction'])!=(c['id'],c['mode'],run['run'],run['direction'])
                               or not (p/c['trace']).is_file() or row['trace_sha256']!=sha(p/c['trace'])
                               for row,c in zip(records,cases))):
                    problems.append([run['run'],'trace records do not match frozen run'])
                    continue
                reviewed+=len(records)
                reviewed_runs.add(run['run'])
                trace_count+=summary['samples']
                for entry in summary['issues']:
                    problems.append([run['run'],entry['id'],entry['mode'],entry['reason']])
                    for c in cases:
                        if c['id']==entry['id'] and c['mode']==entry['mode'] and c['status']=='PASS':
                            c.update(status='FAIL',issue='TRACE_REVIEW',trace_reason=entry['reason'])
            else:problems.append([run['run'],'missing trace review'])
    all_reviewed=bool(result and trace_count and reviewed==result['expected']+result['linked_checks']
                      and reviewed_runs=={r['run'] for r in result['runs'] if r['kind'] in ('routes','passages')})
    if result and not all_reviewed:problems.append(['incomplete trace coverage'])
    status='RUNNING' if not result else ('FAIL' if problems else result['status'])
    counts={k:{'pass':sum(r['status']=='PASS' for r in value),'observed':len(value)} for k,value in collected.items()}
    distance=round(sum(r['distance_m'] for r in collected['routes'] if r['status']=='PASS' and 'distance_m' in r),1)
    summary=dict(campaign=key,revision=version,test_revision=pilot,freeze_sha256=sha(folder/'freeze.json'),baseline='frozen',
                 status=status,finalized=bool(result),verified_samples=trace_count,passed_distance_m=distance,checks=counts,
                 issues=problems,reviewed_cases=reviewed,trace_review_complete=all_reviewed)
    write(folder/'evidence.json',dict(**summary,runs=runs,incomplete_runs=[r for r in runs if r['engine']!='complete'],
                                      mixed_outcomes=[],frontage_reviews=[],**collected))
    write(folder/'progress.json',summary)
    return summary

if __name__=='__main__':
    arg=argparse.ArgumentParser()
    arg.add_argument('campaign')
    arg.add_argument('--watch',action='store_true')
    args=arg.parse_args()
    while True:
        summary=export(args.campaign)
        print(summary['status'],summary['checks'],summary['issues'][:6],flush=True)
        if not args.watch or summary['finalized']:break
        time.sleep(40)
    raise SystemExit(int(summary['status']=='FAIL'))
