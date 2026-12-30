"""Verify the live west survey on the original boundaries and actual camera positions."""
import json
import math
import unittest

from buildings import verify


OWNERS={"D749-8":[797],"D760-0":[699],"D760-1":[699],"D760-2":[599,699]}
CAMERAS={"D647","D889","D760","D749","osm-221182520","osm-910126414","osm-913610792","E154"}
COURT_CAMERAS={"CEA2","osm-221182652","osm-1034601500","DE05"}


def read(log,token):
    prefix="TW660 "+token+" "
    # Most audits read a handful of records from a multi-megabyte trace.
    # Seek the matching lines without allocating every other record.
    result=[]
    start=0
    while (at:=log.find(prefix,start))>=0:
        start=at+len(prefix)
        if at and log[at-1] not in "\r\n":continue
        end=log.find("\n",start)
        stop=len(log) if end<0 else end
        cr=log.find("\r",start,stop)
        if cr>=0:stop=cr
        result.append(json.loads(log[start:stop]))
        start=stop+1
    return result


def edge(key,rows):
    allowed={f"Krakowska/wall650_{n}/wall650_{n}_col" for n in OWNERS[key]}
    verify(len(rows)==19,"incomplete edge")
    seen=set()
    peak=0
    for i,(index,h,rays) in enumerate(rows,1):
        verify(i==index and -10<h<-5 and len(rays)==6,"station")
        for sample in rays:
            verify(sample is not None,"missing face")
            owner,offset,alignment=sample
            verify(owner in allowed and 0<=offset<.003 and .9999<alignment<1.00001,"offset or owner")
            peak=max(peak,offset)
            seen.add(owner)
    verify(seen==allowed,"missing wall tile")
    return dict(count=114,peak_error_m=peak,tiles=sorted(seen))


def approach(rows):
    verify(len(rows)==3,"entry stations")
    steps=[]
    for (offset,samples,blocked),expected in zip(rows,[-.42,0,.42]):
        verify(abs(offset-expected)<.001 and len(samples)==4 and blocked==["",""],"entry blocked")
        for j,sample in enumerate(samples):
            verify(sample and -12<sample[0]<10 and .95<sample[1]<=1.00001,"missing floor")
            if j:
                steps.append(abs(sample[0]-samples[j-1][0]))
    verify(max(steps)<.09,"approach discontinuity")
    return dict(clear=6,ground=12,max_step_m=max(steps))


def west(log,lots):
    (grade,lift,points,panels),=read(log,"D760 datum")
    verify(abs(grade+6.603)<.01 and abs(grade-lift+8.6859)<.0001 and points==31,"vertical registration")
    verify(panels=={"roof650_3":[14,0],"wall650_599":[20,20],"wall650_600":[4,4],
                    "wall650_699":[11,11]},"displaced neighbour")
    for key,count in [("D760",11),("D749",14),("E10D",5)]:
        lot=lots[key]
        verify(lot["direct_contacts"]==lot["ground"]==lot["samples"]==count and not lot["issues"],key)
    data,=read(log,"west survey")
    verify(set(data["edges"])==set(OWNERS) and set(data["entries"])=={"D760","D749","D7CC"},"west")
    osm,gml,common=data["areas"]
    verify(abs(osm-758.1596055)<.004 and abs(gml-814.8139)<.004 and 751.15<common<751.19,
           "wrong footprints")
    return dict(grade=grade,lift=lift,points=points,panels=panels,
                areas=data["areas"],overlap_larger=common/max(osm,gml),
                edges={k:edge(k,rs) for k,rs in data["edges"].items()},
                entries={k:approach(rs) for k,rs in data["entries"].items()})


