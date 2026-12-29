"""Cross-check real wall impacts at the cathedral and the WSD roof profile."""
import json
import math
import unittest
from pathlib import Path


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def check_return(data,old):
    expected={(i,j,h,s) for i in [0,1] for j in range(1,20)
              for h in [7.03,7.53,8.17,8.91,9.52] for s in (-1,1)}
    require(len(data)==len(expected) and {tuple(r[:4]) for r in data}==expected,"corner coverage")
    for *_,owner,error in data:
        require(owner=="OldTownEast/ParishGMLWalls" and 0<=error<=.002,"corner impact")
    require(old==[[n,""] for n in range(1,20)],"old collision still present")


def north(first,last,data):
    ax,az=143.070404,-119.413162
    ux,uz=110.645-ax,-124.788-az
    length=math.hypot(ux,uz)
    ux,uz=ux/length,uz/length
    require(len(data)==19,"north stations")
    for j,(index,x,gap,hits) in enumerate(data,1):
        a,b=[(v*(20-j)+w*j)/20 for v,w in zip(first,last)]
        projection=(a-ax)*ux+(b-az)*uz
        across=(a-ax)*(-uz)+(b-az)*ux
        require(j==index and .072<x<length-.072 and abs(x-projection)<.0001 and
                .195<gap<1.085 and abs(gap-(.2065-across))<.0001,"plaster offset")
        require([h for h,_,_ in hits]==[8.29,9.12,9.68,10.38,11.06],"north levels")
        for h,owner,error in hits:
            require(owner=="OldTownEast/BiblosNorth" and 0<=error<=.002,"north contact")


def check_parish(log,samples,folder):
    def read(prefix):
        val, = [line[len(prefix):] for line in log.splitlines() if line.startswith(prefix) and not line.startswith("TW660 WSD returns ")]
        return json.loads(val)
    require(read('PARISH_WALL_SWAP ')==[2]*14,'unexpected triangle swap')
    check_return(*read('TW660 parish corner '))
    r, = [r for key,r,*_ in json.loads((folder/'parcels.json').read_bytes()) if key=='D718']
    for i in [4,5]:
        record=read('TW660 Biblos '+str(i)+' ')
        require(record['valid'] is True,'bookshop')
        north(r[i-1],r[i],record['data'])
    for k,n in [('D717',5),('D718',11),('DDB9',52),('D400',4)]:
        row=samples[k]
        require(not row['issues'] and not row['unverified_edges'] and
                row['samples']==row['direct_contacts']==row['ground']==n,k)
    peaks,windows,planes=read('TW660 WSD ')
    require(len(peaks)==13 and windows==331 and planes==22,"seminary sections")
    # Heights in the existing Survey backdrop of district.glb.
    for (x,y),expected in zip(peaks,[16.334,16.304,16.304,16.384,16.234,16.294,16.304,
                                     16.284,16.274,16.264,16.274,16.294,16.304]):
        require((3.1<x<3.5 or 10<x<10.35) and abs(y-expected)<.001,"gable")
    return dict(corner=380,retired=19,north=190,gables=len(peaks),sashes=windows)


class ReturnChecks(unittest.TestCase):
    def test_corner(self):
        old=[[n,""] for n in range(1,20)]
        records=[[i,j,h,s,"OldTownEast/ParishGMLWalls",0.] for i in [0,1] for j in range(1,20)
                 for h in [7.03,7.53,8.17,8.91,9.52] for s in (-1,1)]
        check_return(records,old)
        self.assertRaises(ValueError,check_return,records[1:]+records[-1:],old)
        old[7][1]="approaches/Approach walls"
        self.assertRaises(ValueError,check_return,records,old)
        old[7][1]=""
        records[15][-1]=.521
        self.assertRaises(ValueError,check_return,records,old)

    def test_empty_profile(self):
        with self.assertRaises(ValueError):
            north((1,1),(2,2),[])

