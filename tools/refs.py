"""list IR references to DS range: refs.py PROG lo hi"""
import sys
from pas import *
g=Gen(sys.argv[1]); lo,hi=int(sys.argv[2],16),int(sys.argv[3],16); L=set()
for k,q in g.procs.items():
    if not hasattr(q,'sc'): continue
    def f(m):
        if m.op=='m' and m.a[0]=='g':
            es=max([c for c,_ in g.terms(m.a[3])]) if m.a[3] is not None else 0
            if lo<=m.a[2]+es<hi: L.add((m.a[2],es,m.z,'%x:%x'%k,str(m.a[3])[:60] if es else ''))
    for it in q.sc.items: walk(it.v,f)
d={}
for a,es,z,k,i in sorted(L): d.setdefault((a,es,z),[]).append((k,i))
for (a,es,z),v in d.items(): print('%x'%a,'stride %d ->%x'%(es,a+es) if es else '','z%d'%z,len(v),v[:3])