def additional_cameras(files):
    cameras=set()
    if "v660/closed_doors.gd" in files:cameras.update(["DC31","DC32","DC33","DC34"])
    if "v660/storefronts.gd" in files:cameras.update(["DCF8","DCF9","DCFA","E08C","E08E","E0B4","D648"])
    if "v660/savings.gd" in files:cameras.add("E167")
    if "v660/drive_checks.gd" in files:cameras.add("D7CC")
    if "v660/court_survey.gd" in files:cameras.update(COURT_CAMERAS)
    if "v660/planty_ticket.gd" in files:cameras.add("osm-1570125472")
    if "v660/passage_survey.gd" in files:cameras.update(["D887","D888"])
    if "v660/rynek5_bay.gd" in files:cameras.add("DD20")
    if "v660/rynek2_wing.gd" in files:cameras.add("DD51")
    if "v660/pavilion_pair.gd" in files:cameras.update(["osm-229322837","osm-942539756"])
    if "v660/market_checks.gd" in files:
        cameras.update(["E3B3","E3B4","E424","DDC3","E2B5","DDB2","DDE6","DE03","E16F"])
    if "v660/smolik.gd" in files and "Smolik_Masonry" in files["v660/smolik.gd"].read_text("utf8"):
        cameras.add("D678")
    if "v660/geometry_cache.gd" in files and "WSD_Garden_DDB9" in files["v660/geometry_cache.gd"].read_text("utf8"):
        cameras.add("DDB9")
    if "v660/geometry_cache.gd" in files and "Zydowska_4_D76E" in files["v660/geometry_cache.gd"].read_text("utf8"):
        cameras.add("D76E")
    if "v660/district.gd" in files and "func stair_return(" in files["v660/district.gd"].read_text("utf8"):
        cameras.update(["D63D","DB7B"])
    if "v660/motion_academy.gd" in files and "AcademyLantern" in files["v660/motion_academy.gd"].read_text("utf8"):
        cameras.add("DD1B")
    if "v660/geometry_cache.gd" in files and "Bernardynska_24a_Apse" in files["v660/geometry_cache.gd"].read_text("utf8"):
        cameras.update(["twB24","twB24a","E86D"])
    if "v660/door_audit.gd" in files:
        from test_door_audit import ids
        cameras.update(ids(files["v660/door_audit.gd"]))
    return cameras


def camera_checks(log,frames,extra=None):
    cameras=CAMERAS | (extra or set())
    expected={k for k in frames if k.startswith("views/") and k[6:].rsplit("-",1)[0] in cameras}
    checks={}
    for key,point,radius,blocked,rays in read(log,"camera gap"):
        verify(key in expected and key not in checks and len(rays)==16 and abs(radius-.23)<.00001
               and math.dist(frames[key]["camera"],point)<.001,key)
        hits=[hit for hit in rays if hit]
        verify(all(0<=dist<=3.001 and owner for dist,owner in hits),"camera distance")
        checks[key]=dict(radius=radius,blocked=blocked,nearest=min(hits,default=None))
    verify(checks.keys()==expected,"camera coverage")
    return checks


def all_cameras(root,tag,sha,extra):
    from buildings import digest,rows,unique
    from capture_districts import groups
    folder=root/("series"+tag)
    frames={}
    checks={}
    for label,ids,offset,_ in groups(tag):
        sector=root/label
        verify((sector/"pck.sha256").read_text().strip()==sha,label)
        subset=unique(rows(sector/f"view-{offset:04}.jsonl"))
        expected={"views/"+key+"-"+angle for key in ids for angle in ("front","left","right","detail","control")}
        verify(expected=={k for k in subset if k.startswith("views/")} and not frames.keys() & subset.keys(),label)
        frames.update(subset)
        if folder.exists():
            verify(digest(sector/"engine.log")==digest(folder/"engine.log"),label)
        else:
            checks.update(camera_checks((sector/"engine.log").read_text("utf-8-sig"),subset,extra))
    if folder.exists():
        verify((folder/"pck.sha256").read_text().strip()==sha and
               frames==unique(rows(folder/"view-0000.jsonl")),"sector telemetry mismatch")
        checks=camera_checks((folder/"engine.log").read_text("utf-8-sig"),frames,extra)
    verify(len(checks)==5*len(CAMERAS | (extra or set())),"incomplete camera survey")
    return checks


class WestTests(unittest.TestCase):
    def test_owner_and_offset(self):
        rows=[[i,-6.5,[["Krakowska/wall650_699/wall650_699_col",0.,1.] for _ in range(6)]]
              for i in range(1,20)]
        self.assertEqual(edge("D760-0",rows)["count"],114)
        for i,bad in enumerate(["other",.01,.92]):
            ray=rows[1][2][2]
            old=ray[i]
            ray[i]=bad
            self.assertRaises(ValueError,edge,"D760-0",rows)
            ray[i]=old
        self.assertRaises(ValueError,edge,"D760-2",rows)

    def test_approach(self):
        rows=[[x,[[0,1] for _ in range(4)],["",""]] for x in [-.42,0,.42]]
        self.assertEqual(approach(rows)["clear"],6)
        rows[1][2][0]="wall"
        self.assertRaises(ValueError,approach,rows)
        rows[1][2][0]=""
        rows[2][1][1][0]=.35
        self.assertRaises(ValueError,approach,rows)

    def test_capture_link(self):
        row=["views/D647-front",[7,4,0],.23,["object"],[None]*16]
        frames={row[0]:dict(camera=row[1])}
        log="TW660 camera gap "+json.dumps(row)
        self.assertEqual(camera_checks(log,frames)[row[0]]["blocked"],["object"])
        self.assertRaises(ValueError,camera_checks,"",frames)
        frames[row[0]]["camera"]=[7,4,.02]
        self.assertRaises(ValueError,camera_checks,log,frames)
