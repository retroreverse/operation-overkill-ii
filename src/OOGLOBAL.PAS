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
 TRank=record name:Str20; score:longint; rank:byte; end;
 Tarray_1_100_of_TRank=array[1..100] of TRank;
 Str150=string[150];
 TBest=record name:Str20; days:integer; score:longint; end;
 Tarray_1_10_of_TBest=array[1..10] of TBest;
 Str3=string[3];
 Str10=string[10];
 Str40=string[40];
 Tarray_1_20_of_byte=array[1..20] of byte;
 Str30=string[30];
 TDateInfo=record date:Str10; hour:word; min:word; sec:word; sec100:word; x19:array[1..3] of byte; longdate:Str40; 
  time:Str10; end;
 WordRec=record lo:byte; hi:byte; end;
 TPos=record x:byte; y:byte; z:byte; end;
 TRec33=record p1:TPos; p2:TPos; p3:TPos; p4:TPos; f12:byte; f13:byte; f14:byte; f15:word; f17:integer; f19:integer; 
  f21:byte; f22:byte; f23:byte; f24:byte; f25:byte; f26:integer; f28:Tarray_1_5_of_byte; end;
 TClock=record b:byte; h:word; m:word; s:word; s100:word; end;
 TProjSlot=record on:boolean; n:byte; end;
 TClockStr=record date:Str10; hour:word; min:word; sec:word; sec100:word; end;
 TPair=record a:integer; b:integer; end;
 TVocHdr=record sig:Tarray_1_20_of_byte; dataofs:word; end;
 TScan=record grid:array[-1..1] of array[-1..1] of byte; f9:byte; f10:integer; f12:array[1..3] of byte; f15:array[1..2] 
  of integer; f19:byte; f20:byte; f21:array[1..2] of byte; f23:array[1..2] of byte; f25:byte; end;
 TAfbP=record f0:byte; f1:byte; f2:byte; end;
 TInvent=record f0:Str20; f21:longint; f25:byte; f26:byte; f27:byte; f28:longint; f32:longint; f36:integer; f38:boolean;
   end;
 TArmour=record f0:char; f1:longint; f5:byte; f6:byte; f7:byte; f8:byte; f9:integer; f11:integer; end;
 TBase=record f0:Str20; f21:byte; f22:byte; f23:byte; f24:integer; f26:byte; f27:integer; f29:Str2; f32:Str20; 
  f53:boolean; f54:byte; end;
 TRec43=record f0:byte; f1:byte; f2:array[1..9] of byte; f11:array[1..5] of integer; f21:array[1..11] of array[1..2] of 
  byte; end;
 TDesc=record f0:byte; f1:byte; f2:byte; f3:array[1..80] of byte; f83:byte; f84:array[1..80] of byte; end;
 TMail=record f0:Str20; f21:Str20; f42:Str20; f63:Str40; f104:byte; f105:byte; f106:integer; 
  f108:Tarray_1_20_of_string_80_; end;
 TRec1022=record f0:longint; f4:Str20; f25:longint; f29:Str20; f50:byte; f51:Str20; f72:integer; f74:Str20; f95:byte; 
  f96:Str20; f117:byte; f118:Str20; f139:integer; f141:Str20; f162:longint; f166:Str20; f187:longint; f191:Str20; 
  f212:array[1..10] of Str80; end;
 TFront=record f0:char; f1:Str80; end;
 TInfo=record f0:Str40; f41:Str20; f62:Str20; f83:char; f84:Str40; end;
 TRec631=record f0:Str20; f21:boolean; f22:byte; f23:byte; f24:array[1..1] of integer; f26:integer; f28:array[1..3] of 
  integer; f34:array[1..3] of integer; f40:array[1..2] of integer; f44:byte; f45:Tarray_1_4_of_byte; f49:byte; 
  x50:array[1..7] of byte; f57:byte; x58:array[1..1] of byte; f59:boolean; f60:byte; f61:byte; f62:byte; 
  f63:array[1..4] of string[70]; f347:array[1..4] of string[70]; end;
 TMsgF=record f0:Str40; f41:Str20; f62:byte; f63:Str20; f84:byte; f85:Tarray_1_20_of_string_80_; end;
 TWpn=record f0:byte; f1:byte; f2:byte; f3:byte; dmg:array[1..3] of integer; end;
 TRec65=record f0:boolean; f1:boolean; f2:boolean; f3:Str20; f24:Str40; end;
 TRec24=record f0:Str20; f21:char; f22:integer; end;
 TRec54=record f0:array[1..15] of byte; f15:array[1..32] of byte; f47:array[1..2] of byte; f49:Tarray_1_5_of_byte; end;
 TRec57=record f0:Str20; f21:Str20; f42:Str10; f53:longint; end;
 TPlayer=record f0:Str20; f21:Str30; f52:Str10; f63:boolean; f64:boolean; f65:boolean; f66:boolean; f67:integer; 
  f69:byte; f70:byte; f71:array[1..1] of integer; f73:integer; f75:integer; f77:longint; f81:longint; f85:byte; 
  f86:byte; f87:array[1..1] of integer; f89:integer; f91:integer; f93:Str20; f114:byte; f115:byte; f116:byte; f117:byte;
   f118:array[1..1] of byte; f119:byte; f120:array[1..1] of byte; f121:byte; f122:array[1..1] of integer; f124:integer; 
  f126:array[1..1] of integer; f128:integer; f130:byte; f131:byte; f132:array[1..1] of integer; f134:integer; 
  f136:integer; f138:array[1..1] of integer; f140:integer; f142:integer; f144:array[1..1] of integer; f146:integer; 
  f148:byte; f149:array[1..12] of byte; f161:array[1..12] of byte; f173:integer; f175:byte; f176:byte; f177:longint; 
  f181:longint; f185:array[1..9] of byte; projs:array[1..11] of TProjSlot; f216:integer; f218:Str80; f299:boolean; 
  f300:boolean; f301:integer; f303:integer; f305:integer; end;
 TSfx=record f0:string[8]; f9:longint; f13:longint; x17:array[1..1] of byte; end;
 TRec26=record f0:Str20; f21:byte; f22:byte; f23:byte; f24:byte; f25:boolean; end;
 TRec27=record x0:array[1..27] of byte; end;
