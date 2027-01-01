"""Identify both street surveys in C169 and retain support for older logs."""
ZAK=(99,99,99,37,37)
ZYD=(135,75,76,76,70,25,29,29,29,3,3,3,22)

def paths(records,expected,local):
    # C169 wrote two TW_Z8_FOOT lines. They differ in route count and
    # every route's sample schema. Never infer identity from log order.
    result={}
    for group in records:
        shape=tuple(map(len,group))
        if shape not in (ZAK,ZYD) or shape in result:
            raise ValueError('unknown or duplicate Z8 tracks')
        result[shape]=group
    if expected not in result or (local and len(result)!=1):
        raise ValueError('missing or mixed Z8 tracks')
    return result[expected]
