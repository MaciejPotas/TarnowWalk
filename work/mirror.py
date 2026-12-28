"""Orthographic reflection layers, derived solely from the city meshes.
The camera-independent depth split separates the cafe from the far frontage.
"""
from pathlib import Path
import numpy as np
import subprocess
import tempfile
from read import surfaces

def reflection_field(folder):
    layers = []
    for node, i, name, color, tex, vertices, _, _, ids in surfaces(str(folder)):
        cafe = node == 'City/Cafe Tramwaj'
        if not (cafe or node.endswith(('E2C1','DC67','DB25','D655','E880','D652','D654','9228493124'))):
            continue
        p = vertices - [-.5, 0., 6.17]
        local = p @ np.array([[.908136,0,-.418674],[0,1,0],[-.418674,0,-.908136]])
        # Premultiplied linear radiance, divided by opacity only at composition.
        rgb = (.045,.051,.073)
        if 'roof' in name: rgb=(.10,.125,.18)
        if 'sill' in name or 'ivory' in name: rgb=(.12,.135,.17)
        if 'iron' in name or 'bark' in name or 'bronze' in name: rgb=(.012,.013,.024)
        if any(s in name for s in ['pane','glass','interior','shop','blind']):
            rgb=(.018,.031,.053)
        if cafe:
            rgb = {2:(.26,.023,.017),4:(.73,.35,.116),5:(.25,.182,.13),
                   6:(.087,.119,.162),12:(1.,.72,.41)}.get(i,(.018,.02,.026))
        tri = local[ids].reshape(-1,9)
        params=np.broadcast_to((*rgb,float(cafe or node.endswith('9228493124'))),(len(tri),4))
        layers.append(np.hstack((tri,params)))
    with tempfile.TemporaryDirectory() as tmp:
        exe=Path(tmp)/'reflection'
        subprocess.run(['g++','-std=c++17','-O3','-ffp-contract=off',
                        Path(__file__).with_name('mirror.cpp'),'-o',exe],check=True)
        data = np.ascontiguousarray(np.concatenate(layers),dtype='f')
        blob = subprocess.run([exe],input=data.tobytes(),stdout=subprocess.PIPE,check=True).stdout
        if len(blob)!=2048*1024*4: raise ValueError('Reflection atlas size')
        pixel = np.frombuffer(blob,'u1').reshape(2,512,2048,4)
        if np.min((pixel[:,:,:,3]!=0).sum(axis=(1,2)))<1000: raise ValueError('Missing skyline or tram')
        return blob
