"""Type inference and Pascal emission for a scanned program."""
import sys,collections,re,os,glob
from struct_ import *
import types_ as ty
from types_ import T,parse,RECS
sys.setrecursionlimit(8000)
NUM={'byte','shortint','integer','word','longint'}
def walk(n,f):
    if isinstance(n,N):
        f(n)
        for a in n.a: walk(a,f)
    elif isinstance(n,(tuple,list)):
        for a in n: walk(a,f)
def walkt(n,f):
    """walk without descending into temporary-result addresses"""
    if isinstance(n,N):
        f(n)
        for a in (n.a[1:] if n.op in('sval','setv') else n.a): walkt(a,f)
    elif isinstance(n,(tuple,list)):
        for a in n: walkt(a,f)
class UF:
    def __init__(s): s.p={}; s.v=collections.defaultdict(collections.Counter)
    def f(s,x):
        while s.p.get(x,x)!=x: x=s.p[x]
        return x
    def u(s,a,b):
        a,b=s.f(a),s.f(b)
        if a!=b: s.p[a]=b; s.v[b].update(s.v.pop(a,{}))
    def vote(s,k,t,w=1): s.v[s.f(k)][t]+=w

class Gen:
    def __init__(g,name,seg_units=None):
        g.p=p=build(Prog(name)); g.name=name; g.ok,g.bad=scan_all(p)
        g.uf=UF(); g.gvars={}; g.pnames={}; g.lovr=collections.defaultdict(dict); g.sig={}; g.unames={}; g.rtlsegs=set(); g.uinit={}; g.opt={}; g.subs=[]; g.nest=set(); g.uextra=collections.defaultdict(list); g.userrec={}; g.vrange=(0,0); g.own={}; g.gseg=None; g.exports=set(); g.uorder=[]; g.sigs=[]; g.tunit=None; g.pval=collections.defaultdict(list); g.crange=(0,0); g.guname='GLOB'; g.strg=set(); g.CA={}; g.fovr={}
        g.procs={(s.seg,e):q for s in p.segs.values() for e,q in s.procs.items()}
        g.load(f'{ROOT}/re/common.txt'); g.load(f'{ROOT}/re/{name}_shared.txt',1); g.load(f'{ROOT}/re/{name}.txt'); name=='OOII' and [g.load(x) for x in glob.glob(f'{ROOT}/re/*_exports.txt')]; g.frames(); g.overrides(); g.regions()
        for r in range(2): g.infer(); g.retype()
    # ---- database
    def load(g,fn,fixed=0):
        if not os.path.exists(fn): return
        txt=open(fn).read(); txt=re.sub(r'(?m)^#.*$','',txt)
        for m in re.finditer(r'(?ms)^type\s+(\w+)\s*=\s*record(.*?)^end',txt): ty.record(m[1],m[2]); g.userrec[m[1]]=RECS[m[1].lower()]; fixed and ty.AUTO.pop(m[1].lower(),0)
        txt=re.sub(r'(?ms)^type\s+(\w+)\s*=\s*record(.*?)^end;?','',txt)
        for l in txt.split('\n'):
            w=l.split(None,3)
            if not w: continue
            if w[0]=='var': o=int(w[1],16); g.gvars[o]=(w[2],parse(w[3]))
            elif w[0]=='unit': g.unames[int(w[1],16)]=w[2]
            elif w[0]=='rtl': g.rtlsegs.add(int(w[1],16))
            elif w[0]=='consts': g.crange=(int(w[1],16),int(w[2],16))
            elif w[0]=='pval': a=l.split(); s,o=a[1].split(':'); g.pval[(int(s,16),int(o,16))].append((int(a[2],16),int(a[3])))
            elif w[0]=='own': a=l.split(); g.own[int(a[1],16)]=[int(x,16) for x in a[2:6]]
            elif w[0]=='export': a,b=w[1].split(':'); g.exports.add((int(a,16),int(b,16)))
            elif w[0]=='sig': a,b=w[1].split(':'); g.sigs.append(((int(a,16),int(b,16)),l.split(None,2)[2]))
            elif w[0]=='uorder': g.uorder=[int(x,16) for x in l.split()[1:]]
            elif w[0]=='typeunit': g.tunit=int(w[1],16)
            elif w[0]=='glob': g.gseg=int(w[1],16)
            elif w[0]=='vars': g.vrange=(int(w[1],16),int(w[2],16))
            elif w[0]=='fld': a=l.split(None,4); g.fovr.setdefault(a[1].lower(),[]).append((int(a[2]),a[3],parse(a[4])))
            elif w[0]=='nest': s,o=w[1].split(':'); g.nest.add((int(s,16),int(o,16)))
            elif w[0]=='sub': a=l.split('|'); g.subs.append((int(a[0].split()[1],16),a[1],a[2]))
            elif w[0]=='opt': g.opt[w[1] if w[1]=='M' else int(w[1],16)]=w[2]
            elif w[0]=='extra': g.uextra[int(w[1],16)].append(l.split(None,2)[2])
            elif w[0]=='rec': ty.autorec(w[1],int(w[2]))
            elif w[0]=='proc': s,o=w[1].split(':'); g.pnames[(int(s,16),int(o,16))]=w[2]; 
            elif w[0]=='local': s,o=w[1].split(':'); a=w[3].split(None,1); d=w[2] if w[2]=='res' else int(w[2],16); g.lovr[(int(s,16),int(o,16))][d]=(a[0],parse(a[1]) if len(a)>1 else None)
    def overrides(g):
        """hand-written procedure texts re/ovr/PROG_SEG_OFF.pas; the first statement is the header"""
        OV=[(tuple(int(x,16) for x in os.path.basename(fn)[:-4].split('_')[1:]),open(fn).read().rstrip('\n').split('\n')) for fn in glob.glob(f'{ROOT}/re/ovr/{g.name}_*.pas')]
        for k,tx in OV+[(k,[t]) for k,t in g.sigs]:
            q=g.procs[k]; h=re.match(r'(?is)\s*(procedure|function)\s+(\w+)\s*(?:\((.*?)\))?\s*(?::\s*([\w\[\]]+))?\s*;',tx[0])
            g.pnames[k]=h[2]; q.ovr=tx; q.err=None; q.serr=None; q.key=k; q.far=q.ins[-1].mnemonic==M.RETF; q.base=6 if q.far else 4; q.nested=None
            L=[]
            for part in (h[3] or '').split(';'):
                if not part.strip(): continue
                md='v'; ns,t=part.split(':'); ns=ns.strip()
                if ns.lower().startswith('var '): md='r'; ns=ns[4:]
                if ns.lower().startswith('const '): md='c'; ns=ns[6:]
                for n in ns.split(','): L.append((n.strip(),parse(t),md))
            q.params=[]; q.pv={}; off=q.base
            for n,t,md in reversed(L):
                z=4 if md!='v' or t.k in('string','array','rec') else max(2,t.size)
                kd='ref' if md!='v' else ('vstr',0,t.size-1) if t.k=='string' else t.size
                q.params.insert(0,(off,z,kd)); q.pv[off]=(n,t,md); off+=z
            q.nparam=off-q.base; q.lv=[]; q.lvd={}; q.vars=[]; q.rt=parse(h[4]) if h[4] else None; q.res=q.rt.size if h[4] else 0
            q.sc=type('X',(),dict(items=[],strcopies=[],splus=None,retn=0,main=False,temps=[],strs=[],res=q.res))(); q.lf={}; q.st=None; q.tree=[]
    def pname(g,k): return g.pnames.get(k) or f'P{k[0]:04X}_{k[1]:04X}'
    # ---- frames & params
    def frames(g):
        for k,q in g.procs.items(): q.key=k; q.serr=None
        for k,q in g.procs.items():
            if q.err: continue
            sc=q.sc; q.far=q.ins[-1].mnemonic==M.RETF
            q.base=(6 if q.far else 4)+(2 if q.nested else 0); n=sc.retn-(2 if q.nested else 0); q.nparam=n
            facts=collections.defaultdict(set); q.idx=collections.defaultdict(set)
            q.key=k
        # collect frame facts, including accesses from nested procedures
        for k,q in g.procs.items():
            if q.err: continue
            q.lf=getattr(q,'lf',None) or collections.defaultdict(set)
        for k,q in g.procs.items():
            if q.err: continue
            def f(m):
                if m.op=='m':
                    r=g.frame_of(q,m)
                    if r: r[0].lf[r[1]].add((m.z,m.a[3] is not None))
                if m.op=='sval' or m.op=='setv':
                    a=m.a[0]
                    if a.op=='m' and a.a[0]=='l' and m.op=='setv': sc_.temps.append((a.a[2]+32,32))
            sc_=q.sc
            for m in sc_.strs:
                r=g.frame_of(q,m)
                if r: r[0].__dict__.setdefault('strl',set()).add(r[1]+(1 if m.a[3] is not None and 0 else 0)) if m.a[3] is None else None
                elif m.a[0]=='g' and m.a[3] is None: g.strg.add(m.a[2])
            for it in q.sc.items: walkt(it.v,f)
            if q.sc.temps: q.tmps=1; q.tmax=max(q.sc.temps)[0]
        # constant long stores split in two word stores
        for k,q in g.procs.items():
            if q.err: continue
            for it in q.sc.items:
                if it.k!='s': continue
                P=[]
                if it.v[0]=='recio' and it.v[2].op=='m' and it.v[2].a[0]=='g':
                    r=g.gvars.get(it.v[2].a[2]); P=[(it.v[3],r[1].a[0] if r and r[1].k=='fileof' else None)]
                if it.v[0]=='r:=':
                    for a,b in((it.v[1],it.v[2]),(it.v[2],it.v[1])):
                        if b.op=='m' and b.a[0]=='g' and b.a[3] is None and b.a[2] in g.gvars: P.append((a,g.gvars[b.a[2]][1]))
                for m,t in P:
                    if t is None or t.k!='rec' or m.op!='m' or m.a[3] is not None: continue
                    r=g.frame_of(q,m)
                    if r and r[1]<0 and r[1] not in g.lovr[r[0].key]: g.lovr[r[0].key][r[1]]=(f'l{-r[1]:X}',t)
        # file element types follow the variables moved through them
        RP=[]; KT={}
        def ky(q,m):
            if m.op!='m' or m.a[3] is not None: return None
            if m.a[0]=='g': return ('g',m.a[2])
            r=g.frame_of(q,m); return ('l',r[0].key,r[1]) if r and r[1]<0 else None
        for k,q in g.procs.items():
            if q.err: continue
            for it in q.sc.items:
                if it.k=='s' and it.v[0]=='recio':
                    a,b=ky(q,it.v[2]),ky(q,it.v[3])
                    if a and b: RP.append((a,b))
        for a,(n,t) in g.gvars.items():
            KT[('g',a)]=t.a[0] if t.k=='fileof' else t
        for k,d in g.lovr.items():
            for a,(n,t) in d.items():
                if t is not None and isinstance(a,int): KT[('l',k,a)]=t.a[0] if t.k=='fileof' else t
        for _ in range(4):
            for a,b in RP:
                for x,y,isf in((a,b,0),(b,a,1)):
                    if x in KT and KT[x].k=='rec' and y not in KT:
                        KT[y]=KT[x]
                        if y[0]=='l': g.lovr[y[1]][y[2]]=(None,T('fileof',KT[x]) if isf else KT[x])
        L4=set()
        for k,q in g.procs.items():
            if q.err: continue
            def f(m):
                if m.op=='m' and m.z==4 and m.a[3] is None: L4.add(('g',m.a[2]) if m.a[0]=='g' else (k,m.a[2]) if m.a[0]=='l' else 0)
            for it in q.sc.items: walk(it.v,f)
        for k,q in g.procs.items():
            if q.err: continue
            I=q.sc.items; n=0
            while n+1<len(I):
                a,b=I[n],I[n+1]
                if a.k=='s'==b.k and a.v[0]==':='==b.v[0] and a.v[2].op=='c'==b.v[2].op and a.v[1].z==2==b.v[1].z and adj(a.v[1],b.v[1],2) and ((('g',a.v[1].a[2]) if a.v[1].a[0]=='g' else (k,a.v[1].a[2])) in L4) and b.e-b.s in(5,6) and a.e-a.s in(5,6):
                    I[n:n+2]=[It('s',a.s,b.e,(':=',memoff(a.v[1],0,4),pair(a.v[2],b.v[2])))]
                n+=1
        for k,q in g.procs.items():
            if q.err: continue
            try: q.sc.nest=k in g.nest; q.st,q.tree=structure(q.sc); q.serr=None
            except (Fail,RecursionError) as e: q.serr=repr(e); q.err='struct '+repr(e)
        for k,q in g.procs.items():
            if not q.err:
                g.params(q)
                for d,src,kd,mx in q.sc.strcopies:
                    if src in g.lovr[k] and d not in g.lovr[k]: g.lovr[k][d]=g.lovr[k][src]
        g.spread()
    def spread(g):
        """propagate structured types between by-reference parameters and the variables passed to them"""
        K={}; E=[]; use={}
        for k,q in g.procs.items():
            if q.err: continue
            def f(m,q=q,k=k):
                if m.op=='m' and m.a[0]=='p':
                    b=m.a[1]; px=b.op=='pidx'; b=b.a[0] if px else b
                    if b.op=='m' and b.a[0]=='l' and b.a[2]>0 and b.a[3] is None:
                        u=use.setdefault((k,b.a[2]),set()); u.add('x' if px or m.a[2] else 'z' if m.z else '0')
                if m.op=='call':
                    c=g.procs[m.a[0]]
                    if c.err or not hasattr(c,'params'): return
                    for (o,z,kd),e in g.args(c,m):
                        if isinstance(kd,tuple) and kd[0]=='vstr': continue
                        if not(isinstance(e,N) and e.op=='addr' and e.a[0].op=='m'): continue
                        a=e.a[0]; n=None
                        if a.a[3] is not None: continue
                        if a.a[0]=='g': n=('g',a.a[2]); 
                        elif a.a[0] in('l','u'):
                            r=g.frame_of(q,a); n=('l',r[0].key,r[1]) if r and r[1]<0 else None
                        elif a.a[0]=='p' and a.a[2]==0 and a.a[1].op=='m' and a.a[1].a[0]=='l' and a.a[1].a[2]>0: n=('l',k,a.a[1].a[2])
                        if n: E.append((n,('l',c.key,o)))
            for it in q.sc.items: walk(it.v,f)
            for m in q.sc.strs+[it.v[1] for it in q.sc.items if it.k=='s' and it.v[0]=='s:=']:
                if m.op=='m' and m.a[0]=='p' and m.a[2]==0 and m.a[1].op=='m' and m.a[1].a[0]=='l': use.setdefault((k,m.a[1].a[2]),set()).add('s')
                if m.op=='m' and m.a[3] is None:
                    r=g.frame_of(q,m)
                    if r: use.setdefault((r[0].key,r[1]),set()).add('s')
        for a,(n,t) in g.gvars.items(): K[('g',a)]=t
        for k,d in g.lovr.items():
            for a,(n,t) in d.items():
                if t is not None and isinstance(a,int): K[('l',k,a)]=t
        ch=True
        while ch:
            ch=False
            for a,b in E:
                for x,y in((a,b),(b,a)):
                    t=K.get(x)
                    if t is None or y in K or y[0]=='g' or t.k not in('rec','array'): continue
                    if t.k=='array' and t.a[2].k=='char': continue
                    if y[2]>0:
                        kd=[c for a,z,c in g.procs[y[1]].params if a==y[2]]
                        if kd and isinstance(kd[0],tuple) and (kd[0][0]=='vstr' or kd[0][2]!=t.size): continue
                    u=use.get((y[1],y[2]),set())
                    if 's' in u and 'x' not in u and not(y[2]<0 and (t.k=='array' or any(y[2]<d<y[2]+t.size for d in g.procs[y[1]].lf))): continue
                    if y[2]>0 and u and u<={'z','0'} and 'z' in u: continue
                    q=g.procs[y[1]]
                    if y[2]<0 and any(d<y[2]+t.size and y[2]<d for d in g.lovr[y[1]] if isinstance(d,int)): continue
                    K[y]=t; g.lovr[y[1]][y[2]]=(None,t); ch=True
    def frame_of(g,q,m):
        """frame variable -> (owner proc, disp)"""
        if m.a[0]=='l': return q,m.a[2]
        if m.a[0]=='u':
            b=m.a[1]; o=q; 
            while True:
                if not o.nested: return None
                o2=g.procs[o.nested]
                if b.op=='m' and b.a[0]=='l' and o is q or b.op=='m' and b.a[0]=='u':
                    if b.a[0]=='u': o=o2; b=b.a[1]; continue
                    # count levels: chain length
                    lv=0; c=m
                    while c.a[0]=='u': lv+=1; c=c.a[1]
                    r=q
                    for _ in range(lv):
                        if not r.nested: return None
                        r=g.procs[r.nested]
                    return (r,m.a[2]) if not r.err else None
                return None
        return None
    def params(g,q):
        """parameter list: (off,size,kind)"""
        n=q.nparam; b=q.base; own={}
        def setp(o,z,kind):
            if o<b or o+z>b+n: return
            for x in list(own):
                if x<o+z and o<x+own[x][0]:
                    if own[x][1]!='?' and not isinstance(own[x][1],tuple) and own[x][1]!='ref' and own[x][1]>100: return
                    if own[x][0]>=z and not(own[x][0]==z and (own[x][1]=='?' or own[x][1]==1 and kind==2)): return
                    del own[x]
            own[o]=(z,kind)
        for o,z in g.pval.get(q.key,()): own[o]=(z,z+100)
        for d,src,kd,mx in q.sc.strcopies: own[src]=(4,('vstr' if kd=='str' else 'vrec',d,mx))
        for d,fs in q.lf.items():
            for z,ix in fs:
                if d>=b and z and z<8: 
                    kd='?'
                    setp(d-(d-b)%2 if z==1 and 0 else d,max(z,2),z)
        for a in q.calls:
            if q.nested and a: a=a[:-1]
            o=b
            for e in reversed(a):
                if isinstance(e,N) and e.op in('addr','sval','setv'):
                    if o in own and own[o][0]==4 or not any(x<o+4 and o<x+own[x][0] for x in own): own.setdefault(o,(4,'ref'))
                    o+=4
                else: o+=2
        # real/long triples from call sites
        for a in q.calls:
            a=a[:-1] if q.nested and a else a; o=b; L=[]
            for e in reversed(a): L.append((o,e)); o+=4 if isinstance(e,N) and e.op in('addr','sval','setv') else 2
            for i in range(len(L)):
                if i+1<len(L) and isinstance(L[i][1],N) and isinstance(L[i+1][1],N) and L[i+1][1].op=='sgn' and L[i+1][1].a[0] is L[i][1]: setp(L[i][0],4,4)
                if i+2<len(L) and all(isinstance(L[i+j][1],N) for j in range(3)) and L[i][1].z==2:
                    r=real3(L[i][1],L[i+1][1],L[i+2][1]) if L[i][1].op in('r0','r3') or L[i][1].op=='m' and any(x<L[i][0]+6 and L[i][0]<x+own[x][0] and own[x][0]==6 for x in own) else None
                    if r is not None: setp(L[i][0],6,6)
                if i+1<len(L) and all(isinstance(L[i+j][1],N) for j in range(2)) and L[i][1].op=='lo' and L[i+1][1].op=='hi': setp(L[i][0],4,4)
        o=b; r=[]
        while o<b+n:
            if o in own: r.append((o,own[o][0],own[o][1])); o+=own[o][0]
            else: r.append((o,2,'?')); o+=2
        q.params=r[::-1]
        # locals floor
    # ---- globals
    def regions(g):
        D=collections.defaultdict(set); IX=collections.defaultdict(set); SM={}; g.gkind=collections.defaultdict(collections.Counter)
        terms=g.terms
        for q in g.procs.values():
            if q.err and not hasattr(q,'sc'): continue
            def f(m):
                if m.op=='m' and m.a[0]=='g':
                    if m.a[3] is None: D[m.a[2]].add(m.z)
                    else: IX[m.a[2]].add((max([c for c,_ in terms(m.a[3])] or [1]),m.z))
            for it in q.sc.items:
                walk(it.v,f)
                if it.k=='s':
                    v=it.v
                    if v[0]=='s:=' and v[1].a[0]=='g':
                        if v[1].a[3] is None: SM[v[1].a[2]]=v[3]
                        else: IX[v[1].a[2]].add(('s',v[3]))
                    if v[0]=='std' and v[1].split(':')[0] in('assign','reset','rewrite','close') and v[2][0].op=='m' and v[2][0].a[0]=='g': g.gkind[v[2][0].a[2]]['text' if v[1].endswith('T') else 'file']+=1
                    if v[0]=='io' and v[2].op=='m' and v[2].a[0]=='g': g.gkind[v[2].a[2]]['text']+=1
        g.SM=SM
        # facts inside auto records
        RF={n:(collections.defaultdict(set),collections.defaultdict(set),{},set()) for n in ty.AUTO}
        def descend(t,off,idx,es_hint=None):
            """-> (record name, offset, remaining index) for auto records"""
            while True:
                if t.k=='rec':
                    if t.a[0].lower() in RF: return t.a[0].lower(),off,idx
                    f=[(o,f) for n,o,f in RECS[t.a[0].lower()] if o<=off<o+f.size]
                    if not f: return None
                    off-=f[0][0]; t=f[0][1]; continue
                if t.k=='array':
                    es=t.a[2].size
                    if idx is None: off%=es; t=t.a[2]; continue
                    ts=g.terms(idx); me=[x for c,x in ts if c==es]
                    if not me: return None
                    o2=off+t.a[0]*es
                    if o2>=0x8000: o2-=65536
                    if len(ts)==1 and not 0<=o2<es: return None
                    r=None
                    for c,x in ts:
                        if c!=es: r=N('*',x,C(c)) if r is None else N('+',r,N('*',x,C(c)))
                    idx=r; off=o2; t=t.a[2]; continue
                return None
        def locate(q,m):
            if m.op!='m': return None
            if m.a[0]=='g':
                if m.a[3] is None:
                    r=g.ufind(m.a[2]); return descend(r[2],m.a[2]-r[0],None) if r else None
                for o,(n,t) in g.gvars.items():
                    if t.k in('array','rec'):
                        d=m.a[2]-o
                        if d>0x8000: d-=65536
                        if t.k=='rec' and t.a[0].lower() in RF:
                            st=max([c for c,_ in terms(m.a[3])] or [1])
                            if 0<=d+st<t.size: return t.a[0].lower(),d,m.a[3]
                            continue
                        r=descend(t,d,m.a[3])
                        if r: return r
                return None
            if m.a[0]=='p':
                b=m.a[1]; ix=m.a[3]
                if b.op=='pidx': ix=b.a[1]; b=b.a[0]
                pt=g.ptype(q,b)
                return descend(pt,m.a[2],ix) if pt else None
            r=g.frame_of(q,m)
            if r and r[1]>0 and (r[0].key not in g.pval or m.z==4): r=None
            if r:
                for ld,(n,t) in g.lovr[r[0].key].items():
                    if isinstance(ld,int) and t is not None and (ld<=r[1]<ld+t.size or m.a[3] is not None and ld<=r[1]+t.a[0]*t.a[2].size<ld+t.size if t.k=='array' else ld<=r[1]<ld+t.size):
                        z=descend(t,r[1]-ld,m.a[3])
                        if z: return z
            return None
        g.locate=locate
        for q in g.procs.values():
            if q.err and not hasattr(q,'lf'): continue
            def f(m):
                r=locate(q,m)
                if r:
                    n,o,ix=r
                    if ix is None: RF[n][0][o].add(m.z)
                    else: RF[n][1][o].add((max([c for c,_ in terms(ix)] or [1]),m.z))
                if m.op=='chra':
                    r=locate(q,m.a[0])
                    if r and r[2] is None: g.CA[(r[0],r[1])]=m.a[1].a[0]
            for m in q.sc.strs:
                r=locate(q,m)
                if r and r[2] is None: RF[r[0]][3].add(r[1])
                elif r:
                    e_=max([c for c,_ in terms(r[2])] or [1])
                    if e_>1: RF[r[0]][1][r[1]]|={('s',0),(e_,1)}
                elif m.a[0]=='g' and m.a[3] is not None:
                    e_=max([c for c,_ in terms(m.a[3])] or [1])
                    if e_>1: IX[m.a[2]]|={('s',0),(e_,1)}
            for it in q.sc.items:
                walkt(it.v,f)
                if it.k=='s' and it.v[0]=='s:=':
                    r=locate(q,it.v[1])
                    if r:
                        if r[2] is None: RF[r[0]][2][r[1]]=it.v[3]
                        else: RF[r[0]][1][r[1]].add(('s',it.v[3]))
        g.RF=RF
        for n,(d,ix,sm,strs) in RF.items():
            nm,size=ty.AUTO[n]
            ex={o:(a,t) for o,a,t in g.fovr.get(n,[])}
            A=g.layout(d,ix,sm,strs,ex,0,size,{},n); L=sorted(list(A.items())+list(ex.items())); fl=[]; c=0
            for o,(a,t) in L:
                if o>c: fl.append((f'x{c}',c,T('array',1,o-c,T('byte'))))
                fl.append((a,o,t)); c=o+t.size
            if c<size: fl.append((f'x{c}',c,T('array',1,size-c,T('byte'))))
            if c>size: print('record overflow',n,c,size)
            RECS[n]=fl; g.userrec[nm]=fl
        g.auto=g.layout(D,IX,SM,g.strg,g.gvars,0,0x10000,g.gkind,None)
        g.gl=sorted(list(g.auto.items())+list(g.gvars.items()))
        g.goff=[o for o,_ in g.gl]
    def ufind(g,d):
        for o,(n,t) in g.gvars.items():
            if o<=d<o+t.size: return o,n,t
        return None
    def ptype(g,q,b):
        """pointee type of a pointer expression, when declared"""
        if b.op!='m': return None
        if b.a[0]=='g':
            if b.a[3] is None:
                r=g.ufind(b.a[2]); t=r[2] if r else None; off=b.a[2]-r[0] if r else 0
                if t and t.k=='array': t=t.a[2]
                return t.a[0] if t and t.k=='ptr' else None
            for o,(n,t) in g.gvars.items():
                if t.k=='array' and t.a[2].k=='ptr' and (o-t.a[0]*4)&0xffff==b.a[2]: return t.a[2].a[0]
            return None
        r=g.frame_of(q,b)
        if r:
            v=g.lovr[r[0].key].get(r[1])
            if v and v[1] is not None: return v[1].a[0] if v[1].k=='ptr' else v[1]
            if r[1]>0 and r[0].calls:
                c=collections.Counter()
                for a in r[0].calls:
                    if not hasattr(r[0],'params'): continue
                    for (oo,z,kd),e in g.args(r[0],N('call',r[0].key,tuple(a))):
                        if oo==r[1] and isinstance(e,N) and e.op=='addr' and e.a[0].op=='m' and e.a[0].a[0]=='g' and e.a[0].a[3] is None:
                            u=g.ufind(e.a[0].a[2])
                            if u and u[0]==e.a[0].a[2] and u[2].k=='rec': c[str(u[2])]+=1
                if c: return parse(c.most_common(1)[0][0])
        return None
    def layout(g,D,IX,SM,strs,uservars,lo,hi,kinds,recname):
        """lay out variables in [lo,hi) from access facts"""
        arr={}; arr2=[]
        for d,es in sorted({(d,s) for d in IX for s,_ in IX[d] if s!='s'}):
            mx=[z for s,z in IX[d] if s=='s' or z==0 and s>4] if es==max([s for s,_ in IX[d] if s!='s']) else []
            hit=[a for a in arr if arr[a][0]==es and a<=d<a+es]
            if hit: arr[hit[0]][1].append((d-hit[0],max(z for s,z in IX[d] if s==es),mx)); continue
            if d in arr: arr2.append((d,es,[(0,max(z for s,z in IX[d] if s==es),mx)])); continue
            arr[d]=[es,[(0,max(z for s,z in IX[d] if s==es),mx)]]
        user=[(o,o+t.size) for o,(n,t) in uservars.items()]
        inu=lambda o:any(a<=o<b for a,b in user)
        starts={}
        for d in D:
            if not inu(d): starts[d]='d'
        for d,es,fl in [(d,a[0],a[1]) for d,a in arr.items()]+arr2:
            s=(d+es)&0xffff
            if es==1 and (d in strs or d in SM or 0 in D.get(d,())) : continue
            if not inu(s) and s>=(2 if recname is None else 0): starts[s]=('a',es,fl)
        S=sorted(x for x in starts if lo<=x<hi); auto={}; end=0
        allb=sorted(set(S)|{a for a,b in user}|{hi})
        for i,o in enumerate(S):
            if o<end: continue
            k=starts[o]; ab=lambda b:isinstance(k,tuple) and k[1]>4 and starts.get(b)=='d' and (b-o)%k[1]==0 and not inu(b)
            nx=min(b for b in allb if b>o and not ab(b)); gap=nx-o; z=D.get(o,set())
            if o in kinds: t=T('text') if kinds[o]['text']>kinds[o]['file'] else T('file')
            elif (recname,o) in g.CA: t=T('array',1,g.CA[(recname,o)],T('char'))
            elif isinstance(k,tuple):
                es,fl=k[1],k[2]; mx=[x for d_,_,l in fl if d_==0 for x in l] or es>4 and (o in strs or 0 in z)
                if es>1:
                    c=max(gap//es,1)
                    et=T('string',es-1) if mx or fl[0][1]==0 or es in(21,13,81) else {1:T('byte'),2:T('integer'),4:T('longint'),6:T('real')}.get(es) or T('array',0,es-1,T('byte'))
                    if es==2 and fl[0][1]==1: et=T('array',1,2,T('byte'))
                    t=T('array',1,c,et)
                else:
                    if fl[0][1]<=1: t=T('array',1,max(gap,1),T('byte'))
                    else: t=T('integer')
            elif o in SM: t=T('string',SM[o])
            elif z-{0} and o not in strs: t={1:T('byte'),2:T('integer'),4:T('longint'),6:T('real'),32:T('set')}[max(z-{0})]
            else: t=T('string',max(1,min(gap-1,255)))
            if t.size>gap and t.k in('string',) and recname: t=T('string',gap-1) if gap>1 else T('byte')
            auto[o]=((f'g_{o:04X}' if recname is None else f'f{o}'),t); end=o+t.size
        return auto
    def gfind(g,d):
        import bisect
        i=bisect.bisect_right(g.goff,d)-1
        if i<0: return None
        o,(n,t)=g.gl[i]
        return (o,n,t) if o<=d<o+t.size else None
    # ---- keys for inference
    def key(g,q,m):
        """inference key of an lvalue node"""
        if m.op!='m': return None
        sp=m.a[0]
        if sp=='g':
            d=m.a[2]
            r=g.gidx(d,m.a[3]) if m.a[3] is not None else g.gfind(d)
            if r is None: return None
            o,t=r[0],r[2]; d-=o
            return g.norm(('g',o),t,d-65536 if d>=0x8000 else d)
        r=g.frame_of(q,m)
        if r:
            o,d=r
            for ld,(n,t) in g.lovr[o.key].items():
                if t is None or not isinstance(ld,int) or ld>0 and not(o.key in g.pval and ld==d): continue
                if t.k in('rec','array') and (ld<=d<ld+t.size or m.a[3] is not None and t.k=='array' and ld<=d+t.a[0]*t.a[2].size<ld+t.size): return g.norm(('l',o.key,ld),t,d-ld)
            return ('l',o.key,d) if m.a[3] is None else ('li',o.key,d)
        if sp=='p':
            b=m.a[1]; b=b.a[0] if b.op=='pidx' else b
            if b.op!='m': return None
            pt=g.ptype(q,b); k=g.key(q,b)
            if pt is not None and pt.k in('rec','array'): return g.norm(('^',k),pt,m.a[2])
            return ('^',k,m.a[2]) if k else None
        return None
    def norm(g,root,t,off):
        """key of the leaf at off inside a typed variable; record fields are shared by all variables of the type"""
        while True:
            if t.k=='rec':
                f=[(o,x) for _,o,x in RECS[t.a[0].lower()] if o<=off<o+x.size]
                if not f: return root+(off,)
                root=('R',t.a[0].lower(),f[0][0]); off-=f[0][0]; t=f[0][1]
            elif t.k=='array': off%=t.a[2].size; root+=('e',); t=t.a[2]
            elif t.k=='string': return root+('s',) if off else root
            else: return root
    def retype(g):
        """refine automatically laid out bytes and words from the inferred usage"""
        def rt(root,t):
            if t.k=='byte': return g.scalar(root,1)
            if t.k=='integer': return g.scalar(root,2)
            if t.k=='array': return T('array',t.a[0],t.a[1],rt(root+('e',),t.a[2]))
            return t
        for o,(n,t) in g.auto.items(): g.auto[o]=(n,rt(('g',o),t))
        for nm,_ in ty.AUTO.values():
            fl=[(n,o,rt(('R',nm.lower(),o),t)) for n,o,t in RECS[nm.lower()]]
            RECS[nm.lower()]=fl; g.userrec[nm]=fl
        g.gl=sorted(list(g.auto.items())+list(g.gvars.items()))
    def leaf(g,t,off):
        """normalised offset path inside a type (array elements collapse)"""
        if t.k=='array':
            es=t.a[2].size; return ('e',g.leaf(t.a[2],off%es))
        if t.k=='rec':
            for n,o,f in RECS[t.a[0].lower()]:
                if o<=off<o+f.size: return (o,g.leaf(f,off-o))
        return 0 if t.k!='string' else ('s' if off else 0)
    def gidx(g,d,idx):
        """array variable addressed by d+idx -> (off,name,type)"""
        best=None; tr=g.__dict__.setdefault('trial',Emit(g,None))
        for o,(n,t) in g.gl:
            if t.k in('array','string','rec'):
                dd=d-o
                if dd>=0x8000: dd-=65536
                if dd>=t.size or dd<-t.size-4096: continue
                try: tr.path(n,t,dd,idx,0,'try')
                except Fail: continue
                if best is None or t.k!='string' and best[2].k=='string': best=(o,n,t,None)
        return best
    def reach(g,t,es,base=0):
        r=[]
        if t.k=='string' : 
            if es==1: r.append((0,1,base,1))
        elif t.k=='array':
            e=t.a[2].size
            if e==es: r.append((t.a[0],e,base,t.size))
            elif e<es or 1:
                for x in g.reach(t.a[2],es,base): r.append(x)
        elif t.k=='rec':
            for n,o,f in RECS[t.a[0].lower()]: r+=g.reach(f,es,base+o)
        return r
    def terms(g,x):
        if x.op=='+' :
            a,b=g.terms(x.a[0]),g.terms(x.a[1])
            if len(a)==1==len(b) and same(a[0][1],b[0][1]) and x.a[1].op!='c': return [(a[0][0]+b[0][0],a[0][1])]
            if len(a)>=1 and len(b)>=1 and (max(c for c,_ in a)>1 or max(c for c,_ in b)>1): return a+b
            return [(1,x)]
        if x.op=='*' and isc(x.a[1]) and x.a[0].op=='*' and isc(x.a[0].a[1]): return g.terms(N('*',x.a[0].a[0],C(x.a[0].a[1].a[0]*x.a[1].a[0])))
        if x.op=='*' and isc(x.a[1]): return [(x.a[1].a[0],x.a[0])]
        if x.op=='*' and isc(x.a[0]): return [(x.a[0].a[0],x.a[1])]
        return [(1,x)]
    # ---- inference
    def infer(g):
        g.uf=uf=UF()
        for q in g.procs.values():
            if q.err: continue
            K=lambda m:g.key(q,m) if isinstance(m,N) else None
            def leafk(e):
                if e.op=='m': return K(e)
                if e.op in('zx','b0','zx4','sx4') : return leafk(e.a[0])
                if e.op=='call' and e.z in(1,2,4): return ('r',e.a[0])
                return None
            def vote(e,t,w=1):
                k=leafk(e)
                if k: uf.vote(k,t,w)
            def link(a,b):
                ka,kb=K(a) if a.op=='m' else ('r',a.a[0]) if a.op=='call' else None,K(b) if b.op=='m' else ('r',b.a[0]) if b.op=='call' else None
                if ka and kb and a.z==b.z: uf.u(ka,kb)
            def f(n):
                o=n.op
                if o=='bool' and n.a[0].op=='m': vote(n.a[0],'boolean',3)
                if o=='zx': vote(n.a[0],'num',1)
                if o=='sx': vote(n.a[0],'shortint',2)
                if o=='sgn' or o=='sx4': vote(n.a[0],'integer',2)
                if o=='zx4' and n.a[0].op=='m': vote(n.a[0],'word',2)
                if o in('div','mod') and n.z==2: vote(n.a[0],'integer' if n.x=='s' else 'word',2)
                if o in('+','-','*','neg') and n.z==1: 
                    for a in n.a: vote(a,'num')
                if o in('and?','or?','notb'):
                    pass
                if o=='rel':
                    c,a,b,s=n.a
                    if s in('s','u') and a.z==2:
                        for x in(a,b):
                            if x.op=='m': vote(x,'integer' if s=='s' else 'word',3)
                    if s=='s' and a.z==1: 
                        for x in(a,b): vote(x,'shortint',3)
                    if s in('s','u') and a.z==1:
                        for x in(a,b): vote(x,'num',1)
                    if a.z==1:
                        for x,y in((a,b),(b,a)):
                            if y.op=='c':
                                v=y.a[0]
                                if v==0 and c in('=','<>'): vote(x,'boolean',1)
                                elif 32<=v<127 and v not in(32,50,60,80,99,100,90,75,40,70,35,45,55,65,85,95) and c in('=','<>'): vote(x,'char',1)
                                elif v in(13,27,8): vote(x,'char',.5)
                                elif v<32: vote(x,'num',.6)
                                else: vote(x,'num',.1)
                        link(a,b)
                    elif a.op=='m'==b.op: link(a,b)
                if o in('in','inl'): 
                    if n.a[0].z==1:
                        if o=='inl':
                            vs=[c.a[0] for el in n.a[1] for c in el]
                            vote(n.a[0],'char' if all(v>=32 for v in vs) and any(v>=65 for v in vs) else 'num',2)
                        else: vote(n.a[0],'char',2)
                if o=='chrs': vote(n.a[0],'char',4)
                if o=='fn':
                    if n.a[0]=='upcase': vote(n.a[1],'char',4)
                    if n.a[0]=='copy': [vote(x,'num') for x in n.a[2:]]
                    if n.a[0] in('TextColor','Delay','GotoXY'): [vote(x,'num') for x in n.a[1:] if isinstance(x,N)]
                if o=='wrf':
                    for nm,v,w in n.a[1]:
                        if nm=='WrChr': vote(v,'char',4)
                if o=='call':
                    c=g.procs[n.a[0]]
                    if not c.err:
                        for (off,z,kd),e in g.args(c,n):
                            pk=('l',c.key,off)
                            if kd in(1,2,4,'?') and isinstance(e,N) and not(kd==4 and e.op=='addr'):
                                ee=e
                                if e.op=='m' and e.z==(1 if kd==1 else e.z): 
                                    kk=K(e)
                                    if kk: uf.u(pk,kk)
                                elif e.op=='bool': uf.vote(pk,'boolean',3)
                                elif e.op=='call': uf.u(pk,('r',e.a[0]))
                                elif e.op=='c' and kd==1:
                                    v=e.a[0]; uf.vote(pk,'num' if 1<v<32 else 'char' if 32<v<127 else 'x',.4)
                                elif e.op in('+','-','zx','*'): uf.vote(pk,'num',1)
                                elif e.op=='fn' and e.x=='c' or e.op=='fn' and e.a[0]=='upcase': uf.vote(pk,'char',3)
                            elif kd in('ref',4) and isinstance(e,N) and e.op=='addr' and e.a[0].op=='m':
                                kk=K(e.a[0])
                                if kk: uf.u(('^',pk,0),kk)
            if getattr(q,'ovr',None) and q.rt: uf.vote(('r',q.key),q.rt.k,50)
            for it in q.sc.items:
                v=it.v
                if it.k=='cj': walk(v,f); g.vb(v,vote); continue
                if v is None: continue
                walk(v,f)
                if v[0]==':=':
                    d,e=v[1],v[2]; link(d,e)
                    if d.z==1:
                        if e.op in('bool','notb') or e.op=='fn' and e.x=='b' or e.op=='fn' and e.a[0] in('eof','eoln','odd'): vote(d,'boolean',3)
                        elif e.op=='c': 
                            cv=e.a[0]
                            vote(d,'x' if cv<2 else 'num' if cv<32 else 'char',.3)
                        elif e.op=='fn' and (e.x=='c' or e.a[0]=='upcase'): vote(d,'char',3)
                        elif e.op in('b0','+','-','*','zx'): vote(d,'num',1)
                    if d.z==2 and e.op in('zx',): vote(d,'integer',.2)
                if v[0] in('inc','dec'): vote(v[1],'num',2)
                if v[0]=='std' and v[1]=='val' and v[2][1].z==1: vote(v[2][1],'num',20)
                if v[0]=='std': 
                    if v[1] in('TextColor','TextBackground','GotoXY','Window','Delay'): [vote(x,'num') for x in v[2]]
                    if v[1].startswith('Get') : pass
                if v[0]=='s:=' : 
                    k=K(v[1])
                    if k: uf.vote(k,('s',v[3]),5)
            if q.sc.res:
                uf.u(('r',q.key),('l',q.key,-q.sc.res))
            for p_ in q.params:
                pass
    def vb(g,v,vote):
        """boolean leaf votes"""
        if v.op in('and?','or?','notb'): 
            for a in v.a: g.vb(a,vote)
    def args(g,c,n):
        """map call node args to callee params -> [((off,z,kind),expr)]"""
        a=list(n.a[1]); a=a[:-1] if c.nested else a
        L=[]; o=c.base
        for e in reversed(a):
            z=4 if isinstance(e,N) and e.op in('addr','sval','setv') else 2; L.append((o,z,e)); o+=z
        r=[]; by={o:(z,e) for o,z,e in L}
        for (o,z,kd) in c.params:
            if o not in by: r.append(((o,z,kd),N('?'))); continue
            z2,e=by[o]
            if z==4 and z2==2:
                h=by.get(o+2,(0,None))[1]; v=pair(e,h) if isinstance(e,N) and isinstance(h,N) else None; e=v if v is not None else N('?pair',e,h)
            elif z==6: 
                v=real3(e,by[o+2][1],by[o+4][1]); e=v if v is not None else N('?real')
            r.append(((o,z,kd),e))
        return r
    def scalar(g,k,z,default=None):
        if z==6: return T('real')
        v=g.uf.v.get(g.uf.f(k),{})
        if z==1:
            c={t:v.get(t,0) for t in('char','boolean','shortint')}; num=v.get('num',0)
            if c['char'] and c['char']>=num: return T('char')
            if c['boolean']>=1 and c['boolean']>num and not c['char']: return T('boolean')
            if v.get('boolean',0)>=3 and num<3*v.get('boolean',0) and not c['char']: return T('boolean')
            return T('byte')
        if z==2: return T('word') if v.get('word',0)>v.get('integer',0) else T('integer')
        if z==4: return T('longint')
        return default or T('byte')

IOS={'reset','rewrite','append','close','erase','rename','seek','truncate','flush','blockread','blockwrite','chdir','mkdir','rmdir','getdir'}
PREC={'*':3,'/':3,'div':3,'mod':3,'and':3,'shl':3,'shr':3,'+':2,'-':2,'or':2,'xor':2}
def lit(b):
    """Pascal literal for raw bytes"""
    o='';inq=False
    for c in b:
        if c<32 or c==127 or c==26:
            if inq: o+="'"; inq=False
            o+=f'#{c}'
        else:
            if not inq: o+="'"; inq=True
            o+="''" if c==39 else chr(c)
    if inq: o+="'"
    return o or "''"
def rnum(v,x):
    if v==int(v) and abs(v)<1e9: return f'{int(v)}.0' if v>=0 else f'-{int(-v)}.0'
    for p in range(1,16):
        t=repr(float(f'%.{p}g'%v))
        if enc48(float(t))==x: return t if '.' in t or 'e' in t else t+'.0'
    return repr(v)
def enc48(v):
    import math
    if v==0: return (0,0,0)
    m,e=math.frexp(abs(v)); k=int(m*(1<<40)+.5)
    if k>>40: k>>=1; e+=1
    k&=0x7fffffffff; k|=(1<<39) if v<0 else 0
    return ((k&255)<<8|(e+128),(k>>8)&0xffff,(k>>24)&0xffff)
ARGT={'val':{2:'integer'},'blockread':{3:'word'},'blockwrite':{3:'word'},'GetDate':{0:'word',1:'word',2:'word',3:'word'},'GetTime':{0:'word',1:'word',2:'word',3:'word'},'FindFirst':{2:'searchrec'},'FindNext':{0:'searchrec'},'GetFTime':{1:'longint'},'GetFAttr':{1:'word'},'UnpackTime':{1:'datetime'},'PackTime':{0:'datetime',1:'longint'},'FSplit':{1:'string[67]',2:'string[8]',3:'string[4]'}}
class Emit:
    """prints one procedure"""
    def __init__(s,g,q):
        s.g=g; s.q=q
        if q is None: return
        s.seg=q.seg; s.out=[]; s.locals(q)
    def locals(s,q):
        g=s.g
        if hasattr(q,'lv'): return
        k=q.key; ov=g.lovr.get(k,{}); rz={0:0,'str':0}.get(q.res,q.res)
        lo=min([d for d in q.lf if d<0] or [0]); bound=getattr(q,'tmax',None) if hasattr(q,'tmps') else None
        F={d:f for d,f in q.lf.items() if d<0}
        ft=getattr(q.st,'fortmp',set())
        for d in list(F):
            if d in ft: del F[d]
        wt=set(q.sc.withtmp)
        F={d:f for d,f in F.items() if d not in wt}
        SM={};KD={};RC={};RG=set();AT={}
        def note(own,it):
            v=it.v
            if v[0]=='s:=' :
                r=g.frame_of(own,v[1])
                if r and r[0] is q and v[1].a[3] is None: SM[r[1]]=v[3]
                elif r and r[0] is q: SM[('i',r[1])]=v[3]
            if v[0]=='std' and v[1].split(':')[0] in('assign','reset','rewrite','close'):
                r=g.frame_of(own,v[2][0]); 
                if r and r[0] is q: KD[r[1]]='text' if v[1].endswith('T') else 'file'
            if v[0]=='set:=':
                r=g.frame_of(own,v[1])
                if r and r[0] is q: KD[r[1]]='set'
            if v[0]=='std' and v[1] in ARGT:
                for i,t in ARGT[v[1]].items():
                    if i<len(v[2]) and isinstance(v[2][i],N) and v[2][i].op=='m' or i<len(v[2]) and isinstance(v[2][i],N) and v[2][i].op=='addr':
                        m=v[2][i]; m=m.a[0] if m.op=='addr' else m; r=g.frame_of(own,m)
                        if r and r[0] is q and m.a[3] is None: AT[r[1]]=t
            if v[0]=='std' and v[1] in('Intr','MsDos'):
                r=g.frame_of(own,v[2][-1])
                if r and r[0] is q: RG.add(r[1])
            if v[0]=='recio':
                r=g.frame_of(own,v[2]); 
                if r and r[0] is q: KD.setdefault(r[1],'file')
        subs=[x for x in g.procs.values() if not x.err and s.inside(x,q)]
        for x in subs:
            for it in x.sc.items:
                if it.k=='s': note(x,it)
            for m,mx in getattr(x.sc,'mxs',()):
                r=g.frame_of(x,m)
                if r and r[0] is q and m.a[3] is None: SM[r[1]]=mx
        for d,src,kd,mx in q.sc.strcopies: 
            if kd=='str': SM[d]=mx
            else: RC[d]=mx
        CA={}
        for x in subs:
            def fc(m,x=x):
                if m.op=='chra':
                    r=g.frame_of(x,m.a[0])
                    if r and r[0] is q and m.a[0].a[3] is None: CA[r[1]]=m.a[1].a[0]
            for it in x.sc.items: walk(it.v,fc)
        IXs={}
        def fi(own):
            def f(m):
                if m.op=='m' and m.a[3] is not None:
                    r=g.frame_of(own,m)
                    if r and r[0] is q and r[1]<0x100: IXs.setdefault(r[1],max(c for c,_ in g.terms(m.a[3])))
            return f
        for x in subs:
            for it in x.sc.items: walkt(it.v,fi(x))
        st={}
        for d in F:
            if any(not ix for z,ix in F[d]): st[d]='d'
        for d in [d for d in st if d<0 and any(a<d<=a+mx for a,_,_,mx in q.sc.strcopies)]: del st[d]
        SX=set(getattr(q,'strl',()))|set(SM)
        for d,es in IXs.items():
            if any(u!='res' and v[1] is not None and v[1].k=='array' and u<=d+es*v[1].a[0]<u+es for u,v in ov.items()): continue
            if d+es in ov or any(d+es==x[0] for x in q.sc.strcopies): continue
            if es==1 and (d in SX or d in st): SX.add(d); st.setdefault(d,'d'); continue
            st[d+es]=('a',es)
        L=[]; user=sorted(u for u in ov if u!='res'); end=-99999
        for d in sorted(set(st)|{u for u in user if u<0}):
            if d>=0 or d<end: continue
            if -rz<=d<0 and rz: continue
            up=min([x for x in list(st)+[u for u in user if u<0] if x>d and x<0]+[-rz if rz else 0]); gap=up-d
            z=max([zz for zz,ix in F.get(d,()) if not ix] or [zz for zz,ix in F.get(d,())] or [0])
            if d in ov: n,t=ov[d]; 
            else: n,t=None,None
            if t is None:
                if d in AT: t=parse(AT[d])
                elif d in RG: t=T('regs')
                elif d in KD: t=T(KD[d])
                elif d in SM: t=T('string',SM[d])
                elif d in RC: t=T('array',1,RC[d],T('byte'))
                elif d in CA: t=T('array',1,CA[d],T('char'))
                elif isinstance(st.get(d),tuple):
                    es=st[d][1]; t=T('array',1,max(1,gap//es),{1:g.scalar(('li',k,d-es),1),2:g.scalar(('li',k,d-es),2),4:T('longint')}.get(es,T('string',es-1)))
                elif z and d not in SX:
                    t=g.scalar(('l',k,d),z); u=s.passed(q,subs,d) if z==1 else None
                    if u is not None and u.k=='string': t=u
                elif s.passed(q,subs,d) is not None: t=s.passed(q,subs,d)
                else: t=T('string',max(1,min(255,gap-1)))
            L.append((d,n or f'l{-d:X}',t)); end=d+t.size
        # records transferred by typed file i/o
        for x in subs:
            szs={}
            for it in x.sc.items:
                if it.k!='s': continue
                v=it.v
                if v[0]=='std' and v[1] in('reset:F','rewrite:F') and v[2][1].op=='c': szs[repr(v[2][0])]=v[2][1].a[0]
                if v[0]=='recio':
                    rf=g.frame_of(x,v[2]); rv=g.frame_of(x,v[3])
                    if rv and rv[0] is q and rv[1]<0 and repr(v[2]) in szs:
                        d=rv[1]; sz=szs[repr(v[2])]; nm=f'TRec_{k[0]:X}_{k[1]:X}_{-d:X}'
                        if d in ov or nm.lower() in RECS: continue
                        ins_=[y for y in L if d<=y[0]<d+sz]; L=[y for y in L if not d<=y[0]<d+sz]; fl=[]; c=d
                        for y in sorted(ins_,key=lambda y:y[0]):
                            t=y[2]
                            if y[0]>c: fl.append((f'x{c-d}',c-d,T('array',1,y[0]-c,T('byte'))))
                            if t.size+y[0]>d+sz: t=T('string',d+sz-y[0]-1) if t.k=='string' else T('array',1,d+sz-y[0],T('byte'))
                            fl.append((f'f{y[0]-d}',y[0]-d,t)); c=y[0]+t.size
                        if c<d+sz: fl.append((f'x{c-d}',c-d,T('array',1,d+sz-c,T('byte'))))
                        RECS[nm.lower()]=fl; g.autorec=getattr(g,'autorec',{}); g.autorec[nm]=fl
                        L.append((d,f'l{-d:X}',T('rec',nm)))
                        if rf and rf[0] is q: L=[(y[0],y[1],T('fileof',T('rec',nm))) if y[0]==rf[1] else y for y in L]
        L.sort(key=lambda y:y[0])
        q.lv=L; q.lvd={d:(n,t) for d,n,t in L}
        # parameters
        q.pv={}
        for i,(o,z,kd) in enumerate(q.params):
            n,t=ov.get(o,(None,None)); n=n or f'a{i+1}'
            if isinstance(kd,tuple):
                if kd[0]=='vstr': t=t or T('string',kd[2]); m='v'; q.lvd[kd[1]]=(n,t); q.lv=[x for x in q.lv if x[0]!=kd[1]]
                else: t=t or s.calltype(q,o,kd[2]) or T('array',1,kd[2],T('byte')); m='v'; q.lvd[kd[1]]=(n,t); q.lv=[x for x in q.lv if x[0]!=kd[1]]
            elif z==4 and s.isref(q,o): m,t=s.reftype(q,o,t)
            else: t=t or g.scalar(('l',k,o),1 if kd==1 else z); m='v'
            q.pv[o]=(n,t,m)
        for x in subs:
            for it in x.sc.items:
                if it.k=='s' and it.v[0]=='recio':
                    rf=g.frame_of(x,it.v[2])
                    if rf and rf[0] is q and rf[1] in q.lvd and q.lvd[rf[1]][1].k=='file' and x is q:
                        try: t2=s.lv(it.v[3])[1]
                        except Fail: continue
                        n=q.lvd[rf[1]][0]; q.lvd[rf[1]]=(n,T('fileof',t2)); q.lv=[(a,b,T('fileof',t2)) if a==rf[1] else (a,b,c) for a,b,c in q.lv]
        q.vars=[]; cur=-rz
        copies={d:mx+(1 if kd=='str' else 0) for d,src,kd,mx in q.sc.strcopies}
        allv=sorted([(d,n,t.size,t) for d,n,t in q.lv]+[(d,None,z,None) for d,z in copies.items()],key=lambda x:-x[0])
        for d,n,z,t in allv:
            e=cur-z; e-=(z>1 and e%2)
            if d<e: s.lfill(q,cur,cur-d-z)
            if n: q.vars.append((n,t))
            cur=d
        TM=[(x-z,z) for x,z in q.sc.temps]+[(d,max([z for z,_ in q.lf.get(d,[(1,0)])])) for d in ft]+[(d,4) for d in wt]
        if TM:
            mt=max(d+z for d,z in TM)
            def ok(c):
                for d,z in TM:
                    if d+z<mt-1: continue
                    e=c-z; e-=(z>1 and e%2)
                    if e!=d: return False
                return True
            if not ok(cur):
                c=next((c for c in(mt+1,mt) if c<cur and ok(c)),mt)
                if c<cur and cur-c<4096: s.lfill(q,cur,cur-c)
        elif -q.sc.frame<cur-1: s.lfill(q,cur,cur+q.sc.frame)
        if q.res:
            q.rt=ov.get('res',(0,None))[1] or (T('string',s.resmax(q)) if q.res=='str' else g.scalar(('r',k),q.res))
        q.strres=(q.base+q.nparam) if q.res=='str' else None
    def lfill(s,q,cur,k):
        if cur&1 and k>1: q.vars.append((f'fill{-cur:X}',T('byte'))); cur-=1; k-=1
        odd=k>1 and k&1; k-=odd
        q.vars.append((f'fill{-cur:X}',T('array',1,k,T('byte')) if k>1 else T('byte')))
        if odd: q.vars.append((f'fill{-cur+k:X}',T('byte')))
    def passed(s,q,subs,d):
        """type of a local that is only ever passed by reference"""
        g=s.g; R=[]
        def f(n):
            if n.op!='call': return
            c=g.procs[n.a[0]]
            if c.err or getattr(c,'busy',0): return
            for (o,z,kd),e in g.args(c,n):
                if isinstance(e,N) and e.op=='addr' and e.a[0].op=='m' and e.a[0].a[3] is None:
                    r=g.frame_of(x,e.a[0])
                    if r and r[0] is q and r[1]==d:
                        if c is q: R.append(s.reftype(q,o,None)[1]); continue
                        q.busy=1
                        try: Emit(g,c)
                        finally: q.busy=0
                        if o in getattr(c,'pv',{}): R.append(c.pv[o][1])
        for x in subs:
            for it in x.sc.items: walk(it.v,f)
        return R[0] if R else None
    def resmax(s,q):
        m=0; o=q.base+q.nparam
        for it in q.sc.items:
            if it.k=='s' and it.v[0]=='s:=':
                a=it.v[1]
                if a.a[0]=='p' and a.a[1].op=='m' and a.a[1].a[0]=='l' and a.a[1].a[2]==o: m=max(m,it.v[3])
        return m or 255
    def inside(s,x,q):
        while True:
            if x is q: return True
            if not x.nested: return False
            x=s.g.procs[x.nested]
    def isref(s,q,o):
        n=[0]
        def f(m):
            if m.op=='m' and m.a[0]=='p':
                b=m.a[1]
                if b.op=='pidx': b=b.a[0]
                if b.op=='m' and b.a[0]=='l' and b.a[2]==o: n[0]+=1
        for it in q.sc.items: walk(it.v,f)
        if n[0]: return True
        for a in q.calls:
            for (oo,z,kd),e in s.g.args(q,N('call',q.key,tuple(a))):
                if oo==o and isinstance(e,N) and e.op in('addr','sval'): return True
        return False
    def calltype(s,q,o,size):
        g=s.g; c=collections.Counter()
        for a in q.calls:
            for (oo,z,kd),e in g.args(q,N('call',q.key,tuple(a))):
                if oo==o and isinstance(e,N) and e.op=='addr' and e.a[0].op=='m':
                    m=e.a[0]
                    if m.a[0]=='g' and m.a[3] is None:
                        r=g.gfind(m.a[2])
                        if r and r[0]==m.a[2] and r[2].size==size: c[str(r[2])]+=1
        return parse(c.most_common(1)[0][0]) if c else None
    def reftype(s,q,o,t):
        """type and mode of a by-reference parameter"""
        g=s.g; c=collections.Counter(); lits=False
        for a in q.calls:
            for (oo,z,kd),e in g.args(q,N('call',q.key,tuple(a))):
                if oo!=o or not isinstance(e,N): continue
                if e.op=='sval' or e.op=='addr' and e.a[0].op=='lit': lits=True
                elif e.op=='addr':
                    m=e.a[0]
                    if m.a[0]=='g' and m.a[3] is None:
                        r=g.gfind(m.a[2])
                        if r and r[0]==m.a[2]: c[str(r[2])]+=1
        v=g.uf.v.get(g.uf.f(('^',('l',q.key,o),0)),{})
        ss=[x[1] for x in v if isinstance(x,tuple)]
        if t is None:
            zs=set()
            def f(m):
                if m.op=='m' and m.a[0]=='p' and m.a[1].op=='m' and m.a[1].a[0]=='l' and m.a[1].a[2]==o: zs.add((m.a[2],m.z))
            for it in q.sc.items: walk(it.v,f)
            z0=[z for d,z in zs if d==0 and z]
            isp=lambda m:m.op=='m' and m.a[0]=='p' and m.a[1].op=='m' and m.a[1].a[0]=='l' and m.a[1].a[2]==o and m.a[2]==0
            direct=any(isp(m) for m in q.sc.strs) or any(it.k=='s' and it.v[0]=='s:=' and isp(it.v[1]) for it in q.sc.items)
            for it in q.sc.items:
                if it.k!='s': continue
                w=None
                if it.v[0]=='recio' and it.v[3].op=='m' and isp(it.v[3]) and it.v[2].op=='m' and it.v[2].a[0]=='g':
                    r=g.gfind(it.v[2].a[2]); w=r[2].a[0] if r and r[2].k=='fileof' else None
                if it.v[0]=='r:=':
                    for a,b in((it.v[1],it.v[2]),(it.v[2],it.v[1])):
                        if a.op=='m' and isp(a) and b.op=='m' and b.a[0]=='g' and b.a[3] is None:
                            r=g.gfind(b.a[2]); w=r[2] if r and r[2].k=='rec' and r[0]==b.a[2] else None
                if w: return 'r',w
            fw=[]
            def fc(n):
                if n.op!='call': return
                c2=g.procs[n.a[0]]
                if c2.err or c2 is q: return
                for (oo,z,kd),e in g.args(c2,n):
                    if isinstance(e,N) and e.op=='addr' and isp(e.a[0]):
                        if oo in g.lovr[c2.key]: fw.append(g.lovr[c2.key][oo][1])
                        elif hasattr(c2,'pv') and oo in c2.pv: fw.append(c2.pv[oo][1])
                        elif not getattr(c2,'busy',0): 
                            q.busy=1
                            try: Emit(g,c2); fw.append(c2.pv[oo][1])
                            finally: q.busy=0
            if not lits:
                for it in q.sc.items: walk(it.v,fc)
                fw=[x for x in fw if x.k in('rec','array','fileof','text')]
                if fw: return 'r',fw[0]
                for a in q.calls:
                    for (oo,z,kd),e in g.args(q,N('call',q.key,tuple(a))): pass
            if ss and not lits and not direct and sum(n for x,n in v.items() if isinstance(x,tuple))<sum(n for x,n in v.items() if not isinstance(x,tuple)): ss=[]
            if lits or ss: t=T('string',ss[0] if ss else 255)
            elif not direct and z0 and z0[0] or not direct and not c and sum(n for x,n in v.items() if not isinstance(x,tuple)): z0=z0 or [1]; t=g.scalar(('^',('l',q.key,o),0),z0[0])
            elif c: t=parse(c.most_common(1)[0][0])
            else: t=T('string',255)
        return ('c' if lits else 'r'),t
    # ---- lvalues
    def part(s,name,t,off,z):
        return (name,t,off,z)
    def path(s,name,t,off,idx,z,ctx):
        """text,type of the leaf at off+idx; raises Fail"""
        k=t.k
        if k=='array':
            es=t.a[2].size; lo=t.a[0]
            if idx is None:
                i=off//es
                if z==0 and off==0 and ctx!='elem' and not(ctx=='str' and t.a[2].k!='char'): return name,t
                return s.path(f'{name}[{lo+i}]',t.a[2],off-i*es,None,z,ctx)
            o2=(off+lo*es)&0xffff if name[0]!='l' and 0 else off+lo*es
            if o2>=0x8000: o2-=65536
            ts=s.g.terms(idx); me=[x for c,x in ts if c==es]; rest=[(c,x) for c,x in ts if c!=es]
            if es==1: me=[idx]; rest=[]
            if not me: 
                i=off//es
                if t.a[2].k=='rec' and 0<=i<=t.a[1]-lo: return s.path(f'{name}[{lo+i}]',t.a[2],off-i*es,idx,z,ctx)
                raise Fail(f'index stride {name} es={es} {ts}')
            if len(me)>1: raise Fail('index dup')
            if not rest and not 0<=o2<max(es,1):
                k=o2//es; raise Fail(f'array origin {name} {o2} es {es}')
            ri=None
            for c,x in rest:
                y=N('*',x,C(c)) if c!=1 else x; ri=y if ri is None else N('+',ri,y)
            return s.path(f'{name}[{s.x(me[0],"num") if s.q else ""}]',t.a[2],o2,ri,z,ctx)
        if k=='rec':
            for n,o,f in RECS[t.a[0].lower()]:
                if idx is None:
                    if z==0 and off==0 and ctx not in('elem','field','str'): return name,t
                    if o<=off<o+f.size: return s.path(f'{name}.{n}',f,off-o,None,z,ctx)
                else:
                    try: return s.path(f'{name}.{n}',f,off-o,idx,z,ctx)
                    except Fail: pass
            raise Fail(f'rec {name}+{off}')
        if k=='string':
            if idx is not None: 
                if off: raise Fail('string idx')
                return f'{name}[{s.x(idx,"num") if s.q else ""}]',T('char')
            if off==0 and z!=1: return name,t
            if off==0: return f'length({name})',T('byte')
            return f'{name}[{off}]',T('char')
        if k=='regs':
            if z==0 and off==0: return name,t
            return name+'.'+({0:'al',1:'ah',2:'bl',3:'bh',4:'cl',5:'ch',6:'dl',7:'dh'}[off] if z==1 else {0:'ax',2:'bx',4:'cx',6:'dx',8:'bp',10:'si',12:'di',14:'ds',16:'es',18:'flags'}[off]),T('byte' if z==1 else 'word')
        if idx is not None: raise Fail(f'index on scalar {name}')
        if off==0 and (z==0 or z==t.size or k in('file','text','fileof','set')): return name,t
        if z==1 and t.size==2: return (f'lo({name})' if off==0 else f'hi({name})'),T('byte')
        if z==1 and off==0: return f'lo({name})',T('byte')
        if k=='longint' and z==2 and off==0: return f'word({name})',T('word')
        if k in('text','file','fileof') : return f'textrec({name}).x{off}',T('byte')
        raise Fail(f'part {name}:{t}+{off} z{z}')
    def lv(s,m,ctx=None):
        g=s.g; q=s.q; sp,base,d,idx=m.a; z=m.z
        if m.x is not None and hasattr(s,'withs'):
            for wid,wt,wo in reversed(s.withs):
                if wid is m.x:
                    ix=idx
                    if sp=='p': ix=base.a[1] if base.op=='pidx' and not wo[1] else idx
                    elif wo[1]: ix=idx.x if idx is not None and idx.op=='+' else None
                    n,t=s.path('\x01',wt,d-wo[0],ix,z,'field'); return n.replace('\x01.',''),t
        if sp=='g':
            if idx is not None:
                r=g.gidx(d,idx)
                if r is None: raise Fail(f'gidx {d:x} {idx}')
                return s.path(r[1],r[2],(d-r[0]) if d-r[0]<0x8000 else d-r[0]-65536,idx,z,ctx)
            r=g.gfind(d)
            if r is None: raise Fail(f'global {d:x}')
            return s.path(r[1],r[2],d-r[0],None,z,ctx)
        if sp in('l','u'):
            r=g.frame_of(q,m)
            if r is None: raise Fail('frame')
            o,d=r
            if not hasattr(o,'lvd'): Emit(g,o)
            if d>0 and d in o.pv: n,t,_=o.pv[d]; return s.path(n,t,0,idx,z,ctx)
            if o.res and o.res!='str' and -o.res<=d<0: return s.path(g.pname(o.key) if ctx=='dst' else f'RESULT_{g.pname(o.key)}',o.rt,d+o.res,None,z,ctx)
            if d>0:
                for po,(n,t,_) in o.pv.items():
                    if po<=d<po+t.size: return s.path(n,t,d-po,idx,z,ctx)
            best=None
            for ld,(n,t) in o.lvd.items():
                if idx is None:
                    if ld<=d<ld+t.size: return s.path(n,t,d-ld,None,z,ctx)
                else:
                    try: best=s.path(n,t,d-ld,idx,z,ctx) if best is None or ld==d else best
                    except Fail: pass
            if best: return best
            raise Fail(f'local {d:x} {idx}')
        if sp=='p':
            b=base; 
            if b.op=='pidx': idx=b.a[1]; b=b.a[0]
            if b.op=='m':
                r=g.frame_of(q,b)
                if r and r[1]>0:
                    o=r[0]
                    if not hasattr(o,'lvd'): Emit(g,o)
                    if o.res=='str' and r[1]==o.strres: return ('length('+g.pname(o.key)+')' if z==1 else g.pname(o.key) if ctx=='dst' else 'RESULT'),o.rt
                    if r[1] in o.pv and o.pv[r[1]][2]!='v': n,t,_=o.pv[r[1]]; return s.path(n,t,d,idx,z,ctx)
                n,t=s.lv(b)
                if t.k=='ptr' and t.a[0]: return s.path(n+'^',t.a[0],d,idx,z,ctx)
                if z==0 and idx is None and d==0: return n+'^',T('pointer')
                raise Fail(f'deref {n}:{t}+{d}')
            if b.op=='mkptr' : return f'mem[${b.a[0].a[0]:X}:{s.x(b.a[1])}]',T('byte')
            if b.op=='c' and z in(0,1): return f'mem[${(b.a[0]>>16)&0xffff:X}:${(b.a[0]&0xffff)+d:X}]',T('byte')
            raise Fail(f'ptr {b.op}')
        raise Fail(f'space {sp}')
    # ---- expressions
    def x(s,n,want=None,p=0):
        t,pr,ty_=s.ex(n,want)
        if want and ty_ is not None and ty_!='c':
            k=ty_.k
            if want=='char' and k in NUM: t,pr=f'chr({t})',4
            elif want=='char' and k=='boolean': t,pr=f'chr(ord({t}))',4
            elif want=='num' and k in('char','boolean'): t,pr=f'ord({t})',4
            elif want=='boolean' and k in NUM|{'char'}: t,pr=(f'boolean({t})',4)
        return f'({t})' if pr<p else t
    def const(s,v,z,want):
        if want=='char': return lit(bytes([v&255]))
        if want=='boolean' and v in(0,1): return ['false','true'][v]
        if want=='boolean': return f'boolean({v})'
        if want=='integer' and v>=0x8000 and z==2: return str(v-65536)
        return str(v)
    def isstr(s,n): return n.op in('addr','sval','scat','chrs','chra') or n.op=='fn' and n.z==4 and n.a[0] in('copy','paramstr','FExpand','GetEnv','FSearch')
    def st(s,n):
        """string-valued operand"""
        if n.op=='addr':
            a=n.a[0]
            if a.op=='lit': b=s.seg.b; o=a.a[0]; return lit(b[o+1:o+1+b[o]])
            t,ty_=s.lv(a,'str'); return t
        if n.op=='sval': return s.st(n.a[1])
        if n.op=='scat': return '+'.join(s.st(a) if a.op!='scat' else '('+s.st(a)+')' for a in n.a[0])
        if n.op=='chrs': return s.x(n.a[0],'char')
        if n.op=='chra': return s.lv(n.a[0])[0]
        return s.ex(n)[0]
    def kindof(s,n):
        """'char','boolean','num' of an 8-bit expression, or None for constants"""
        if n.op=='c': return None
        if n.op in('bool','notb','rel','and?','or?','in','inl'): return 'boolean'
        if n.op=='m':
            t=s.lv(n)[1].k; return t if t in('char','boolean') else 'num'
        if n.op=='call': 
            t=s.g.procs[n.a[0]]; Emit(s.g,t); return t.rt.k if t.rt.k in('char','boolean') else 'num'
        if n.op=='fn': return 'char' if n.x=='c' or n.a[0]=='upcase' else 'boolean' if n.x=='b' or n.a[0] in('odd','eof','eoln') else 'num'
        if n.op=='b0' : return 'num'
        return 'num'
    def intk(s,n):
        """signedness class of a 16-bit operand: i,w or None"""
        if n.op=='m':
            t=s.lv(n)[1].k; return 'w' if t=='word' else 'i' if t=='integer' else None
        if n.op in('+','-','*','div','mod','and','or','xor'):
            r={s.intk(a) for a in n.a[:2]}
            return 'x' if r>={'i','w'} else 'w' if 'w' in r else 'i' if 'i' in r else None
        if n.op=='call':
            t=s.g.procs[n.a[0]]; Emit(s.g,t); return 'w' if t.rt.k=='word' else 'i'
        return None
    def ex(s,n,want=None):
        o=n.op; I=T('integer')
        if o=='m': 
            t,ty_=s.lv(n); return t,4,ty_
        if o=='c': return s.const(n.a[0],n.z,want),4 if n.a[0]>=0 else 2,'c'
        if o=='rc': return rnum(n.a[0],n.x),4 if n.a[0]>=0 else 2,T('real')
        if o in('zx','zx4','sx4','flt'):
            t,p,ty_=s.ex(n.a[0],None)
            if ty_!='c' and ty_.k in('char','boolean'): t,p=f'ord({t})',4
            return t,p,(T('byte') if o=='zx' else ty_ if o in('sx4','zx4') else T('real'))
        if o=='sx':
            t,p,ty_=s.ex(n.a[0],None)
            if ty_!='c' and ty_.k=='boolean': t,p=f'ord({t})',4
            elif ty_!='c' and ty_.k=='char': t,p=f'shortint({t})',4
            return t,p,T('shortint')
        if o in('lo','hi') and n.a[0].op=='m':
            t,ty_=s.lv(n.a[0])
            if ty_.k in('ptr','pointer'): return ('ofs(' if o=='lo' else 'seg(')+t+'^)',4,T('word')
        if o=='mkptr': return f'ptr({s.x(n.a[0],"num")},{s.x(n.a[1],"num")})',4,T('pointer')
        if o in('b0','lo'): 
            t,p,ty_=s.ex(n.a[0],None); return t,p,ty_
        if o=='b1': t=s.x(n.a[0]); return f'hi({t})',4,T('byte')
        if o=='hi': raise Fail('hi')
        if o in('neg','not'):
            t=s.x(n.a[0],'num',4); return ('-' if o=='neg' else 'not ')+t,(2 if o=='neg' else 4),I if n.z<4 else T('longint')
        if o=='port': return f'port[{s.x(n.a[0],"num")}]',4,T('byte')
        if o in PREC:
            a,b=n.a[0],n.a[1]; p=PREC[o]
            if o=='+' and b.op=='c' and n.z==2 and b.a[0]>=0x8000 and n.x!='inc': 
                return f'{s.x(a,"num",2)}+(-{65536-b.a[0]})',2,I
            if a.op=='c' and b.op!='c' and o in('*','+','and','or','xor'): a,b=b,a
            if o=='*' and n.z==2 and b.op=='c' and b.a[0]>=0x8000: b=C(b.a[0]-65536,2)
            ta,tb=s.x(a,'num',p),s.x(b,'num',p+1)
            if n.z==2 and o in('+','-','*','and','or','xor','div','mod'):
                ka,kb=s.intk(a),s.intk(b)
                if {ka,kb}=={'i','w'}:
                    if kb=='w': tb=f'integer({s.x(b,"num")})'
                    else: ta=f'integer({s.x(a,"num")})'
            if n.z==4 and a.op in('sx4','zx4') and b.op in('sx4','zx4') and a.op==b.op: ta=f'longint({s.x(a,"num")})'
            r=T('real') if n.z==6 else T('longint') if n.z==4 else (T('word') if n.op in('div','mod') and n.x=='u' and s.intk(a)=='w' else I)
            return f'{ta}{o if o in "+-*/" else " "+o+" "}{tb}',p,r
        if o in('shl','shr'): return f'{s.x(n.a[0],"num",3)} {o} {s.x(n.a[1],"num",4)}',3,I
        if o=='bool': return s.cx(n.a[0]),1,T('boolean')
        if o in('rel','and?','or?','notb','in','inl','setle'): return s.cx(n),1,T('boolean')
        if o=='call': 
            q=s.g.procs[n.a[0]]
            if q.err: raise Fail('callee '+q.err)
            Emit(s.g,q); return s.callt(n),4,q.rt if q.res else None
        if o=='fn': return s.fnx(n)
        if o in('sval','addr','scat','chrs','chra'): return s.st(n),2 if o=='scat' or o=='sval' else 4,T('string',255)
        if o in('r0','r1'): return s.ex(n.a[0],want)
        raise Fail(f'expr {o}')
    def ptrc(s,v):
        k=((v>>16)&0xffff,v&0xffff)
        if k in s.g.pnames or k in s.g.procs: return '@'+s.g.pname(k)
        return f'ptr(${k[0]:X},${k[1]:X})'
    def sett(s,n,p=0):
        """set expression text"""
        if n.op=='setv': return s.sett(n.a[1],p)
        if n.op=='setc': n=n.a[0]
        if n.op=='setop': t=s.sett(n.a[1])+n.a[0]+s.sett(n.a[2],1); return f'({t})' if p else t
        if n.op=='setl': return '['+','.join('..'.join(s.x(e,'char') for e in x) if isinstance(x,tuple) else s.sett(x) for x in n.a[0])+']'
        if n.op=='addr': return s.sett(n.a[0],p)
        if n.op=='lit':
            b=s.seg.b[n.a[0]:n.a[0]+32]; f=lambda v:s.const(v,1,'char'); vs=[i for i in range(256) if b[i>>3]>>(i&7)&1]; el=[]; i=0
            while i<len(vs):
                j=i
                while j+1<len(vs) and vs[j+1]==vs[j]+1: j+=1
                if j-i>=2: el.append(f(vs[i])+'..'+f(vs[j]))
                else: el+=[f(v) for v in vs[i:j+1]]
                i=j+1
            return '['+','.join(el)+']'
        return s.lv(n)[0]
    def fnx(s,n):
        if n.a[0]=='length': return f'length({s.st(n.a[1])})',4,T('byte')
        f=n.a[0]; a=n.a[1:]; ch=n.x=='c' or f=='upcase'
        def w(e):
            if s.isstr(e): return s.st(e)
            if e.op=='m' and e.z==0: return s.lv(e)[0]
            return s.x(e,'char' if f=='upcase' else 'num')
        if f in('FExpand','GetEnv','copy','pos','paramstr','FSearch'): args=[s.st(e) if s.isstr(e) else s.x(e,'num') for e in a]
        else: args=[w(e) for e in a]
        if f in('eof','eoln') and a[0].op=='m' and a[0].a[0]=='g' and s.g.gname(a[0].a[2])=='input': args=[]
        t=f+('('+','.join(args)+')' if args else '')
        r='char' if ch else 'boolean' if n.x=='b' or f in('odd','eof','eoln','seekeof','seekeoln') else {1:'byte',2:'integer',4:'longint',6:'real'}[n.z]
        if n.z==4 and s.isstr(n): return t,4,T('string',255)
        return t,4,T(r)
    def lvt(s,t,m):
        """variable text whose type matches parameter type t: descend into leading fields when needed"""
        n,u=s.lv(m)
        while t.k in('rec','array') and str(u)!=str(t):
            if u.k=='rec': f=RECS[u.a[0].lower()][0]; n+='.'+f[0]; u=f[2]
            elif u.k=='array': n+=f'[{u.a[0]}]'; u=u.a[2]
            else: return s.lv(m)[0]
        return n
    def callt(s,n):
        g=s.g; q=g.procs[n.a[0]]
        if q.err: raise Fail('callee '+q.err)
        Emit(g,q); r=[]
        for (o,z,kd),e in g.args(q,n):
            nm,t,m=q.pv[o]
            if m in('r','c'):
                if isinstance(e,N) and e.op=='addr' and e.a[0].op!='lit' and t.k!='string': r.append(s.lvt(t,N('m',*e.a[0].a,z=0 if t.k in('rec','array','file','fileof','text','regs') else t.size,x=e.a[0].x)))
                elif isinstance(e,N) and e.op in('addr','sval'): r.append(s.st(e))
                else: r.append(s.lv(N('m','p',e,0,None,z=0))[0])
            elif isinstance(kd,tuple):
                r.append(s.lv(e.a[0])[0] if e.op=='addr' and t.k!='string' and e.a[0].op!='lit' else s.st(e) if s.isstr(e) else s.lv(N('m','p',e,0,None,z=0))[0])
            elif t.k in('array','rec') and isinstance(e,N) and e.op=='m': r.append(s.lv(memoff(e,0,0))[0])
            elif z==4 and isinstance(e,N) and e.op=='addr': r.append('@'+s.st(e))
            else:
                if not isinstance(e,N): raise Fail('arg')
                r.append(s.x(e,t.k if t.k in('char','boolean') or t.k=='integer' and e.op=='c' else 'num'))
        return g.pname(n.a[0])+('('+','.join(r)+')' if r else '')
    def cx(s,c,p=0):
        """condition text; p: 0 top, 1 operand of and/or/not"""
        o=c.op
        W=lambda t:f'({t})' if p else t
        if o=='true': return 'true'
        if o=='and?':
            def f(z): return s.cx(z,1) if z.op!='and?' else s.cx(z)
            return W(f(c.a[0])+' and '+s.cx(c.a[1],1))
        if o=='or?':
            def f(z): return s.cx(z,1) if z.op!='or?' else s.cx(z)
            return W(f(c.a[0])+' or '+s.cx(c.a[1],1))
        if o=='notb':
            return 'not '+s.cx(c.a[0],1)
        if o=='bool': return s.cx(c.a[0],p)
        if o=='inl':
            k=s.kindof(c.a[0]); el=[]
            for e in c.a[1]: el.append('..'.join(s.const(v.a[0],1,k) for v in e))
            return W(f'{s.x(c.a[0])} in [{",".join(el)}]')
        if o=='in':
            st=c.a[1]; k=s.kindof(c.a[0])
            if st.a[0]=='c':
                b=s.seg.b[st.a[2]:st.a[2]+32]; vs=[i for i in range(256) if b[i>>3]>>(i&7)&1]; el=[]; i=0
                while i<len(vs):
                    j=i
                    while j+1<len(vs) and vs[j+1]==vs[j]+1: j+=1
                    f=lambda v:s.const(v,1,k)
                    if j-i>=2: el.append(f(vs[i])+'..'+f(vs[j]))
                    else: el+= [f(v) for v in vs[i:j+1]]
                    i=j+1
                t='['+','.join(el)+']'
            else: t=s.lv(N('m',*st.a,z=0))[0]
            return W(f'{s.x(c.a[0])} in {t}')
        if o=='rel':
            r,a,b,sg=c.a
            if sg=='scmp': return W(f'{s.st(a)}{r}{s.st(b)}')
            if sg=='rcmp': return W(f'{s.x(a,None,2)}{r}{s.x(b,None,2)}')
            if sg=='setcmp': raise Fail('setcmp')
            if a.z==1:
                ka=s.kindof(a); kb=s.kindof(b)
                if ka=='boolean' and isc(b,0): return s.x(a,None,4 if r=='=' else p*4) if r=='<>' else 'not '+s.x(a,None,4)
                k=ka or kb or 'num'
                if ka and kb and ka!=kb: k='num'
                if a.op=='c' and b.op!='c' : pass
                return W(f'{s.x(a,k,2)}{r}{s.x(b,k,2)}')
            if a.z==4 and a.op=='m' and b.op=='c' and s.lv(a)[1].k in('ptr','pointer'): return W(f'{s.x(a)}{r}'+('nil' if b.a[0]==0 else s.ptrc(b.a[0])))
            k='integer' if sg=='s' and a.z==2 else 'num'
            if b.op=='c' and b.a[0]>=0x8000 and a.z==2 and s.intk(a)!='w': k='integer'
            return W(f'{s.x(a,"num",2)}{r}{s.x(b,k,2)}')
        # boolean valued expression
        t,pr,ty_=s.ex(c)
        if ty_ is not None and ty_!='c' and ty_.k!='boolean': return W(f'{t}<>0')
        return t
    # ---- statements
    def stmt(s,v):
        k=v[0]
        if k==':=':
            d,e=v[1],v[2]; t,ty_=s.lv(d,'dst')
            if t.startswith('length('):
                if isc(e,0): return t[7:-1]+":=''"
                t=t[7:-1]+'[0]'; ty_=T('char')
            if t.startswith(('lo(','hi(')) and ty_.k=='byte': t='WordRec('+t[3:-1]+').'+t[:2]
            if t.startswith(('lo(','hi(')): raise Fail('part store '+t)
            if e.op=='getmem': return f'getmem({t},{s.x(e.a[0])})'
            if ty_.k in('ptr','pointer') and e.op=='c':
                if e.a[0]==0: return f'{t}:=nil'
                return f'{t}:={s.ptrc(e.a[0])}'
            w=ty_.k if ty_.k in('char','boolean','integer') else 'num'
            if w=='integer':
                if e.op!='c': w='num'
            return f'{t}:={s.x(e,w)}'
        if k=='port:=': return f'port[{s.x(v[1],"num")}]:={s.x(v[2],"num")}'
        if k=='inline': return f'inline({v[1]})'
        if k=='set:=': return f'{s.lv(v[1],"dst")[0]}:={s.sett(v[2])}'
        if k in('inc','dec'):
            t,ty_=s.lv(v[1])
 
            if ty_.k in('ptr','pointer'): t=f'longint({t})'
            if t.startswith('length('): t=t[7:-1]+'[0]'
            return f'{k}({t})' if v[2] is None else f'{k}({t},{s.x(v[2],"num")})'
        if k=='s:=':
            t,ty_=s.lv(v[1],'dst')
            if ty_.k in('rec','array'): t,ty_=s.lv(v[1],'str')
            return f'{t}:={s.st(v[2])}'
        if k=='r:=': 
            a,b=s.lv(v[1],'dst'),s.lv(v[2]); return f'{a[0]}:={b[0]}'
        if k=='call': return s.callt(v[1])
        if k=='fcall': return s.fnx(v[1])[0]
        if k=='io':
            nm,f,a=v[1:]; r=[]
            if f.a[0]=='g' and s.g.gname(f.a[2]) in('output','input'): pass
            else: r.append(s.lv(f)[0])
            for n,e,w in a:
                if n=='WrStr': t=s.st(e)
                elif n=='WrChr': t=s.x(e,'char')
                elif n=='WrBool': t=s.x(e,'boolean')
                elif n.startswith('Rd'): t=s.lv(e)[0]
                else: t=s.x(e,'num')
                if n=='WrReal':
                    if not(isc(w[1],65535) and isc(w[0])): t+=':'+s.x(w[0])+('' if isc(w[1],65535) else ':'+s.x(w[1]))
                elif n.startswith('Wr') and not isc(w[0],0): t+=':'+s.x(w[0])
                r.append(t)
            return nm+('('+','.join(r)+')' if r else '')
        if k=='recio': return f'{v[1]}({s.lv(v[2])[0]},{s.lv(v[3])[0]})'
        if k=='std':
            nm=v[1].split(':')[0]; a=v[2]; F_=v[1].endswith(':F')
            if nm=='halt': return 'halt' if isc(a[0],0) else f'halt({s.x(a[0])})'
            if nm in('reset','rewrite') and F_:
                sz=a[1].a[0] if a[1].op=='c' else None; t,ty_=s.lv(a[0])
                return f'{nm}({t})' if ty_.k=='fileof' else f'{nm}({t},{s.x(a[1])})'
            r=[]
            for i,e in enumerate(a):
                if not isinstance(e,N): r.append(str(e)); continue
                if nm=='str' and i in(1,2) and len(a)==4 or nm=='str' and i==1 and len(a)==3:
                    if isc(e,0) and i==1 and len(a)==3: continue
                    r[-1]+=':'+s.x(e); continue
                if s.isstr(e): r.append(s.st(e))
                elif e.op=='m' and e.z==0: r.append(s.lv(e)[0])
                elif nm=='SetIntVec' and i==1 and e.op=='c': r.append(s.ptrc(e.a[0]))
                elif nm=='val' and i==1: r.append(s.lv(e)[0])
                else: r.append(s.x(e,'num' if nm!='fillchar' else 'num'))
            return nm+('('+','.join(r)+')' if r else '')
        if k in('include','exclude'):
            d,e=v[1],v[2]; o='or' if k=='include' else 'and'; t,ty_=s.lv(d); return f'{t}:={t} {o} {s.x(e,"num")}'
        raise Fail(f'stmt {k}')
    def uses(s,st):
        r={}
        def f(m):
            if m.op=='m' and m.x is not None and m.a[0] in('p','g','l'): r[id(m.x)]=m
        def g_(b):
            for x in b or []: h(x)
        def h(x):
            if x.k=='s': walk(x.v,f)
            elif x.k=='case':
                walk(x.v,f); [g_(b) for _,b in x.arms]; g_(x.els)
            else:
                for n in('c','v','a','b'):
                    y=getattr(x,n,None)
                    if isinstance(y,N): walk(y,f)
                    elif isinstance(y,list): g_(y)
                g_(getattr(x,'body',None))
        h(st); return r
    def block(s,b,ind):
        out=[]; lab={}
        U=[s.uses(x) for x in b]; i=0
        while i<len(b):
            if b[i].k=='s' and b[i].v[0]=='wsave':
                es,di=b[i].v[2:]; k=0
                if es=='DS':
                    wid=di; m=s.q.sc.offs_mem('g',di,0,0); wo=(m.a[2],m.a[3] is not None)
                elif es=='SS': wid=di; m=s.q.sc.offs_mem('l',di,0,0); wo=(m.a[2],m.a[3] is not None)
                elif es.op=='hi': wid=es.a[0]; pp,kk=s.q.sc.ptr(es,di); m=N('m','p',pp,kk,None,z=0); wo=(kk,pp.op=='pidx')
                elif es.op=='seg': wid=es.a[0]; m=N('m',*wid.a,z=0); wo=(m.a[2],m.a[3] is not None)
                else: raise Fail('wsave es')
                t,ty_=s.lv(m)
                while ty_.k!='rec':
                    if ty_.k!='array': raise Fail(f'wsave {t}:{ty_}')
                    t+=f'[{ty_.a[0]}]'; ty_=ty_.a[2]
                J=[j for j in range(i+1,len(b)) if id(wid) in U[j]]
                if not J: raise Fail('wsave unused')
                j=max(J); s.withs.append((wid,ty_,wo))
                out.append(' '*ind+f'with {t} do begin'); out+=s.block(b[i+1:j+1],ind+1); out.append(' '*ind+'end;'); s.withs.pop(); i=j+1; continue
            w=[k for k in U[i] if any(k in U[j] for j in range(i+1,len(b))) and not any(id(z[0])==k for z in s.withs)]
            w=[k for k in w if U[i][k].a[0]!='p']
            if w:
                k=w[0]; j=max(j for j in range(i,len(b)) if k in U[j]); m=U[i][k]
                try:
                    if m.a[0]=='p': t,ty_=s.lv(N('m','p',m.a[1] if m.a[1].op!='pidx' else m.a[1],0,None,z=0)); wo=0
                    else: raise Fail('with computed')
                    if ty_.k!='rec': raise Fail(f'with {t}:{ty_}')
                except Fail as e: raise Fail('WITH '+str(e))
                s.withs.append((m.x,ty_,(wo,False))); 
                out.append(' '*ind+f'with {t} do begin'); out+=s.block(b[i:j+1],ind+1); out.append(' '*ind+'end;'); s.withs.pop(); i=j+1; continue
            x=b[i]; A=x.it.s
            if A in s.q.st.labels and A not in s.done: s.done.add(A); out.append(f'L{A:X}:')
            out+=s.stm(x,ind); i+=1
        return out
    def body(s,b,ind):
        """statement or compound, returns (lines) without trailing ';' on last"""
        l=s.block(b,ind+1)
        return l
    def stm(s,x,i):
        p=' '*i; k=x.k
        def comp(b,head,tail=';',force=False):
            l=s.block(b,i+1)
            if len(b)==1 and not force and not l[0].startswith('L') and not l[0].lstrip().startswith('with'):
                l[-1]=l[-1][:-1]+tail if l[-1].endswith(';') else l[-1]+tail
                if len(l)==1: return [p+head+' '+l[0].lstrip()]
                return [p+head]+l
            if not l: return [p+head+(' '+tail if tail else ' begin end')]
            return [p+head+' begin']+l+[p+'end'+tail]
        if k=='s': 
            v=x.v
            if v[0]=='wsave': raise Fail('wsave')
            t=s.stmt(v)
            if (v[0] in('io','recio') or v[0]=='std' and v[1].split(':')[0] in IOS) and not(x.it.w and 'io' in x.it.w): t='{$I-}'+t+'{$I+}'
            return [p+t+';']
        if k in('exit','break','continue'): return [p+k+';']
        if k=='goto': return [p+f'goto L{x.t:X};']
        if k=='if':
            c=s.cx(x.c)
            if x.b is None: return comp(x.a,f'if {c} then')
            dang=len(x.a)==1 and x.a[0].k in('if','while','for') 
            r=comp(x.a,f'if {c} then','',force=dang)
            if len(x.b)==1 and x.b[0].k=='if':
                l=s.stm(x.b[0],i); return r+[p+'else '+l[0].lstrip()]+l[1:]
            return r+comp(x.b,'else')
        if k=='while': return comp(x.body,f'while {s.cx(x.c)} do')
        if k=='repeat': return [p+'repeat']+s.block(x.body,i+1)+[p+f'until {s.cx(x.c)};']
        if k=='for':
            t,ty_=s.lv(x.v); w=ty_.k if ty_.k in('char','boolean','integer') else 'num'
            return comp(x.body,f'for {t}:={s.x(x.a,w)} {"downto" if x.dn else "to"} {s.x(x.b,w)} do')
        if k=='case':
            kd=s.kindof(x.v) if x.v.z==1 else 'integer'; r=[p+f'case {s.x(x.v)} of']
            for el,b in x.arms:
                h=','.join('..'.join(s.const(v.a[0],v.z,kd) for v in e) for e in el)+':'
                l=s.block(b,i+2)
                if len(b)==1 and len(l)==1: r.append(p+' '+h+' '+l[0].lstrip())
                else: r+=[p+' '+h+' begin']+l+[p+' end;']
            if x.els is not None: 
                l=s.block(x.els,i+2)
                r+= [p+' else']+l
            return r+[p+'end;']
        raise Fail('stm '+k)
    def tname(s,t):
        """named type for parameter lists"""
        g=s.g
        if t.k=='string': return 'string' if t.a[0]==255 else g.tn(t,f'Str{t.a[0]}')
        if t.k in('array','fileof','ptr','set'): return g.tn(t,re.sub(r'[^A-Za-z0-9]+','_','T'+str(t)))
        return str(t)
    def head(s,name=None):
        q=s.q; g=s.g; r=[]
        for o,z,kd in q.params:
            n,t,m=q.pv[o]; r.append(({'v':'','r':'var ','c':'const '}[m])+n+':'+s.tname(t))
        h=('function ' if q.res else 'procedure ')+(name or g.pname(q.key))+('('+'; '.join(r)+')' if r else '')
        return h+(':'+s.tname(q.rt) if q.res else '')
    def text(s,ind=0):
        q=s.q; p=' '*ind; s.withs=[]; s.done=set(); q.done=True
        nest=[x for x in s.g.procs.values() if x.nested==q.key]
        r=[]
        if q.err or q.serr: raise Fail(q.err or q.serr)
        ini=q.key in g_inits(s.g)
        if not q.sc.main and not ini: r.append(p+s.head()+';')
        if q.st.labels: r.append(p+'label '+','.join(f'L{x:X}' for x in sorted(q.st.labels))+';')
        b=s.block(q.tree,ind+1)
        for A in q.st.labels-s.done:
            if A==q.st.exit: b.append(f'L{A:X}:')
            else: raise Fail(f'label {A:x}')
        if q.vars and not q.sc.main:
            r.append(p+'var '+q.vars[0][0]+':'+s.g.vt(q.vars[0][1])+';'); r+=[p+' '+n+':'+s.g.vt(t)+';' for n,t in q.vars[1:]]
        for x in sorted(nest,key=lambda x:x.entry): r+=s.g.ptext(x,ind+1)
        if q.sc.main or q.key in g_inits(s.g): return r,b
        return r+[p+'begin']+b+[p+'end;']
def _wrap(l,w=120):
    out=[]
    while len(l)>w:
        # find a break position outside quotes
        inq=False; best=0
        for i,c in enumerate(l[:w]):
            if c=="'": inq=not inq
            elif not inq and c in ' ,+(;=' and i>4 : best=i+1
        if not best:
            # split the literal
            inq=False; qs=0
            for i,c in enumerate(l[:w-4]):
                if c=="'":
                    inq=not inq
                    if inq: qs=i
            j=w-6
            while l[j-1]=="'" or l[j]=="'": j-=1
            e=j
            while True:
                e=l.index("'",e)
                if l[e:e+2]=="''": e+=2; continue
                break
            # include following control characters / literals
            f=e+1
            while f<len(l) and l[f] in "#'0123456789":
                if l[f]=="'":
                    f+=1
                    while True:
                        f=l.index("'",f)
                        if l[f:f+2]=="''": f+=2; continue
                        break
                f+=1
            l=l[:qs]+'('+l[qs:j]+"'+'"+l[j:f]+')'+l[f:]
            # break after the '+'
            k=j+3; out.append(l[:k]); l=l[k:]; continue
        out.append(l[:best]); l='  '+l[best:]
    return out+[l]
def g_inits(g):
    """unit initialisation procedures called from the main program prologue"""
    if not hasattr(g,'_inits'):
        p=g.p; q=p.segs[p.m.cs].procs[p.m.ip]; g._inits=set()
        for i in q.ins:
            if i.code!=Code.CALL_PTR1616: break
            a,b=i.far_branch_selector,i.far_branch16
            if p.segs[a].kind!='rtl': g._inits.add(p.target(a,b))
    return g._inits
def _gname(g,d):
    r=g.gfind(d); return r[1].lower() if r and r[0]==d else None
Gen.gname=_gname
def _tn(g,t,n):
    g.types=getattr(g,'types',{}); g.types.setdefault(n,t); return n
Gen.tn=_tn
def _vt(g,t):
    """variable type text: reuse the declared name of an identical structured type"""
    if t.k=='fileof' and t.a[0].k=='string' and t.a[0].a[0]<255: g.tn(t.a[0],f'Str{t.a[0].a[0]}')
    if t.k in('array','ptr','fileof','string'):
        x=str(t)
        for n,u in getattr(g,'types',{}).items():
            if u.k==t.k and str(u)==x: return n
    if t.k=='array': return f'array[{t.a[0]}..{t.a[1]}] of {_vt(g,t.a[2])}'
    if t.k=='fileof': return f'file of {_vt(g,t.a[0])}'
    return x if t.k=='ptr' else str(t)
Gen.vt=_vt
def _ptext(g,q,ind=0):
    try:
        if q.err: raise Fail(q.err)
        if getattr(q,'ovr',None): return list(q.ovr)
        return Emit(g,q).text(ind)
    except (Fail,AttributeError,KeyError,TypeError,IndexError,ValueError) as e:
        g.fails=getattr(g,'fails',[]); g.fails.append((q.key,f'{type(e).__name__} {e}'))
        n=g.pname(q.key)
        if os.environ.get('TB')=='%x:%x'%q.key: import traceback; traceback.print_exc()
        try: h=Emit(g,q).head() if not q.err else f'procedure {n}'
        except Exception as e2: h=f'procedure {n}'
        return [' '*ind+h+';',' '*ind+f'{{@fail {str(e)[:80].replace("}","")}}}',' '*ind+'begin end;']
Gen.ptext=_ptext
