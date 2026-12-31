{ =========================================================================== }
{  OOGLOBAL.PAS                                                               }
{  Shared data types, item tables, and global state variables                 }
{ =========================================================================== }
unit OOGLOBAL;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos;
type
 Tarray_1_5_of_byte=array[1..5] of byte;
 Tarray_1_4_of_byte=array[1..4] of byte;
 Tarray_0_4_of_boolean=array[0..4] of boolean;
 Str80=string[80];
 Str20=string[20];
 Str2=string[2];
 Str15=string[15];
 Tarray_1_40_of_boolean=array[1..40] of boolean;
 Tarray_1_20_of_string_80_=array[1..20] of Str80;
 TRank=record name:Str20; { +0x00 Display name }
   score:longint; { +0x15 Accumulated points }
   rank:byte; { +0x19 Rank }
   end;
 Tarray_1_100_of_TRank=array[1..100] of TRank;
 Str150=string[150];
 TBest=record name:Str20; { +0x00 Display name }
   days:integer; { +0x15 Days }
   score:longint; { +0x17 Accumulated points }
   end;
 Tarray_1_10_of_TBest=array[1..10] of TBest;
 Str3=string[3];
 Str10=string[10];
 Str40=string[40];
 Tarray_1_20_of_byte=array[1..20] of byte;
 Str30=string[30];
 TDateInfo=record date:Str10; { +0x00 Date }
   hour:word; { +0x0B Hours }
   min:word; { +0x0D Minutes }
   sec:word; { +0x0F Seconds }
   sec100:word; { +0x11 Hundredths of a second }
   x19:array[1..3] of byte; { +0x13 reserved span }
   longdate:Str40;  { Expanded date text }
  time:Str10; { Time value }
   end;
 WordRec=record lo:byte; { +0x00 Low byte }
   hi:byte; { +0x01 High byte }
   end;
 TPos=record x:byte; { +0x00 Horizontal coordinate }
   y:byte; { +0x01 Vertical coordinate }
   z:byte; { +0x02 Vertical level }
   end;
 TRec33=record p1:TPos; { +0x00 P1 }
   p2:TPos; { P2 }
   p3:TPos; { P3 }
   p4:TPos; { P4 }
   f12:byte; { +0x0C unknown }
   f13:byte; { +0x0D unknown }
   f14:byte; { +0x0E unknown }
   f15:word; { +0x0F unknown }
   f17:integer; { +0x11 unknown }
   f19:integer;  { +0x13 unknown }
  f21:byte; { +0x15 unknown }
   f22:byte; { +0x16 unknown }
   f23:byte; { +0x17 unknown }
   f24:byte; { +0x18 unknown }
   f25:byte; { +0x19 unknown }
   f26:integer; { +0x1A unknown }
   f28:Tarray_1_5_of_byte; { +0x1C unknown }
   end;
 TClock=record b:byte; { +0x00 B }
   h:word; { +0x01 H }
   m:word; { +0x03 M }
   s:word; { +0x05 S }
   s100:word; { +0x07 S100 }
   end;
 TProjSlot=record on:boolean; { +0x00 On }
   n:byte; { +0x01 N }
   end;
 TClockStr=record date:Str10; { +0x00 Date }
   hour:word; { +0x0B Hours }
   min:word; { +0x0D Minutes }
   sec:word; { +0x0F Seconds }
   sec100:word; { +0x11 Hundredths of a second }
   end;
 TPair=record a:integer; { +0x00 A }
   b:integer; { +0x02 B }
   end;
 TVocHdr=record sig:Tarray_1_20_of_byte; { +0x00 Sig }
   dataofs:word; { Dataofs }
   end;
 TScan=record grid:array[-1..1] of array[-1..1] of byte; { +0x00 Grid }
   f9:byte; { +0x09 unknown }
   f10:integer; { +0x0A unknown }
   f12:array[1..3] of byte; { +0x0C unknown }
   f15:array[1..2] { +0x0F array data }
  of integer; f19:byte; { +0x13 unknown }
   f20:byte; { +0x14 unknown }
   f21:array[1..2] of byte; { +0x15 unknown }
   f23:array[1..2] of byte; { +0x17 unknown }
   f25:byte; { +0x19 unknown }
   end;
 TAfbP=record f0:byte; { +0x00 unknown }
   f1:byte; { +0x01 unknown }
   f2:byte; { +0x02 unknown }
   end;
 TInvent=record f0:Str20; { +0x00 unknown }
   f21:longint; { +0x15 unknown }
   f25:byte; { +0x19 unknown }
   f26:byte; { +0x1A unknown }
   f27:byte; { +0x1B unknown }
   f28:longint; { +0x1C unknown }
   f32:longint; { +0x20 unknown }
   f36:integer; { +0x24 unknown }
   f38:boolean; { +0x26 unknown }
   end;
 TArmour=record f0:char; { +0x00 unknown }
   f1:longint; { +0x01 unknown }
   f5:byte; { +0x05 unknown }
   f6:byte; { +0x06 unknown }
   f7:byte; { +0x07 unknown }
   f8:byte; { +0x08 unknown }
   f9:integer; { +0x09 unknown }
   f11:integer; { +0x0B unknown }
   end;
 TBase=record f0:Str20; { +0x00 unknown }
   f21:byte; { +0x15 unknown }
   f22:byte; { +0x16 unknown }
   f23:byte; { +0x17 unknown }
   f24:integer; { +0x18 unknown }
   f26:byte; { +0x1A unknown }
   f27:integer; { +0x1B unknown }
   f29:Str2; { +0x1D unknown }
   f32:Str20;  { +0x20 unknown }
  f53:boolean; { +0x35 unknown }
   f54:byte; { +0x36 unknown }
   end;
 TRec43=record f0:byte; { +0x00 unknown }
   f1:byte; { +0x01 unknown }
   f2:array[1..9] of byte; { +0x02 unknown }
   f11:array[1..5] of integer; { +0x0B unknown }
   f21:array[1..11] of array[1..2] of { +0x15 array data }
  byte; end;
 TDesc=record f0:byte; { +0x00 unknown }
   f1:byte; { +0x01 unknown }
   f2:byte; { +0x02 unknown }
   f3:array[1..80] of byte; { +0x03 unknown }
   f83:byte; { +0x53 unknown }
   f84:array[1..80] of byte; { +0x54 unknown }
   end;
 TMail=record f0:Str20; { +0x00 unknown }
   f21:Str20; { +0x15 unknown }
   f42:Str20; { +0x2A unknown }
   f63:Str40; { +0x3F unknown }
   f104:byte; { +0x68 unknown }
   f105:byte; { +0x69 unknown }
   f106:integer;  { +0x6A unknown }
  f108:Tarray_1_20_of_string_80_; { +0x6C unknown }
   end;
 TRec1022=record f0:longint; { +0x00 unknown }
   f4:Str20; { +0x04 unknown }
   f25:longint; { +0x19 unknown }
   f29:Str20; { +0x1D unknown }
   f50:byte; { +0x32 unknown }
   f51:Str20; { +0x33 unknown }
   f72:integer; { +0x48 unknown }
   f74:Str20; { +0x4A unknown }
   f95:byte;  { +0x5F unknown }
  f96:Str20; { +0x60 unknown }
   f117:byte; { +0x75 unknown }
   f118:Str20; { +0x76 unknown }
   f139:integer; { +0x8B unknown }
   f141:Str20; { +0x8D unknown }
   f162:longint; { +0xA2 unknown }
   f166:Str20; { +0xA6 unknown }
   f187:longint; { +0xBB unknown }
   f191:Str20;  { +0xBF unknown }
  f212:array[1..10] of Str80; { +0xD4 unknown }
   end;
 TFront=record f0:char; { +0x00 unknown }
   f1:Str80; { +0x01 unknown }
   end;
 TInfo=record f0:Str40; { +0x00 unknown }
   f41:Str20; { +0x29 unknown }
   f62:Str20; { +0x3E unknown }
   f83:char; { +0x53 unknown }
   f84:Str40; { +0x54 unknown }
   end;
 TRec631=record f0:Str20; { +0x00 unknown }
   f21:boolean; { +0x15 unknown }
   f22:byte; { +0x16 unknown }
   f23:byte; { +0x17 unknown }
   f24:array[1..1] of integer; { +0x18 unknown }
   f26:integer; { +0x1A unknown }
   f28:array[1..3] of { +0x1C array data }
  integer; f34:array[1..3] of integer; { +0x22 unknown }
   f40:array[1..2] of integer; { +0x28 unknown }
   f44:byte; { +0x2C unknown }
   f45:Tarray_1_4_of_byte; { +0x2D unknown }
   f49:byte;  { +0x31 unknown }
  x50:array[1..7] of byte; { +0x32 reserved span }
   f57:byte; { +0x39 unknown }
   x58:array[1..1] of byte; { +0x3A reserved span }
   f59:boolean; { +0x3B unknown }
   f60:byte; { +0x3C unknown }
   f61:byte; { +0x3D unknown }
   f62:byte;  { +0x3E unknown }
  f63:array[1..4] of string[70]; { +0x3F unknown }
   f347:array[1..4] of string[70]; { +0x15B unknown }
   end;
 TMsgF=record f0:Str40; { +0x00 unknown }
   f41:Str20; { +0x29 unknown }
   f62:byte; { +0x3E unknown }
   f63:Str20; { +0x3F unknown }
   f84:byte; { +0x54 unknown }
   f85:Tarray_1_20_of_string_80_; { +0x55 unknown }
   end;
 TWpn=record f0:byte; { +0x00 unknown }
   f1:byte; { +0x01 unknown }
   f2:byte; { +0x02 unknown }
   f3:byte; { +0x03 unknown }
   dmg:array[1..3] of integer; { +0x04 Damage }
   end;
 TRec65=record f0:boolean; { +0x00 unknown }
   f1:boolean; { +0x01 unknown }
   f2:boolean; { +0x02 unknown }
   f3:Str20; { +0x03 unknown }
   f24:Str40; { +0x18 unknown }
   end;
 TRec24=record f0:Str20; { +0x00 unknown }
   f21:char; { +0x15 unknown }
   f22:integer; { +0x16 unknown }
   end;
 TRec54=record f0:array[1..15] of byte; { +0x00 unknown }
   f15:array[1..32] of byte; { +0x0F unknown }
   f47:array[1..2] of byte; { +0x2F unknown }
   f49:Tarray_1_5_of_byte; { +0x31 unknown }
   end;
 TRec57=record f0:Str20; { +0x00 unknown }
   f21:Str20; { +0x15 unknown }
   f42:Str10; { +0x2A unknown }
   f53:longint; { +0x35 unknown }
   end;
 TPlayer=record f0:Str20; { +0x00 Player handle }
   f21:Str30; { +0x15 BBS user name }
   f52:Str10; { +0x34 unknown }
   f63:boolean; { +0x3F unknown }
   f64:boolean; { +0x40 ANSI output enabled }
   f65:boolean; { +0x41 unknown }
   f66:boolean; { +0x42 unknown }
   f67:integer;  { +0x43 unknown }
  f69:byte; { +0x45 unknown }
   f70:byte; { +0x46 unknown }
   f71:array[1..1] of integer; { +0x47 unknown }
   f73:integer; { +0x49 unknown }
   f75:integer; { +0x4B unknown }
   f77:longint; { +0x4D Crystals carried }
   f81:longint; { +0x51 unknown }
   f85:byte;  { +0x55 unknown }
  f86:byte; { +0x56 unknown }
   f87:array[1..1] of integer; { +0x57 unknown }
   f89:integer; { +0x59 unknown }
   f91:integer; { +0x5B unknown }
   f93:Str20; { +0x5D unknown }
   f114:byte; { +0x72 unknown }
   f115:byte; { +0x73 Map column }
   f116:byte; { +0x74 Map row }
   f117:byte; { +0x75 Current area }
   f118:array[1..1] of byte; { +0x76 unknown }
   f119:byte; { +0x77 unknown }
   f120:array[1..1] of byte; { +0x78 unknown }
   f121:byte; { +0x79 unknown }
   f122:array[1..1] of integer; { +0x7A Current HP }
   f124:integer;  { +0x7C Maximum HP }
  f126:array[1..1] of integer; { +0x7E unknown }
   f128:integer; { +0x80 unknown }
   f130:byte; { +0x82 Radiation percentage }
   f131:byte; { +0x83 unknown }
   f132:array[1..1] of integer; { +0x84 unknown }
   f134:integer;  { +0x86 unknown }
  f136:integer; { +0x88 unknown }
   f138:array[1..1] of integer; { +0x8A unknown }
   f140:integer; { +0x8C unknown }
   f142:integer; { +0x8E unknown }
   f144:array[1..1] of integer; { +0x90 unknown }
   f146:integer;  { +0x92 unknown }
  f148:byte; { +0x94 unknown }
   f149:array[1..12] of byte; { +0x95 unknown }
   f161:array[1..12] of byte; { +0xA1 unknown }
   f173:integer; { +0xAD unknown }
   f175:byte; { +0xAF unknown }
   f176:byte; { +0xB0 unknown }
   f177:longint;  { +0xB1 unknown }
  f181:longint; { +0xB5 unknown }
   f185:array[1..9] of byte; { +0xB9 unknown }
   projs:array[1..11] of TProjSlot; { Projs }
   f216:integer; { +0xD8 unknown }
   f218:Str80; { +0xDA unknown }
   f299:boolean;  { +0x12B unknown }
  f300:boolean; { +0x12C unknown }
   f301:integer; { +0x12D unknown }
   f303:integer; { +0x12F unknown }
   f305:integer; { +0x131 unknown }
   end;
 TSfx=record f0:string[8]; { +0x00 unknown }
   f9:longint; { +0x09 unknown }
   f13:longint; { +0x0D unknown }
   x17:array[1..1] of byte; { +0x11 reserved span }
   end;
 TRec26=record f0:Str20; { +0x00 unknown }
   f21:byte; { +0x15 unknown }
   f22:byte; { +0x16 unknown }
   f23:byte; { +0x17 unknown }
   f24:byte; { +0x18 unknown }
   f25:boolean; { +0x19 unknown }
   end;
 TRec27=record x0:array[1..27] of byte; { +0x00 reserved span }
   end;
