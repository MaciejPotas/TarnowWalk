"""Separate fleet review evidence from building decisions for one export."""
import hashlib
import csv
import math
import json
import re


def classify(ledger, rows):
    if not rows:
        return 'empty'
    if re.fullmatch(r'fleet(?:[A-Z]+|[0-9]+)', ledger.parent.name):
        required = {'id', 'runtime', 'sha256', 'proofs', 'modes'}
        kind = 'fleet'
    else:
        required = {'id', 'capture_stage', 'physics_stage', 'audit_stage', 'status', 'pck_sha256'}
        kind = 'building'
    if not required.issubset(rows[0]):
        raise ValueError(f'Unexpected {kind} decision format in {ledger}')
    return kind


def check_braking(rows, key, delta):
    # The long departure from the Swit apron accelerates past the cockpit
    # photo. Compare the last pre-brake sample and the braking frame.
    before = [r for r in rows if r['id'] == 'brake_begin/'+key]
    after = [r for r in rows if r['id'] == 'fleet/'+key+'_brake']
    if len(before) != 1 or len(after) != 1:
        return False
    a,b = before[0],after[0]
    if any((r['mode'],r['model']) != (1,int(key[3:])) for r in (a,b)):
        return False
    change = abs(a['mps']) - abs(b['mps'])
    return (a['frame'] < b['frame'] and a['time_us'] < b['time_us']
            and math.isfinite(change) and change > 0 and math.isclose(change,delta,abs_tol=1e-5))


def verified_vehicle(row, record, build, audit, digest):
    if not build or record.get('runtime') != build or row.get('id') != record.get('id'):
        return False
    if hashlib.sha256(json.dumps(row, sort_keys=True).encode()).hexdigest() != record['sha256']:
        return False
    stage = row['etap']
    key = 'skate' if row['id'] == 'board' else row['id']
    expected_modes = [2] if key == 'skate' else [0, 1]
    proofs = json.loads(record['proofs'])
    required = {f'{stage}/{name}' for name in ('fleet.log', 'fleet.json', 'telemetry.jsonl', 'checks.csv', 'scores.csv')}
    if not required.issubset(proofs) or json.loads(record['modes']) != expected_modes:
        return False
    if not any(k.startswith(f'{stage}/fleet/{key}_') and k.endswith('.jpg') for k in proofs):
        return False
    if row['status'] == 'PASS' and int(row['wyglad'] or -1) < 80:
        return False
    for name, checksum in proofs.items():
        path = (audit / name).resolve()
        if not path.is_relative_to((audit / stage).resolve()) or not checksum or digest(path) != checksum:
            return False
    if key.startswith('car') and row['status']=='PASS' and stage not in ('fleetL','fleet2'):
        with (audit/stage/'checks.csv').open(encoding='utf-8-sig') as file:
            checks = [r for r in csv.DictReader(file) if r['id']==key and r['runtime']==build]
        if len(checks)!=1:
            return False
        with (audit/stage/'telemetry.jsonl').open(encoding='utf-8-sig') as file:
            samples = [json.loads(line) for line in file if line.strip()]
        return check_braking(samples,key,float(checks[0]['brakeDelta']))
    return True
