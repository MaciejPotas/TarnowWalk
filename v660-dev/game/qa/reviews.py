"""Join a finished independent review to the previously verified export of the same name."""
from buildings import verify, digest, rows, unique, qa, game
from pathlib import Path
import csv, json, shutil, sys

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
            if cat=='architecture':verify(row['reference_urls'].strip(),key)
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
        else:
            record[cat]=dict(reviewed=len(data),threshold=sum(n>=80 for n in points[cat].values()),
                             below={i:n for i,n in points[cat].items() if n<80},sha256=digest(file))
    missing=qa/('braki-architektura-'+label+'.csv')
    if missing.exists():shutil.copyfile(missing,docs/missing.name)
    record['both_scores_80']=sorted(i for i in ids if min(s.get(i,0) for s in points.values())>=80)
    cert.write_text(json.dumps(record,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print(label,len(ids),len(record['both_scores_80']))
    return record

if __name__=='__main__':
    for label in sys.argv[1:]:update(label)

