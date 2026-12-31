import struct,sys,os
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'vendor_iced'))
class MZ:
    def __init__(s,path):
        d=open(path,'rb').read(); s.d=d
        h=struct.unpack('<14H',d[:28])
        s.last,s.pages,s.nrel,s.hdr,s.mina,s.maxa,s.ss,s.sp,s.csum,s.ip,s.cs,s.rofs,s.ovn=h[1:]
        s.hs=s.hdr*16; s.end=s.pages*512-(512-s.last if s.last else 0)
        s.img=d[s.hs:s.end]; s.tail=d[s.end:]
        s.rel=[struct.unpack('<HH',d[s.rofs+4*i:s.rofs+4*i+4]) for i in range(s.nrel)]
        s.rl=set(b*16+a for a,b in s.rel)
        s.segs=sorted(set(struct.unpack('<H',s.img[r:r+2])[0] for r in s.rl)|{s.cs})
