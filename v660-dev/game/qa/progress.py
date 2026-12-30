"""Publish the surveyed buildings of a single verified PCK, with earlier reviews kept separate."""
from reviews import docs, qa, game, verify, digest, rows, unique, update
import csv, json, sys, html, math
from buildings import packaged
import acceptance
import building_policy as policy
from pathlib import Path

def read(name):
    with (docs/name).open(encoding='utf-8-sig',newline='') as f:
        return list(csv.DictReader(f))

def write(name,data):
    with (docs/name).open('w',encoding='utf8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=data[0].keys(),lineterminator='\n')
        w.writeheader()
        w.writerows(data)

def refresh_geometry(inventory, plan, parcels):
    """Use the packaged survey even when only storeys or the ridge changed."""
    updates={}
    by_id={row['id']:row for row in inventory}
    seen=set()
    for key,ring,_,_,top,levels,_,_,_,_,facade,reference in plan:
        verify(key in by_id and key in parcels and key not in seen,key)
        seen.add(key)
        lot=parcels[key]
        verify(ring==lot[1] and abs(top-lot[3])<.011 and len(ring)>=3,(key,'inconsistent geometry'))
        a,b=ring[:2]
        row=by_id[key]
        if (json.loads(row['footprint_xz'])==ring and abs(float(row['height_m'])-top)<.011
                and str(row['floors'])==str(levels)):
            continue
        updates[key]=dict(x_east=round(sum(x for x,z in ring)/len(ring),2),
                          z_south=round(sum(z for x,z in ring)/len(ring),2),
                          footprint_xz=json.dumps(ring),height_m=round(top,2),floors=levels,
                          orientation_deg=round(math.degrees(math.atan2(b[1]-a[1],b[0]-a[0])),1),
                          reference=reference,facade=facade)
    for key,values in updates.items():
        by_id[key].update(values)
    return set(updates)

def build(tag, labels):
    main=json.loads((docs/('evidence-Rynek'+tag+'.json')).read_bytes())
    sha=main['pck']
    verify(sha==digest(game.parent/'run/TarnowWalk.pck'),'stale executable pack')
    probe=qa/('probe'+tag)
    verify(sha==(probe/'pck.sha256').read_text().strip(),'stale probe')
    samples=unique(rows(probe/'parcels.jsonl'))
    inventory=read('building_inventory.csv')
    verify(len(inventory)==len(samples)==985,'incomplete inventory')
    if 'thresholds' in main:
        packaged(game.parent/'run/TarnowWalk.pck')
        refresh_geometry(inventory,json.loads((game/'v660/eastern.json').read_bytes()),
                         {r[0]:r for r in json.loads((game/'v660/parcels.json').read_bytes())})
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
        legacy='both_scores_80' in data and 'thresholds' not in data
        matching=data['both_scores_80' if legacy else 'both_scores_met']
        for key in ids:
            a,v=arch.get(key,{}),visual.get(key,{})
            score_a,score_v=a.get('architecture',''),v.get('visual','')
            threshold=80 if legacy else data['thresholds'][key]
            low=any(int(s)<threshold for s in (score_a,score_v) if s)
            qualified=key in matching
            state='REJECTED' if low else ('PENDING TECHNICAL REVIEW' if qualified else 'NOT VERIFIED')
            review=report_rows.get(key,{})
            if review.get('decision')=='FAIL':state='REJECTED'
            if key in decisions and acceptance.accepted(key,a,v,review,
                        (samples if current else archived_probes[tag_old])[key],decisions,legacy=legacy):
                verify(qualified,(key,'pair'))
                state='APPROXIMATE PASS' if a['architecture_gate']=='APPROXIMATE' else 'PASS'
            note=' '.join(x for x in [a.get('changes',''),v.get('repair',''),decisions.get(key,{}).get('reason','')] if x)
            refs=a.get('reference_urls','')
            role=dict(etap=label,id=key,architektura=score_a,wyglad=score_v,status=state,
                      rendery='qa/'+label+'/views/'+key+'-*.jpg',odniesienie=refs,obserwacje=note)
            if current:
                # Extra fields belong to the live report only. Keep the CSV history schema.
                role=dict(role,minimum=threshold,approximate=a.get('architecture_gate')=='APPROXIMATE')
                if key in latest:
                    # Multiple cameras for one ID never count as two buildings.
                    # Retain the lower status until both assessments agree.
                    first=latest[key]
                    repeated.setdefault(key,[first['etap']]).append(label)
                    rank=['REJECTED','NOT VERIFIED','PENDING TECHNICAL REVIEW','APPROXIMATE PASS','PASS']
                    if rank.index(first['status'])<=rank.index(state):role=first.copy()
                latest[key]=role
            if a or v:log.append({k:value for k,value in role.items() if k not in ('minimum','approximate')})
        if current:groups[label]=dict(rendered=len(ids),visual=len(visual),architecture=len(arch),both=len(matching))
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
        if row['validation'] in ('PASS','APPROXIMATE PASS'):
            row.update(accepted_pck=sha,accepted_stage=rev['etap'],release_match='True')
        row['minimum']=rev.get('minimum',policy.limit(key))
        row['reconstruction']='APPROXIMATE' if rev.get('approximate') else ('DOCUMENTED' if row['architecture'] else 'UNASSESSED')
        flags='pass' if row['validation']=='PASS' else 'bad' if row['validation']=='REJECTED' else ('pair' if row['validation']=='PENDING TECHNICAL REVIEW' else 'partial' if rev else 'pending')
        if row['validation']=='APPROXIMATE PASS':flags='approx'
        markers.append([float(row['x_east']),float(row['z_south']),flags,key])
        listing.append([key,row['address'],row['architecture'],row['visual'],flags,rev.get('etap',''),
                        rev.get('odniesienie',''),rev.get('obserwacje',''),row['physical_id'],prior.get(key,[]),s['direct_contacts'],s['samples'],s['unverified_edges'],technical.get(key,{}).get('reason',''),candidates.get(key,''),row['minimum'],row['reconstruction']])
    verify({x[0] for x in listing}==samples.keys(),'an ID was silently remapped')
    verify(len(set(x[8] for x in listing))==972,'unexpected aliases')
    write('visual_scores.csv',log)
    write('building_inventory.csv',inventory)
    validation=docs/'validation_results.json'
    obj=json.loads(validation.read_bytes())
    report=dict(pck=sha,tag=tag,groups=groups,repeated=repeated,unique_captures=len(latest),verified=sum(r['validation']=='PASS' for r in inventory),technical=len(technical),parcels=985,physical=972,smoke=main['smoke'],
                surveyed_over_time=len(set(prior)|set(latest)),ground=main['ground'],sweeps=main['instrumented']['sweeps'],probe_flags=main['issues'],
                named_meshes=985-main['unnamed'],status='REJECTED' if main.get('failed_test') else 'OPEN',failed_test=main.get('failed_test'))
    report['approximate']=sum(r['validation']=='APPROXIMATE PASS' for r in inventory)
    obj['local_building_campaign']=report
    validation.write_text(json.dumps(obj,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    streets=[[r[k] for k in ('street','id','validation','walk','car','skate')] for r in read('street_inventory.csv')]
    cars=[[r[k] for k in ('model','status','visual')] for r in read('vehicle_inventory.csv')]
    bundle=dict(rows=listing,markers=markers,streets=streets,cars=cars,report=report)
    template=(game/'qa/buildings.html').read_text(encoding='utf-8-sig')
    (docs/'buildings.html').write_text(template.replace('/*DATA*/',json.dumps(bundle,ensure_ascii=False).replace('</','<\\/')),encoding='utf8')
    print(report)

if __name__=='__main__':build(sys.argv[1],sys.argv[2:])

