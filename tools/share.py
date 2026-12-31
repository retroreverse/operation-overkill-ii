"""match procedures of shared units between two programs: PAIRS maps B unit -> A unit"""
from prog import *
UNITS={'MAINTOO':{0x869:0xfeb,0x8be:0x1973,0x913:0x196a,0x9c2:0x196d,0xd0c:0x1a59,0xec5:0x1a5d,0x12f7:0x20b9,0x1af1:0x28de,0x1b31:0x291e,0x1d29:0x2b6a,0x1dd0:0x2c11,0x1df7:0x2c38,0x1ec5:0x2d06,0x1ee5:0x2d26},
 'OOSETUP':{0x1293:0x1a5d,0x12e0:0x2c11,0x12e2:0x2c38,0x12f5:0x2b6a,0x12f9:0x2d26}}
LIBS={0x1867:'FASTTTT5',0x182c:'KEYTTT5',0x1742:'WINTTT5',0x16d2:'STRNTTT5',0x15ad:'READTTT5',0x1322:'DIRTTT5',0xcbe:'MISCTTT5',0xcd5:'LISTTTT5'}
def shape(p,q):
    r=[]
    for i in q.ins:
        t=str(i.mnemonic); 
        if i.code==Code.CALL_PTR1616 and p.segs[i.far_branch_selector].kind=='rtl': t+='/'.join(p.rtl(i.far_branch_selector,i.far_branch16))
        r.append(t+'.'.join(str(i.op_kind(k)) if i.op_kind(k)!=K.REGISTER else str(i.op_register(k)) for k in range(i.op_count)))
    return tuple(r)
def match(pa,pb,name):
    """dict (segB,off)->(segA,off) and list of unmatched"""
    M_={}; U=[]
    import difflib
    for sb,sa in UNITS[name].items():
        A,B=pa.segs[sa],pb.segs[sb]; a=sorted(A.procs); b=sorted(B.procs)
        sa_=[hash(shape(pa,A.procs[e])) for e in a]; sb_=[hash(shape(pb,B.procs[e])) for e in b]
        d={}
        for t,i,j,k,m in difflib.SequenceMatcher(None,sa_,sb_,autojunk=False).get_opcodes():
            if t=='equal':
                for x,y in zip(range(i,j),range(k,m)): M_[(sb,b[y])]=(sa,a[x])
            else: U+=[(sb,b[y],[hex(a[x]) for x in range(i,j)],len(B.procs[b[y]].ins)) for y in range(k,m)]
    return M_,U
if __name__=='__main__':
    n=sys.argv[1]; pa,pb=build(Prog('OOII')),build(Prog(n)); M_,U=match(pa,pb,n)
    print(len(M_),'matched'); 
    for sb,o,h,l in U: print('%x:%x'%(sb,o),l,'candidates',h)
    print('own',[(hex(s),len(g.procs)) for s,g in pb.segs.items() if g.kind!='rtl' and s not in UNITS[n]])