const
 blanks:Str80='                                                                              '; { Blanks }
 LineFeedChar:byte=10;                { ASCII line-feed character (#10) }
 ExpLevel1:longint=1000;              { XP threshold for Level 1 }
 ExpLevel2:longint=2000;              { XP threshold for Level 2 }
 ExpLevel3:longint=4000;              { XP threshold for Level 3 }
 ExpLevel4:longint=8000;              { XP threshold for Level 4 }
 ExpLevel5:longint=16000;             { XP threshold for Level 5 }
 ExpLevel6:longint=32000;             { XP threshold for Level 6 }
 ExpLevel7:longint=64000;             { XP threshold for Level 7 }
 ExpLevel8:longint=128000;            { XP threshold for Level 8 }
 ExpLevel9:longint=256000;            { XP threshold for Level 9 }
 ExpLevel10:longint=406000;           { XP threshold for Level 10 }
 ExpLevel11:longint=556000;           { XP threshold for Level 11 }
 ExpLevel12:longint=706000;           { XP threshold for Level 12 }
 ExpLevel13:longint=856000;           { XP threshold for Level 13 }
 ExpLevelMax:longint=10000000;        { XP cap for maximum level }
 racenames:array[0..4] of string[11]=('New User','Savian','Xynthian','Zilenian','Dygamorian'); { Racenames }
 handnames:array[0..26] of Str20=('ú','Steel Chain','Salanger','Natase','TransAxe','Electric Sword','Tevix-Bahn',
  'Xendrix','Trilasm','Exavator','Raxhaven','SanPlizer','Devastator','Z-Tempest','Herculean','Trignet','Extinguisher',
  'Shovel','Nail Gun','Jack Knife','Metal Shears','Wall Hook','Hoist','Propeller','Pickaxe','Sledge Hammer',
  'Hydra-Jack');
 ammonames:array[0..5] of Str20=('ú','ZZETs','Power Pack','Cirze Supply','Infinex','Firenet'); { Ammonames }
 itemnames:array[0..45] of Str20=('ú','Rations','Hemp Rope','Silencer','Transmitter','Summoner','MedPack','Thumpers',
  'Galacticom','Gasmask','Duroplast','Aerial Scan','VacPack','Telegrasp','Red Key','Blue Key','Green Key','Techkit',
  'Rusted Wire','Clay Package','Alarm Clock','Broken Keypad','Code Key','Alien Device','Trikorder','Remote Control',
  'Human Skull','Floppy Disk','Alien Skull','Hydrite Egg','Lazer Key','Landmine','Zimmer','Re-Bar Scrap','Door Hinge',
  'Broken Wrench','Steel Coupling','Pipe Fitting','Rotted Cabling','Pipe Die','Chrome Pipe','Gate Valve','Butane Tank',
  'Drill Bit','I-Bar Clamp','Copper Tubing');
 suitnames:array[0..3] of Str20=('ú','Environmental Suit','Combat Suit','Anti-G Suit'); { Suitnames }
 armournames:array[0..12] of Str20=('ú','Leather','HeXonium','Laser Vest','Shezvarin','Reflecto','Mudrane Sheathing',
  'Breonesin Sheeting','Barbed Wire','Asbestos Pads','Cuprid Vest','Sheet Metal','PolyCarbon');
 projnames:array[0..11] of string[12]=('None','Project #1','Project #2','Project #3','Project #4','Project #5',
  'Project #6','Project #7','Project #8','Project #9','Project #10','Project #11');
 colornames:array[1..11] of string[12]=('Transparent','Ivory','Gray','Brown','Silver','Purple','Amber','Crimson',
  'Sapphire','Black','Gold');
 cannonnames:array[0..4] of Str20=('None','Plasma Cannon','Spore Sprayer','Gamma-Radix Cannon','Zaxtron Accelerator');
  { Cannonnames }
 diseasenames:array[0..10] of string[14]=('None','Pneumonia','Malaria','Yellow Fever','Hydrocism','Staph','Rabies',
  'Polio','Black Plague','Delyria','Poison');
 bankfn:string[12]='BANK.OO';     { Bankfn }
 basesfn:string[12]='BASES.OO';   { Basesfn }
 controlfn:string[12]='CONTROL.OO'; { Controlfn }
 emailfn:string[12]='EMAIL.OO';   { Emailfn }
 famefn:string[12]='FAME.DAT';    { Famefn }
 frontierfn:string[12]='FRONTIER.OO'; { Frontierfn }
 informfn:string[12]='INFORM.OO'; { Informfn }
 itemsfn:string[12]='ITEMS.OO';   { Itemsfn }
 messagesfn:string[12]='MESSAGES.OO'; { Messagesfn }
 monstersfn:string[12]='MONSTERS.DAT'; { Monstersfn }
 nukemfn:string[12]='NUKEM.OO';   { Nukemfn }
 overkillfn:string[12]='OVERKILL.OO'; { Overkillfn }
 prisonfn:string[12]='PRISON.OO'; { Prisonfn }
 quotesfn:string[12]='QUOTES.DAT'; { Quotesfn }
 shipfn:string[12]='SHIP.OO';     { Shipfn }
 squadronfn:string[12]='SQUADRON.OO'; { Squadronfn }
 supplyfn:string[12]='SUPPLY.OO'; { Supplyfn }
 userfn:string[12]='USERFILE.OO'; { Userfn }
var
 SavedExitProc:pointer;               { Previous Turbo Pascal ExitProc chain }
 PauseOnInput:boolean;                { Pause screen scrolling on key input }
 f_afbp:file of TAfbP;            { File of TAfbP records }
 r_afbp:TAfbP;                    { Afbp record buffer }
 AfbMapFile:string[12];               { Current Air Force Base map filename }
 ActiveEvents:array[1..10] of byte;   { Active daily random event flags }
 MaxPlayers:byte;                     { Maximum player slots allowed }
 f_inv:file of TInvent;           { File of TInvent records }
 r_inv:TInvent;                   { Inv record buffer }
 BaseItemCount:integer;               { Item count stored in current base }
 BaseBinFile:Str80;                   { Active base storage bin filename }
 BaseLogFile:Str80;                   { Active base activity log filename }
 f_arm:file of TArmour;           { File of TArmour records }
 f_base:file of TBase;            { File of TBase records }
 r_base:TBase;                    { Base record buffer }
 bases:array[1..40] of TBase;     { Bases }
 ModemBaudRate:word;                  { Caller connect baud rate }
 AidedPlayers:array[1..9] of byte;    { Recruits already aided this session }
 LastBaseIdx:byte;                    { Last visited base record index }
 SoundIrq:byte;                       { Sound Blaster IRQ line }
 SoundBasePort:integer;               { Sound Blaster base I/O address }
 CurBaseIdx:byte;                     { Current base record index }
 f_any:file;                      { F any }
 BackspaceCount:integer;              { Consecutive backspaces in line input }
 BulletinHeader:string;               { Custom header line for Top 10 bulletins }
 TermLineFlags:array[5..8] of byte;   { Dirty-line flags for ANSIterm redraw }
 fill2612:array[1..18] of byte;   { Preserve data segment spacing }
 QueuedInput:Str80;                   { Buffered type-ahead input string }
 MissileTick:byte;                    { Missile launch animation frame counter }
 AnsiEnabled:boolean;                 { True if caller has ANSI color enabled }
 CombatSpeedDelay:integer;            { Action combat timing factor }
 ReservedInt1:integer;            { Reserved int1 }
 ComplexX:byte;                       { Complex X coordinate on Map 1 }
 ComplexY:byte;                       { Complex Y coordinate on Map 1 }
 f_r43:file of TRec43;            { File of TRec43 records }
 r_r43:TRec43;                    { R43 record buffer }
 ComplexName:Str20;                   { Sysop-configured Complex name }
 ConfigFileName:Str80;                { Active configuration file (OOCONFIG.DAT) }
 VocDrvSize:longint;                  { Size of loaded CT-VOICE driver image }
 HostCpuType:byte;                    { Detected host CPU class }
 TermCursorRow:byte;                  { Current ANSIterm output row }
 VocBufSize:longint;                  { Allocated VOC playback buffer size }
 CurJulianDay:integer;                { Current Julian day count since 1993 }
 f_desc:file of TDesc;            { File of TDesc records }
 r_desc:TDesc;                    { Description record buffer }
 TimeAllowedMin:integer;              { Total session minutes allowed caller }
 SoundFxLoaded:boolean;               { True when SOUND.FX is open and active }
 AbortKeyChar:char;                   { Key pressed to abort scrolling output }
 f_mail:file of TMail;            { File of TMail records }
 r_mail:TMail;                    { Mail record buffer }
 SysopPageEndHr:byte;                 { End hour for sysop paging window }
 SysopPageEndMin:byte;                { End minute for sysop paging window }
 OpponentObjName:Str20;               { Object-form name of current opponent }
 IsMonsterFight:boolean;              { True during monster (vs. PvP) combat }
 f_r1022:file of TRec1022;        { File of TRec1022 records }
 r_r1022:TRec1022;                { R1022 record buffer }
 CurAnsiColor:byte;                   { Last ANSI foreground color sent }
 MaxFrontierLines:integer;            { Max lines retained in Frontier log }
 f_front:file of TFront;          { File of TFront records }
 r_front:TFront;                  { Front record buffer }
 StatusBarHidden:boolean;             { True while local status bar is hidden }
 MaxBarTurns:byte;                    { Daily Barlon Tavern turns per player }
 LeavingComplex:boolean;              { True when exiting Complex to wasteland }
 ShowStatusBar:boolean;               { True to display local sysop status bar }
 TotalBases:byte;                     { Number of base records loaded }
 TotalItems:integer;                  { Number of ground item records }
 TotalPlayers:byte;                   { Number of active player records }
 TotalWeapons:byte;                   { Number of weapon/Nukem records }
 HungerThreshold:integer;             { Turns before hunger warnings begin }
 InactiveDaysMax:integer;             { Days before inactive player purge }
 f_info:file of TInfo;            { File of TInfo records }
 r_info:TInfo;                    { Information record buffer }
 LineInputBuf:string[100];            { Current line-editor input buffer }
 InLineInput:boolean;                 { True while reading a line of input }
 InterBbsMode:boolean;                { True when InterBBS mode is active }
 armptr:array[1..400] of ^TArmour; { Armptr }
 f_items:file of TArmour;         { File of TArmour records }
 ItemsAllocated:boolean;              { True once item pointer table is allocated }
 r_arm:TArmour;                   { Armor record buffer }
 MaxRangedWpnId:byte;                 { Highest ranged weapon ID allowed }
 VisitedPlayers:array[1..5] of Str20;  { Handles already encountered this call }
 LocalMode:boolean;                   { True when running locally (no modem) }
 GameOverFlag:boolean;                { True when session should terminate }
 r_r631:TRec631;                  { R631 record buffer }
 f_r631:file of TRec631;          { File of TRec631 records }
 WorldMapFile:string[12];             { Active wasteland map filename }
 MapAllocated:boolean;                { True once 25x30 map grid is allocated }
 map:array[1..25] of array[1..30] of ^char; { Map }
 MonsterCntLvl1:array[1..1] of byte;  { Monster count on map level 1 }
 MonsterCntLvl2:byte;                 { Monster count on map level 2 }
 MonsterCntLvl3:byte;                 { Monster count on map level 3 }
 MonsterCntLvl4:byte;                 { Monster count on map level 4 }
 MonsterCntLvl5:byte;                 { Monster count on map level 5 }
 MonsterCntShip:byte;                 { Monster count aboard transport ship }
 MaxBasesPerUser:byte;                { Maximum bases a single recruit may own }
 f_msgf:file of TMsgF;            { File of TMsgF records }
 r_msgf:TMsgF;                    { Msgf record buffer }
 MinBasesForRaid:byte;                { Minimum bases before Hydrite raids }
 MinBaudRate:integer;                 { Minimum baud rate required to play }
 MaxTimePerCall:integer;              { Sysop cap on minutes per call }
 MonsterActivity:byte;                { Current wasteland monster activity level }
 CurMonsterIdx:integer;               { Record index of active monster }
 OpponentFled:boolean;                { True if opponent fled current fight }
 MultitaskerType:byte;                { 0=DOS, 1=DesqView, 2=OS/2 }
 MultiNodeLock:boolean;               { True to enforce OONODE.DAT node lock }
 IsNewPlayer:boolean;                 { True if caller is creating a new recruit }
 TotalEmails:integer;                 { Record count in EMAIL.DAT }
 FrontierCount:integer;               { Line count in FRONTIER.OO }
 TotalInformRecs:integer;             { Record count in INFORM.DAT }
 TotalCommMsgs:byte;                  { Record count in MESSAGES.DAT }
 NodeLockedOk:boolean;                { True if this node created OONODE.DAT }
 r_wpn:TWpn;                      { Weapon record buffer }
 f_wpn:file of TWpn;              { File of TWpn records }
 r_r65:TRec65;                    { R65 record buffer }
 f_r65:file of TRec65;            { File of TRec65 records }
 HydriteThreatMax:byte;               { Threshold for Hydrite ship alerts }
 DataPath:Str80;                      { Path to game data files }
 BanListPath:Str80;                   { Path to BANNED.DAT }
 NewsPath:Str80;                      { Path to NEWS.ASC }
 TextFilePath:Str80;                  { Path to game .ASC/.ANS display files }
 AnsiScorePath:Str80;                 { Output directory for ANSI bulletins }
 AsciiScorePath:Str80;                { Output directory for ASCII bulletins }
 MaxCallsPerDay:byte;                 { Maximum calls per recruit per day }
 f_r24:file of TRec24;            { File of TRec24 records }
 r_r24:TRec24;                    { R24 record buffer }
 PrisonExitX:byte;                    { Wasteland X coord outside Hydrite Prison }
 PrisonExitY:byte;                    { Wasteland Y coord outside Hydrite Prison }
 f_str:file of Str80;             { File of Str80 records }
 r_str:Str80;                     { String record buffer }
 CurMsgIndex:integer;                 { Current Comm. Post message index }
 BbsUserName:Str20;                   { Caller real name from BBS drop file }
 NeedRedrawMap:boolean;               { True when local map needs full redraw }
 RegCodeStr:Str20;                    { Registration code from OOCONFIG.DAT }
 BbsSystemName:Str80;                 { BBS name from OOCONFIG.DAT }
 HelpRequested:boolean;               { True when user pressed F1 for help }
 CombatEnded:boolean;                 { True when current battle has concluded }
 scan:TScan;                          { Field scanner 3x3 grid and readouts }
 PronounHeCap:Str3;                   { Capitalized subject pronoun (He/She) }
 PronounHe:Str3;                      { Lowercase subject pronoun (he/she) }
 PronounHisCap:Str3;                  { Capitalized possessive pronoun (His/Her) }
 PronounHis:Str3;                     { Lowercase possessive pronoun (his/her) }
 PronounHim:Str3;                     { Object pronoun (him/her) }
 f_r33:file of TRec33;            { File of TRec33 records }
 r_r33:TRec33;                    { R33 record buffer }
 SoundFxEnabled:boolean;              { True if Sound Blaster FX are enabled }
 fill5A1E:Tarray_1_4_of_byte;     { Preserve data segment spacing }
 GameInitialized:boolean;             { True after startup data files are loaded }
 fill5A23:byte;                   { Preserve data segment spacing }
 SysopPageStartHr:byte;               { Start hour for sysop paging window }
 SysopPageStartMin:byte;              { Start minute for sysop paging window }
 GuardStartWpn2:byte;                 { Default Gate Guard secondary weapon }
 GuardStartWpn1:byte;                 { Default Gate Guard primary weapon }
 GuardStartArmor:byte;                { Default Gate Guard armor type }
 StartLevel:byte;                     { Starting experience level for recruits }
 StartCrystals:longint;               { Starting crystal grant for new recruits }
 LoginJulianDay:integer;              { Julian day when caller logged in }
 LoginMinute:integer;                 { Minute of hour when caller logged in }
 LoginHour:integer;                   { Hour of day when caller logged in }
 StormMinX:byte;                      { West boundary of active wasteland storm }
 StormMinY:byte;                      { North boundary of active wasteland storm }
 UnlimitedSupply:boolean;             { True if Supply Room stock is unlimited }
 f_r54:file of TRec54;            { File of TRec54 records }
 r_r54:TRec54;                    { R54 record buffer }
 f_r57:file of TRec57;            { File of TRec57 records }
 r_r57:TRec57;                    { R57 record buffer }
 SysopOverride:boolean;               { True when sysop local override is active }
 EnemyRangedDry:boolean;              { True when enemy ranged ammo is spent }
 PlayerRangedDry:boolean;             { True when player ranged ammo is spent }
 AnsiTermActive:boolean;              { True if Overkill ANSIterm mode is active }
 DebugTraceOn:boolean;                { True when TESTLOCK.UP debug trace is on }
 CurWeatherType:byte;                 { Current wasteland weather condition }
 ThumperTargetX:byte;                 { Active Thumper X coordinate }
 ThumperTargetY:byte;                 { Active Thumper Y coordinate }
 ThumperTargetZ:byte;                 { Active Thumper map level }
 ReservedWord1:integer;           { Reserved word1 }
 ReservedWord2:integer;           { Reserved word2 }
 ReservedWord3:integer;           { Reserved word3 }
 wpns:array[1..29] of TWpn;           { Loaded Nukem/weapon state table }
 TempByte1:byte;                  { Temporary byte1 }
 TempByte2:byte;                  { Temporary byte2 }
 TempByte3:byte;                  { Temporary byte3 }
 TempByte4:byte;                  { Temporary byte4 }
 TempInt1:integer;                { Temporary int1 }
 TempInt2:integer;                { Temporary int2 }
 TempInt3:integer;                { Temporary int3 }
 SessionKills:integer;                { Total kills scored during this session }
 PackedDosTime:integer;               { DOS-packed timestamp of last clock sync }
 today:TDateInfo;                     { Current date/time strings and fields }
 year:word;                           { Current system year }
 month:word;                          { Current system month (1..12) }
 day:word;                            { Current system day of month (1..31) }
 dow:word;                            { Current day of week (0=Sun..6=Sat) }
 MaxDailyMinutes:integer;             { Daily cumulative time limit per recruit }
 IgnoreCarrier:boolean;               { True to skip carrier-drop halt check }
 WorkTextFile:text;                   { Shared scratch text file handle }
 AnsiOutFile:text;                    { Output text handle for ANSI bulletins }
 OpponentSubjName:Str20;              { Subject-form name of current opponent }
 fill5F51:byte;                   { Preserve data segment spacing }
 fill5F52:array[1..26] of byte;   { Preserve data segment spacing }
 r26:array[1..100] of TRec26;     { R26 }
 f_player:file of TPlayer;            { Master player database (USERS.DAT) }
 player:TPlayer;                      { Active logged-in player record }
 player2:TPlayer;                     { Opponent or target player record }
 SysopName:Str20;                     { Sysop name from OOCONFIG.DAT }
 CurPlayerRec:byte;                   { Record index of logged-in recruit }
 OpponentRecNum:byte;                 { Record index of current opponent }
 UseFossilDriver:boolean;             { True to use FOSSIL instead of ASYNC }
 CurHandle:Str20;                     { Logged-in recruit handle (uppercase) }
 unused6CAA:string;               { Unused6caa }
implementation
begin
 PauseOnInput:=false;
 AfbMapFile:='';
 MaxPlayers:=0;
 BackspaceCount:=0;
 BaseBinFile:='';
 BaseItemCount:=0;
 BaseLogFile:='';
 ModemBaudRate:=0;
 CurBaseIdx:=0;
 TermLineFlags[5]:=0;
 TermLineFlags[6]:=0;
 TermLineFlags[7]:=0;
 QueuedInput:='';
 MissileTick:=0;
 AnsiEnabled:=false;
 ReservedInt1:=0;
 ComplexX:=0;
 ComplexY:=0;
 ConfigFileName:='OOCONFIG.DAT';
 VocDrvSize:=0;
 HostCpuType:=0;
 TermCursorRow:=0;
 VocBufSize:=0;
 CurJulianDay:=0;
 TimeAllowedMin:=0;
 SoundFxLoaded:=false;
 AbortKeyChar:=#0;
 OpponentObjName:='';
 IsMonsterFight:=false;
 CurAnsiColor:=3;
 LeavingComplex:=false;
 ShowStatusBar:=true;
 TotalBases:=0;
 TotalItems:=0;
 TotalPlayers:=1;
 TotalWeapons:=0;
 LineInputBuf:='';
 LineInputBuf:='';
 InLineInput:=false;
 InterBbsMode:=false;
 ItemsAllocated:=false;
 LocalMode:=false;
 GameOverFlag:=false;
 MapAllocated:=false;
 MonsterActivity:=0;
 CurMonsterIdx:=0;
 OpponentFled:=false;
 MultitaskerType:=0;
 IsNewPlayer:=false;
 TotalEmails:=0;
 FrontierCount:=0;
 TotalInformRecs:=0;
 TotalCommMsgs:=0;
 NodeLockedOk:=false;
 OpponentRecNum:=0;
 PrisonExitX:=0;
 PrisonExitY:=0;
 BbsUserName:='';
 CurMsgIndex:=0;
 NeedRedrawMap:=true;
 HelpRequested:=false;
 CombatEnded:=false;
 PronounHeCap:='';
 PronounHe:='';
 PronounHisCap:='';
 PronounHis:='';
 PronounHim:='';
 SoundFxEnabled:=false;
 GameInitialized:=false;
 LoginJulianDay:=0;
 LoginMinute:=0;
 LoginHour:=0;
 StormMinX:=0;
 StormMinY:=0;
 UnlimitedSupply:=true;
 SysopOverride:=false;
 EnemyRangedDry:=false;
 PlayerRangedDry:=false;
 AnsiTermActive:=false;
 DebugTraceOn:=false;
 SessionKills:=0;
 IgnoreCarrier:=false;
 OpponentSubjName:='';
 CurPlayerRec:=0;
 CurHandle:='';
 player.f0:='';
 player.f21:='';
 player.f67:=900;
 BbsSystemName:='';
 RegCodeStr:='';
 SysopName:='';
 AnsiScorePath:='';
 AsciiScorePath:='';
 BulletinHeader:='';
 MultiNodeLock:=false;
 UseFossilDriver:=false;
 CombatSpeedDelay:=0;
 ComplexName:='';
 WorldMapFile:='';
 MaxTimePerCall:=0;
 MinBaudRate:=0;
 MaxCallsPerDay:=0;
 SysopPageStartHr:=0;
 SysopPageStartMin:=0;
 SysopPageEndHr:=0;
 SysopPageEndMin:=0;
 MaxRangedWpnId:=0;
 InactiveDaysMax:=0;
 HydriteThreatMax:=0;
 MaxFrontierLines:=0;
 MaxBasesPerUser:=0;
 MaxBarTurns:=0;
 HungerThreshold:=0;
 StartLevel:=0;
 StartCrystals:=0;
 GuardStartWpn2:=0;
 GuardStartWpn1:=0;
 GuardStartArmor:=0;
 DataPath:='';
 TextFilePath:='';
 MinBasesForRaid:=0;
 MaxDailyMinutes:=0;
end.
