{ =========================================================================== }
{  OOINIT.PAS                                                                 }
{  Session startup, configuration loader, and node locking                    }
{ =========================================================================== }
unit OOINIT;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure InitEnvironment;
procedure VerifyDataFiles;
procedure LoadAllDataFiles;
procedure InitGameSession(var Flag:boolean);
procedure VerifyMaintDate;
function CpuType:word;
procedure LoadConfig;
procedure LockNodeFile;
procedure ReadBbsInfo;
procedure LoadShipData;
procedure LoadControlData;
implementation
uses OOLIB,OODISP,OODATE,OOIO,OOCOMM;
procedure InitSessionFlags; forward;
procedure ParseDropLine(TextStr:string; var Num:byte; var Idx:byte); forward;
function StripConfigComment(TextStr:Str80):Str80; forward;
function ParseByte(TextStr:Str80; var Num:byte):boolean; forward;
function ParseInt(TextStr:Str80; var Num:integer):boolean; forward;
function ParseWord(TextStr:Str80; var Amt:longint):boolean; forward;
function DetectDesqView:boolean; forward;
function DetectOS2:boolean; forward;
procedure LoadItems; forward;
procedure LoadBases; forward;
procedure LoadMonsters; forward;
procedure LoadPlayerIndex; forward;
procedure LoadMessages; forward;
procedure LoadWeapons; forward;
procedure LoadOverkillData; forward;
procedure CopyBinaryFile(TextStr:string; NameStr:string); forward;
procedure CheckMapFiles; forward;
function IsBannedName(TextStr:Str20; Num:byte):boolean; forward;
function HandleInUse(TextStr:Str20):boolean; forward;
procedure PromptNewHandle(TextStr:Str20; var Found:boolean); forward;
function VerifyAccessCode(TextStr:Str20):boolean; forward;
{ InitSessionFlags - Initialize session flags }
procedure InitSessionFlags;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 for I:=1 to 10 do ActiveEvents[I]:=2;
 for I:=9 to 25 do TermLineFlags[I]:=0;
 I:=101;
 Found:=false;
 repeat
  dec(I);
  if length(r26[I].f0)>0 then begin
   TotalPlayers:=I;
   Found:=true;
  end;
 until (I=1) or Found;
 if not Found then TotalPlayers:=1;
 I:=41;
 Found:=false;
 repeat
  dec(I);
  if length(bases[I].f0)>0 then begin
   TotalBases:=I;
   Found:=true;
  end;
 until (I=1) or Found;
 if not Found then TotalBases:=0;
 if TotalPlayers>MaxPlayers then halt(41);
 FindEmptyItemSlot;
 MonsterActivity:=RandByte(5);
end;
{ ParseDropLine - Parse drop line }
procedure ParseDropLine(TextStr:string; var Num:byte; var Idx:byte);
var fill100:byte;                 { Preserve data segment spacing }
 Found:boolean;                   { Indicates a matching entry }
 Line:Str80;                      { Current line of text }
begin
 Num:=70;
 Idx:=70;
 Found:=true;
 Line:=TextStr;
 if pos(':',Line)>0 then begin
  delete(Line,pos(':',Line),length(Line)-pos(':',Line)+1);
  Num:=StrToInt(Line);
  if (Num=0) and (length(Line)>0) then Found:=false;
  if Found then begin
   Line:=TextStr;
   delete(Line,1,pos(':',Line));
   if pos(':',Line)>0 then Found:=false
   else begin
    Idx:=StrToInt(Line);
    if Idx>60 then Found:=false;
   end;
  end;
 end
 else Found:=false;
 if not Found then begin
  Num:=99;
  Idx:=99;
 end;
end;
{ StripConfigComment - Strip config comment }
function StripConfigComment(TextStr:Str80):Str80;
var Line:string;                  { Current line of text }
begin
 Line:=TextStr;
 Line:=TrimStr(Line);
 if Line[1]='|' then Line:='NOPE'
 else begin
  if pos('|',Line)>0 then delete(Line,pos('|',Line),length(Line)-pos('|',Line)+1);
  Line:=TrimStr(Line);
  if length(Line)<1 then Line:='NOPE';
 end;
 StripConfigComment:=Line;
end;
{ ParseByte - Parse byte }
function ParseByte(TextStr:Str80; var Num:byte):boolean;
var I:integer;
begin
 val(TextStr,Num,I);
 if I<>0 then ParseByte:=false
 else ParseByte:=true;
