import re
SZ={'byte':1,'char':1,'boolean':1,'shortint':1,'integer':2,'word':2,'longint':4,'pointer':4,'real':6,'file':128,'text':256}
RECS={}
class T:
    def __init__(s,k,*a): s.k=k; s.a=a
    @property
    def size(s):
        k=s.k
        if k in SZ: return SZ[k]
        if k=='string': return s.a[0]+1
        if k=='array': return (s.a[1]-s.a[0]+1)*s.a[2].size
        if k=='rec': 
            r=RECS[s.a[0].lower()]; return r[-1][1]+r[-1][2].size if r else 0
        if k=='ptr' or k=='pointer': return 4
        if k=='fileof': return 128
        if k=='set': return 32
        if k=='regs': return 20
        raise Exception(k)
    def __str__(s):
        k=s.k
        if k=='string': return 'string' if s.a[0]==255 else f'string[{s.a[0]}]'
        if k=='array': return f'array[{s.a[0]}..{s.a[1]}] of {s.a[2]}'
        if k=='rec': return s.a[0]
        if k=='ptr': return '^'+str(s.a[0]) if s.a[0] else 'pointer'
        if k=='fileof': return f'file of {s.a[0]}'
        if k=='set': return 'set of char'
        if k=='regs': return 'registers'
        return k
def parse(t):
    t=t.strip(); l=t.lower()
    if l in SZ: return T(l)
    if l=='string': return T('string',255)
    m=re.match(r'string\s*\[(\d+)\]$',l)
    if m: return T('string',int(m[1]))
    m=re.match(r'array\s*\[(.*?)\]\s*of\s+(.*)$',t,re.I|re.S)
    if m:
        r=parse(m[2])
        for d in reversed(m[1].split(',')):
            a,b=d.split('..'); r=T('array',int(a),int(b),r)
        return r
    m=re.match(r'file\s+of\s+(.*)$',t,re.I)
    if m: return T('fileof',parse(m[1]))
    if l.startswith('^'): return T('ptr',parse(t[1:]))
    if l.startswith('set of'): return T('set')
    if l=='registers': return T('regs')
    if l in RECS: return T('rec',t)
    raise Exception('type '+t)
AUTO={}
def _std():
    record('searchrec','fill:array[1..21] of byte;attr:byte;time:longint;size:longint;name:string[12]')
    record('datetime','year:word;month:word;day:word;hour:word;min:word;sec:word')

def autorec(name,size): AUTO[name.lower()]=(name,size); RECS[name.lower()]=[('raw',0,T('array',1,size,T('byte')))]
def record(name,body):
    f=[]; o=0
    for d in body.split(';'):
        if not d.strip(): continue
        ns,t=d.split(':',1); ty=parse(t)
        for n in ns.split(','): f.append((n.strip(),o,ty)); o+=ty.size
    RECS[name.lower()]=f

_std()
