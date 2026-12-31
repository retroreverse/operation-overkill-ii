"""dump annotated asm of a target procedure: pd.py PROG seg:off [from to]; also used as module"""
import sys,re
from dec import *
from iced_x86 import Formatter,FormatterSyntax
f=Formatter(FormatterSyntax.NASM)
def text(p,i):
    t=f.format(i)
    if i.code==Code.CALL_PTR1616:
        s,o=i.far_branch_selector,i.far_branch16
        t='call '+('/'.join(p.rtl(s,o)) or p.rt[s]+'_%04x'%o if p.segs[s].kind=='rtl' else 'P%04X_%04X'%p.target(s,o))
    return t
if __name__=='__main__':
    p=build(Prog(sys.argv[1])); s,o=[int(x,16) for x in sys.argv[2].split(':')]
    a,b=(int(sys.argv[3],16),int(sys.argv[4],16)) if len(sys.argv)>4 else (0,65536)
    out=[]
    for i in p.segs[s].procs[o].ins:
        if a<=i.ip16<b: out.append('%x:%s'%(i.ip16,text(p,i)))
    print(' ; '.join(out))