end;
{ ParseInt - Parse integer }
function ParseInt(TextStr:Str80; var Num:integer):boolean;
var I:integer;
begin
 val(TextStr,Num,I);
 if I<>0 then ParseInt:=false
 else ParseInt:=true;
end;
{ ParseWord - Parse word }
function ParseWord(TextStr:Str80; var Amt:longint):boolean;
var I:integer;
begin
 val(TextStr,Amt,I);
 if I<>0 then ParseWord:=false
 else ParseWord:=true;
end;
{ LoadConfig - Load config }
procedure LoadConfig;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
 Line:Str80;                      { Current line of text }
begin
 if FileExistsDisp('TESTLOCK.UP') then DebugTraceOn:=true
 else DebugTraceOn:=false;
 if not FileExistsDisp(ConfigFileName) then halt(50);
 assign(WorkTextFile,ConfigFileName);
 reset(WorkTextFile);
 I:=0;
 while not eof(WorkTextFile) do begin
  inc(I);
  Found:=false;
  while not eof(WorkTextFile) and not Found do begin
   readln(WorkTextFile,Line);
   Line:=StripConfigComment(Line);
   if Line<>'NOPE' then Found:=true;
  end;
  if I<=37 then begin
   Line:=UpStr(Line);
   case I of
    1: BbsSystemName:=Line;
    2: RegCodeStr:=Line;
    3: SysopName:=Line;
    4: begin
    end;
    5: begin
    end;
    6: AnsiScorePath:=Line;
    7: AsciiScorePath:=Line;
    8: BulletinHeader:=Line;
    9: if Line[1]='Y' then MultiNodeLock:=true;
    10: begin
     if Line[1]='D' then directvideo:=true
     else directvideo:=false;
    end;
    11: if Line[1]='F' then UseFossilDriver:=true;
    12: begin
     if not ParseInt(Line,CombatSpeedDelay) then halt(54)
     else if HostCpuType=4 then CombatSpeedDelay:=CombatSpeedDelay*2;
    end;
    13: ComplexName:=Line;
    14: WorldMapFile:=Line;
    15: if not ParseInt(Line,MaxTimePerCall) then halt(55);
    16: if not ParseByte(Line,MaxCallsPerDay) then halt(56);
    17: if not ParseInt(Line,MinBaudRate) then halt(72);
    18: begin
     ParseDropLine(Line,SysopPageStartHr,SysopPageStartMin);
     if (SysopPageStartHr=99) and (SysopPageStartMin=99) then halt(58);
    end;
    19: begin
     ParseDropLine(Line,SysopPageEndHr,SysopPageEndMin);
     if (SysopPageEndHr=99) and (SysopPageEndMin=99) then halt(59);
    end;
    20: if not ParseByte(Line,MaxRangedWpnId) then halt(60);
    21: if not ParseInt(Line,InactiveDaysMax) then halt(61);
    22: if not ParseByte(Line,HydriteThreatMax) then halt(62);
    23: if not ParseInt(Line,MaxFrontierLines) then halt(63);
    24: if not ParseByte(Line,MaxBasesPerUser) then halt(64);
    25: if not ParseByte(Line,MaxBarTurns) then halt(65);
    26: if not ParseInt(Line,HungerThreshold) then halt(66);
    27: if not ParseByte(Line,StartLevel) then halt(67);
    28: if not ParseWord(Line,StartCrystals) then halt(68);
    29: begin
     case Line[1] of
      'N': GuardStartWpn2:=0;
      'T': begin
       case Line[4] of
        'L': GuardStartWpn2:=8;
        'G': GuardStartWpn2:=15;
        else
         halt(69);
       end;
      end;
      'E': GuardStartWpn2:=9;
      'R': GuardStartWpn2:=10;
      'S': GuardStartWpn2:=11;
      'D': GuardStartWpn2:=12;
      'Z': GuardStartWpn2:=13;
      else
       halt(69);
     end;
    end;
    30: begin
     case Line[1] of
      'N': begin
       case Line[2] of
        'I': GuardStartWpn1:=0;
        'A': GuardStartWpn1:=3;
        else
         halt(70);
       end;
      end;
      'S': begin
       case Line[2] of
        'T': GuardStartWpn1:=1;
        'A': GuardStartWpn1:=2;
        else
         halt(70);
       end;
      end;
      'T': begin
       case Line[2] of
        'R': GuardStartWpn1:=4;
        'E': GuardStartWpn1:=6;
        else
         halt(70);
       end;
      end;
      'E': GuardStartWpn1:=5;
      else
       halt(70);
     end;
    end;
    31: begin
     case Line[1] of
      'N': GuardStartArmor:=0;
      'L': begin
       case Line[2] of
        'E': GuardStartArmor:=1;
        'A': GuardStartArmor:=3;
        else
         halt(71);
       end;
      end;
      'H': GuardStartArmor:=2;
      'S': GuardStartArmor:=4;
      else
       halt(71);
     end;
    end;
    32: DataPath:=Line;
    33: TextFilePath:=Line;
    34: if not ParseByte(Line,MinBasesForRaid) then halt(82);
    35: if not ParseInt(Line,MaxDailyMinutes) then halt(57);
    36: NewsPath:=Line;
    37: BanListPath:=Line;
   end;
  end;
 end;
 close(WorkTextFile);
 if I>37 then halt(51)
 else if I<37 then halt(53);
