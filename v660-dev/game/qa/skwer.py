"""Two upper windows and a vent at the blind return. Three unobstructed lanes."""
import json
from pathlib import Path
import sys

def check(log):
    def records(key):
        return [json.loads(v[len(key):]) for v in log.splitlines() if v.startswith(key)]
    (windows,width),=records("TW_INN_WEST ")
    lanes,=records("TW_INN_PATH ")
    if abs(width-35.361585)>.001 or windows!=[[6,0,2.211,8.574,1.091,1.943],
          [6,1,2.211,12.048,1.117,1.893],[6,2,2.211,14.525,.411,.719]]:
        raise ValueError('west gable')
    if any(v[0]=='E090' and v[1] in (0,1,2,3,4,5,6,16,17,18) for v in records("TW660 door paving ")):
        raise ValueError('false entrance on the west wall')
    if len(lanes)!=3 or not all(len(lane)==149 and all(3.63<y<4.62 for y in lane) for lane in lanes):
        raise ValueError('missing terrain')
    step=max(abs(a-b) for lane in lanes for a,b in zip(lane,lane[1:]))
    if step>.04 or any(max(row)-min(row)>.22 for row in zip(*lanes)):
        raise ValueError('path slope')
    return dict(capsules=447,max_step=round(step,6),side_windows=2,side_vents=1)

if __name__=="__main__":
    print(check(Path(sys.argv[1]).read_text("utf-8-sig")))
