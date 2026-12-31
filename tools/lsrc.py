"""Annotated compact listing of a compiled probe: lsrc.py BASE (needs BASE.exe/.map/.PAS)"""
import sys,re
from mz import MZ; from dis import dis
b=sys.argv[1]; m=MZ(b.lower()+'.exe'); T=open(b.lower()+'.map',encoding='latin1').read(); src=open(b+'.PAS').read().split('\n')
import os
HERE=os.path.dirname(os.path.abspath(__file__))
import rtl
segs={int(a,16)>>4:n for a,n in re.findall(r' ([0-9A-F]{5})H [0-9A-F]{5}H [0-9A-F]{5}H (\S+) +CODE',T)}
pub={(int(a,16),int(c,16)):n for a,c,n in re.findall(r'\n ([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)',T)}
end=int(re.search(r'\n 00000H ([0-9A-F]{5})',T)[1],16)+1
ln={int(o,16):int(n) for n,o in re.findall(r' +(\d+) 0000:([0-9A-F]{4})',T[T.index('Line num'):])}
out=[]
for ip,h,t in dis(m.img,0,0,end):
    if ip in ln: print(' ; '.join(out)); out=[]; print(f'#{ip:04x} {src[ln[ip]-1]}')
    g=re.match(r'call ([0-9A-F]+)h?:([0-9A-F]+)h?',t)
    if g:
        s,o=int(g[1],16),int(g[2],16); t='call '+(pub.get((s,o)) or '/'.join(rtl.name(m.img,s,o,segs[s])) or t)
    if re.match(r'j|call [0-9A-F]',t): t+=f'<{ip:x}>'
    out.append(t)
print(' ; '.join(out))
