"""Publish the surveyed buildings of a single verified PCK, with earlier reviews kept separate."""
from reviews import docs, qa, game, verify, digest, rows, unique, update
import csv, json, sys, html
import acceptance
from pathlib import Path

def read(name):
    with (docs/name).open(encoding='utf-8-sig',newline='') as f:
        return list(csv.DictReader(f))

def write(name,data):
    with (docs/name).open('w',encoding='utf8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=data[0].keys(),lineterminator='\n')
        w.writeheader()
        w.writerows(data)

def build(tag, labels):
    main=json.loads((docs/('evidence-Rynek'+tag+'.json')).read_bytes())
    sha=main['pck']
    verify(sha==digest(game.parent/'run/TarnowWalk.pck'),'stale executable pack')
    probe=qa/('probe'+tag)
    verify(sha==(probe/'pck.sha256').read_text().strip(),'stale probe')
    samples=unique(rows(probe/'parcels.jsonl'))
    inventory=read('building_inventory.csv')
    verify(len(inventory)==len(samples)==985,'incomplete inventory')
    log=read('visual_scores.csv')
    groups={}
    latest={}
    technical={}
    repeated={}
    archived_probes={}
    candidates={r['physical_id']:r['candidate'] for r in read('osm_address_candidates.csv')}
    # Rebuild earlier, separately evidenced review entries when assessment
    # completed after a build was replaced. Never use them on the live map.
    history=[]
    for f in sorted(docs.glob('evidence-*.json')):
        label=f.stem[9:]
        if label in labels or not label.startswith(('Rynek','outer','district','streets','sector')):continue
        if not (qa/label/'pck.sha256').is_file():continue
        if any((docs/(kind+'-'+label+'.csv')).exists() for kind in ('architecture','visual')):
            history.append(label)
    for label in history+list(labels):
        current=label in labels
        data=update(label) if current else json.loads((docs/('evidence-'+label+'.json')).read_bytes())
        verify(data['pck']==(qa/label/'pck.sha256').read_text('utf-8-sig').strip().lower(),label)
        if current:verify(data['pck']==sha,label)
        log=[r for r in log if r['etap']!=label]
        captures=qa/label
        file,=captures.glob('view-*.jsonl')
        arch=unique(read('architecture-'+label+'.csv')) if (docs/('architecture-'+label+'.csv')).exists() else {}
        visual=unique(read('visual-'+label+'.csv')) if (docs/('visual-'+label+'.csv')).exists() else {}
        ids=[t['id'][6:-6] for t in rows(file) if t['id'].startswith('views/') and t['id'].endswith('-front')]
        report_rows=acceptance.reviews(label,tag,sha,ids,True) if current else {}
        decisions=acceptance.decisions(label,data['pck'])
        verify(decisions.keys()<=set(ids),label)
        verify(not decisions or data.get('release')!='REJECTED',label)
        if current:
            for k,entry in report_rows.items():
                if k not in technical or entry['decision']=='FAIL' or (technical[k]['decision']=='PASS' and entry['decision']=='PENDING'):
                    technical[k]=entry
        elif decisions:
            tag_old, = {r['build'] for r in read('technical-'+label+'.csv')}
            old_probe=qa/('probe'+tag_old)
            verify((old_probe/'pck.sha256').read_text('utf-8-sig').strip().lower()==data['pck'],label)
            if tag_old not in archived_probes:
                archived_probes[tag_old]=unique(rows(old_probe/'parcels.jsonl'))
            report_rows=acceptance.reviews(label,tag_old,data['pck'],ids,False)
        for key in ids:
            a,v=arch.get(key,{}),visual.get(key,{})
            score_a,score_v=a.get('architecture',''),v.get('visual','')
            low=any(int(s)<80 for s in (score_a,score_v) if s)
            qualified=key in data['both_scores_80']
            state='REJECTED' if low else ('PENDING TECHNICAL REVIEW' if qualified else 'NOT VERIFIED')
            review=report_rows.get(key,{})
            if review.get('decision')=='FAIL':state='REJECTED'
            if key in decisions and acceptance.accepted(key,a,v,review,
                        (samples if current else archived_probes[tag_old])[key],decisions):
                verify(qualified,(key,'pair'))
                state='PASS'
            note=' '.join(x for x in [a.get('changes',''),v.get('repair',''),decisions.get(key,{}).get('reason','')] if x)
            refs=a.get('reference_urls','')
            role=dict(etap=label,id=key,architektura=score_a,wyglad=score_v,status=state,
                      rendery='qa/'+label+'/views/'+key+'-*.jpg',odniesienie=refs,obserwacje=note)
            if current:
                if key in latest:
                    # Multiple cameras for one ID never count as two buildings.
                    # Retain the lower status until both assessments agree.
                    first=latest[key]
                    repeated.setdefault(key,[first['etap']]).append(label)
                    rank=['REJECTED','NOT VERIFIED','PENDING TECHNICAL REVIEW','PASS']
                    if rank.index(first['status'])<=rank.index(state):role=first.copy()
                latest[key]=role
            if a or v:log.append(role)
        if current:groups[label]=dict(rendered=len(ids),visual=len(visual),architecture=len(arch),both=len(data['both_scores_80']))
    prior={}
    staged={f.name for f in qa.iterdir() if f.is_dir() and (f/'views').is_dir() and not (f/'archived-frame-hashes.txt').is_file()}
    for entry in log:
        if entry['etap'] in history:
            prior.setdefault(entry['id'],[]).append([entry['etap'],entry['architektura'],entry['wyglad'],entry['etap'] in staged and (qa/entry['etap']/'views'/(entry['id']+'-front.jpg')).is_file()])
    markers=[]
    listing=[]
    for row in inventory:
        key=row['id'] if row['id'] in samples else row['physical_id']
        s=samples[key]
        rev=latest.get(key,{})
        row.update(probe_samples=s['samples'],probe_ground=s['ground'],probe_contacts=s['contacts'],
                   probe_run='probe'+tag,probe_flags=' | '.join(s['issues']),release_match=str(row['accepted_pck']==sha))
        # Historical approvals stay in accepted_pck and visual_scores.
        row.update(validation=rev.get('status','NOT VERIFIED'),architecture=rev.get('architektura',''),
                   visual=rev.get('wyglad',''),captures=rev.get('rendery',''))
        if s['node']:row['scene_node']=s['node']
        if rev.get('obserwacje'):row['issues']=rev['obserwacje']
        if s['issues']:row['validation']='REJECTED'
        if s['issues']:row['issues']=' | '.join(s['issues'])+' '+row['issues']
        if row['validation']=='PASS':
            row.update(accepted_pck=sha,accepted_stage=rev['etap'],release_match='True')
        flags='pass' if row['validation']=='PASS' else 'bad' if row['validation']=='REJECTED' else ('pair' if row['validation']=='PENDING TECHNICAL REVIEW' else 'partial' if rev else 'pending')
        markers.append([float(row['x_east']),float(row['z_south']),flags,key])
        listing.append([key,row['address'],row['architecture'],row['visual'],flags,rev.get('etap',''),
                        rev.get('odniesienie',''),rev.get('obserwacje',''),row['physical_id'],prior.get(key,[]),s['direct_contacts'],s['samples'],s['unverified_edges'],technical.get(key,{}).get('reason',''),candidates.get(key,'')])
    verify({x[0] for x in listing}==samples.keys(),'an ID was silently remapped')
    verify(len(set(x[8] for x in listing))==972,'unexpected aliases')
    write('visual_scores.csv',log)
    write('building_inventory.csv',inventory)
    validation=docs/'validation_results.json'
    obj=json.loads(validation.read_bytes())
    report=dict(pck=sha,tag=tag,groups=groups,repeated=repeated,unique_captures=len(latest),verified=sum(r['validation']=='PASS' for r in inventory),technical=len(technical),parcels=985,physical=972,smoke=main['smoke'],
                surveyed_over_time=len(set(prior)|set(latest)),ground=main['ground'],sweeps=main['instrumented']['sweeps'],probe_flags=main['issues'],
                named_meshes=985-main['unnamed'],status='REJECTED' if main.get('failed_test') else 'OPEN',failed_test=main.get('failed_test'))
    obj['local_building_campaign']=report
    validation.write_text(json.dumps(obj,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    streets=[[r[k] for k in ('street','id','validation','walk','car','skate')] for r in read('street_inventory.csv')]
    cars=[[r[k] for k in ('model','status','visual')] for r in read('vehicle_inventory.csv')]
    bundle=dict(rows=listing,markers=markers,streets=streets,cars=cars,report=report)
    template=(game/'qa/buildings.html').read_text(encoding='utf-8-sig')
    (docs/'buildings.html').write_text(template.replace('/*DATA*/',json.dumps(bundle,ensure_ascii=False).replace('</','<\\/')),encoding='utf8')
    print(report)

if __name__=='__main__':build(sys.argv[1],sys.argv[2:])

