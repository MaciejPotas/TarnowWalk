"""Calibrate ground-level openings against physical samples captured by clearance.gd."""
from evidence import base,sha,write
from supports import openings
import collections,json,math,sys
from pathlib import Path
SKIP={'DC4C','D6B0'} # Measured stoops and matching portals.
def fit(root,source):
    site=base/'clearance'/source
    tables=['facets','elevations']
    for name in tables:
        expected=site/'changes'/'v660'/(name+'.json')
        assert sha(expected)==sha(root/'v660'/expected.name),name
    ledger=site/'eave-datums.jsonl'
    lookup={(r['file'],r['idx']):r for r in map(json.loads,ledger.read_bytes().splitlines())}
    excluded=[p[0][0]for p in json.loads((root/'v660'/'rebase.json').read_bytes())]
    fitted={}
    count=collections.Counter()
    for code,file,idx,a,b,rows in openings(ledger,excluded):
        if code in SKIP:continue
        region=lookup[file,idx]
        for j,i,door,t,w,base_y,h in rows:
            if j:continue
            taps=[r[0]for r in region['profiles'][i] if r and r[1]>.8]
            if len(taps)<5:continue
            low=min(taps);high=max(taps)
            cap=region['row'][8]
            # Threshold and sill visible at the highest adjacent sample.
            # Keep the existing head aligned where it leaves usable height.
            if door:
                if -.026<base_y-high and base_y-low<.171:continue
                foot=high+.038
                door_h=min(2.84,max(1.834,base_y+h-foot),cap-foot-.338)
                if door_h<1.78:
                    # Small yard service hatch below the rear eaves.
                    assert code=='DC75'
                head=foot+door_h
            else:
                if base_y-high>.101:continue
                foot=high+.153
                head=max(foot+.483,base_y+h)
            assert foot+.425<head<cap-.08,(code,file,idx,i,foot,head,cap)
            record=[int(door),round(foot,4),round(head-foot,4),round(low,4),round(high,4)]
            fitted.setdefault(file[0]+str(idx),{})[str(i)]=record
            count['doors'if door else 'windows']+=1
    write(root/'v660'/'motion_thresholds.json',dict(ledger=sha(ledger),openings=fitted))
    path=root/'v660'/'courtyards.gd'
    gd=path.read_text(encoding='utf-8')
    def single(a,b):
        nonlocal gd
        assert gd.count(a)==1,a
        gd=gd.replace(a,b)
    single(' rows.append_array(',''' var facets_count=rows.size()
 var floors=JSON.parse_string(FileAccess.get_file_as_string("res://v660/motion_thresholds.json")).openings
 var risers=d.material("897f70",.82)
 rows.append_array(''')
    single(' for r in rows:', ''' for row_i in rows.size():
  var r=rows[row_i]
  var references=floors.get(("f"+str(row_i)) if row_i<facets_count else ("e"+str(row_i-facets_count)),{})''')
    single('    var c=mid+axis*x+Vector3.UP*y','''    var c=mid+axis*x+Vector3.UP*y
    var dimensions=references.get(str(i),null) if level==0 else null''')
    single('     var h=minf(rowsize*.843,2.624)','''     var h=minf(rowsize*.843,2.624)
     if dimensions!=null:
      assert(dimensions[0]==1)
      c.y=dimensions[1]
      h=dimensions[2]
      var base_height=c.y-dimensions[3]+.106
      d.box(c+front*.295-Vector3.UP*(base_height*.5),Vector3(w+.214,base_height,.565),risers,yaw)
      if base_height>.25:
       var curb=d.barrier(c+front*.295-Vector3.UP*(base_height*.5),Vector3(w+.214,base_height,.565))
       curb.name="EntrySill_"+r[0]+"_"+str(row_i)+"_"+str(i)
       curb.rotation.y=yaw''')
    single('    var pos=c+Vector3.UP*rowsize*(.64 if low else .499)','''    var pos=c+Vector3.UP*rowsize*(.64 if low else .499)
    if dimensions!=null:
     assert(dimensions[0]==0)
     h=dimensions[2]
     pos.y=dimensions[1]+h*.5''')
    path.write_text(gd,encoding='utf-8')
    print("Physical grade",count)
    return ['v660/motion_thresholds.json','v660/courtyards.gd']
