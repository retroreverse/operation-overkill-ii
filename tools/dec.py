"""Symbolic scanner: turns one TP7 procedure into a linear item list (statements, cond jumps, jumps)."""
import struct,sys
from prog import *
from iced_x86 import Register as R, Mnemonic as M, OpKind as K, Code
REG={R.AX:'ax',R.BX:'bx',R.CX:'cx',R.DX:'dx',R.SI:'si',R.DI:'di',R.BP:'bp',R.SP:'sp',R.AL:'al',R.AH:'ah',R.BL:'bl',R.BH:'bh',R.CL:'cl',R.CH:'ch',R.DL:'dl',R.DH:'dh',R.ES:'es',R.DS:'ds',R.SS:'ss',R.CS:'cs'}
LO={'al':'ax','bl':'bx','cl':'cx','dl':'dx'}; HI={'ah':'ax','bh':'bx','ch':'cx','dh':'dx'}
class Err(Exception): pass
class N:
    __slots__=('op','a','z','x','used')
    def __init__(s,op,*a,z=2,x=None): s.op=op;s.a=a;s.z=z;s.x=x;s.used=0
    def __repr__(s): return f"{s.op}{s.z}({','.join(map(repr,s.a))})"
def same(p,q):
    if p is q: return True
    if not isinstance(p,N) or not isinstance(q,N): return p==q
    if p.op=='call' or q.op=='call': return False
    return p.op==q.op and p.z==q.z and len(p.a)==len(q.a) and all(same(a,b) for a,b in zip(p.a,q.a))
def C(v,z=2): return N('c',v,z=z)
def isc(n,v=None): return isinstance(n,N) and n.op=='c' and (v is None or n.a[0]==v)
# mem: ('m', space, base, disp, idx) space: 'g' global, 'l' frame, 'p' pointer base expr, 'u' outer frame (base = level)
def mem(sp,base,disp,idx,z): return N('m',sp,base,disp,idx,z=z)
def memoff(n,d,z): return N('m',n.a[0],n.a[1],n.a[2]+d,n.a[3],z=z,x=n.x)
def adj(a,b,d):
    return isinstance(a,N) and isinstance(b,N) and a.op=='m'==b.op and a.a[0]==b.a[0] and a.a[2]+d==b.a[2] and same(a.a[1],b.a[1]) and same(a.a[3],b.a[3])
def pair(lo,hi):
    """combine two 16-bit halves to a 32-bit expression, or None"""
    if lo.op=='lo' and hi.op=='hi' and lo.a[0] is hi.a[0]: return lo.a[0]
    if hi.op=='sgn' and hi.a[0] is lo: return N('sx4',lo,z=4)
    if lo.op=='c' and hi.op=='c': 
        v=hi.a[0]<<16|lo.a[0]; return C(v-(1<<32) if v>>31 else v,4)
    if adj(lo,hi,2): return memoff(lo,0,4)
    if isc(hi,0): return N('zx4',lo,z=4)
    if lo.op=='+' and hi.op=='adc' or lo.op=='-' and hi.op=='sbb':
        a=pair(lo.a[0],hi.a[0]); b=pair(lo.a[1],hi.a[1])
        if a and b: return N(lo.op,a,b,z=4)
    if lo.op==hi.op and lo.op in('and','or','xor'):
        a=pair(lo.a[0],hi.a[0]); b=pair(lo.a[1],hi.a[1])
        if a and b: return N(lo.op,a,b,z=4)
    if lo.op=='neg' and hi.op=='sbb' and hi.a[0].op=='not':
        a=pair(lo.a[0],hi.a[0].a[0])
        if a: return N('neg',a,z=4)
    if lo.op=='not' and hi.op=='not':
        a=pair(lo.a[0],hi.a[0]); 
        if a: return N('not',a,z=4)
    if hi.op=='c' and hi.a[0]>=0x40 and lo.op!='c': return N('mkptr',hi,lo,z=4)
    if lo.op=='off' and hi.op=='seg' and lo.a[0] is hi.a[0]: return N('addr',lo.a[0],z=4)
    return None
def real3(a,b,d):
    if a.op=='r0' and b.op=='r1' and d.op=='r2' and a.a[0] is b.a[0] is d.a[0]: return a.a[0]
    if a.op==b.op==d.op=='c':
        e=a.a[0]&255
        if e==0: return N('rc',0.0,z=6)
        m=(d.a[0]<<24|b.a[0]<<8|a.a[0]>>8); s=-1 if m>>39 else 1
        m=(m&0x7fffffffff)|1<<39
        return N('rc',s*m*2.0**(e-129-39),z=6,x=(a.a[0],b.a[0],d.a[0]))
    if adj(a,b,2) and adj(b,d,2): return memoff(a,0,6)
    if d.op=='xor' and isc(d.a[1],0x8000):
        r=real3(a,b,d.a[0]); 
        if r: return N('neg',r,z=6)
    if d.op=='and' and isc(d.a[1],0x7fff):
        r=real3(a,b,d.a[0]); 
        if r: return N('fn','abs',r,z=6)
    return None
CC={M.JE:'=',M.JNE:'<>',M.JL:'<',M.JGE:'>=',M.JLE:'<=',M.JG:'>',M.JB:'<',M.JAE:'>=',M.JBE:'<=',M.JA:'>',M.JNS:'ns',M.JS:'s'}
SIGNED={M.JL,M.JGE,M.JLE,M.JG}
NEG={'=':'<>','<>':'=','<':'>=','>=':'<','>':'<=','<=':'>','ns':'s','s':'ns'}
def neg(c):
    if c.op=='rel': return N('rel',NEG[c.a[0]],c.a[1],c.a[2],c.a[3],z=1,x=c.x)
    if c.op=='notb': return c.a[0]
    if c.op=='and?': return N('or?',neg(c.a[0]),neg(c.a[1]),z=1)
    if c.op=='or?': return N('and?',neg(c.a[0]),neg(c.a[1]),z=1)
    return N('notb',c,z=1)
class It:
    __slots__=('k','s','e','v','t','w')
    def __init__(s,k,st,e,v=None,t=None): s.k=k;s.s=st;s.e=e;s.v=v;s.t=t;s.w=None
    def __repr__(s): return f'{s.k}@{s.s:x}-{s.e:x} {s.v} ->{s.t if s.t is None else hex(s.t)}'
def fixlong(items):
    """merge hi/lo word compare chains (including far-jump trampolines) into 32-bit compares"""
    out=[]; k=0; tg={x.t for x in items if x.t is not None}
    def rel(x): return x.k=='cj' and x.v.op=='rel' and x.v.a[3] in('e','u','s') and x.v.a[1].z==2
    def cj(k):
        """normalised jump at k -> (It, next)"""
        if k>=len(items) or not rel(items[k]): return None,k
        x=items[k]
        if k+1<len(items) and items[k+1].k=='jmp' and items[k+1].s==x.e and x.t==items[k+1].e and items[k+1].s not in tg:
            y=items[k+1]; return It('cj',x.s,y.e,neg(x.v),y.t),k+2
        return x,k+1
    def srcs(a,b): return pair(b.v.a[1],a.v.a[1]),pair(b.v.a[2],a.v.a[2])
    while k<len(items):
        a,j=cj(k); done=False
        if a is not None:
            m=a; two=False
            b,j2=cj(j)
            if b is not None and b.v.x is a.v.x and items[j].s==(items[j-1].e): two=True; j=j2; b,j2=cj(j)
            if b is not None and b.v.a[3]!='s' and items[j].k=='cj':
                raw=items[j]; L,Rr=srcs(a,raw)
                if L is not None and Rr is not None and (L.op!='zx4' or Rr.op!='c') and not(len(a.v.x)>4 and a.v.x[4] and raw.v.a[2].op!='c'):
                    ext=lambda n:n.op in('sgn','hi','c')
                    if two or a.v.a[3]=='e'==b.v.a[3] and (raw.v.a[1].op!='c' or Rr.op!='c') and a.t in(b.t,b.e,raw.e):
                        out.append(It('cj',a.s,raw.e,N('rel',raw.v.a[0],L,Rr,'s' if two else 'e',z=1),raw.t)); out[-1].w='far' if any(y.k=='jmp' for y in items[k:j]) else None; k=j+1; done=True
        if not done: out.append(items[k]); k+=1
    return out
