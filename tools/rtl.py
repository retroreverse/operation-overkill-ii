"""Name RTL (System/Crt/Dos) entry points in a target image by instruction signature."""
import re,os,sys
from mz import MZ; from iced_x86 import *
HERE=os.path.dirname(os.path.abspath(__file__)); T=os.path.join(HERE,'..','work','t')
def sig(img,seg,off,n=14):
    dc=Decoder(16,img[seg*16+off:seg*16+off+160],ip=off); r=[]
    f=Formatter(FormatterSyntax.NASM)
    for i in dc:
        if len(r)>=n: break
        t=f.format(i)
        if i.is_call_near or i.is_jmp_short_or_near or i.is_jcc_short_or_near or i.is_call_far: t=str(i.mnemonic)
        else: t=re.sub(r'\[[0-9A-F]+h?\]','[M]',t)
        t=re.sub(r'(mov \w+,)[0-9A-F]{2,4}h?$',r'\1I',t)
        r.append(t)
        if t.startswith('ret'): break
    return tuple(r)
def known():
    m=MZ(T+'/t2.exe'); tx=open(T+'/t2.map',encoding='latin1').read(); K={}
    segs={n:int(a,16)>>4 for a,n in re.findall(r' ([0-9A-F]{5})H [0-9A-F]{5}H [0-9A-F]{5}H (\S+) +CODE',tx)}
    for l in open(T+'/names.txt'):
        a,n=l.split(); K.setdefault(('System',sig(m.img,segs['System'],int(a,16))),[]).append(n)
    for a,b,n in re.findall(r'\n ([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)',tx):
        for u in('Crt','Dos'):
            if u in segs and int(a,16)==segs[u] and int(b,16)<0x1000: K.setdefault((u,sig(m.img,segs[u],int(b,16))),[]).append(n)
    from prog import ALIAS
    imgs={}
    for (n,u,o),nm in ALIAS.items():
        if n not in imgs:
            m=MZ(os.path.join(HERE,'..','orig',n+'.EXE')); imgs[n]=m.img
        sg={'OOINFO':{'System':0x40f,'Crt':0x3ab},'OOSETUP':{'System':0x19a0,'Crt':0x193c,'Dos':0x1904},'MAINTOO':{'System':0x1f97,'Crt':0x1f33,'Dos':0x1f0e},'OOII':{'System':0x2e4d,'Crt':0x2de9,'Dos':0x2dc4,'Overlay':0x2d4f}}[n][u]
        k=(u,sig(imgs[n],sg,o)); 
        if nm not in K.get(k,[]): K.setdefault(k,[]).append(nm)
    return K
K=None
def name(img,seg,off,unit):
    global K
    K=K or known()
    return K.get((unit,sig(img,seg,off)),[])
