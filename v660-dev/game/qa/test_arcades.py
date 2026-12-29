"""Visible joinery and measured contact profiles on a complete Windows export."""
import json
import unittest


def need(ok, what):
    if not ok:
        raise ValueError(what)


def check_impacts(data, expected):
    by_point = {(x,y):(name,depth) for x,y,name,depth in data}
    need(len(data)==len(by_point) and by_point.keys()==expected.keys(), 'coverage')
    for cell,(owner,depth) in by_point.items():
        name,z = expected[cell]
        need(owner==name and abs(depth-z)<.001, (cell,owner,depth,name,z))


def arch():
    expected={}
    for x in [1.32,1.96,2.77,3.21,4.22,4.96]:
        for y in [4.05,5.21,6.12,7.15]:
            if y>6.73 or not 1.746<x<4.643:
                expected[x,y]='District walls',0.
            elif 2.123<x<3.629:
                expected[x,y]='Walowa4Entry2876_5075',-1.07
            else:
                expected[x,y]='Walowa4Entry3195_5225',-1.37
    return expected


def pier():
    stations={4.304:(.3415,.285),4.538:(.3415,.24),4.726:(.3415,.285),5.44786:(.517,0.)}
    return {(x,y):('MarketContact_03',base if y==.31 else face)
            for x,(base,face) in stations.items() for y in [.31,1.12,1.65,2.073]}


def inspect(log,samples):
    def read(prefix):
        line, = [s for s in log.splitlines() if s.startswith(prefix)]
        return json.loads(line[len(prefix):])
    check_impacts(read('W4 test '),arch())
    check_impacts(read('TW660 gallery profile '),pier())
    original,changed,cut=read('TW660 W4 opening ')
    need(original==10311 and changed-original==18 and len(set(cut))==2, 'two triangles replaced by eight')
    for key,count in [('D7D2',6),('E174',33),('DB7A',9)]:
        row=samples[key]
        need(row['samples']==row['direct_contacts']==row['ground']==count and
             not row['unverified_edges'] and not row['issues'],key)
    windows,clear=read('TW660 WSD returns ')
    need(windows==57 and .14<clear<.18,'tower and upper window clearance')
    bays,street,transom,lintel=read('TW660 Bernardynska 4 ')
    need(bays==5 and transom-street>2.1 and lintel-transom>.55,'transom')
    count,balconies,w,grade=read('TW660 Urszulanska ')
    need((count,balconies)==(15,3) and 14.93<w<14.94 and -5<grade<-4,'Urszulanska 27')
    n,length,ground,eave=read('TW660 Shops5 ')
    need(n==8 and 18.9<length<19 and abs(eave-ground-12.3)<.001,'Lwowska')
    return dict(pier=len(pier()),gate=len(arch()),rotunda=windows,clearance=clear,
                urszulanska=count,balconies=balconies,lwowska=n)


class Frontages(unittest.TestCase):
    def test_old_plane_would_obstruct_the_door(self):
        points=arch()
        data=[[x,y,name,z] for (x,y),(name,z) in points.items()]
        check_impacts(data,points)
        data[8][2:]=['District walls',0.]
        self.assertRaises(ValueError,check_impacts,data,points)

    def test_pier_rejects_missing_or_duplicated_samples_and_flat_contact(self):
        points=pier()
        data=[[x,y,name,z] for (x,y),(name,z) in points.items()]
        check_impacts(data,points)
        for out in [data[:-1], data+[data[0]], data[:-1]+[data[2]]]:
            self.assertRaises(ValueError,check_impacts,out,points)
        data[-1][-1]=.305
        self.assertRaises(ValueError,check_impacts,data,points)