class Scan:
    def __init__(s,p,q):
        s.p=p;s.q=q;s.items=[];s.st=[];s.r={k:N('reg',k) for k in('ax','bx','cx','dx','si','di')}; s.r['es']=N('reg','es'); s.fl=None
        s.r['ds']='DS'; s.withs=[]; s.frame=0; s.splus=None; s.strcopies=[]; s.cur=None; s.lits=set(); s.serial=0; s.withtmp={}
        s.loadat={}; s.temps=[]; s.mxs=[]; s.strs=[]
    def get(s,n):
        if n in LO:
            v=s.r[LO[n]]
            if v.op=='zx' or v.op=='sx': return v.a[0]
            if v.op=='c': return C(v.a[0]&255,1)
            if v.z==1 and v.op!='hb': return v
            if v.op=='hb': v=v.a[0]; return v if v.z==1 else N('b0',v,z=1)
            return N('b0',v,z=1)
        if n in HI:
            v=s.r[HI[n]]; 
            if v.op=='c': return C(v.a[0]>>8,1)
            return N('b1',v,z=1)
        if n=='bp': return N('reg','bp')
        if n in('ss','cs','ds'): return n.upper()
        return s.r[n]
    def set(s,n,v):
        if n in LO: s.r[LO[n]]=v if v.op!='c' else C(v.a[0],1); s.r[LO[n]].z if 0 else None; return
        if n in HI:
            o=s.r[HI[n]]
            if isc(v,0): 
                s.r[HI[n]]=C(o.a[0]&255) if o.op=='c' else N('zx',o if o.z==1 else N('b0',o,z=1)); return
            s.r[HI[n]]=N('hb',o,v); return
        s.r[n]=v
    def ea(s,i,z=None):
        """memory operand -> mem node"""
        z=z or i.memory_size and {1:1,2:2}.get(SIZES.get(i.memory_size),2) or 2
        d=i.memory_displacement&0xffff; b=i.memory_base; x=i.memory_index; sg=i.memory_segment
        sd=d-65536 if d>=0x8000 else d
        if b==R.BP:
            return mem('l',None,sd,s.r['di'] if x==R.DI else s.r['si'] if x==R.SI else None,z)
        if b==R.NONE and x==R.NONE:
            if sg==R.DS: return mem('g',None,d,None,z)
            if sg==R.ES: n=N('m','a',s.r['es'],d,None,z=z); return n
            if sg==R.SS: return mem('g',None,d,None,z)
            if sg==R.CS: return mem('c',None,d,None,z)
            raise Err('ea seg')
        base=s.r[REG[b if b!=R.NONE else x]]
        if b!=R.NONE and x!=R.NONE: raise Err('ea bx+si')
        if sg==R.CS: return mem('c',None,d,base,z)
        if sg==R.SS:
            # outer frame through static link
            u,ix=s.link(base)
            if u is not None and ix is not None: return N('m','u',u,sd,ix,z=z)
            return N('m','u',base,sd,None,z=z)
        if sg==R.DS:
            if s.r['ds']!='DS': raise Err('ds changed')
            return mem('g',None,d,base,z)
        if sg==R.ES:
            n=s.ea_es(sd,base,z)
            if n.x is not None and n.a[3] is not None and n.a[3].x is not None: return n
            n.x=s.r['es'].a[0] if isinstance(s.r['es'],N) and s.r['es'].op in('hi','seg') else base; return n
        raise Err('ea')
    def ea_es(s,sd,base,z):
        if 1:
            es=s.r['es']; 
            if es=='DS':
                # address of global element
                return s.offs_mem('g',base,sd,z)
            if isinstance(es,N) and es.op=='seg' and es.a[0].op=='sval' and sd==0: return N('fn','length',es.a[0],z=1)
            if isinstance(es,N) and es.op=='seg' and base.op=='off' and es.a[0] is base.a[0]: return memoff(es.a[0],sd,z)
            pr=None
            if isinstance(es,N): 
                pp,k=s.ptr(es,base)
                if pp is not None:
                    if not hasattr(pp,'op'): raise Err('ptr')
                    return N('m','p',pp,k+sd,None,z=z)
            if es=='SS': return s.offs_mem('l',base,sd,z)
            raise Err(f'es {es} {base}')
        raise Err('ea')
    def ptr(s,es,base):
        """es:base -> (pointer expr, extra displacement)"""
        k=0; b=base; idx=None
        if es.op=='hi' and b.op=='lo' and es.a[0] is b.a[0]: return es.a[0],0
        if b.op=='+' and b.a[1].op=='c': k=b.a[1].a[0]; b=b.a[0]; k=k-65536 if k>=0x8000 else k
        if es.op=='hi':
            if b.op=='lo' and es.a[0] is b.a[0]: return es.a[0],k
            if b.op=='+':
                for u,v in((b.a[0],b.a[1]),(b.a[1],b.a[0])):
                    if u.op=='lo' and u.a[0] is es.a[0]: return N('pidx',es.a[0],v,z=4),k
        q=pair(b,es)
        if q is not None: return q,k
        return None,0
    def link(s,off):
        """split static link + index"""
        def il(u): return u.op=='m' and u.a[0]=='l' and u.a[3] is None and u.z==2 and u.a[2]==(6 if s.q.ins[-1].mnemonic==M.RETF else 4) and (s.q.seg.seg,s.q.entry) in s.p.nestset
        if il(off): return off,None
        if off.op=='+':
            for u,v in((off.a[0],off.a[1]),(off.a[1],off.a[0])):
                if il(u): return u,v
        return None,None
    def offs_mem(s,sp,off,d,z):
        """offset expression in a known segment -> mem node"""
        if off.op=='+' and sp in 'gl':
            D=[di for es,di in s.withtmp.values() if es==('DS' if sp=='g' else 'SS') and di.op=='+' and di.a[1].op=='c']
            for di in D:
                if off is di:           # the "with" record itself (field at offset 0)
                    k=(di.a[1].a[0]+d)&0xffff; n=mem(sp,None,k if sp=='g' or k<0x8000 else k-65536,di.a[0],z); n.x=di; return n
            k0=0; o=off
            if off.a[1].op=='c' and off.a[0].op=='+' and not any(off is x for x in D): k0=off.a[1].a[0]; o=off.a[0]
            for di in D:
                for u,v in((o.a[0],o.a[1]),(o.a[1],o.a[0])):
                    if u is di:     # indexed field of a "with" record that itself is an array element
                        k=(di.a[1].a[0]+k0+d)&0xffff; n=mem(sp,None,k if sp=='g' or k<0x8000 else k-65536,N('+',di.a[0],v,z=2,x=v),z); n.x=di; return n
        if sp=='l' and off.op=='+' and off.a[1].op=='c' and off.a[1].a[0]>=0x8000: off=N('+',off.a[0],C(off.a[1].a[0]-65536),z=2)
        if sp=='l' and off.op=='+' and off.a[1].op=='c' and (s.q.seg.seg,s.q.entry) in s.p.nestset:
            u,ix=s.link(off.a[0])
            if u is not None: return N('m','u',u,off.a[1].a[0]+d,ix,z=z)
        if off.op=='off': return memoff(off.a[0],d,z)
        if off.op=='c': return mem(sp,None,off.a[0]+d,None,z)
        if off.op=='+' :
            a,b=off.a
            if b.op=='c': 
                if a.op=='off': return memoff(a.a[0],b.a[0]+d,z)
                return mem(sp,None,(b.a[0]+d)&0xffff if sp=='g' else b.a[0]+d,a,z)
            for u,v in((a,b),(b,a)):
                if u.op=='off' and u.a[0].a[3] is None: return N('m',u.a[0].a[0],u.a[0].a[1],u.a[0].a[2]+d,v,z=z)
        return mem(sp,None,d,off,z)
    def op(s,i,n):
        k=i.op_kind(n)
        if k==K.REGISTER: return s.get(REG[i.op_register(n)])
        if k==K.MEMORY: return s.ea(i)
        v=i.immediate(n)
        z=1 if i.op0_kind==K.REGISTER and REG.get(i.op0_register) in {**LO,**HI} or i.op0_kind==K.MEMORY and SIZES.get(i.memory_size)==1 else 2
        return C(v&(0xff if z==1 else 0xffff),z)
    def emit(s,i,k,v,t=None):
        it=It(k,s.cur if s.cur is not None else i.ip16,i.next_ip16,v,t); s.items.append(it); s.cur=i.next_ip16; s.serial+=1; return it
    def push(s,v): s.st.append(v)
    def pop(s,n=1):
        if len(s.st)<n: raise Err('stack underflow')
        r=s.st[-n:]; del s.st[-n:]; return r
    def popz(s,z):
        """pop z bytes, list of entries bottom..top"""
        r=[]; t=0
        while t<z:
            if not s.st: raise Err('stack underflow in call')
            e=s.st.pop(); r.append(e); t+=4 if isinstance(e,N) and e.op in('addr','sval','setv') else 2
        if t!=z: raise Err('arg size mismatch')
        return r[::-1]
    def run(s):
        ins=s.q.ins; n=len(ins); j=0; g=s.q.seg
        # prologue
        def is_(j,m,*a): return j<n and ins[j].mnemonic==m
        if ins[0].mnemonic!=M.PUSH and s.q.entry==s.p.m.ip and g.seg==s.p.m.cs:
            while ins[j].code==Code.CALL_PTR1616: j+=1
        j+=2; s.start=j
        fr=0
        if ins[j].mnemonic in(M.MOV,M.XOR) and ins[j].op0_register==R.AX and ins[j+1].code==Code.CALL_PTR1616 and s.p.segs[ins[j+1].far_branch_selector].kind=='rtl' and s.p.rtl(ins[j+1].far_branch_selector,ins[j+1].far_branch16)==['StackChk']:
            fr=ins[j].immediate(1) if ins[j].mnemonic==M.MOV else 0; j+=2; s.splus=True
        else: s.splus=False
        if ins[j].mnemonic==M.SUB and ins[j].op0_register==R.SP: fr=ins[j].immediate(1)&0xffff; j+=1
        elif ins[j].mnemonic==M.DEC and ins[j].op0_register==R.SP: fr=1; j+=1
        s.frame=fr; s.chkframe=fr
        # value parameter copies
        if is_(j,M.MOV) and ins[j].op0_register==R.BX and ins[j].op1_register==R.SS:
            j+=4
            while not(ins[j].mnemonic==M.MOV and ins[j].op0_register==R.DS):
                if ins[j].mnemonic!=M.LEA: raise Err('copy prologue')
                dst=ins[j].memory_displacement&0xffff; dst=dst-65536 if dst>=0x8000 else dst; src=ins[j+1].memory_displacement; j+=2
                if ins[j].mnemonic==M.LODSB:
                    j+=1; mx=255
                    if ins[j].mnemonic==M.CMP: mx=ins[j].immediate(1); j+=3
                    while ins[j].mnemonic!=M.MOVSB: j+=1
                    s.strcopies.append((dst,src,'str',mx)); j+=1
                else:
                    ln=ins[j].immediate(1); j+=1
                    while ins[j].mnemonic==M.CLD: j+=1
                    w=ins[j].mnemonic==M.MOVSW; s.strcopies.append((dst,src,'rec',ln*(2 if w else 1))); j+=1
            j+=1
        # epilogue
        e=n-1; s.main=ins[-1].mnemonic==M.CALL
        s.retn=0
        if s.main:
            e-=1
            if ins[e].mnemonic==M.XOR: e-=1
            if ins[e].mnemonic==M.POP: e-=1
            if ins[e].mnemonic==M.MOV and ins[e].op0_register==R.SP: e-=1
            e+=1
        else:
            s.retn=ins[e].immediate(0) if ins[e].op_count else 0; e-=1
            if ins[e].mnemonic!=M.POP: raise Err('epilogue')
            if ins[e-1].mnemonic==M.MOV and ins[e-1].op0_register==R.SP: e-=1
        s.far=ins[-1].mnemonic==M.RETF
        s.exit=ins[e].ip16
        # function result load
        s.res=None; f=e
        def ld(k,reg,disp): 
            i=ins[k]; return k>=j and i.mnemonic==M.MOV and i.op0_kind==K.REGISTER and i.op0_register==reg and i.op1_kind==K.MEMORY and i.memory_base==R.BP and i.memory_index==R.NONE and (i.memory_displacement&0xffff)==(disp&0xffff)
        if ld(e-1,R.AL,-1): s.res=1; f=e-1
        elif ld(e-1,R.AX,-2): s.res=2; f=e-1
        elif ld(e-1,R.DX,-2) and ld(e-2,R.AX,-4): s.res=4; f=e-2
        elif e-3>=j and ld(e-1,R.DX,-2) and ld(e-2,R.BX,-4) and ld(e-3,R.AX,-6): s.res=6; f=e-3
        s.exit=ins[f].ip16 if f<n else ins[-1].ip16; s.bodyend=f
        s.targets={i.near_branch16 for i in ins if (i.is_jcc_short_or_near or i.is_jmp_short_or_near)}
        s.cur=ins[j].ip16 if j<n else 0; s.bodystart=s.cur
        s.saved={}
        while j<f:
            s.j=j; a=ins[j].ip16
            if a in s.saved:
                if s.items and s.items[-1].k=='jmp' and s.items[-1].e==a: s.r,s.fl=dict(s.saved[a][0]),s.saved[a][1]
            j=s.step(ins,j)
        if s.st: raise Err(f'stack not empty at end: {s.st}')
        s.dropcalls(); return s
    def dropcalls(s):
        used=set()
        def walk(n):
            if isinstance(n,N):
                if n.op in('call','fn'): used.add(id(n))
                for a in n.a: walk(a)
            elif isinstance(n,(tuple,list)):
                for a in n: walk(a)
        for x in s.items:
            if x.k=='s' and x.v[0] in('call','fcall'):
                for a in x.v[1].a: walk(a)
            else: walk(x.v)
        out=[]; st=None
        for x in s.items:
            if st is not None: x.s=st; st=None
            if x.k=='s' and x.v[0] in('call','fcall') and id(x.v[1]) in used: st=x.s; continue
            out.append(x)
        s.items=fixlong(out)
    def fold(s,F_,T_):
        """fold trailing cond jumps targeting F_/T_ into one boolean"""
        k=len(s.items); 
        while k and s.items[k-1].k=='cj' and s.items[k-1].t>=s.items[k-1].e and s.items[k-1].t<=T_: k-=1
        run=fixlong(s.items[k:]); del s.items[k:]
        if not run: raise Err('bool fold')
        c=reduce_run(run,F_)
        # c jumps to T_ if true else falls to F_
        if len(c)!=1: raise Err('bool fold irreducible')
        x=c[0]
        if x.t==T_: v=x.v
        elif x.t==F_: v=neg(x.v)
        else: raise Err('bool fold target')
        s.cur=run[0].s
        return N('bool',v,z=1)
    def step(s,ins,j):
        i=ins[j]; m=i.mnemonic; r=s.r; nx=ins[j+1] if j+1<len(ins) else None
        def reg(n): return REG[i.op_register(n)] if i.op_kind(n)==K.REGISTER else None
        if m==M.MOV:
            d=reg(0)
            # boolean materialisation
            if d=='al' and i.op1_kind==K.IMMEDIATE8 and i.immediate(1)==0 and nx.is_jcc_short_or_near and ins[j+2].mnemonic==M.INC and nx.near_branch16==ins[j+3].ip16 and ins[j+2].op0_register==R.AX:
                r['ax']=N('bool',neg(s.cond(nx)),z=1); return j+3
            if d=='al' and i.op1_kind==K.IMMEDIATE8 and i.immediate(1)==0 and nx.is_jmp_short_or_near and ins[j+2].mnemonic==M.MOV and ins[j+2].op0_register==R.AL and ins[j+2].op1_kind==K.IMMEDIATE8 and ins[j+2].immediate(1)==1 and nx.near_branch16==ins[j+3].ip16:
                r['ax']=s.fold(i.ip16,ins[j+2].ip16); return j+3
            if d=='al' and i.op1_kind==K.IMMEDIATE8 and i.immediate(1)==1 and nx.is_jmp_short_or_near and ins[j+2].mnemonic==M.MOV and ins[j+2].op0_register==R.AL and ins[j+2].op1_kind==K.IMMEDIATE8 and ins[j+2].immediate(1)==0 and nx.near_branch16==ins[j+3].ip16:
                v=s.fold(i.ip16,ins[j+2].ip16); r['ax']=N('bool',neg(v.a[0]),z=1); return j+3
            if d:
                v=s.op(i,1)
                if d in('es','ds'): r[d]=v if not (d=='ds' and v=='DS') else 'DS'; return j+1
                if isinstance(v,str): r[d]=N('segv',v); return j+1
                s.set(d,v); return j+1
            return s.store(ins,j)
        if m==M.LEA:
            e=s.ea(i); r[reg(0)]=N('off',e); return j+1
        if m in(M.LES,M.LDS):
            e=s.ea(i,4)
            if m==M.LES and reg(0)=='di' and e.a[0]=='l' and e.a[3] is None and e.a[2] in s.withtmp: r['es'],r['di']=s.withtmp[e.a[2]]; return j+1
            r[reg(0)]=N('lo',e); r['es' if m==M.LES else 'ds']=N('hi',e); s.loadat[reg(0)]=s.serial
            if m==M.LDS: raise Err('lds')
            return j+1
        if m==M.PUSH:
            v=s.op(i,0) if i.op0_kind in(K.REGISTER,K.MEMORY) else C(i.immediate(0)&0xffff)
            if isinstance(v,str): s.push(v); return j+1
            if s.st:
                t=s.st[-1]
                if isinstance(t,str) and i.op0_kind==K.REGISTER and i.op0_register in(R.DI,R.AX) and t in('DS','SS','CS'):
                    if i.op0_register==R.DI:
                        s.st.pop()
                        if t=='CS':
                            if v.op!='c': raise Err('cs addr')
                            s.lits.add(v.a[0]); s.push(N('addr',N('lit',v.a[0]),z=4)); return j+1
                        s.push(N('addr',s.offs_mem('g' if t=='DS' else 'l',v,0,0),z=4)); return j+1
                if isinstance(t,N) and i.op0_kind==K.REGISTER and i.op0_register==R.DI and v.op in('lo','+','off') and t.op in('hi','seg') or (isinstance(t,N) and t.op=='hi' and v.op=='+' and i.op0_register==R.DI):
                    if t.op=='seg' and v.op=='off': s.st.pop(); s.push(N('addr',v.a[0],z=4)); return j+1
                    pp,k=s.ptr(t,v)
                    if pp is not None: s.st.pop(); s.push(N('addr',N('m','p',pp,k,None,z=0,x=t.a[0] if t.op in('hi','seg') else None),z=4)); return j+1
            s.push(v if v.z==2 or v.op in('bool',) else v); return j+1
        if m==M.POP:
            v=s.pop()[0]; d=reg(0)
            if isinstance(v,N) and v.op=='sval' and nx.mnemonic==M.POP: r['di']=N('off',v); r['es']=N('seg',v); return j+2
            if isinstance(v,N) and v.op=='addr':
                # pop di / pop es of an address
                if nx.mnemonic==M.POP and REG[nx.op0_register]=='es': r[d]=N('off',v.a[0]); r['es']=N('seg',v.a[0]); return j+2
                raise Err('pop addr')
            r[d]=v; return j+1
        if m==M.XOR and reg(0) and reg(0)==reg(1): s.set(reg(0),C(0,1 if reg(0) in HI or reg(0) in LO else 2)); s.fl=None; return j+1
        if m==M.CBW: 
            v=s.get('al'); r['ax']=N('sx',v); return j+1
        if m==M.CWD: r['dx']=N('sgn',r['ax']); return j+1
        if m in(M.CMP,):
            s.fl=('cmp',s.op(i,0),s.op(i,1),i.ip16,i.op1_kind!=K.REGISTER and i.op1_kind!=K.MEMORY); return j+1
        if m==M.TEST:
            a,b=s.op(i,0),s.op(i,1)
            if a.op=='m' and b.op=='setbit':
                f=a; s.fl=('setin',b.a[0],N('m',a.a[0],a.a[1],a.a[2],None if a.a[3] is b.a[1] or a.a[3] is None or a.a[3].op=='setidx' else a.a[3],z=32)); 
            else: s.fl=('test',a,b)
            return j+1
        if m==M.OR and reg(0) and reg(0)==reg(1): 
            v=s.get(reg(0)); s.fl=('cmp',v,C(0,v.z),i.ip16)
            if reg(0)=='ax' and nx.mnemonic==M.JNS and ins[j+2].mnemonic==M.NEG: r['ax']=N('fn','abs',v,z=2); return j+3
            if reg(0)=='dx' and nx.mnemonic==M.JNS:
                k=j+2
                while ins[k].ip16<nx.near_branch16: k+=1
                a=pair(r['ax'],r['dx'])
                if a: v=N('fn','abs',a,z=4); r['ax']=N('lo',v); r['dx']=N('hi',v); return k
            return j+1
        if m in(M.ADD,M.SUB,M.AND,M.OR,M.XOR,M.ADC,M.SBB):
            o={M.ADD:'+',M.SUB:'-',M.AND:'and',M.OR:'or',M.XOR:'xor',M.ADC:'adc',M.SBB:'sbb'}[m]
            d=reg(0)
            if d=='sp': raise Err('sp arith')
            b=s.op(i,1)
            if not d:
                a=s.ea(i)
                if m in(M.ADD,M.SUB):
                    if nx.mnemonic==(M.ADC if m==M.ADD else M.SBB) and nx.op0_kind==K.MEMORY:
                        a2=s.ea(nx); b2=s.op(nx,1)
                        if adj(a,a2,2):
                            v=pair(b,b2)
                            if v is None: raise Err('inc long')
                            s.emit(nx,'s',('inc' if m==M.ADD else 'dec',memoff(a,0,4),v)); return j+2
                    s.emit(i,'s',('inc' if m==M.ADD else 'dec',a,b)); return j+1
                if m==M.OR: s.emit(i,'s',('include',a,b)); return j+1
                if m==M.AND: s.emit(i,'s',('exclude',a,b)); return j+1
                raise Err(f'mem {o}')
            a=s.get(d); v=N(o,a,b,z=a.z)
            if o in'+-' and a.op=='*' and a.x in('sh','mk') and a.a[0] is b and b.op!='c': v=N('*',b,C(a.a[1].a[0]+(1 if o=='+' else -1),a.z),z=a.z,x='mk')
            if o=='-' and a.op=='xor' and b.op=='sgn' and same(a.a[1],b) and same(a.a[0],b.a[0]): v=N('fn','abs',b.a[0],z=2)
            s.set(d,v); s.fl=('arith',v)
            if d=='dx' and o in('adc','sbb') and isinstance(r['ax'],N):
                w=pair(r['ax'],v)
                if w is not None: r['ax']=N('lo',w,z=2); r['dx']=N('hi',w,z=2)
            return j+1
        if m in(M.INC,M.DEC):
            d=reg(0); o='+' if m==M.INC else '-'
            if d=='sp': raise Err('sp')
            if d: a=s.get(d); s.set(d,N(o,a,C(1,a.z),z=a.z,x='inc')); return j+1
            s.emit(i,'s',('inc' if m==M.INC else 'dec',s.ea(i),None)); return j+1
        if m in(M.MUL,M.IMUL):
            if reg(0) and i.op_count==1 or i.op0_kind==K.MEMORY:
                b=s.op(i,0)
                if b.z==1: a=s.get('al'); r['ax']=N('*',a,b,z=2,x='b'); return j+1
                r['ax']=N('*',r['ax'],b,z=2); r['dx']=N('reg','dxm'); return j+1
            raise Err('imul')
        if m in(M.DIV,M.IDIV):
            b=s.op(i,0)
            if b.z==1: raise Err('div8')
            a=r['ax']; sg='s' if m==M.IDIV else 'u'
            if sg=='u' and not isc(r['dx'],0) or sg=='s' and r['dx'].op!='sgn': raise Err('div dx')
            r['ax']=N('div',a,b,z=2,x=sg); r['dx']=N('mod',a,b,z=2,x=sg); return j+1
        if m==M.XCHG:
            a,b=reg(0),reg(1)
            if {a,b}=={'al','ah'}: r['ax']=N('fn','swap',r['ax'],z=2); return j+1
            if a in LO or a in HI: raise Err('xchg8')
            r[a],r[b]=r[b],r[a]; return j+1
        if m in(M.SHL,M.SHR):
            d=reg(0)
            if not d: raise Err('mem shift')
            a=s.get(d)
            if i.op1_kind==K.REGISTER:
                cnt=r['cx']
                if m==M.SHL and cnt.op=='c' and cnt.z==1: s.set(d,N('*',a,C(1<<cnt.a[0],a.z),z=a.z,x='sh')); return j+1
                s.set(d,N('shl' if m==M.SHL else 'shr',a,cnt,z=a.z)); return j+1
            c=i.immediate(1); k=j+1
            if m==M.SHR and d=='al' and c==1 and nx.mnemonic==M.MOV and nx.op0_register==R.AL and ins[j+2].mnemonic in(M.JAE,M.JB) and ins[j+3].mnemonic==M.INC:
                v=N('fn','odd',a,z=1); r['ax']=v if ins[j+2].mnemonic==M.JAE else N('notb',v,z=1); return j+4
            if m==M.SHR and d=='al' and nx.is_jcc_short_or_near: s.fl=('odd',a); return j+1
            while ins[k].mnemonic==m and ins[k].op0_register==i.op0_register and ins[k].op1_kind!=K.REGISTER and ins[k].ip16 not in s.targets: c+=1; k+=1
            if m==M.SHL and a.op=='*' and a.x=='mk': s.set(d,N('*',a.a[0],C(a.a[1].a[0]<<c,a.z),z=a.z,x='mk')); return k
            s.set(d,N('*' if m==M.SHL else 'shr',a,C(1<<c if m==M.SHL else c,a.z),z=a.z,x='sh' if m==M.SHL else 'sh1')); return k
        if m==M.IN and i.op0_register==R.AL:
            a=C(i.immediate(1)) if i.op1_kind==K.IMMEDIATE8 else r['dx']; s.set('al',N('port',a,s.serial,z=1)); return j+1
        if m==M.OUT and i.op1_register==R.AL:
            a=C(i.immediate(0)) if i.op0_kind==K.IMMEDIATE8 else r['dx']; s.emit(i,'s',('port:=',a,s.get('al'))); return j+1
        if m in(M.CLI,M.STI): s.emit(i,'s',('inline',{M.CLI:'$FA',M.STI:'$FB'}[m])); return j+1
        if m==M.NEG: d=reg(0); a=s.get(d); s.set(d,N('neg',a,z=a.z)); return j+1
        if m==M.NOT: d=reg(0); a=s.get(d); s.set(d,N('not',a,z=a.z)); return j+1
        if m==M.AND and 0: pass
        if i.is_jcc_short_or_near:
            s.saved.setdefault(i.near_branch16,(dict(s.r),s.fl)); s.emit(i,'cj',s.cond(i),i.near_branch16); return j+1
        if i.is_jmp_short_or_near:
            s.saved.setdefault(i.near_branch16,(dict(s.r),s.fl)); s.emit(i,'jmp',None,i.near_branch16); return j+1
        if i.is_call_near or i.is_call_far: return s.call(ins,j)
        raise Err(f'ins {i}')
    def cond(s,i):
        f=s.fl; o=CC.get(i.mnemonic); sg='s' if i.mnemonic in SIGNED else 'u'
        if f is None or o is None: raise Err(f'cond {i}')
        if f[0]=='cmp':
            if o in('ns','s'): return N('rel','>=' if o=='ns' else '<',f[1],f[2],'s',z=1,x=f)
            return N('rel',o,f[1],f[2],sg if o not in('=','<>') else 'e',z=1,x=f)
        if f[0] in('rcmp','scmp','setcmp'): return N('rel',o,f[1],f[2],f[0],z=1,x=f)
        if f[0]=='setin':
            c=N('in',f[1],f[2],z=1); return c if o=='<>' else neg(c)
        if f[0]=='setle': return N('setle',f[1],f[2],z=1) if o=='=' else neg(N('setle',f[1],f[2],z=1))
        if f[0]=='test': return N('rel',o,N('and',f[1],f[2],z=f[1].z),C(0,f[1].z),'e',z=1,x=f)
        if f[0]=='arith' and o in('=','<>') and f[1].op=='or' and pair(*f[1].a) is not None and f[1].a[0].op!='c': return N('rel',o,pair(*f[1].a),C(0,4),'e',z=1,x=f)
        if f[0]=='arith' and o in('=','<>'): return N('rel',o,f[1],C(0,f[1].z),'e',z=1,x=f)
        if f[0]=='odd': v=N('fn','odd',f[1],z=1); return v if i.mnemonic==M.JB else neg(v)
        raise Err(f'cond {f[0]} {i}')
    def store(s,ins,j):
        i=ins[j]; d=s.ea(i); r=s.r; v=s.op(i,1); nx=ins[j+1]
        if isinstance(v,str): raise Err('store seg')
        if d.z==1: s.emit(i,'s',(':=',d,v)); return j+1
        def nxt(k,disp):
            if k>=len(ins) or ins[k].mnemonic!=M.MOV or ins[k].op0_kind!=K.MEMORY or ins[k].ip16 in s.targets: return None
            try: e=s.ea(ins[k])
            except Err: return None
            return s.op(ins[k],1) if e.z==2 and adj(d,e,disp) else None
        v2=nxt(j+1,2)
        if v2 is not None and not isinstance(v2,str):
            v3=nxt(j+2,4)
            regs=[ins[k].op1_register if ins[k].op1_kind==K.REGISTER else None for k in(j,j+1,j+2 if j+2<len(ins) else j)]
            if v3 is not None and not isinstance(v3,str) and (regs==[R.AX,R.BX,R.DX] or regs==[R.AX]*3):
                w=real3(v,v2,v3)
                if w is not None: s.emit(ins[j+2],'s',(':=',memoff(d,0,6),w)); return j+3
            if regs[0] is None and regs[1] is None and v.op=='c'==v2.op:
                v4=nxt(j+3,6) if v3 is not None else None
                if v3 is not None and not isinstance(v3,str) and v3.op=='c' and v.a[0]==v2.a[0]==v3.a[0]==0: s.emit(ins[j+2],'s',(':=',memoff(d,0,6),N('rc',0.0,z=6,x=(0,0,0)))); return j+3
                if v3 is not None and not isinstance(v3,str) and v3.op=='c' and ins[j+2].op1_kind!=K.REGISTER and (v4 is None or v4.op!='c') and 0x60<(v.a[0]&255)<0xb0:
                    s.emit(ins[j+2],'s',(':=',memoff(d,0,6),real3(v,v2,v3))); return j+3
                if v2.a[0]==0 or d.a[0]=='g' and (d.a[2]) in s.p.__dict__.get('longs',()):
                    s.emit(ins[j+1],'s',(':=',memoff(d,0,4),pair(v,v2))); return j+2
            if regs[0]==R.AX and regs[1]==R.DX or regs[0]==R.AX==regs[1] and isc(v,0) or regs[0]==R.CX and regs[1]==R.BX or regs[:2]==[None,None] and False:
                w=pair(v,v2)
                if w is None and isc(v,0): w=N('mkptr',v2,v,z=4)
                if w is not None: s.emit(ins[j+1],'s',(':=',memoff(d,0,4),w)); return j+2
            if regs[0]==R.DI and regs[1]==R.ES and v.op in('lo','off','+'):
                pass
        if v2 is None and nx.mnemonic==M.MOV and nx.op0_kind==K.MEMORY and nx.op1_kind==K.REGISTER and nx.op1_register==R.ES and i.op1_register==R.DI and nx.memory_base==R.BP or i.op1_register==R.DI and nx.mnemonic==M.MOV and nx.op1_kind==K.REGISTER and nx.op1_register==R.ES:
            es=r['es']; k=memoff(d,0,4); s.emit(nx,'s',('wsave',k,es,r['di'])); s.withtmp[k.a[2]]=(es,r['di']); return j+2
        s.emit(i,'s',(':=',d,v)); return j+1
    # ---- calls
    def val2(s,e): return e
    def long(s,lo,hi):
        v=pair(lo,hi)
        if v is None: raise Err(f'long {lo} {hi}')
        return v
    def rfn(s,v): r=s.r; r['ax']=N('r0',v);r['bx']=N('r1',v);r['dx']=N('r2',v)
    def lfn(s,v): r=s.r; r['ax']=N('lo',v);r['dx']=N('hi',v)
    def getr(s): 
        r=s.r; v=real3(r['ax'],r['bx'],r['dx'])
        if v is None: raise Err(f"real {r['ax']} {r['bx']} {r['dx']}")
        return v
    def getr2(s):
        r=s.r; v=real3(r['cx'],r['si'],r['di'])
        if v is None: raise Err(f"real2 {r['cx']} {r['si']} {r['di']}")
        return v
    def poplong(s): lo,hi=None,None; hi,lo=s.pop(2); return s.long(lo,hi)
    def sval(s,tmp,v):
        """replace result temp pointer on the stack by value"""
        if tmp.op=='m' and tmp.a[0]=='l':
            z=256
            if v.op=='scat' and len(v.a[0])==1 and v.a[0][0].op=='addr' and v.a[0][0].a[0].op=='lit': z=min(256,s.q.seg.b[v.a[0][0].a[0].a[0]]+1)
            s.temps.append((tmp.a[2]+z,z))
        s.push(N('sval',tmp,v,z=4))
    def strarg(s):
        e=s.pop()[0]
        if not isinstance(e,N) or e.op not in('addr','sval'): 
            if isinstance(e,N) and s.st:
                h=s.pop()[0]; v=pair(e,h) if isinstance(h,N) else None
                if v is not None: return N('addr',N('m','p',v,0,None,z=0),z=4)
            raise Err(f'strarg {e}')
        if e.op=='addr' and e.a[0].op=='m': s.strs.append(e.a[0])
        return e.a[1] if e.op=='sval' else e
    def call(s,ins,j):
        i=ins[j]; p=s.p; r=s.r
        if i.is_call_far:
            sg,of=i.far_branch_selector,i.far_branch16
            if p.segs[sg].kind=='rtl':
                n=p.rtl(sg,of)
                if len(n)!=1:
                    u=p.rt[sg]
                    n=[x for x in n] or [f'{u}_{of:04x}']
                    if set(n)&{'RAdd','RSub','RMul'}: n=[s.rop(sg,of)]
                    elif set(n)&{'RCmp','RFloat'}: n=[s.rop(sg,of)]
                    else: n=[n[0]]
                j2=s.rtlcall(p.rt[sg],n[0],ins,j)
                return j2 or j+1
            sg,of=p.target(sg,of)
        else:
            sg,of=s.q.seg.seg,i.near_branch16
        g=p.segs[sg]; q=g.procs.get(of)
        if q is None: raise Err(f'call unknown {sg:x}:{of:x}')
        if i.is_call_near and q.ins[-1].mnemonic==M.RETF:
            if s.st and s.st[-1]=='CS': s.st.pop()
            else: raise Err('near call to far without push cs')
        rt=q.ins[-1]; n=rt.immediate(0) if rt.op_count else 0
        if hasattr(q,'npop'): n=q.npop
        args=s.popz(n)
        q.nested=s.p.nestpar.get((sg,of))
        c=N('call',(sg,of),tuple(args),z=0); it=s.emit(i,'s',('call',c)); q.calls=getattr(q,'calls',[]); q.calls.append(args); c.x=it
        for k in('ax','bx','cx','dx','si','di','es'): r[k]=N('reg',k+'?')
        res=getattr(q,'res',0)
        if res=='str':
            if not s.st or not(isinstance(s.st[-1],N) and s.st[-1].op=='addr'): raise Err('string func result')
            t=s.st.pop(); c.z=4; s.sval(t.a[0],c)
        elif res==1: c.z=1; r['ax']=c
        elif res==2: c.z=2; r['ax']=c
        elif res==4: c.z=4; s.lfn(c)
        elif res==6: c.z=6; s.rfn(c)
        return j+1
    def rop(s,sg,of):
        """real arithmetic thunks share a signature; order by address inside the thunk table"""
        b=s.p.segs[sg].b; k=s.p.__dict__.setdefault('_rop',{})
        if sg not in k:
            # RDiv is unique; thunks: RAdd +0, RSub +6, RSqr +c, RMul +12, RDiv +18, RCmp +22, RFloat +26, RTrunc +2a, RRound +32
            b0=None
            for o in range(len(b)-0x40):
                if s.p.rtl(sg,o)==['RDiv']: b0=o; break
            k[sg]=b0
        d=of-k[sg]; return {-0x18:'RAdd',-0x12:'RSub',-0xc:'RSqr',-6:'RMul',0:'RDiv',10:'RCmp',14:'RFloat'}[d]
    def rtlcall(s,u,n,ins,j):
        i=ins[j]; r=s.r; L=s.long
        def clob(*k):
            for x in k or('ax','bx','cx','dx','si','di','es'): r[x]=N('reg',x+'!')
        def fn(z,*a): v=N('fn',n.lower(),*a,z=z); return v
        def stm(name,*a): s.emit(i,'s',('std',name,a)); clob()
        if n=='IOCheck': 
            if s.items and s.items[-1].k=='s' and s.items[-1].e==i.ip16: s.items[-1].e=i.next_ip16; s.items[-1].w=(s.items[-1].w or ())+('io',); s.cur=i.next_ip16
            return
        if n=='StackChk': raise Err('stackchk')
        if n=='StrStore':
            mx,=s.pop(); d=s.pop()[0]; v=s.strarg()
            if d.op!='addr': raise Err('strstore dst')
            s.emit(i,'s',('s:=',N('m',*d.a[0].a,z=0,x=d.a[0].x),v,mx.a[0])); clob(); return
        if n=='StrLoad':
            v=s.strarg(); t=s.pop()[0]; s.sval(t.a[0],N('scat',(v,),z=4)); clob(); return
        if n=='StrCat':
            v=s.strarg(); t=s.pop()[0]
            if t.op!='sval': raise Err('strcat')
            a=t.a[1]; s.sval(t.a[0],N('scat',(a.a[0] if a.op=='scat' else (a,))+(v,),z=4)); clob(); return
        if n=='ChrStr':
            c=s.pop()[0]; t=s.pop()[0]; s.sval(t.a[0],N('chrs',c,z=4)); clob(); return
        if n=='Copy':
            a=s.pop(2); v=s.strarg(); t=s.pop()[0]; s.sval(t.a[0],N('fn','copy',v,*a,z=4)); clob(); return
        if n=='ChrArr':
            z=s.pop()[0]; v=s.pop()[0]; t=s.pop()[0]; s.sval(t.a[0],N('chra',v.a[0],z,z=4)); clob(); return
        if n=='ParamStr': a=s.pop()[0]; t=s.pop()[0]; s.sval(t.a[0],N('fn','paramstr',a,z=4)); clob(); return
        if n=='Delete': a=s.pop(2); v=s.strarg(); return stm('delete',v,*a)
        if n=='Insert':
            pos=s.pop()[0]; mx=s.pop()[0]; d=s.strarg(); v=s.strarg(); return stm('insert',v,d,pos)
        if n=='Pos': b=s.strarg(); a=s.strarg(); clob(); r['ax']=N('fn','pos',a,b,z=2); return
        if n=='StrCmp': b=s.strarg(); a=s.strarg(); clob(); s.fl=('scmp',a,b); return
        if n in('LMul','LDiv'):
            a=L(r['ax'],r['dx']); b=L(r['cx'],r['bx']); clob()
            if n=='LMul': s.lfn(N('*',a,b,z=4))
            else: s.lfn(N('div',a,b,z=4,x='s')); v=N('mod',a,b,z=4,x='s'); r['cx']=N('lo',v); r['bx']=N('hi',v)
            return
        if n in('LShl','LShr'): a=L(r['ax'],r['dx']); c=r['cx']; clob(); s.lfn(N(n[1:].lower(),a,c,z=4)); return
        if n in('RAdd','RSub','RMul','RDiv'):
            a=s.getr(); b=s.getr2(); clob(); s.rfn(N({'RAdd':'+','RSub':'-','RMul':'*','RDiv':'/'}[n],a,b,z=6)); return
        if n=='RCmp': a=s.getr(); b=s.getr2(); s.fl=('rcmp',a,b); return
        if n=='RFloat': a=L(r['ax'],r['dx']); clob(); s.rfn(N('flt',a,z=6)); return
        if n in('RTrunc','RRound'): a=s.getr(); clob(); s.lfn(N('fn',n[1:].lower(),a,z=4)); return
        if n in('Sqrt','Int','Frac','Sin','Cos','Ln','Exp','ArcTan','RSqr'): a=s.getr(); clob(); s.rfn(N('fn',n.lower().replace('rsqr','sqr'),a,z=6)); return
        if n=='RandomI': a=s.pop()[0]; clob(); r['ax']=N('fn','random',a,z=2); return
        if n=='RandomR': clob(); s.rfn(N('fn','random',z=6)); return
        if n=='UpCase': a=s.pop()[0]; clob(); r['ax']=N('fn','upcase',a,z=1); return
        if n=='SetLoad': z=s.pop()[0]; v=s.pop()[0]; t=s.pop()[0]; s.temps.append((t.a[0].a[2]+32,32)); s.push(N('setv',t.a[0],v,z=4)); clob(); return
        if n=='SetEmpty': t=s.pop()[0]; s.push(N('setv',t.a[0],N('setl',()),z=4)); clob(); return
        if n=='SetIncl': a=s.pop()[0]; t=s.pop()[0]; v=t.a[1] if t.op=='setv' else N('setl',()); s.push(N('setv',t.a[0],N('setl',(v.a[0] if v.op=='setl' else (v,))+((a,),)),z=4)); clob(); return
        if n=='SetRange': a=s.pop(2); t=s.pop()[0]; v=t.a[1]; s.push(N('setv',t.a[0],N('setl',(v.a[0] if v.op=='setl' else (v,))+((a[0],a[1]),)),z=4)); clob(); return
        if n in('SetAdd','SetSub','SetMul'): b=s.pop()[0]; t=s.pop()[0]; s.push(N('setv',t.a[0],N('setop',{'A':'+','S':'-','M':'*'}[n[3]],t.a[1],b.a[1] if b.op=='setv' else b),z=4)); clob(); return
        if n=='SetStore':
            z=s.pop()[0]; d=s.pop()[0]; v=s.pop()[0]
            s.emit(i,'s',('set:=',d.a[0],v.a[1] if v.op=='setv' else v,z)); clob(); return
        if n=='SetIn':
            al=s.get('al'); cnt=r['dx']; r['ax']=N('setbit',al,None,z=1); r['dx']=N('setidx',al); s.setx=al; r['ax']=N('setbit',al,r['dx'],z=1); return
        if n in('SetEq','SetLe'):
            b=s.pop()[0]; a=s.pop()[0]; b=b.a[1] if b.op=='setv' else b; a=a.a[1] if a.op=='setv' else a; clob(); s.fl=('setcmp' if n=='SetEq' else 'setle',a,b); return
        if n=='RecMove': z=s.pop()[0]; d=s.pop()[0]; v=s.pop()[0]; s.emit(i,'s',('r:=',d.a[0],v.a[0] if v.op=='addr' else v,z.a[0])); clob(); return
        if n=='GetMem': 
            z=s.pop()[0]; clob(); s.lfn(N('getmem',z,z=4)); return
        if n=='FreeMem': 
            z=s.pop()[0]; a=s.pop(1)[0]; 
            if a.op!='addr' and a.op!='m': lo=a; a=s.pop()[0]; a=pair(lo,a)
            elif a.op=='m': a=pair(a,s.pop()[0])
            return stm('freemem',a,z)
        if n in('MemAvail','MaxAvail','FilePos','FileSize'):
            a=[s.fil()] if n[0]=='F' else []; clob(); s.lfn(N('fn',n.lower(),*a,z=4)); return
        # text I/O
        if n in('WrStr','WrChr','WrBool'): w=s.pop()[0]; v=s.strarg() if n=='WrStr' else s.pop()[0]; return s.wr(n,v,(w,),i)
        if n=='WrInt': w=s.pop()[0]; v=s.poplong(); return s.wr(n,v,(w,),i)
        if n=='WrReal': w=s.pop(2); lo3=s.pop(3); return s.wr(n,real3(lo3[2],lo3[1],lo3[0]),tuple(w),i)
        if n in('WrEnd','WrLnEnd','RdLnEnd','RdEnd'):
            f=s.st.pop(); a=()
            if f.op=='wrf': a=f.a[1]; f=f.a[0]
            else: f=f.a[0]
            nm={'WrEnd':'write','WrLnEnd':'writeln','RdLnEnd':'readln','RdEnd':'read'}[n]
            if n=='WrEnd' and a and a[0][0].startswith('Rd'): nm='read'
            s.emit(i,'s',('io',nm,f,a)); clob(); return
        if n=='RdStr': mx=s.pop()[0]; d=s.pop()[0]; return s.wr(n,d.a[0],(mx,),i)
        if n in('RdInt','RdChr','RdReal'):
            f=s.st[-1]; clob(); v=N('rdval',n,z={'RdInt':4,'RdChr':1,'RdReal':6}[n])
            if n=='RdInt': s.lfn(v)
            elif n=='RdChr': r['ax']=v
            else: s.rfn(v)
            # following store(s) take the value
            k2=s.until(ins,j+1); it=s.items.pop(); s.cur=it.s
            if it.v[0]!=':=': raise Err('read target')
            s.wr(n,it.v[1],(),i); return k2
        if n in('EofT','EolnT','EofF','SeekEof','SeekEoln'): f=s.fil(); clob(); r['ax']=N('fn',{'EofT':'eof','EolnT':'eoln','EofF':'eof'}.get(n,n.lower()),f,z=1); return
        if n in('AssignT','AssignF'): v=s.strarg(); f=s.fil(); return stm('assign:'+n[-1],f,v)
        if n in('ResetT','RewriteT','AppendT','CloseT','CloseF','Erase','Truncate','Flush'): f=s.fil(); return stm((n[:-1] if n[-1] in'TF' else n).lower()+':'+('T' if n[-1]=='T' or n=='Flush' else 'F'),f)
        if n in('ResetF','RewriteF'): z=s.pop()[0]; f=s.fil(); return stm(n[:-1].lower()+':F',f,z)
        if n=='Seek': v=s.poplong(); f=s.fil(); return stm('seek',f,v)
        if n=='Rename': v=s.strarg(); f=s.fil(); return stm('rename',f,v)
        if n in('BlockRead','BlockWrite'): t=s.pop()[0]; 
        if n in('BlockRead','BlockWrite'):
            if t.op!='addr': 
                h=s.pop()[0]
                if not(isc(t,0) and isc(h,0)): raise Err('blockread res')
                t=None
            c=s.pop()[0]; b=s.pop1addr(); f=s.fil(); return stm(n.lower(),f,b,c,*([t] if t else []))
        if n in('RdRec','WrRec'):
            b=s.pop()[0]; f=s.st.pop()
            v=b.a[0] if b.op=='addr' else b
            if f.op!='addr': raise Err('rec file')
            s.push(f); s.emit(i,'s',('recio','read' if n=='RdRec' else 'write',f.a[0],v)); clob()
            # file pointer is popped by an 'add sp' free: the runtime keeps it for further items
            nx=ins[j+1]; return s.recend(ins,j)
        if n in('IOResult','ParamCount'): clob(); r['ax']=N('fn',n.lower(),z=2); return
        if n=='Halt': a=r['ax']; s.emit(i,'s',('std','halt',(a,))); return
        if n=='RunError': a=r['ax']; s.emit(i,'s',('std','runerror',(a,))); return
        if n=='Randomize': return stm('randomize')
        if n in('ChDir','MkDir','RmDir'): return stm(n.lower(),s.strarg())
        if n=='GetDir': mx=s.pop()[0]; d=s.pop()[0]; a=s.pop()[0]; return stm('getdir',a,d.a[0])
        if n=='FillChar': v=s.pop()[0]; c=s.pop()[0]; d=s.pop1addr(); return stm('fillchar',d,c,v)
        if n=='Move': c=s.pop()[0]; d=s.pop1addr(); a=s.pop1addr(); return stm('move',a,d,c)
        if n=='StrLong': mx=s.pop()[0]; d=s.pop()[0]; s.mxs.append((d.a[0],mx.a[0])); w=s.pop()[0]; v=s.poplong(); return stm('str',v,w,d.a[0])
        if n=='StrReal': mx=s.pop()[0]; d=s.pop()[0]; s.mxs.append((d.a[0],mx.a[0])); w=s.pop(2); a=s.pop(3); return stm('str',real3(a[2],a[1],a[0]),*w,d.a[0])
        if n in('ValLong','ValReal','ValLong2'):
            c=s.pop()[0]; v=s.strarg(); clob()
            nv=N('rdval','val',z=4 if n!='ValReal' else 6)
            s.lfn(nv) if n!='ValReal' else s.rfn(nv)
            k2=s.until(ins,j+1); it=s.items.pop(); s.cur=it.s
            if it.v[0]!=':=': raise Err('val target')
            s.emit(ins[k2-1],'s',('std','val',(v,it.v[1],c.a[0]))); return k2
        if u in('Crt','Dos','Overlay'): return s.unitcall(u,n,i,ins,j,clob,stm)
        raise Err(f'rtl {u}.{n}')
    def until(s,ins,k):
        n=len(s.items)
        while len(s.items)==n: k=s.step(ins,k)
        return k
    def pop1addr(s):
        d=s.pop()[0]
        if d.op=='addr': return d.a[0]
        h=s.pop()[0]; v=pair(d,h)
        if v is None: raise Err('addr arg')
        return N('m','p',v,0,None,z=0)
    def recend(s,ins,j):
        # Read(f,r) leaves the file pointer: 'pop' performed by RTL ret; model: remove it when no further RdRec follows
        k=j+1
        while ins[k].is_call_far and s.p.segs[ins[k].far_branch_selector].kind=='rtl' and s.p.rtl(ins[k].far_branch_selector,ins[k].far_branch16)==['IOCheck']: k+=1; s.cur=ins[k].ip16; s.items[-1].w=('io',)
        if ins[k].mnemonic==M.ADD and ins[k].op0_register==R.SP: s.st.pop(); k+=1; s.items[-1].e=ins[k].ip16; s.cur=ins[k].ip16
        return k
    def fil(s):
        f=s.pop()[0]
        if f.op!='addr': 
            h=s.pop()[0]; v=pair(f,h) if isinstance(h,N) and isinstance(f,N) else None
            if v is None: raise Err('file arg')
            return N('m','p',v,0,None,z=0)
        return f.a[0]
    def wr(s,n,v,w,i):
        f=s.st.pop()
        if v is None: raise Err('write arg')
        if f.op=='addr': s.push(N('wrf',f.a[0],((n,v,w),),z=4))
        elif f.op=='wrf': s.push(N('wrf',f.a[0],f.a[1]+((n,v,w),),z=4))
        else: raise Err('write file')
        for x in('ax','bx','cx','dx','si','di','es'): s.r[x]=N('reg',x+'!')
    UN={'OvrInit':'s','OvrInitEMS':'','Delay':'w','Sound':'w','NoSound':'','ReadKey':':c','KeyPressed':':b','ClrScr':'','ClrEol':'','InsLine':'','DelLine':'','GotoXY':'bb','WhereX':':1','WhereY':':1','TextColor':'b','TextBackground':'b','TextMode':'w','Window':'bbbb','LowVideo':'','HighVideo':'','NormVideo':'',
     'GetDate':'aaaa','GetTime':'aaaa','SetDate':'wwww','SetTime':'wwww','FindFirst':'swa','FindNext':'a','GetFAttr':'aa','SetFAttr':'aw','GetFTime':'aa','SetFTime':'al','PackTime':'aa','UnpackTime':'la','DiskFree':'w:4','DiskSize':'w:4','DosExitCode':':2','DosVersion':':2','Exec':'ss','SwapVectors':'','GetIntVec':'wa','SetIntVec':'wl','Intr':'wa','MsDos':'a','FSplit':'saaa','FExpand':'s:s','GetEnv':'s:s','FSearch':'ss:s','AssignCrt':'a','Keep':'w'}
    def unitcall(s,u,n,i,ins,j,clob,stm):
        if n not in s.UN: raise Err(f'rtl {u}.{n}')
        sg=s.UN[n]; a,_,res=sg.partition(':'); v=[]
        for c in reversed(a):
            if c in'wb': v.append(s.pop()[0])
            elif c=='a': 
                e=s.pop()[0]
                if e.op!='addr': h=s.pop()[0]; e=N('addr',N('m','p',pair(e,h),0,None,z=0),z=4)
                v.append(e.a[0])
            elif c=='s': v.append(s.strarg())
            elif c=='l': v.append(s.pop()[0] if isinstance(s.st[-1],N) and s.st[-1].op=='addr' else s.poplong())
        v=v[::-1]
        if not res: return stm(n,*v)
        if res=='s': t=s.pop()[0]; s.sval(t.a[0],N('fn',n,*v,z=4)); clob(); return
        z={'c':1,'b':1}.get(res) or int(res); clob(); f=N('fn',n,*v,z=z,x=res); it=s.emit(i,'s',('fcall',f)); 
        if z==4: s.lfn(f)
        else: s.r['ax']=f
