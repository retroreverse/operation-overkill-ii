"""dump scanned items of a procedure: it.py PROG seg:off [pattern]"""
import sys,re
from pas import *
g=Gen(sys.argv[1]); s,o=[int(x,16) for x in sys.argv[2].split(':')]; q=g.procs[(s,o)]
for it in q.sc.items:
    t=f'{it.k} {it.s:x}-{it.e:x} {it.v}'+(f' ->{it.t:x}' if it.t else '')
    if len(sys.argv)<4 or re.search(sys.argv[3],t): print(t[:400])
