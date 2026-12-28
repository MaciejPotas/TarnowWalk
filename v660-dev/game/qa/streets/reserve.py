"""Arrange rendering time without skipping or aborting any physics case."""
import argparse,time
from evidence import base
parser=argparse.ArgumentParser()
parser.add_argument('seconds',type=int,help='Time from now, or zero to clear the reservation')
parser.add_argument('--exclusive',action='store_true',help='Wait on all new physics launches. By default, allow two street workers.')
args=parser.parse_args()
deadline=str(time.time()+args.seconds)
for name,value in [('render_until',deadline),('reserved_until',deadline if args.exclusive else '0')]:
    path=base/(name+'.txt')
    temp=path.with_suffix('.tmp')
    temp.write_text(value,encoding='ascii')
    temp.replace(path)
print('Active campaign limit',0 if args.exclusive else 2,'for',args.seconds,'seconds')