end;
{ LockNodeFile - Lock node file }
procedure LockNodeFile;
begin
 if not MultiNodeLock then exit;
 if not FileExistsDisp(DataPath+'OONODE.DAT') then begin
  NodeLockedOk:=true;
  assign(WorkTextFile,DataPath+'OONODE.DAT');
  rewrite(WorkTextFile);
  writeln(WorkTextFile,'Locking out other incoming users.');
  close(WorkTextFile);
 end
 else NodeLockedOk:=false;
end;
{ ReadBbsInfo - Read BBS info }
procedure ReadBbsInfo;
var Ch:char;                      { Input character or menu response }
begin
 if not FileExistsDisp(DataPath+'BBSINFO.OO') then halt(21);
 assign(WorkTextFile,DataPath+'BBSINFO.OO');
 reset(WorkTextFile);
 readln(WorkTextFile,BbsUserName);
 readln(WorkTextFile,ComPortNum);
 readln(WorkTextFile,ModemBaudRate);
 readln(WorkTextFile,TimeAllowedMin);
 readln(WorkTextFile,Ch);
 close(WorkTextFile);
 if TimeAllowedMin>MaxTimePerCall then TimeAllowedMin:=MaxTimePerCall;
 if ComPortNum=0 then ModemBaudRate:=0;
 if ModemBaudRate=0 then LocalMode:=true;
 if Ch='Y' then AnsiEnabled:=true
 else AnsiEnabled:=false;
 BbsUserName:=UpStr(BbsUserName);
 BbsUserName:=TrimStr(BbsUserName);
end;
{ DetectDesqView - Detect desq view }
function DetectDesqView:boolean;
var Regs:registers;               { Regs }
begin
 Regs.cx:=17477;
 Regs.cx:=21329;
 Regs.ax:=11009;
 Intr(33,Regs);
 DetectDesqView:=Regs.al<>255;
end;
{ DetectOS2 - Detect os 2 }
function DetectOS2:boolean;
var Regs:registers;               { Regs }
begin
 Regs.ax:=5760;
 Intr(47,Regs);
 DetectOS2:=Regs.al=0;
end;
{ InitEnvironment - Initialize environment }
procedure InitEnvironment;
var I:integer;
 J:integer;
begin
 if DetectDesqView then begin
  MultitaskerType:=1;
  SysopLog('DesqView Environment');
 end
 else if DetectOS2 then begin
  MultitaskerType:=2;
  SysopLog('OS/2 Environment');
 end;
 LoadConfig;
 for J:=1 to 30 do for I:=1 to 25 do getmem(map[I][J],1);
 MapAllocated:=true;
 for J:=1 to 400 do getmem(armptr[J],13);
 ItemsAllocated:=true;
 I:=0;
 if RegCodeStr<>CalcRegChecksum(BbsSystemName,1) then I:=1;
 if I=1 then begin
  MaxPlayers:=10;
  HelpRequested:=false;
 end
 else begin
  HelpRequested:=true;
  MaxPlayers:=100;
 end;
 if MultiNodeLock then LockNodeFile;
 if LocalMode and not GameOverFlag then TimeAllowedMin:=MaxTimePerCall
 else ReadBbsInfo;
 if UseFossilDriver then CommUseFossil
 else CommUseAsync;
 OpenModem;
 if NodeLockedOk then SysopLog('Locking out other node.');
 if not MultiNodeLock then exit;
 if NodeLockedOk then exit;
 SendCRLF;
 ShowFile(0,TextFilePath+'TWONODES.ASC',0,false,22);
 SendCRLF;
 if MapAllocated then
  for J:=1 to 30 do
   for I:=1 to 25 do begin
    freemem(map[I][J],1);
    map[I][J]:=nil;
   end;
 if ItemsAllocated then
  for J:=1 to 400 do begin
   freemem(armptr[J],13);
   armptr[J]:=nil;
  end;
 CloseModem;
 writeln;
 halt(26);
