"""Compare procedures of a rebuilt image with the target: cmpx.py PROG built.exe built.map [-v N]"""
import sys,re
from dec import *
from iced_x86 import Formatter,FormatterSyntax
_f=Formatter(FormatterSyntax.NASM)
def load(exe,mp,ovr=None):
    tx=open(mp,encoding='latin1').read()
    segs=[(int(a,16)>>4,n) for a,n in re.findall(r' ([0-9A-F]{5})H [0-9A-F]{5}H [0-9A-F]{5}H (\S+) +CODE',tx)]
    rt={s:{'system':'System','crt':'Crt','dos':'Dos','overlay':'Overlay','oocrt':'Crt'}[n.lower()] for s,n in segs if n.lower() in('system','crt','dos','overlay','oocrt')}
    p=Prog('built',exe,rt,ovr if ovr else ''); build(p); p.segname=dict(segs); return p
def norm(p,q,order,maskds=False):
    r=[]
    for i in q.ins:
        t=_f.format(i)
        if i.code==Code.CALL_PTR1616:
            s,o=i.far_branch_selector,i.far_branch16
            if p.segs[s].kind=='rtl':
                n='/'.join(p.rtl(s,o)) or f'{p.rt[s]}?'
                t='call '+n
            else: t='callu '+str(order.get(p.target(s,o)))
        elif i.is_call_near: t='callu '+str(order.get((q.seg.seg,i.near_branch16)))
        elif i.is_jcc_short_or_near or i.is_jmp_short_or_near: t=t.split()[0]+(' L%d'%q.im.get(i.near_branch16,-1))
        elif i.mnemonic==M.MOV and i.op1_kind==K.IMMEDIATE16 and i.immediate(1) in q.lits and i.immediate(1)<len(q.seg.b):
            k=i.immediate(1); b=q.seg.b; t='mov di,LIT '+b[k+1:k+1+b[k]].decode('latin1')
        r.append(t)
    return r
def prep(p,units):
    """order: (seg,entry)->(unit index, proc index)"""
    o={}
    for u,s in enumerate(units):
        for n,e in enumerate(sorted(p.segs[s].procs)): o[(s,e)]=(u,n)
    for s in units:
        for q in p.segs[s].procs.values(): q.im={i.ip16:n for n,i in enumerate(q.ins)}
    return o
def compare(pt,ut,pb,ub,names=None,verbose=0,ds=True):
    ot,ob=prep(pt,ut),prep(pb,ub); ok=tot=0; bad=[]
    for a,b in zip(ut,ub):
        A,B=pt.segs[a],pb.segs[b]; ea,eb=sorted(A.procs),sorted(B.procs)
        if len(ea)!=len(eb): print(f'unit {a:04x}: {len(ea)} procs vs {len(eb)}')
        for x,y in zip(ea,eb):
            tot+=1; na,nb=norm(pt,A.procs[x],ot),norm(pb,B.procs[y],ob)
            if not ds:
                f=lambda t:re.sub(r'\[[0-9A-F]+h?\]','[M]',t); na=[f(t) for t in na]; nb=[f(t) for t in nb]
            la=A.b[A.procs[x].gap[0]:x]; lb=B.b[B.procs[y].gap[0]:y]
            if na==nb and la==lb: ok+=1
            else: bad.append((a,x,na,nb,la==lb))
    print(f'{ok}/{tot} procedures identical')
    import difflib
    for a,x,na,nb,l in bad[:verbose]:
        print(f'--- {a:04x}:{x:04x} {len(na)} vs {len(nb)} lits {"same" if l else "DIFFER"}')
        n=0; h=lambda u:re.sub(r' L-?\d+$','',u)
        if [h(u) for u in na]!=[h(u) for u in nb]: na=[h(u) for u in na]; nb=[h(u) for u in nb]
        for t,i,j,k,m in difflib.SequenceMatcher(None,na,nb,autojunk=False).get_opcodes():
            if t!='equal':
                print(f'  @{list(A.b and pt.segs[a].procs[x].im)[min(i,len(na)-1)]:x} T: '+' ; '.join(na[max(0,i-1):j][:9])); print('        B: '+' ; '.join(nb[max(0,k-1):m][:9])); n+=1
                if n>4: break
    return bad
if __name__=='__main__':
    n=sys.argv[1]; pt=build(Prog(n)); import os; ov=sys.argv[2][:-3]+'ovr'; pb=load(sys.argv[2],sys.argv[3],ov if os.path.exists(ov) else None)
    v=int(sys.argv[5]) if len(sys.argv)>5 else 5
    ut=[s for s,g in pt.segs.items() if g.kind!='rtl']; ub=[s for s,g in pb.segs.items() if g.kind!='rtl']
    compare(pt,ut,pb,ub,verbose=v)
