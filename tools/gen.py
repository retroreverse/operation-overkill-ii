"""Generate a compilable Pascal tree for a target program: gen.py PROG OUTDIR"""
import sys,os,shutil,re
from pas import *; from pas import _wrap,g_inits
SKIP_VARS={'input','output'}
ONLY=None
def write(d,name,lines):
    if ONLY is not None and name not in ONLY: return
    open(f'{d}/{name}.PAS','w',encoding='latin1').write('\n'.join(z for l in lines for z in _wrap(l))+'\n')
def align(cur,z): return cur+(cur&1) if z>1 else cur
def filler(cur,off,z):
    """[(offset,size)] of filler variables so that a z-byte variable lands on off"""
    if align(cur,z)==off: return []
    k=off-cur
    if k<=0: return None
    if k==1: return [(cur,1)]
    r=[]
    if cur&1: r.append((cur,1)); cur+=1; k-=1
    if k: r.append((cur,k))
    return r
def layout_text(g,lo,hi,fmt):
    o=[]; cur=lo
    for off,(n,t) in [x for x in g.gl if lo<=x[0]<hi]+[(hi,(None,None))]:
        z=t.size if t else 2; f=filler(cur,off,z)
        if f is None: print(f'odd {off:x} {t} cur {cur:x}'); f=[]
        for a,k in f:
            if t is None and k==1: continue
            o.append(fmt(f'fill{a:04X}',T('array',1,k,T('byte')) if k>1 else T('byte'),a))
        if t: o.append(fmt(n,t,off)); cur=off+t.size
    return o
def globals_text(g,lo,hi): return layout_text(g,lo,hi,lambda n,t,a:f' {n}:{g.vt(t)};')
def consts_text(g,lo,hi):
    D=g.p.data
    def fmt(n,t,a):
        try: return f' {n}:{g.vt(t)}={cval(g,t,D[a:a+t.size])};'
        except Exception as e: print(f'const {a:x} {t}: {e}'); return f' {n}:{t};'
    return layout_text(g,lo,hi,fmt)
def cval(g,t,b):
    """Pascal initialiser text for raw bytes of a type"""
    import struct
    k=t.k
    if k in('byte',): return str(b[0])
    if k=='shortint': return str(struct.unpack('b',b)[0])
    if k=='boolean': return ['false','true'][b[0]]
    if k=='char': return lit(b[:1])
    if k=='integer': return str(struct.unpack('<h',b)[0])
    if k=='word': return str(struct.unpack('<H',b)[0])
    if k=='longint': return str(struct.unpack('<i',b)[0])
    if k=='string':
        if any(b[b[0]+1:]) or b[0]>=len(b): raise Exception('string garbage '+repr(b[:40]))
        return lit(b[1:1+b[0]])
    if k=='real': 
        w=struct.unpack('<HHH',b); return rnum(real3(*[C(x) for x in w]).a[0],w)
    if k in('ptr','pointer'):
        if any(b): raise Exception('pointer const')
        return 'nil'
    if k=='array':
        n=t.a[2].size
        if t.a[2].k=='char' : return lit(b)
        return '('+','.join(cval(g,t.a[2],b[i:i+n]) for i in range(0,len(b),n))+')'
    if k=='rec':
        return '('+';'.join(f'{n}:{cval(g,f,b[o:o+f.size])}' for n,o,f in RECS[t.a[0].lower()])+')'
    raise Exception('const '+str(t))