end;
{ LoadShipData - Load ship data }
procedure LoadShipData;
begin
 assign(f_r33,DataPath+shipfn);
 reset(f_r33);
 read(f_r33,r_r33);
 close(f_r33);
end;
{ LoadItems - Load items }
procedure LoadItems;
var I:integer;
begin
 assign(f_items,DataPath+itemsfn);
 reset(f_items);
 for I:=1 to 300 do begin
  seek(f_items,I);
  read(f_items,armptr[I]^);
 end;
 close(f_items);
end;
{ LoadBases - Load bases }
procedure LoadBases;
var I:byte;
begin
 assign(f_base,DataPath+basesfn);
 reset(f_base);
 for I:=1 to 40 do begin
  seek(f_base,I);
  read(f_base,bases[I]);
 end;
 close(f_base);
end;
{ LoadMonsters - Load monsters }
procedure LoadMonsters;
var I:byte;
begin
 assign(f_r631,DataPath+monstersfn);
 reset(f_r631);
 read(f_r631,r_r631);
 for I:=1 to 6 do MonsterCntLvl1[I]:=r_r631.f45[I];
 close(f_r631);
end;
{ LoadPlayerIndex - Load player index }
procedure LoadPlayerIndex;
var I:byte;
begin
 assign(f_player,DataPath+userfn);
 reset(f_player);
 for I:=0 to 100 do begin
  r26[I].f0:='';
  r26[I].f21:=0;
  r26[I].f22:=0;
  r26[I].f23:=0;
  r26[I].f24:=0;
  r26[I].f25:=true;
 end;
 for I:=0 to 100 do begin
  seek(f_player,I);
  read(f_player,player2);
  r26[I].f0:=player2.f0;
  r26[I].f21:=player2.f115;
  r26[I].f22:=player2.f116;
  r26[I].f23:=player2.f114;
  r26[I].f24:=player2.f117;
  if player2.f122[1]>0 then r26[I].f25:=false
  else r26[I].f25:=true;
 end;
end;
{ LoadMessages - Load messages }
procedure LoadMessages;
begin
 assign(f_msgf,DataPath+messagesfn);
 reset(f_msgf);
 TotalCommMsgs:=filesize(f_msgf);
 close(f_msgf);
 assign(f_mail,DataPath+emailfn);
 reset(f_mail);
 TotalEmails:=filesize(f_mail);
 close(f_mail);
 assign(f_info,DataPath+informfn);
 reset(f_info);
 TotalInformRecs:=filesize(f_info);
 close(f_info);
 assign(f_front,DataPath+frontierfn);
 reset(f_front);
 FrontierCount:=filesize(f_front);
 close(f_front);
end;
{ VerifyMaintDate - Verify maintenance date }
procedure VerifyMaintDate;
var I:word;
 J:word;
 K:word;
 Idx:word;                        { Selected entry number }
begin
 GetDate(I,J,K,Idx);
 LoadShipData;
 if r_r33.f25<>K then halt(29);
end;
{ LoadWeapons - Load weapons }
procedure LoadWeapons;
var I:byte;
begin
 assign(f_wpn,DataPath+nukemfn);
 reset(f_wpn);
 for I:=0 to 30 do begin
  seek(f_wpn,I);
  read(f_wpn,r_wpn);
  wpns[I].f0:=r_wpn.f0;
  wpns[I].f1:=r_wpn.f1;
  wpns[I].f2:=r_wpn.f2;
  wpns[I].f3:=r_wpn.f3;
  wpns[I].dmg:=r_wpn.dmg;
  if wpns[I].f0>0 then TotalWeapons:=I;
 end;
 close(f_wpn);
end;
{ LoadControlData - Load control data }
procedure LoadControlData;
begin
 assign(f_r43,DataPath+controlfn);
 reset(f_r43);
 read(f_r43,r_r43);
 close(f_r43);
