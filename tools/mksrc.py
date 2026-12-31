#!/usr/bin/env python3
"""mksrc.py - collect the verified per-program sources into the one shared tree src/.
Units are renamed from their OOII load segment (U1A5D) to a descriptive name; every file gets a short header."""
import re,os,glob,sys
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
A,M,S='OOII','MAINTOO','OOSETUP'
U={ # segment: (name, description)
'0B1F':('OOGUARD','gate guard shop: base guard models'),
'0B22':('OOHALL','main hall and barracks menus of the Complex'),
'0CED':('OOENDING','the Hydrite spaceship ending'),
'0CF0':('OOPRISON','the Hydrite prison'),
'0CF3':('OOFIGHT','fights with monsters'),
'0CF6':('OOSPOILS','the end of a fight: spoils, traps and last attacks'),
'0CFA':('OOWEAPON','special weapon effects in a fight'),
'0CFD':('OOCOMP','the control room computer: radar, weather and missile launch'),
'0FC7':('OOSTORE','the supply store'),
'0FCA':('OOSHIP','boarding the Hydrite transport ship'),
'0FCE':('OOSUPPLY','using supplies in the field: food, medpacks, explosives, scanner'),
'0FD7':('OOBASE','player-owned bases'),
'0FDF':('OOTRADER','wasteland encounters'),
'0FE4':('OOEVENT','random events, thieves and the Oracle'),
'0FEB':('OOINVEN','inventory, storage and equipment'),
'1790':('OOBANK','the bank'),
'1793':('OOPERSON','personal options, prison and experience levels'),
'1797':('OOMEDIC','the hospital'),
'179A':('OODARTS','the meat darts game'),
'179D':('OOSQUAD','squadron and private messages'),
'17A0':('OONEWS','the message post'),
'196A':('OOEXIT','leaving the game and records'),
'196D':('OOFAME','the hall of fame and player lists'),
'1970':('OOLOGIN','entering the game'),
'1973':('OOMOVE','movement rules on the maps'),
'1A53':('OONEWCHR','creating a character'),
'1A56':('OOSTATUS','the session status page'),
'1A59':('OOINIT','start-up: drop files, configuration, node locking'),
'1A5D':('OOLIB','common support routines (compiled with stack checking)'),
'20B9':('OODISP','display files, prompts, player records and sound'),
'28DE':('OODATE','dates and the clock'),
'291E':('OOIO','local and remote input/output, sysop keys and chat'),
'2B6A':('OOANSI','ANSI terminal emulation for the local screen'),
'2C11':('OOCOMM','serial port layer over ASYNC and FOSSIL'),
'2C38':('ASYNC','interrupt-driven serial port driver'),
'2D06':('OOFOSSIL','FOSSIL driver calls (INT 14h)'),
'2D26':('OOGLOBAL','types, tables and global variables shared by all programs'),
}
UM={'0460':('MTPVP','player against player fights of the daily maintenance'),'08C2':('MTCOLOR','colour codes and boxes')}
US={'0336':('SUINST','installation: drop file types, file checks, saving the configuration'),'0829':('SUMENU','configuration menus and entry checks'),
    '0D96':('SUHELP','message boxes and help pages'),'1286':('SUGLOB','types and variables shared by the setup units')}
MT={'0FEB':'0869','1973':'08BE','196A':'0913','196D':'09C2','1A59':'0D0C','1A5D':'0EC5','20B9':'12F7','28DE':'1AF1','291E':'1B31','2B6A':'1D29','2C11':'1DD0','2C38':'1DF7','2D06':'1EC5','2D26':'1EE5'}
ST={'1A5D':'1293','2C11':'12E0','2C38':'12E2','2B6A':'12F5','2D26':'12F9'}
D='src'
R={('U'+s).lower():n for T in(U,UM,US) for s,(n,_) in T.items()}
def wrap(l):
    if len(l)<=120: return l
    q=False; k=0        # last break after a comma or before a space outside a string
    for i,c in enumerate(l[:118]):
        if c=="'": q=not q
        elif not q and i>2 and c in ', ': k=i+(c==',')
    return l[:k]+'\n  '+wrap(l[k:].lstrip()) if k else l
def ren(t):
    u=re.sub(r'\bU[0-9A-F]{4}\b',lambda m:R.get(m[0].lower(),m[0]),t)
    return '\n'.join(n if n==o else wrap(n) for o,n in zip(t.split('\n'),u.split('\n')))
def put(n,t): open(f'{D}/{n}','w',encoding='latin1',newline='').write(t)
def get(f): return open(f,encoding='latin1',newline='').read()
def unit(d,s,name,desc,seg):
    f=f'{d}/U{s}.PAS'
    if not os.path.exists(f): f=f'{d}/{name}.PAS'
    t=ren(get(f))
    if name=='ASYNC': t=t.replace('inline($FA);','asm cli end;').replace('inline($FB);','asm sti end;')
    put(name+'.PAS','{ %s - %s\n  code segment %s }\n'%(name,desc,seg)+t)
for s,(n,d) in U.items():
    seg='OOII '+s+(', MAINTOO '+MT[s] if s in MT else '')+(', OOSETUP '+ST[s] if s in ST else ''); unit('work/o2',s,n,d,seg)
for s,(n,d) in UM.items(): unit('work/t_MAINTOO',s,n,d,'MAINTOO '+s)
for s,(n,d) in US.items(): unit('work/t_OOSETUP',s,n,d,'OOSETUP '+s)
for d,n,t in(('work/o2','OOII','the game'),('work/t_MAINTOO','MAINTOO','the daily maintenance program'),('work/t_OOSETUP','OOSETUP','the installation and configuration program'),('work/oi_5','OOINFO','reads the drop file of the BBS and writes the game\'s own')):
    put(n+'.PAS','{ Operation: Overkill II 1.20 - %s: %s }\n'%(n,t)+ren(get(f'{d}/{n}.PAS')))
for f in('re/asm/ASYNC.ASM','re/asm/VOX.ASM','re/asm/FASTTTT5.ASM','re/asm/WINTTT5.ASM'): put(os.path.basename(f),get(f))