const
 blanks:Str80='                                                                              ';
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
 racenames:array[0..4] of string[11]=('New User','Savian','Xynthian','Zilenian','Dygamorian');
 handnames:array[0..26] of Str20=('ú','Steel Chain','Salanger','Natase','TransAxe','Electric Sword','Tevix-Bahn',
  'Xendrix','Trilasm','Exavator','Raxhaven','SanPlizer','Devastator','Z-Tempest','Herculean','Trignet','Extinguisher',
  'Shovel','Nail Gun','Jack Knife','Metal Shears','Wall Hook','Hoist','Propeller','Pickaxe','Sledge Hammer',
  'Hydra-Jack');
 ammonames:array[0..5] of Str20=('ú','ZZETs','Power Pack','Cirze Supply','Infinex','Firenet');
 itemnames:array[0..45] of Str20=('ú','Rations','Hemp Rope','Silencer','Transmitter','Summoner','MedPack','Thumpers',
  'Galacticom','Gasmask','Duroplast','Aerial Scan','VacPack','Telegrasp','Red Key','Blue Key','Green Key','Techkit',
  'Rusted Wire','Clay Package','Alarm Clock','Broken Keypad','Code Key','Alien Device','Trikorder','Remote Control',
  'Human Skull','Floppy Disk','Alien Skull','Hydrite Egg','Lazer Key','Landmine','Zimmer','Re-Bar Scrap','Door Hinge',
  'Broken Wrench','Steel Coupling','Pipe Fitting','Rotted Cabling','Pipe Die','Chrome Pipe','Gate Valve','Butane Tank',
  'Drill Bit','I-Bar Clamp','Copper Tubing');
 suitnames:array[0..3] of Str20=('ú','Environmental Suit','Combat Suit','Anti-G Suit');
 armournames:array[0..12] of Str20=('ú','Leather','HeXonium','Laser Vest','Shezvarin','Reflecto','Mudrane Sheathing',
  'Breonesin Sheeting','Barbed Wire','Asbestos Pads','Cuprid Vest','Sheet Metal','PolyCarbon');
 projnames:array[0..11] of string[12]=('None','Project #1','Project #2','Project #3','Project #4','Project #5',
  'Project #6','Project #7','Project #8','Project #9','Project #10','Project #11');
 colornames:array[1..11] of string[12]=('Transparent','Ivory','Gray','Brown','Silver','Purple','Amber','Crimson',
  'Sapphire','Black','Gold');
 cannonnames:array[0..4] of Str20=('None','Plasma Cannon','Spore Sprayer','Gamma-Radix Cannon','Zaxtron Accelerator');
 diseasenames:array[0..10] of string[14]=('None','Pneumonia','Malaria','Yellow Fever','Hydrocism','Staph','Rabies',
  'Polio','Black Plague','Delyria','Poison');
 bankfn:string[12]='BANK.OO';
 basesfn:string[12]='BASES.OO';
 controlfn:string[12]='CONTROL.OO';
 emailfn:string[12]='EMAIL.OO';
 famefn:string[12]='FAME.DAT';
 frontierfn:string[12]='FRONTIER.OO';
 informfn:string[12]='INFORM.OO';
 itemsfn:string[12]='ITEMS.OO';
 messagesfn:string[12]='MESSAGES.OO';
 monstersfn:string[12]='MONSTERS.DAT';
 nukemfn:string[12]='NUKEM.OO';
 overkillfn:string[12]='OVERKILL.OO';
 prisonfn:string[12]='PRISON.OO';
 quotesfn:string[12]='QUOTES.DAT';
 shipfn:string[12]='SHIP.OO';
 squadronfn:string[12]='SQUADRON.OO';
 supplyfn:string[12]='SUPPLY.OO';
 userfn:string[12]='USERFILE.OO';