end;
{ VerifyDataFiles - Verify data files }
procedure VerifyDataFiles;
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
 I:byte;
 fill3:byte;                      { Preserve data segment spacing }
 fill4:array[1..214] of byte;     { Preserve data segment spacing }
 fillDA:byte;                     { Preserve data segment spacing }
 Line:Str80;                      { Current line of text }
begin
 if PathMissing(DataPath+'TEST.FIL') then halt(32);
 if PathMissing(TextFilePath+'TEST.FIL') then halt(34);
 for I:=1 to 16 do begin
  case I of
   1: Line:=DataPath+itemsfn;
   2: Line:=DataPath+messagesfn;
   3: Line:=DataPath+emailfn;
   4: Line:=DataPath+frontierfn;
   5: Line:=DataPath+nukemfn;
   6: Line:=DataPath+overkillfn;
   7: Line:=DataPath+prisonfn;
   8: Line:=DataPath+famefn;
   9: Line:=DataPath+informfn;
   10: Line:=DataPath+squadronfn;
   11: Line:=DataPath+bankfn;
   12: Line:=DataPath+basesfn;
   13: Line:=DataPath+userfn;
   14: Line:=DataPath+supplyfn;
   15: Line:=DataPath+controlfn;
   16: Line:=DataPath+shipfn;
  end;
  if not FileExistsDisp(Line) then begin
   DataPath:=Line;
   halt(24);
  end;
 end;
 if not FileExistsDisp(DataPath+'PRISONS.MAP') then halt(31);
 if not FileExistsDisp(DataPath+'AFBS.MAP') then halt(23);
 if not FileExistsDisp('DESC.DAT') then halt(33);
 if not FileExistsDisp(quotesfn) then halt(35);
 if not FileExistsDisp(DataPath+monstersfn) then halt(36);
 if PathMissing(AnsiScorePath+'TEST.') then halt(80);
 if PathMissing(AsciiScorePath+'TEST.') then halt(81);
 if not FileExistsDisp(DataPath+WorldMapFile) then halt(19);
end;
{ LoadOverkillData - Load Overkill data }
procedure LoadOverkillData;
begin
 assign(f_r65,DataPath+overkillfn);
 reset(f_r65);
 read(f_r65,r_r65);
 close(f_r65);
end;
{ CopyBinaryFile - Copy binary file }
procedure CopyBinaryFile(TextStr:string; NameStr:string);
var BinFile:file;                 { Bin file handle }
 TmpFile:file;
 I:word;
 J:word;
 fill304:array[1..1792] of byte;  { Preserve data segment spacing }
 Line:string;                     { Current line of text }
begin
 assign(BinFile,TextStr);
 reset(BinFile,1);
 assign(TmpFile,NameStr);
 rewrite(TmpFile,1);
 repeat
  blockread(BinFile,Line,2048,I);
  blockwrite(TmpFile,Line,I,J);
 until (I=0) or (J<>I);
 close(BinFile);
 close(TmpFile);
end;
{ CheckMapFiles - Check map files }
procedure CheckMapFiles;
var I:byte;
 Line:string;                     { Current line of text }
begin
 Line:=WorldMapFile;
 I:=0;
 repeat
  inc(I);
  if Line[I]='.' then delete(Line,I,4);
 until I>=length(Line);
 Line:=Line+'.OO';
 if not FileExistsDisp(DataPath+Line) then CopyBinaryFile(DataPath+WorldMapFile,DataPath+Line);
 if not FileExistsDisp(DataPath+'AFBS.OO') then CopyBinaryFile(DataPath+'AFBS.MAP',DataPath+'AFBS.OO');
 AfbMapFile:='AFBS.OO';
 WorldMapFile:=Line;
end;
{ LoadAllDataFiles - Load all data files }
procedure LoadAllDataFiles;
begin
 LoadItems;
 LoadWeapons;
 LoadBases;
 LoadPlayerIndex;
 LoadOverkillData;
 LoadControlData;
 CheckMapFiles;
 SaveMapData(WorldMapFile,3);
 CalcHitChance(13,PrisonExitX,PrisonExitY);
 SaveMapData(WorldMapFile,1);
 CalcHitChance(99,ComplexX,ComplexY);
 LoadMonsters;
 TextColor(3);
 LoadMessages;
 GameInitialized:=true;
end;
{ IsBannedName - Is banned name }
function IsBannedName(TextStr:Str20; Num:byte):boolean;
var fill16:array[1..44] of byte;  { Preserve data segment spacing }
 fill42:byte;                     { Preserve data segment spacing }
 Line:Str20;                      { Current line of text }
 TxtFile:text;                    { Text file handle }
 Buf:Str80;
