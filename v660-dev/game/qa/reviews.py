"""Join a finished independent review to the previously verified export of the same name."""
from buildings import verify, digest, rows, unique, qa, game
from pathlib import Path
import csv, json, shutil, sys
import building_policy as policy

docs=game/'docs/v660'

def update(label):
    folder=qa/label
    cert=docs/f'evidence-{label}.json'
    record=json.loads(cert.read_bytes())
    verify(record['pck']==(folder/'pck.sha256').read_text('utf-8-sig').strip().lower(),label)
    telemetry,=folder.glob('view-*.jsonl')
    frames=unique(rows(telemetry))
    ids={key[6:-6] for key in frames if key.startswith('views/') and key.endswith('-front')}
    verify(len(ids)==record.get('count',record.get('captured')),label)
    points={}
    legacy='both_scores_80' in record and 'thresholds' not in record
    if not legacy:
        verify(record['thresholds']=={k:policy.limit(k) for k in ids},'changed building classes')
    for cat in ['architecture','visual']:
        file=qa/(cat+'-'+label+'.csv')
        points[cat]={}
        if not file.exists():
            verify(not record.get(cat,{}).get('reviewed') and not record.get('scores',{}).get(cat),'missing review')
            continue
        with file.open(encoding='utf-8-sig',newline='') as stream:
            data=unique(list(csv.DictReader(stream)))
        verify(data.keys()<=ids,file.name)
        for key,row in data.items():
            verify(row.get('build',row.get('run'))==label,(label,key))
            evidence=row.get('renders',row['evidence']).replace('\\','/')
            verify(label+'/views/'+key+'-' in evidence,(label,key))
            if cat=='architecture':policy.check_basis(key,row)
            for view in ['front','left','right','detail','control']:
                name='views/'+key+'-'+view
                path=folder/(name+'.jpg')
                verify(name in frames and path.is_file(),path)
                if 'captures' in record:verify(record['captures'][path.name]==digest(path),path)
            n=int(row[cat])
            verify(0<=n<=100,key)
            points[cat][key]=n
        shutil.copyfile(file,docs/file.name)
        if 'scores' in record:
            record['scores'][cat]=points[cat]
            record['sheets'][cat]=digest(file)
        elif legacy:
            record[cat]=dict(reviewed=len(data),threshold=sum(n>=80 for n in points[cat].values()),
                             below={i:n for i,n in points[cat].items() if n<80},sha256=digest(file))
        else:
            record[cat]=dict(**policy.summary(points[cat]),sha256=digest(file))
    missing=qa/('braki-architektura-'+label+'.csv')
    if missing.exists():shutil.copyfile(missing,docs/missing.name)
    field='both_scores_80' if legacy else 'both_scores_met'
    record[field]=(sorted(i for i in ids if min(s.get(i,0) for s in points.values())>=80)
                   if legacy else policy.qualified(ids,points))
    cert.write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print(label,len(ids),len(record[field]))
    return record

if __name__=='__main__':
    for label in sys.argv[1:]:update(label)