var
 SavedExitProc:pointer;               { Previous Turbo Pascal ExitProc chain }
 PauseOnInput:boolean;                { Pause screen scrolling on key input }
 f_afbp:file of TAfbP;
 r_afbp:TAfbP;
 AfbMapFile:string[12];               { Current Air Force Base map filename }
 ActiveEvents:array[1..10] of byte;   { Active daily random event flags }
 MaxPlayers:byte;                     { Maximum player slots allowed }
 f_inv:file of TInvent;
 r_inv:TInvent;
 BaseItemCount:integer;               { Item count stored in current base }
 BaseBinFile:Str80;                   { Active base storage bin filename }
 BaseLogFile:Str80;                   { Active base activity log filename }
 f_arm:file of TArmour;
 f_base:file of TBase;
 r_base:TBase;
 bases:array[1..40] of TBase;
 ModemBaudRate:word;                  { Caller connect baud rate }
 AidedPlayers:array[1..9] of byte;    { Recruits already aided this session }
 LastBaseIdx:byte;                    { Last visited base record index }
 SoundIrq:byte;                       { Sound Blaster IRQ line }
 SoundBasePort:integer;               { Sound Blaster base I/O address }
 CurBaseIdx:byte;                     { Current base record index }
 f_any:file;
 BackspaceCount:integer;              { Consecutive backspaces in line input }
 BulletinHeader:string;               { Custom header line for Top 10 bulletins }
 TermLineFlags:array[5..8] of byte;   { Dirty-line flags for ANSIterm redraw }
 fill2612:array[1..18] of byte;
 QueuedInput:Str80;                   { Buffered type-ahead input string }
 MissileTick:byte;                    { Missile launch animation frame counter }
 AnsiEnabled:boolean;                 { True if caller has ANSI color enabled }
 CombatSpeedDelay:integer;            { Action combat timing factor }
 ReservedInt1:integer;
 ComplexX:byte;                       { Complex X coordinate on Map 1 }
 ComplexY:byte;                       { Complex Y coordinate on Map 1 }
 f_r43:file of TRec43;
 r_r43:TRec43;
 ComplexName:Str20;                   { Sysop-configured Complex name }
 ConfigFileName:Str80;                { Active configuration file (OOCONFIG.DAT) }
 VocDrvSize:longint;                  { Size of loaded CT-VOICE driver image }
 HostCpuType:byte;                    { Detected host CPU class }
 TermCursorRow:byte;                  { Current ANSIterm output row }
 VocBufSize:longint;                  { Allocated VOC playback buffer size }
 CurJulianDay:integer;                { Current Julian day count since 1993 }
 f_desc:file of TDesc;
 r_desc:TDesc;
 TimeAllowedMin:integer;              { Total session minutes allowed caller }
 SoundFxLoaded:boolean;               { True when SOUND.FX is open and active }
 AbortKeyChar:char;                   { Key pressed to abort scrolling output }
 f_mail:file of TMail;
 r_mail:TMail;
 SysopPageEndHr:byte;                 { End hour for sysop paging window }
 SysopPageEndMin:byte;                { End minute for sysop paging window }
 OpponentObjName:Str20;               { Object-form name of current opponent }
 IsMonsterFight:boolean;              { True during monster (vs. PvP) combat }
 f_r1022:file of TRec1022;
 r_r1022:TRec1022;
 CurAnsiColor:byte;                   { Last ANSI foreground color sent }
 MaxFrontierLines:integer;            { Max lines retained in Frontier log }
 f_front:file of TFront;
 r_front:TFront;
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
 f_info:file of TInfo;
 r_info:TInfo;
 LineInputBuf:string[100];            { Current line-editor input buffer }
 InLineInput:boolean;                 { True while reading a line of input }
 InterBbsMode:boolean;                { True when InterBBS mode is active }
 armptr:array[1..400] of ^TArmour;
 f_items:file of TArmour;
 ItemsAllocated:boolean;              { True once item pointer table is allocated }
 r_arm:TArmour;
 MaxRangedWpnId:byte;                 { Highest ranged weapon ID allowed }
 VisitedPlayers:array[1..5] of Str20;  { Handles already encountered this call }
 LocalMode:boolean;                   { True when running locally (no modem) }
 GameOverFlag:boolean;                { True when session should terminate }
 r_r631:TRec631;
 f_r631:file of TRec631;
 WorldMapFile:string[12];             { Active wasteland map filename }
 MapAllocated:boolean;                { True once 25x30 map grid is allocated }
 map:array[1..25] of array[1..30] of ^char;
 MonsterCntLvl1:array[1..1] of byte;  { Monster count on map level 1 }
 MonsterCntLvl2:byte;                 { Monster count on map level 2 }
 MonsterCntLvl3:byte;                 { Monster count on map level 3 }
 MonsterCntLvl4:byte;                 { Monster count on map level 4 }
 MonsterCntLvl5:byte;                 { Monster count on map level 5 }
 MonsterCntShip:byte;                 { Monster count aboard transport ship }
 MaxBasesPerUser:byte;                { Maximum bases a single recruit may own }
 f_msgf:file of TMsgF;
 r_msgf:TMsgF;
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
 r_wpn:TWpn;
 f_wpn:file of TWpn;
 r_r65:TRec65;
 f_r65:file of TRec65;
 HydriteThreatMax:byte;               { Threshold for Hydrite ship alerts }
 DataPath:Str80;                      { Path to game data files }
 BanListPath:Str80;                   { Path to BANNED.DAT }
 NewsPath:Str80;                      { Path to NEWS.ASC }
 TextFilePath:Str80;                  { Path to game .ASC/.ANS display files }
 AnsiScorePath:Str80;                 { Output directory for ANSI bulletins }
 AsciiScorePath:Str80;                { Output directory for ASCII bulletins }
 MaxCallsPerDay:byte;                 { Maximum calls per recruit per day }
 f_r24:file of TRec24;
 r_r24:TRec24;
 PrisonExitX:byte;                    { Wasteland X coord outside Hydrite Prison }
 PrisonExitY:byte;                    { Wasteland Y coord outside Hydrite Prison }
 f_str:file of Str80;
 r_str:Str80;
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
 f_r33:file of TRec33;
 r_r33:TRec33;
 SoundFxEnabled:boolean;              { True if Sound Blaster FX are enabled }
 fill5A1E:Tarray_1_4_of_byte;
 GameInitialized:boolean;             { True after startup data files are loaded }
 fill5A23:byte;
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
 f_r54:file of TRec54;
 r_r54:TRec54;
 f_r57:file of TRec57;
 r_r57:TRec57;
 SysopOverride:boolean;               { True when sysop local override is active }
 EnemyRangedDry:boolean;              { True when enemy ranged ammo is spent }
 PlayerRangedDry:boolean;             { True when player ranged ammo is spent }
 AnsiTermActive:boolean;              { True if Overkill ANSIterm mode is active }
 DebugTraceOn:boolean;                { True when TESTLOCK.UP debug trace is on }
 CurWeatherType:byte;                 { Current wasteland weather condition }
 ThumperTargetX:byte;                 { Active Thumper X coordinate }
 ThumperTargetY:byte;                 { Active Thumper Y coordinate }
 ThumperTargetZ:byte;                 { Active Thumper map level }
 ReservedWord1:integer;
 ReservedWord2:integer;
 ReservedWord3:integer;
 wpns:array[1..29] of TWpn;           { Loaded Nukem/weapon state table }
 TempByte1:byte;
 TempByte2:byte;
 TempByte3:byte;
 TempByte4:byte;
 TempInt1:integer;
 TempInt2:integer;
 TempInt3:integer;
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
 fill5F51:byte;
 fill5F52:array[1..26] of byte;
 r26:array[1..100] of TRec26;
 f_player:file of TPlayer;            { Master player database (USERS.DAT) }
 player:TPlayer;                      { Active logged-in player record }
 player2:TPlayer;                     { Opponent or target player record }
 SysopName:Str20;                     { Sysop name from OOCONFIG.DAT }
 CurPlayerRec:byte;                   { Record index of logged-in recruit }
 OpponentRecNum:byte;                 { Record index of current opponent }
 UseFossilDriver:boolean;             { True to use FOSSIL instead of ASYNC }
 CurHandle:Str20;                     { Logged-in recruit handle (uppercase) }
 unused6CAA:string;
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
