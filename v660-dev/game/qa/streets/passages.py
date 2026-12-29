"""Connected arcs through covered passages. Do not respawn at a wall or junction."""
import math
chains={
    'Basztowa':['913967054','913956783','913956784'],
    'Tertila':['-913947230','913947231','913947232','913947233','913947234'],
    'Podcienia':['913956777','1226005906','1226005903'],
    'Swit':['177800672','177800673'],
}

def linked(ways):
    result={}
    for name,ids in chains.items():
        path=[]
        for item in ids:
            segment=ways[item.lstrip('-')][2]
            if item.startswith('-'):segment=segment[::-1]
            if path and math.dist(path[-1],segment[0])>.001:
                raise ValueError(f'{name} broken connection at {item}')
            path.extend(segment[1:] if path else segment)
        kind='service' if all(ways[i.lstrip('-')][1]=='service' for i in ids) else 'footway'
        result['LINK-'+name]=[name,kind,path,'']
    return result