begin
 if Num=1 then Buf:='BADNAME.DAT'
 else Buf:=BanListPath+'BANNED.DAT';
 if FileExistsDisp(Buf) then begin
  assign(TxtFile,Buf);
  reset(TxtFile);
  while not eof(TxtFile) and (length(TextStr)<>0) do begin
   readln(TxtFile,Line);
   Line:=UpStr(Line);
   if (length(Line)>0) and (pos(Line,TextStr)>0) then
    if Num=1 then begin
     TextStr:='';
     SendCRLF;
     SendLn('INVALID NAME!');
     SendCRLF;
    end
    else begin
     TextStr:='';
     ShowAlert('Your stalworth presence has been denied, soldier.');
    end;
  end;
  close(TxtFile);
 end;
 if length(TextStr)=0 then begin
  IsBannedName:=false;
  SendCRLF;
 end
 else IsBannedName:=true;
end;
{ HandleInUse - Handle in use }
function HandleInUse(TextStr:Str20):boolean;
var I:integer;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 reset(f_player);
 I:=1;
 while (I<=100) and not Found do begin
  seek(f_player,I);
  read(f_player,player2);
  if player2.f0=TextStr then begin
   SendCRLF;
   SendLn('Sorry, but someone already has that handle!');
   SendCRLF;
   Found:=true;
  end
  else I:=I+1;
 end;
 HandleInUse:=not Found;
end;
{ PromptNewHandle - Prompt new handle }
procedure PromptNewHandle(TextStr:Str20; var Found:boolean);
var I:integer;
 Ch:char;                         { Input character or menu response }
 Key:char;                        { Key }
 Finished:boolean;                { Result from HandleInUse }
begin
 I:=1;
 Finished:=false;
 Found:=false;
 reset(f_player);
 repeat
  seek(f_player,I);
  read(f_player,player);
  if player.f21=TextStr then begin
   Found:=true;
   CurPlayerRec:=lo(I);
   CurHandle:=player.f0;
  end
  else inc(I);
 until Found or ((I=100) or (not CommCarrier or GameOverFlag));
 if Found then exit;
 repeat
  Key:=' ';
  if not GameOverFlag then
   repeat
    SendCRLF;
    SendStr(AnsiColor(11));
    TypeSlow('Please enter a handle.  é ');
    SendStr(AnsiColor(15));
    CurHandle:=UpStr(ReadLineCRLF);
    CurHandle:=TrimStr(CurHandle);
    if not IsBannedName(CurHandle,1) then begin
     GameOverFlag:=true;
     CurHandle:='DEAD';
     player.f0:='DEAD';
    end;
    Finished:=HandleInUse(CurHandle);
   until Finished or (GameOverFlag or not CommCarrier);
  if not GameOverFlag then begin
   SendCRLF;
   SendStr(AnsiColor(11));
   TypeSlow('Enter an Access Code.   é ');
   SendStr(AnsiColor(15));
   player.f52:=ReadLineCRLF;
   player.f52:=UpStr(player.f52);
   player.f52:=TrimStr(player.f52);
   if length(player.f52)=0 then begin
    GameOverFlag:=true;
    CurHandle:='DEAD';
    player.f0:='DEAD';
   end;
  end;
  if not GameOverFlag then begin
   SendCRLF;
   SendStr(AnsiColor(11));
   TypeSlow('State your gender (M/F) é ');
   SendStr(AnsiColor(15));
   repeat
    Ch:=upcase(GetKey);
   until (Ch in ['F','M']) or (not CommCarrier or GameOverFlag);
   if Ch='M' then begin
    player.f66:=false;
    SendLn('Male');
   end
   else begin
    player.f66:=true;
    SendLn('Female');
   end;
  end;
  if not GameOverFlag then begin
   SendCRLF;
   SendLn(AnsiColor(15)+'Recruiting Report:');
   SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~~~~');
   SendLn(AnsiColor(11)+'Handle/Alias : '+AnsiColor(3)+CurHandle);
   SendLn(AnsiColor(11)+'Real Name    : '+AnsiColor(3)+BbsUserName);
   SendLn(AnsiColor(11)+'Access Code  : '+AnsiColor(3)+player.f52);
   SendStr(AnsiColor(11)+'Gender       : '+AnsiColor(3));
   if not player.f66 then SendLn('Male')
   else SendLn('Female');
   SendCRLF;
   SendStr(AnsiColor(9));
   TypeSlow('Information valid? (Yes/No/Quit)  é ');
   repeat
    Key:=upcase(GetKey);
   until (Key in ['N','Q','Y']) or (not CommCarrier or GameOverFlag);
   SendLn(Key);
   if Key='Q' then begin
    player.f0:='';
    player.f21:='';
    player.f52:='';
    player.f66:=false;
    GameOverFlag:=true;
    CurHandle:='DEAD';
   end;
  end;
 until (Key='Y') or (not CommCarrier or GameOverFlag);
