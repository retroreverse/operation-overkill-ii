import sys; from mz import MZ; from iced_x86 import *
def dis(b,seg,start,end):
    dc=Decoder(16,b[seg*16+start:seg*16+end],ip=start); f=Formatter(FormatterSyntax.NASM)
    for i in dc:
        o=seg*16+i.ip16
        yield i.ip16,b[o:o+i.len].hex(),f.format(i)
if __name__=='__main__':
    m=MZ(sys.argv[1]); s,a,e=[int(x,16) for x in sys.argv[2:5]]
    for ip,h,t in dis(m.img,s,a,e): print(f'{ip:04x} {h:16} {t}')