from iced_x86 import MemorySize as MS
SIZES={MS.UINT8:1,MS.INT8:1,MS.UINT16:2,MS.INT16:2,MS.SEG_PTR16:4,MS.DWORD_OFFSET:4}
def reduce_run(run,after):
    """merge consecutive cond jumps (list of It) ending at address `after` into as few as possible"""
    a=[It('cj',x.s,x.e,x.v,x.t) for x in run]
    ch=True
    while ch and len(a)>1:
        ch=False
        for k in range(len(a)-2,-1,-1):
            A,B=a[k],a[k+1]; nxt=a[k+2].s if k+2<len(a) else after
            if any(z.t==B.s for z in a if z is not A): continue
            if A.t==B.t: v=N('or?',A.v,B.v,z=1)
            elif A.t==nxt: v=N('and?',neg(A.v),B.v,z=1)
            else: continue
            a[k:k+2]=[It('cj',A.s,B.e,v,B.t)]; ch=True; break
    return a
def results(p):
    """classify function results before scanning"""
    nests(p)
    for g in p.segs.values():
        for q in g.procs.values():
            ins=q.ins; q.res=0; q.nested=p.nestpar.get((g.seg,q.entry)); q.calls=[]
            e=len(ins)-1
            if ins[e].mnemonic==M.CALL: continue
            n=ins[e].immediate(0) if ins[e].op_count else 0
            e-=1
            if ins[e-1].mnemonic==M.MOV and ins[e-1].op0_register==R.SP: e-=1
            def ld(k,reg,disp):
                i=ins[k]; return i.mnemonic==M.MOV and i.op0_kind==K.REGISTER and i.op0_register==reg and i.op1_kind==K.MEMORY and i.memory_base==R.BP and i.memory_index==R.NONE and (i.memory_displacement&0xffff)==(disp&0xffff)
            if ld(e-1,R.AL,-1): q.res=1
            elif ld(e-1,R.AX,-2): q.res=2
            elif ld(e-1,R.DX,-2) and ld(e-2,R.AX,-4): q.res=4
            elif ld(e-1,R.DX,-2) and ld(e-2,R.BX,-4) and ld(e-3,R.AX,-6): q.res=6
            else:
                base=(6 if ins[-1].mnemonic==M.RETF else 4)+n
                if any(i.mnemonic==M.LES and i.memory_base==R.BP and i.memory_displacement==base for i in ins): q.res='str'
