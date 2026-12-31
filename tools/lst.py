import sys; from mz import MZ; from dis import dis; import re
m=MZ(sys.argv[1]); mp={}
import re
for l in open(sys.argv[2],encoding='latin1'):
    g=re.match(r' ([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)',l)
    if g: mp[(int(g[1],16),int(g[2],16))]=g[3]
s=int(sys.argv[3],16); a=int(sys.argv[4],16); e=int(sys.argv[5],16)
for ip,h,t in dis(m.img,s,a,e):
    g=re.match(r'call ([0-9A-F]+)h?:([0-9A-F]+)h?',t)
    if g: t+='  '+str(mp.get((int(g[1],16),int(g[2],16))))
    if (s,ip) in mp: print('--',mp[(s,ip)])
    print(f'{ip:04x} {t}')
