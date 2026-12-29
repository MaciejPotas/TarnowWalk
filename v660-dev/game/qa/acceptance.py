"""One technical review and one documented facade decision per surveyed ID."""
import csv
import json
import shutil
from buildings import digest, game, qa, unique, verify

docs = game/'docs/v660'


def reviews(label, tag, sha, ids, current):
    name = 'technical-'+label+'.csv'
    src = qa/name if current else docs/name
    if not src.exists():
        return {}
    with src.open(encoding='utf-8-sig', newline='') as f:
        data = unique(list(csv.DictReader(f)))
    verify(data.keys() <= set(ids), label)
    for k,t in data.items():
        verify(t['sha256'].lower()==sha and t['build']==tag and t['reason'].strip() and
               t['decision'] in ('PASS','FAIL','PENDING'), (label,k,'technical'))
        verify(f'{label}/views/{k}-front.jpg' in t['evidence'].replace(chr(92),'/'),
               (label,k,'evidence'))
    if current:
        shutil.copyfile(src,docs/name)
    return data


def decisions(label,sha):
    path = docs/f'acceptance-{label}.json'
    if not path.exists():
        return {}
    data = json.loads(path.read_bytes())
    verify(data['pck']==sha and data['batch']==label, (label,'acceptance'))
    for mode in ('architecture','visual','technical'):
        verify(data['reviews'][mode]==digest(docs/f'{mode}-{label}.csv'),(label,mode))
    return unique(data['buildings'])


def accepted(key, architecture, visual, technical, sample, decisions):
    if key not in decisions:
        return False
    note = decisions[key]
    verify(note['individual_facade'] and note['landmarks'] and note['reason'].strip(),
           (key,'missing facade signoff'))
    verify(architecture.get('architecture_gate')=='PASS' and int(architecture['architecture'])>=80
           and architecture['reference_urls'].strip() and architecture['evidence'].strip()
           and int(visual.get('visual',0))>=80 and visual['reason'].strip()
           and technical.get('decision')=='PASS', (key,'independent reviews'))
    verify(sample['samples']>0 and sample['samples']==sample['ground']==sample['direct_contacts']
           and not sample['issues'] and not sample['unverified_edges'] and not sample['materials'],
           (key,'engineering review'))
    return True
