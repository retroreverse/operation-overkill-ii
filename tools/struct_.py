"""Control-flow structuring of a scanned item list into nested statements."""
from dec import *
def isc1(n): return n.op=='c' and n.a[0]==1
class Fail(Exception): pass
def walk(n,f):
    if isinstance(n,N):
        f(n)
        for a in n.a: walk(a,f)
    elif isinstance(n,(tuple,list)):
        for a in n: walk(a,f)
class S:
    """statement: k in s,if,while,repeat,for,case,exit,break,goto,label,with"""
    def __init__(s,k,**a): s.k=k; s.__dict__.update(a)
class Struct:
    def __init__(s,sc):
        s.sc=sc; s.it=sc.items; s.exit=sc.exit; s.labels=set(); s.end=sc.exit
        s.back={}
        for k,x in enumerate(s.it):
            if x.t is not None and x.t<=x.s: s.back.setdefault(x.t,[]).append(k)
        s.idx={x.s:k for k,x in enumerate(s.it)}; s.idx[s.exit]=len(s.it)
        s.tm=set()
    def at(s,addr):
        if addr not in s.idx: raise Fail(f'no item at {addr:x}')
        return s.idx[addr]
    def addr(s,k): return s.it[k].s if k<len(s.it) else s.exit
    def run(s): return s.block(0,len(s.it),None,None)
    def condrun(s,k,hi,stop=()):
        """normalised conditional-jump run starting at k: list of It, alias of trampoline jumps, next index"""
        a=[]; al={}; j=k
        while j<hi and s.it[j].k=='cj':
            if j>k and (s.it[j].s in s.back or j in stop): break
            x=s.it[j]
            if j+1<hi and s.it[j+1].k=='jmp' and x.t==s.it[j+1].e and s.it[j+1].s==x.e:
                y=s.it[j+1]; d=y.t-y.e if y.t>=y.e else y.s-y.t+0
                if d>122 or y.t<x.s and x.s-y.t>122:
                    al[y.s]=y.t; a.append(It('cj',x.s,y.e,neg(x.v),y.t)); a[-1].w=y.s; j+=2
                    continue
            a.append(It('cj',x.s,x.e,x.v,x.t)); j+=1
        for x in a:
            if x.t in al: x.t=al[x.t]
        return a,j
    def groupin(s,a,after):
        """group compares of one register-held selector into 'in' conditions"""
        out=[]; k=0
        def sel(x): 
            v=x.v
            return v.a[1] if v.op=='rel' and v.a[2].op=='c' and v.a[3] in('e','u','s') and not v.x is None else None
        while k<len(a):
            u=sel(a[k])
            if u is None: out.append(a[k]); k+=1; continue
            j=k; el=[]; tgt=[]
            while j<len(a) and sel(a[j]) is not None and sel(a[j]) is u: j+=1
            grp=a[k:j]
            if len(grp)==1: out.append(a[k]); k+=1; continue
            nxt=a[j].s if j<len(a) else after
            q=0; ok=True; T=F_=None; el=[]
            while q<len(grp):
                x=grp[q]; o=x.v.a[0]; c=x.v.a[2]
                last=q==len(grp)-1
                if o=='=' and not last: el.append((c,)); T=T or x.t; ok&=x.t==T; q+=1
                elif o=='=' and last: el.append((c,)); q+=1; ok&=T in(None,x.t); T=x.t; F_=F_ or nxt; fin=True
                elif o=='<>' and last: el.append((c,)); q+=1; ok&=T in(None,nxt) and F_ in(None,x.t); F_=x.t; fin=False
                elif o=='<' and q+1<len(grp) and grp[q+1].v.a[0] in('<=','>'):
                    y=grp[q+1]; el.append((c,y.v.a[2])); l2=q+2==len(grp)
                    nx2=grp[q+2].s if not l2 else None
                    if x.t!=nx2: ok&=F_ in(None,x.t); F_=x.t
                    if y.v.a[0]=='<=': ok&=T in(None,y.t); T=y.t; fin=True; ok&=True
                    else: 
                        ok&=l2; ok&=T in(None,nxt) and F_ in(None,y.t); F_=y.t; fin=False
                    if l2 and y.v.a[0]=='<=' : ok&=F_ in(None,nxt)
                    q+=2
                else: ok=False; break
            if not ok: 
                # try shorter prefix groups individually
                out.append(a[k]); k+=1; continue
            v=N('inl',u,tuple(el),z=1)
            if fin: out.append(It('cj',grp[0].s,grp[-1].e,v,T))
            else: out.append(It('cj',grp[0].s,grp[-1].e,neg(v),F_))
            k=j
        return out
    def cond(s,k,hi,want=None,stop=()):
        """longest prefix of the run at k reducing to one jump -> (It, next index)"""
        a,j=s.condrun(k,hi,stop); 
        best=None
        for n in range(len(a),0,-1):
            nj=s.at(a[n-1].e) if a[n-1].e in s.idx else None
            if nj is None: continue
            pre=[It('cj',x.s,x.e,x.v,x.t) for x in a[:n]]; after=a[n-1].e
            g=s.groupin(pre,after); r=reduce_run(g,after)
            if len(r)==1 and (want is None or r[0].t in want):
                x=r[0]
                if any(after>y.t>x.s and y.t!=after for y in g if 0): continue
                return x,nj
        if want is not None: return None,None
        raise Fail(f'cond at {s.it[k].s:x}')
    def block(s,lo,hi,brk,cont):
        """structure items lo..hi-1; brk/cont: addresses of loop exit/continue"""
        out=[]; k=lo; endaddr=s.addr(hi)
        while k<hi:
            x=s.it[k]; A=x.s
            bk=[j for j in s.back.get(A,[]) if k<=j<hi and j not in s.tm]
            if bk:
                e=max(bk); k=s.loop(k,e,hi,out); continue
            f=s.forloop(k,hi,out)
            if f is not None: k=f; continue
            if x.k=='s': out.append(S('s',v=x.v,it=x)); k+=1; continue
            if x.k=='jmp':
                if x.t==endaddr and k==hi-1 and False: k+=1; continue
                out.append(s.jump(x.t,brk,cont,x)); k+=1; continue
            k=s.iff(k,hi,out,brk,cont)
        return out
    def jump(s,t,brk,cont,x):
        if t==brk: return S('break',it=x)
        if t==cont: return S('continue',it=x)
        if t==s.exit: return S('exit',it=x)
        s.labels.add(t); return S('goto',t=t,it=x)
    def loop(s,k,e,hi,out):
        """item e jumps back to item k"""
        y=s.it[e]; A=s.it[k].s
        s.tm.add(e)
        if y.k=='jmp' and not(e and s.it[e-1].k=='cj' and s.it[e-1].t==y.e and s.it[e-1].e==y.s):
            end=y.e
            # while: condition run at k whose false target is `end`
            if s.it[k].k=='cj':
                c,n=s.cond(k,e,want=(end,))
                if c is not None:
                    body=s.block(n,e,end,A); out.append(S('while',c=neg(c.v),body=body,it=s.it[k])); return e+1
            body=s.block(k,e,end,A); out.append(S('while',c=N('true'),body=body,it=s.it[k])); return e+1
        # repeat .. until: find the trailing condition run
        ei=e+1; end=y.e
        p=e
        if y.k=='jmp': p=e-1
        # extend backwards over cj / trampoline items
        cand=[p]
        q=p
        while q-1>=k:
            z=s.it[q-1]
            if z.k=='cj': q-=1; cand.append(q)
            elif z.k=='jmp' and q-2>=k and s.it[q-2].k=='cj' and s.it[q-2].t==z.e: q-=2; cand.append(q)
            else: break
        for q in reversed(cand):
            try: a,j=s.condrun(q,ei)
            except Fail: continue
            if j!=ei: continue
            g=s.groupin(a,end); r=reduce_run(g,end)
            if len(r)==1 and r[0].t==A:
                for z in range(q,ei): s.tm.add(z)
                body=s.block(k,q,end,s.addr(q)) if q>k else []
                out.append(S('repeat',c=neg(r[0].v),body=body,it=s.it[k])); return ei
        raise Fail(f'loop at {A:x}')
    def forloop(s,k,hi,out):
        """[tmp:=limit] [cj start>limit] v:=start; jmp L2; L1: inc v; L2: body; cmp v,limit; jne L1"""
        j=k; tmp=None; g=None
        def asg(x): return x.k=='s' and x.v[0]==':='
        it=s.it
        if j<hi and asg(it[j]) and it[j].v[1].op=='m' and it[j].v[1].a[0]=='l' and j+1<hi and it[j+1].k=='cj': tmp=it[j]; j+=1
        if j<hi and it[j].k=='cj':
            g=it[j]; j+=1
            if j<hi and it[j].k=='jmp' and g.t==it[j].e: j+=1
        if not(j+2<hi and asg(it[j]) and it[j+1].k=='jmp' and it[j+2].k=='s' and it[j+2].v[0] in('inc','dec') and it[j+1].t==it[j+2].e and (it[j+2].v[2] is None or it[j+2].v[1].z==4 and isc1(it[j+2].v[2])) and same(it[j+2].v[1],it[j].v[1])): return None
        if g is not None and (g.v.op!='rel' or not same(g.v.a[1],it[j].v[2])): return None
        if tmp is not None and g is None: return None
        L1=it[j+2].s; v=it[j].v[1]; dn=it[j+2].v[0]=='dec'
        bk=[q for q in s.back.get(L1,[]) if q<hi]
        if len(bk)!=1: return None
        e=bk[0]; c=it[e]; cs=e
        if c.k=='jmp': cs=e-1; c=it[cs]
        if c.k!='cj' or c.v.op!='rel' or not same(c.v.a[1],v): return None
        lim=c.v.a[2]
        if tmp is not None: lim=tmp.v[2]; s.fortmp=getattr(s,'fortmp',set()); s.fortmp.add(tmp.v[1].a[2])
        for q in range(cs,e+1): s.tm.add(q)
        endc=it[e].e
        body=s.block(j+3,cs,endc,it[cs].s)
        out.append(S('for',v=v,a=it[j].v[2],b=lim,dn=dn,body=body,it=it[k],tmp=tmp is not None)); return e+1
    def selof(s,k):
        x=s.it[k]
        return x.v.a[1] if x.k=='cj' and x.v.op=='rel' and x.v.a[2].op=='c' and x.v.a[3] in('e','u','s') else None
    def iff(s,k,hi,out,brk,cont):
        u=s.selof(k)
        if u is not None:
            r=s.case(k,hi,u,out,brk,cont)
            if r is not None: return r
        # far conditional exit:  jcc L; jmp X; L:
        c,n=s.cond(k,hi)
        T=c.t; hia=s.addr(hi)
        if T<=c.s: raise Fail(f'backward cond {c.s:x}')
        if T>hia:
            # conditional jump out of this block: goto-like (only possible with explicit jumps)
            # reduce to single-jump form:  if cond then jump
            j=n-1
            if s.it[j].k=='jmp':
                out.append(S('if',c=c.v,a=[s.jump(T,brk,cont,s.it[j])],b=None,it=s.it[k])); return n
            raise Fail(f'cond out of block {c.s:x}->{T:x} hi {hia:x}')
        if T==s.exit and s.it[n-1].k=='jmp' and hi==len(s.it) and n<hi and (hi-n>3):
            # `or` operands reach the jump directly, so a separate jump per test means separate statements
            f=next(i for i in range(k,n) if s.it[i].k=='jmp' and s.it[i].t==T)
            try: c1,n1=(c,n) if f==n-1 else s.cond(k,f+1)
            except Fail: n1=None
            if n1==f+1 and c1.t==T and not getattr(s.sc,'nest',0) and not s.shares(f+1) and not any(s.it[i].k=='cj' and s.it[i].w=='far' for i in range(k,f)):
                out.append(S('if',c=c1.v,a=[s.jump(T,brk,cont,s.it[f])],b=None,it=s.it[k])); return n1
        m=s.at(T)
        # else part
        if m>n and s.it[m-1].k=='jmp' and s.it[m-1].t>=s.it[m-1].e and m-1 not in s.tm and not(m-2>=n and s.it[m-2].k=='cj' and s.it[m-2].t==T and s.it[m-2].e==s.it[m-1].s):
            j=s.it[m-1]; E=j.t
            if E<=hia and not(E==s.exit and E!=hia) and E>=T and not (E==brk or E==cont!=hia) or E==s.exit==hia and E>T:
                if E>T or E!=s.exit:
                    em=s.at(E); a=s.block(n,m-1,brk,cont); b=s.block(m,em,brk,cont)
                    out.append(S('if',c=neg(c.v),a=a,b=b,it=s.it[k],jend=E)); return em
        a=s.block(n,m,brk,cont); out.append(S('if',c=neg(c.v),a=a,b=None,it=s.it[k])); return m
    def shares(s,n):
        """does ES:DI loaded before item n stay in use after it (no label can sit at n)"""
        if not hasattr(s,'es'):
            s.es=[]; W=set()
            for x in s.it:
                r=set()
                def f(m):
                    if m.op=='m' and m.x is not None and isinstance(m.x,N): r.add(id(m.x))
                if x.v is not None: walk(x.v,f)
                if x.k=='s' and x.v[0]=='wsave':
                    W|={id(a) for y in x.v[2:] if isinstance(y,N) for a in(y,)+tuple(z for z in y.a if isinstance(z,N))}
                s.es.append(r)
            s.es=[r-W for r in s.es]
        a=set().union(*s.es[:n]); return any(r&a for r in s.es[n:])
    def case(s,k,hi,u,out,brk,cont):
        arms=[]; p=k; E=None; els=None; hia=s.addr(hi)
        while p<hi and s.selof(p) is not None and s.selof(p) is u:
            # empty arm
            x=s.it[p]
            if E is not None and p+1<hi and x.v.a[0]=='<>' and s.it[p+1].k=='jmp' and x.t==s.it[p+1].e and s.it[p+1].t==E:
                arms.append((((x.v.a[2],),),p+1,p+1)); p+=2; continue
            if E is None and not arms and p+2<hi and x.v.a[0]=='<>' and s.it[p+1].k=='jmp' and x.t==s.it[p+1].e and s.it[p+1].t<=hia and s.selof(p+2) is u and s.it[p+2].v.a[0]=='<>' and p+2 not in [k for k in range(p+2,p+3) if s.it[k].s in s.back]:
                E=s.it[p+1].t; arms.append((((x.v.a[2],),),p+1,p+1)); p+=2; continue
            # empty arm with several labels: tests, then a jump to the end, then more tests of the same register
            q=p
            while q<hi and s.it[q].k=='cj' and s.selof(q) is u: q+=1
            if q>p+1 and q+1<hi and s.it[q].k=='jmp' and s.it[q-1].t==s.it[q].e and s.selof(q+1) is u and s.it[q].t<=hia and E in(None,s.it[q].t):
                a,j=s.condrun(p,q); g=s.groupin([It('cj',x.s,x.e,x.v,x.t) for x in a],s.it[q].s)
                if len(g)==1 and g[0].t==s.it[q].e and neg(g[0].v).op=='inl':
                    E=s.it[q].t; arms.append((neg(g[0].v).a[1],q,q)); p=q+1; continue
            # longest run on this selector
            q=p
            while q<hi and (s.it[q].k=='cj' and s.selof(q) is u or s.it[q].k=='jmp' and s.it[q-1].k=='cj' and s.it[q-1].t==s.it[q].e and q>p): q+=1
            a,j=s.condrun(p,q)
            g=None
            for n in range(len(a),0,-1):
                g=s.groupin([It('cj',x.s,x.e,x.v,x.t) for x in a[:n]],a[n-1].e)
                if len(g)==1 and (g[0].t>a[n-1].e or arms and E is not None and g[0].t==E): break
                g=None
            if g is None: return None if not arms else None
            c=g[0]; T=c.t; v=neg(c.v)
            if T>hia: return None
            if v.op=='inl': el=v.a[1]
            elif v.op=='rel' and v.a[0]=='=': el=((v.a[2],),)
            else: return None
            n=s.at(a[n-1].e); m=s.at(T)
            if m>n and s.it[m-1].k=='jmp' and m-1 not in s.tm and s.it[m-1].t>=T and (E is None or s.it[m-1].t==E):
                if E is None:
                    if s.it[m-1].t>hia or (s.it[m-1].t==s.exit and hia!=s.exit): return None if not arms else None
                    E=s.it[m-1].t
                arms.append((el,n,m-1)); p=m
            else:
                arms.append((el,n,m)); 
                if E is not None and T!=E: return None
                E=T; p=m; break
            if p<hi and s.addr(p)==E: break
        # accept as case only if several arms, or the selector is a plain variable loaded in a register
        if len(arms)==1:
            el=arms[0][0]
            adj=any(len(x)==len(y)==1 and y[0].a[0]==x[0].a[0]+1 for x,y in zip(el,el[1:])) # `in` would merge neighbours into a range
            if not adj and (len(el)>1 or len(el[0])>1) or not adj and not (u.op=='m' and s.it[k].v.x is not None and s.regsel(k)): return None
        elif E is None: return None
        em=s.at(E)
        r=S('case',v=u,arms=[(el,s.block(a,b,brk,cont)) for el,a,b in arms],els=s.block(p,em,brk,cont) if p<em else None,it=s.it[k])
        out.append(r); return em
    def regsel(s,k):
        """True when the compare at item k was made against a register"""
        ip=s.it[k].v.x[3] if len(s.it[k].v.x)>3 else None
        for i in s.sc.q.ins:
            if i.ip16==ip: return i.op0_kind==K.REGISTER
        return False
def structure(sc):
    st=Struct(sc); b=st.run(); return st,b