def fw(h): return h[:-1]+' forward; {$F-}' if h.endswith('\0') else h+' forward;'
def generate(g,d,uname=None,gvar=None):
    p=g.p; os.makedirs(d,exist_ok=True); g.fails=[]
    un={s:(g.unames.get(s) or f'U{s:04X}') for s in p.segs if p.segs[s].kind!='rtl'}
    main=p.m.cs; order=[s for s in p.segs if p.segs[s].kind!='rtl' and s!=main and s not in g.rtlsegs]
    texts={}
    for s in order+[main]:
        sg=p.segs[s]; body=[]; heads=[]; fwd=[]
        tops=[q for e,q in sorted(sg.procs.items()) if not getattr(q,'nested',None) and not(s==main and e==p.m.ip) and (s,e) not in g_inits(g)]
        ff=False
        for q in tops:
            far=q.ins[-1].mnemonic==M.RETF
            exp=far and s!=main and (sg.kind!='ovl' or q.entry in sg.entries or (s,q.entry) in g.exports)
            t=g.ptext(q)
            for x,u,v in g.subs:
                if x==s: t=[l.replace(u,v) for l in t]
            want=far and not exp and sg.kind!='ovl' 
            if want!=ff: t=['{$F'+('+' if want else '-')+'}']+t; ff=want
            body+=t
            h=t[0] if not t[0].startswith('{$F') else t[1]
            h=h.replace(' external;','').replace(' assembler;','')
            (heads if exp else fwd).append((q.entry,('{$F+}'+h+'\0' if want else h)))
        if ff: body.append('{$F-}')
        if sg.kind=='ovl': heads.sort(key=lambda x:sg.entries.index(x[0]) if x[0] in sg.entries else 9999)
        for e,q in sg.procs.items():
            if (s,e) in g_inits(g):
                try:
                    if q.err: raise Fail(q.err)
                    r,b=Emit(g,q).text(); g.uinit[s]=b; body+=r
                except Fail as x: g.fails.append(((s,e),str(x)))
        texts[s]=(heads,fwd,body)
    mq=p.segs[main].procs[p.m.ip]
    try:
        if mq.err: raise Fail(mq.err)
        r,b=Emit(g,mq).text(); md=r
    except Fail as e: g.fails.append((mq.key,str(e))); b=['{@fail main}']; md=[]
    # types live in the common globals unit
    if g.gseg: g.guname=un[g.gseg]
    I={}
    for n,t in getattr(g,'types',{}).items():
        I[n]=f' {n}={"^"+t.a[0].a[0] if t.k=="ptr" and t.a[0] and t.a[0].k=="rec" else t};'
        if t.k=='array': I[n]=f' {n}=array[{t.a[0]}..{t.a[1]}] of {g.vt(t.a[2])};'
    for n,fl in list(g.userrec.items())+list(getattr(g,'autorec',{}).items()): I[n]=f' {n}=record '+' '.join(f'{a}:{g.vt(t)};' for a,_,t in fl)+' end;'
    tyl=['type']; done=set(); low={n.lower():n for n in I}
    def put(n):
        if n in done: return
        done.add(n)
        for w in re.findall(r'\w+',I[n]):
            if w.lower() in low and w.lower()!=n.lower(): put(low[w.lower()])
        tyl.append(I[n])
    for n in I: put(n)
    xt=[]
    if ONLY is not None:
        # types the shared globals unit (generated from OOII) does not know
        sh=open('work/o2/U2D26.PAS',encoding='latin1').read(); have={'dirdisplay','r_display','l_display','key_hooks'}|{m.lower() for m in re.findall(r'(?m)^ (\w+)=',sh[:sh.index('\nconst')])}
        xt=[l for l in tyl[1:] if re.match(r' (\w+)=',l)[1].lower() not in have]; xt=['type']+xt if xt else []
    def data(s):
        if s not in g.own: return []
        a,b,c,e=g.own[s]; r=[]
        if b: r+=['const']+consts_text(g,a,b)
        if e: r+=['var']+globals_text(g,c,e)
        return r
    if not g.gseg: write(d,g.guname,['unit '+g.guname+';','{$A+}','interface']+tyl+data(None)+['implementation','end.'])
    alluses=['oocrt','dos']
    owner={}
    for x in order:
        if x==g.gseg: continue
        for l in data(x)+[h for _,h in texts[x][0]]:
            m=re.match(r'\s*(?:procedure|function)\s+(\w+)|\s+(\w+):',l)
            if m: owner[(m[1] or m[2]).lower()]=x
    def usedby(s,body):
        w={x.lower() for l in body for x in re.findall(r'\w+',l)}; r=[un[x] for x in order if x!=s and x in {owner[y] for y in w if y in owner} and not(xt and x==g.tunit and uses_xt(s))]
        return ['uses '+','.join(r)+';'] if r else []
    xn={re.match(r' (\w+)=',l)[1].lower() for l in xt[1:]}
    def uses_xt(s): return any(w.lower() in xn for l in data(s)+[h for _,h in texts[s][0]+texts[s][1]]+texts[s][2] for w in re.findall(r'\w+',l))
    for s in order:
        heads,fwd,body=texts[s]; n=un[s]; sg=p.segs[s]; sp=any(q.sc.splus for q in sg.procs.values() if hasattr(q,'sc') and q.sc.splus is not None)
        o=[f'unit {n};','{$S'+('+' if sp else '-')+',I+,R-,B-,V-,G-'+g.opt.get(s,',F+,O+' if sg.kind=='ovl' else ',F-')+'}','interface']+(['uses oocrt,dos;']+tyl if s==g.gseg else [f'uses oocrt,dos,{g.guname}'+(','+un[g.tunit] if xt and s!=g.tunit and s not in __import__('share').UNITS[g.name] and uses_xt(s) else '')+';'])+(xt if s==g.tunit else [])+data(s)
        o+=[h for _,h in heads]+['implementation']+usedby(s,body)
        o+=[fw(h) for _,h in fwd if 'external' not in h]+g.uextra.get(s,[])+body
        ini=g.uinit.get(s)
        o+=(['begin']+ini if ini else [])+['end.']; write(d,n,o)
    heads,fwd,body=texts[main]; sp=any(q.sc.splus for q in p.segs[main].procs.values() if hasattr(q,'sc') and q.sc.splus is not None)
    ov=[s for s in order if p.segs[s].kind=='ovl']
    uo=list(reversed(order))
    if g.uorder: i=min(uo.index(x) for x in g.uorder); uo=[x for x in uo if x not in g.uorder]; uo[i:i]=g.uorder
    o=['{$S'+('+' if sp else '-')+',I+,R-,B-,V-,G-'+(',F+' if ov else '')+'}']+(['{$M '+g.opt['M']+'}'] if 'M' in g.opt else [])+[f'program {g.name};','uses '+','.join(alluses+(['overlay'] if ov else [])+([] if g.gseg else [g.guname])+[un[s] for s in uo])+';']
    o+=[f'{{$O {un[s]}}}' for s in ov]+(['{$F-}'] if ov else [])+data(main)
    o+=[fw(h) for _,h in fwd]+body+md+['begin']+b+['end.']; write(d,g.name,o)
    return un
if __name__=='__main__':
    n,d=sys.argv[1:3]; g=Gen(n); f=sys.stdout; sys.stdout=open(os.devnull,'w'); generate(g,d); sys.stdout=f; un=generate(g,d)
    import share
    if n in share.UNITS: ONLY={n}|{un[s] for s in un if s not in share.UNITS[n] and not(n=='OOSETUP' and s in share.LIBS)}; [os.remove(f'{d}/{f}') for f in os.listdir(d) if f.endswith('.PAS')]; generate(g,d)
    print(len(g.fails),'fails'); [print('%04x:%04x %s'%(*k,m)) for k,m in g.fails[:int(sys.argv[3]) if len(sys.argv)>3 else 40]]