def nests(p):
    """lexical parents: bp pushed as last argument, or the caller's own static link handed on"""
    par={}; sib=[]
    for g in p.segs.values():
        if g.kind=='rtl': continue
        for q in g.procs.values():
            I=q.ins
            for k in range(1,len(I)):
                b=I[k]
                if not b.is_call_near: continue
                j=k-1
                if I[j].mnemonic==M.PUSH and I[j].op0_kind==K.REGISTER and I[j].op0_register==R.CS: j-=1
                x=I[j]
                if x.mnemonic!=M.PUSH or x.op0_kind!=K.REGISTER: continue
                if x.op0_register==R.BP: par[(g.seg,b.near_branch16)]=(g.seg,q.entry)
                elif x.op0_register==R.DI and I[j-1].mnemonic==M.MOV and I[j-1].op1_kind==K.MEMORY and I[j-1].op0_register==R.DI:
                    lv=0; m=j-1
                    while I[m].mnemonic==M.MOV and I[m].op1_kind==K.MEMORY and I[m].op0_register==R.DI and I[m].memory_segment==R.SS and I[m].memory_base in(R.DI,R.BP) and I[m].memory_displacement in(4,6):
                        lv+=1
                        if I[m].memory_base==R.BP: break
                        m-=1
                    else: continue
                    sib.append(((g.seg,b.near_branch16),(g.seg,q.entry),lv))
    ch=True
    while ch:
        ch=False
        for c,q,lv in sib:
            if c in par: continue
            u=q
            for _ in range(lv): u=par.get(u) if u else None
            if u: par[c]=u; ch=True
    p.nestpar=par; p.nestset=set(par)
def ovrres(p):
    import glob
    for fn in glob.glob(f'{ROOT}/re/ovr/{p.name}_*.pas'):
        h=open(fn).readline(); m=re.match(r'(?is)\s*function[^:(]*(?:\(.*?\))?\s*:\s*(\w+)',h); _,a,b=os.path.basename(fn)[:-4].split('_')
        w=re.match(r'(?i)\s*procedure\s+\w+\((\w+(?:,\w+)*):word\)',h)
        if w: p.segs[int(a,16)].procs[int(b,16)].npop=2*len(w[1].split(','))
        if m: p.segs[int(a,16)].procs[int(b,16)].res={'byte':1,'char':1,'boolean':1,'integer':2,'word':2,'longint':4,'string':'str'}[m[1].lower()]
def scan_all(p):
    results(p); ovrres(p); ok=0; bad=[]
    for g in p.segs.values():
        for q in g.procs.values():
            try: q.sc=Scan(p,q); q.sc.run(); q.err=None; ok+=1
            except (Err,IndexError,AttributeError,TypeError,KeyError) as e: q.err=f'{type(e).__name__}: {e} @{q.ins[getattr(q.sc,"j",0)].ip16:x}'; bad.append((g.seg,q.entry,q.err))
    return ok,bad
