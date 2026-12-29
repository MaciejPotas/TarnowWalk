"""Separate fleet review evidence from building decisions for one export."""
import hashlib
import json
import re


def classify(ledger, rows):
    if not rows:
        return 'empty'
    if re.fullmatch(r'fleet[A-Z]+', ledger.parent.name):
        required = {'id', 'runtime', 'sha256', 'proofs', 'modes'}
        kind = 'fleet'
    else:
        required = {'id', 'capture_stage', 'physics_stage', 'audit_stage', 'status', 'pck_sha256'}
        kind = 'building'
    if not required.issubset(rows[0]):
        raise ValueError(f'Unexpected {kind} decision format in {ledger}')
    return kind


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
    return True