end;
{ VerifyAccessCode - Verify access code }
function VerifyAccessCode(TextStr:Str20):boolean;
var Found:boolean;                { Indicates a matching entry }
 fill17:byte;                     { Preserve data segment spacing }
 fill18:byte;                     { Preserve data segment spacing }
 Line:Str20;                      { Current line of text }
 I:byte;
begin
 I:=1;
 repeat
  Line:='';
  Found:=false;
  SendCRLF;
  SendStr(AnsiColor(11));
  TypeSlow('Enter your Access Code. é ');
  SendStr(AnsiColor(15));
  ReadPassword(Line,10);
  if Line=player.f52 then Found:=true
  else begin
   Found:=false;
   I:=I+1;
  end;
 until Found or ((I=4) or (not CommCarrier or GameOverFlag));
 if Found then VerifyAccessCode:=true
 else VerifyAccessCode:=false;
end;
{ InitGameSession - Initialize game session }
procedure InitGameSession(var Flag:boolean);
var I:byte;
 Amt:longint;                     { Amount under consideration }
 Ch:char;                         { Input character or menu response }
begin
 SyncSystemClock;
 LoginJulianDay:=CurJulianDay;
 LoginMinute:=today.min;
 LoginHour:=today.hour;
 I:=0;
 TermLineFlags[5]:=0;
 if LocalMode then AnsiEnabled:=true
 else begin
  SendCRLF;
  SendStr(AnsiColor(3)+'Do you have the Overkill Ansiterm installed? (y/N)  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   if SoundFxEnabled then InitSoundFx;
   AnsiTermActive:=true;
  end
  else AnsiTermActive:=false;
 end;
 if not AnsiEnabled then begin
  SendCRLF;
  SendStr('Do you wish to have Ansi color?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then AnsiEnabled:=true;
 end;
 if AnsiTermActive then begin
  SendTermCmd('0');
  SendTermCmd('$P');
 end
 else if AnsiEnabled then ShowFile(1,TextFilePath+'LOGON.ANS',RandByte(10),false,22)
 else ShowFile(1,TextFilePath+'LOGON.ASC',RandByte(10),false,22);
 PausePrompt;
 ClearScreen;
 DrawStatusBar;
 SendStr(AnsiColor(7));
 SendStr(AnsiColor(1));
 for Amt:=1 to 78 do SendStr('Ä');
 SendCRLF;
 SendStr(AnsiColor(13));
 CenterLn('OPERATION : OVERKILL');
 SendStr(AnsiColor(5));
 CenterLn('Version 1.20');
 seek(f_player,0);
 read(f_player,player2);
 if player2.projs[1].on then begin
  SendStr(AnsiColor(9));
  CenterLn('InterBBS Game Setup');
  InterBbsMode:=true;
 end;
 SendCRLF;
 SendStr(AnsiColor(3));
 CenterLn('Copyright (c) 1996-2001 Dustin Nulf');
 SendCRLF;
 CenterLn('Additional Programming:');
 SendCRLF;
 CenterLn('  Michael Montague           Bryan Turner     ');
 SendCRLF;
 SendStr(AnsiColor(7));
 CenterLn(' Overkill World HQ        Pegasus Flight BBS  ');
 CenterLn(' bbs.tarix.dhs.org          (972) 226-2783    ');
 CenterLn('    1:124/3006                1:124/7013      ');
 CenterLn('mikem@tarix.dhs.org      vagabond@darktech.org');
 SendCRLF;
 if HelpRequested then begin
  for Amt:=1 to 32-length(BbsSystemName) shr 1 do SendStr(' ');
  SendStr(AnsiColor(15));
  TypeSlow('Registered to '+BbsSystemName);
  SendCRLF;
 end
 else begin
  for Amt:=1 to 32 do SendStr(' ');
  SendStr(AnsiColor(12));
  TypeSlow('[UNREGISTERED]');
  SendStr(AnsiColor(15));
  SendCRLF;
  SendStr('                ');
  TypeSlow('Please ask your SysOp to register this free software!');
  BbsSystemName:='BBS';
  SendCRLF;
 end;
 SendStr(AnsiColor(1));
 for Amt:=1 to 78 do SendStr('Ä');
 SendCRLF;
 TermLineFlags[5]:=0;
 if LocalMode and (length(BbsUserName)=0) then begin
  SendCRLF;
  SendStr(AnsiColor(11));
  TypeSlow('Enter your real name.   é ');
  SendStr(AnsiColor(15));
  BbsUserName:=UpStr(ReadLineCRLF);
  BbsUserName:=TrimStr(BbsUserName);
 end;
 if not IsBannedName(BbsUserName,2) then begin
  GameOverFlag:=true;
  CurHandle:='DEAD';
  player.f0:='';
 end
 else PromptNewHandle(BbsUserName,Flag);
 if Flag then player.f0:=UpStr(player.f0);
 if not GameOverFlag and Flag then begin
  Amt:=LoginJulianDay-player.f71[1];
  Amt:=Amt*1440;
  Amt:=(LoginHour-player.f73)*60+Amt;
  Amt:=LoginMinute-player.f75+Amt;
  if not SysopOverride and (MinBaudRate>Amt) then begin
   SendCRLF;
   SendStr(AnsiColor(12)+'You haven''t been scheduled for another ');
   Amt:=MinBaudRate-Amt;
   SendStr(AnsiColor(143)+IntToStr(Amt));
   SendStr(AnsiColor(12)+' minute');
   if Amt=1 then SendLn('.')
   else SendLn('s.');
   SendCRLF;
   GameOverFlag:=true;
   CurHandle:='DEAD';
   player.f0:='DEAD';
  end
  else if (player.f70>=MaxCallsPerDay) and not SysopOverride then begin
   SendCRLF;
   SendStr(AnsiColor(12));
   TypeSlow('You have already played your scheduled '+IntToStr(MaxCallsPerDay)+' time(s) per day.');
   SendCRLF;
   GameOverFlag:=true;
   CurHandle:='DEAD';
   player.f0:='DEAD';
  end
  else if player.f301>MaxDailyMinutes then begin
   SendCRLF;
   SendStr(AnsiColor(12));
   TypeSlow('You have already played your allotted '+IntToStr(MaxDailyMinutes)+' minutes per day.');
   SendCRLF;
   GameOverFlag:=true;
   CurHandle:='DEAD';
   player.f0:='DEAD';
  end
  else begin
   if MaxDailyMinutes-player.f301<TimeAllowedMin then TimeAllowedMin:=MaxDailyMinutes-player.f301;
   if VerifyAccessCode(player.f52) then GameOverFlag:=false
   else begin
    SendCRLF;
    SendCRLF;
    SendLn(AnsiColor(12)+'A massive guard waps you across the jaw and throws you out.');
    SendCRLF;
    player.f0:='DEAD';
    CurHandle:='DEAD';
    GameOverFlag:=true;
   end;
  end;
 end;
 Flag:=not Flag;
 InitSessionFlags;
end;
{ CpuType - CPU type }
function CpuType:word; assembler;
{ 1 = 8086, 2 = 80286, 3 = 80386, 4 = 80486 or better }
asm
 mov dx,1
 push sp
 pop ax
 cmp sp,ax
 jne @done
 mov dx,2
 pushf
 pop ax
 or ax,4000h
 push ax
 popf
 pushf
 pop ax
 test ax,4000h
 je @done
 mov dx,3
 db 66h; mov bx,sp         { mov ebx,esp }
 db 66h,83h,0E4h,0FCh      { and esp,-4 }
 db 66h; pushf             { pushfd }
 db 66h; pop ax
 db 66h; mov cx,ax         { ecx = original eflags }
 db 66h; xor ax,0          { xor eax,40000h: flip the AC bit }
 dw 4
 db 66h; push ax
 db 66h; popf
 db 66h; pushf
 db 66h; pop ax
 db 66h; and ax,0
 dw 4
 db 66h; and cx,0
 dw 4
 db 66h; cmp ax,cx
 je @restore
 mov dx,4
@restore:
 db 66h; push cx
 db 66h; popf
 db 66h; mov sp,bx
@done:
 mov ax,dx
end;
end.
