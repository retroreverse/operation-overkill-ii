"""Target program model: resident + overlaid unit segments, procedure discovery."""
import struct,re,os,sys
from mz import MZ; import rtl
from iced_x86 import Decoder,Code,Mnemonic as M,OpKind as K,Register as R,FlowControl as F
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RT={'OOINFO':{0x40f:'System',0x3ab:'Crt'},'OOSETUP':{0x19a0:'System',0x193c:'Crt',0x1904:'Dos'},
 'MAINTOO':{0x1f97:'System',0x1f33:'Crt',0x1f0e:'Dos'},'OOII':{0x2e4d:'System',0x2de9:'Crt',0x2dc4:'Dos',0x2d4f:'Overlay'}}
ALIAS={('OOII','Overlay',0x12):'OvrInit',('OOII','Overlay',0x567):'OvrInitEMS',('OOINFO','System',0xdae):'ChrArr',('OOINFO','Crt',0x2c2):'Delay',('OOSETUP','Crt',0x2c2):'Delay',('MAINTOO','Crt',0x2c2):'Delay',('OOII','Crt',0x2c2):'Delay',
 ('OOINFO','System',0x1754):'ValLong',('OOSETUP','System',0x18c7):'ValLong',('MAINTOO','System',0x1d3a):'ValLong',('OOII','System',0x1d3a):'ValLong',
 ('OOII','System',0x1240):'SetSub',('OOSETUP','Dos',0x318):'Intr',('MAINTOO','Dos',0x1af):'Intr',('OOII','Dos',0x1af):'Intr',('MAINTOO','Dos',0x1a4):'MsDos',('OOII','Dos',0x1a4):'MsDos'}
class Seg:
    """code bytes b (offset 0 = segment offset 0); seg = paragraph used by callers; reloc = set of offsets"""
    def __init__(s,seg,b,rel,kind,entries=None): s.seg=seg;s.b=b;s.rel=rel;s.kind=kind;s.entries=entries or [];s.procs={};s.name='%04X'%seg
class Prog:
    def __init__(p,name,path=None,rt=None,ovr=None):
        p.name=name; m=p.m=MZ(path or f'{ROOT}/orig/{name}.EXE'); p.rt=rt or RT[name]; sg=m.segs; p.dg=sg[-2] if m.ss==sg[-1] else sg[-1]
        ends=dict(zip(sg,sg[1:]+[m.ss])); p.segs={}; p.ovl=[]
        if ovr is None and name=='OOII': ovr=f'{ROOT}/orig/OOII.OVR'
        o=open(ovr,'rb').read() if ovr else b''
        for s in sg:
            if s>=p.dg: continue
            b=m.img[s*16:ends[s]*16]; rel={r-s*16 for r in m.rl if s*16<=r<ends[s]*16}
            if b[:2]==b'\xcd\x3f':
                _,ret,pos,cs,fs,n,link=struct.unpack('<HHIHHHH',b[:16])
                code=o[pos:pos+cs]; fx=struct.unpack('<%dH'%(fs//2),o[pos+cs:pos+cs+fs])
                ent=[struct.unpack('<H',b[0x22+5*i:0x24+5*i])[0] for i in range(n)]
                g=Seg(s,code,set(fx),'ovl',ent); g.stub=b; g.pos=pos; p.ovl.append(g)
            else: g=Seg(s,b,rel,'rtl' if s in p.rt else 'res')
            p.segs[s]=g
        p.data=m.img[p.dg*16:]; p._names={}
    def seg_at(p,s,off):
        """segment word at code offset -> paragraph"""
        return struct.unpack('<H',s.b[off:off+2])[0]
    def rtl(p,seg,off):
        k=(seg,off)
        if k not in p._names:
            n=rtl.name(p.m.img,seg,off,p.rt[seg]) or [ALIAS[k2] for k2 in[(p.name,p.rt[seg],off)] if k2 in ALIAS] or (['Delay'] if (p.name,p.rt[seg],off)==('built','Crt',0x2c2) else []); p._names[k]=n
        return p._names[k]
    def target(p,seg,off):
        """resolve far target (seg,off) -> (seg, code offset) through overlay stubs"""
        g=p.segs[seg]
        if g.kind=='ovl' and off>=0x20: return seg,g.entries[(off-0x20)//5]
        return seg,off
    def discover(p):
        for g in p.segs.values():
            if g.kind=='rtl': continue
            c=set(g.entries); b=g.b
            for x in re.finditer(rb'\x55\x89\xe5(?:\xb8..|\x31\xc0)\x9a',b,re.S): c.add(x.start())
            g.cand=c
        for g in p.segs.values():
            if g.kind=='rtl': continue
            for r in g.rel:
                if r>=3 and g.b[r-3]==0x9a:
                    s,o=p.seg_at(g,r),struct.unpack('<H',g.b[r-2:r])[0]
                    if s in p.segs and p.segs[s].kind!='rtl': s,o=p.target(s,o); p.segs[s].cand.add(o)
class Proc:
    def __init__(s,seg,entry,ins,end): s.seg=seg;s.entry=entry;s.ins=ins;s.end=end;s.lits={}
def sweep(g,entry,p):
    b=g.b; dc=Decoder(16,b[entry:],ip=entry); ins=[]
    for i in dc:
        if i.is_invalid: return None
        ins.append(i)
        if i.flow_control==F.RETURN: return ins
        if i.code==Code.CALL_PTR1616 and p.segs[i.far_branch_selector].kind=='rtl' and p.rtl(i.far_branch_selector,i.far_branch16)==['Halt']:
            k=[x for x in ins if x.is_jcc_short_or_near or x.is_jmp_short_or_near]
            if not any(x.near_branch16>=i.next_ip16 for x in k):
                # main program end: never followed by epilogue
                n=b[i.next_ip16:i.next_ip16+4]
                if entry==p.m.ip and g.seg==p.m.cs and i.next_ip16>=len(b)-16: return ins
    return None
def build(p):
    p.discover()
    for g in p.segs.values():
        if g.kind=='rtl': continue
        ent=set(g.cand)|{x.start() for x in re.finditer(rb'\x55\x89\xe5',g.b)}
        if g.seg==p.m.cs: ent={e for e in ent if e+0!=0 or 0 in g.cand}|{p.m.ip}
        pos=0; g.gaps=[]
        for e in sorted(ent):
            if e<pos: continue
            ins=sweep(g,e,p)
            if not ins: g.gaps.append(('bad',e)); continue
            q=Proc(g,e,ins,ins[-1].next_ip16)
            for j,i in enumerate(ins):
                if i.mnemonic==M.PUSH and i.op0_register==R.CS and j and ins[j-1].mnemonic==M.MOV and ins[j-1].op1_kind==K.IMMEDIATE16: q.lits[ins[j-1].immediate(1)]=1
            q.gap=(pos,e); g.procs[e]=q; pos=q.end
        for q in list(g.procs.values()):
            for i in q.ins:
                if i.is_call_near and i.near_branch16 not in g.procs:
                    e=i.near_branch16; ins=sweep(g,e,p)
                    if ins:
                        x=g.procs[e]=Proc(g,e,ins,ins[-1].next_ip16); x.gap=(e,e); pos=max(pos,x.end); x.asm=True
        g.tail=(pos,len(g.b))
    return p
