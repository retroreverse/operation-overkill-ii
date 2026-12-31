{ =========================================================================== }
{  OOLIB.PAS                                                                  }
{  Common utility routines, player lookup, and Action Combat                  }
{ =========================================================================== }
unit OOLIB;
{$S+,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
const
 ActionHitZone:array[1..3] of string[5]=('A','B','C'); { Action hit zone }
function RandByte(Num:byte):byte;
function RandInt(Num:integer):integer;
function RandLong(Amt:longint):longint;
function RandWord(Num:word):word;
function IsAdjacent(Num:byte; Idx:byte):boolean;
function CalcDistance(Num:byte; Idx:byte; Mode:byte; PosX:byte):integer;
procedure GetDayIndex(var Num:byte);
function PadStr(TextStr:string; Flag:boolean; Num:integer):string;
function UpStr(TextStr:Str150):Str150;
function IntToStr(Amt:longint):Str10;
function StrToInt(TextStr:string):integer;
function TrimStr(TextStr:Str80):Str80;
procedure CenterLn(TextStr:Str80);
function FileExists(TextStr:Str80):boolean;
procedure DeleteFileIfExists(TextStr:Str80);
function PathMissing(TextStr:Str80):boolean;
procedure ShowFile(Num:byte; TextStr:Str80; Idx:byte; Flag:boolean; Mode:integer);
procedure FindEmptyItemSlot;
function MinutesElapsed(Num:word; Idx:word; Mode:word; PosX:word; PosY:word; Col:word):longint;
function FindPlayerByName(Flag:boolean; TextStr:Str20):boolean;
procedure CheckTimeLeft;
procedure WriteGameLog(Ch:char; TextStr:Str80);
procedure ShowPlayerStats(PlrRec:TPlayer; Num:byte; Flag:boolean);
procedure SelectPlayer(Num:byte; var TextStr:Str20);
procedure SaveMapData(TextStr:Str80; Num:byte);
procedure LoadMapData(TextStr:Str80; Num:byte);
function HasItemType(Num:byte):boolean;
procedure LogBulletin(Ch:char; TextStr:Str40; NameStr:Str20; PathStr:Str20);
procedure RemoveItemSlot(Num:byte);
function CalcRegChecksum(TextStr:Str80; Num:byte):Str80;
procedure LoadPrisoners;
procedure ShowCrystals;
procedure LoadBankAccount(TextStr:Str20; var BankRec:TInvent; var Num:byte);
procedure SaveBankAccount(BankRec:TInvent; Num:byte);
function MaxCarrySlots(Num:integer):byte;
procedure ToggleCombatMode;
procedure ShowPlayerWeapons(PlrRec:TPlayer);
procedure SetGenderPronouns(Flag:boolean);
function CombineSkills(Num:byte; Idx:byte):boolean;
function GetRadiationStage:byte;
function CountActiveBases:byte;
procedure CalcHitChance(Num:byte; var Idx:byte; var Mode:byte);
function RunActionCombat(Flag:boolean):boolean;
procedure DropExcessItems(Num:byte);
procedure UpdatePlayerLevel(Flag:boolean);
function IsPlayerOnline(TextStr:Str20):boolean;
procedure ParseNumList(TextStr:Str80; var SlotList:Tarray_1_20_of_byte);
procedure ShowEquipment(PlrRec:TPlayer; Num:byte; Flag:boolean);
function HasAnySlot(SlotList:Tarray_1_20_of_byte):boolean;
procedure ExportFrontier;
function CalcUpkeepCost(Num:byte):longint;
implementation
uses OODISP,OODATE,OOIO,OOCOMM;
{ RandByte - Rand byte }
function RandByte(Num:byte):byte;
var I:byte;
 J:byte;
begin
 I:=random(Num)+1;
 if Num>1 then
  repeat
   J:=random(Num)+1;
  until J<>I
 else J:=I;
 RandByte:=J;
end;
{ RandInt - Rand integer }
function RandInt(Num:integer):integer;
var I:integer;
 J:integer;
begin
 I:=random(Num)+1;
 if Num>1 then
  repeat
   J:=random(Num)+1;
  until J<>I
 else J:=I;
 RandInt:=J;
end;
{ RandLong - Rand long }
function RandLong(Amt:longint):longint;
var Total:longint;                { Running total }
 Cost:longint;                    { Result from random }
begin
 Total:=random(word(Amt))+1;
 if Amt>1 then
  repeat
   Cost:=random(word(Amt))+1;
  until Cost<>Total
 else Cost:=Total;
 RandLong:=Cost;
end;
{ RandWord - Rand word }
function RandWord(Num:word):word;
var I:integer;
 J:integer;
begin
 I:=random(Num)+1;
 if Num>1 then
  repeat
   J:=random(Num)+1;
  until J<>I
 else J:=I;
 RandWord:=J;
end;
{ IsAdjacent - Is adjacent }
function IsAdjacent(Num:byte; Idx:byte):boolean;
begin
 if (abs(player.f115-Num)<=1) and (abs(player.f116-Idx)<=1) then IsAdjacent:=true
 else IsAdjacent:=false;
end;
{ CalcDistance - Calc distance }
function CalcDistance(Num:byte; Idx:byte; Mode:byte; PosX:byte):integer;
var I:integer;
 J:integer;
begin
 I:=abs(Num-Mode);
 J:=abs(Idx-PosX);
 CalcDistance:=round(sqrt(I*I+J*J));
end;
{ GetDayIndex - Get day index }
procedure GetDayIndex(var Num:byte);
var Line:Str80;                   { Current line of text }
begin
 Line:=copy(today.longdate,1,2);
 Num:=(pos(Line,'Su Mo Tu We Th Fr Sa')-1) div 3;
end;
{ PadStr - Pad string }
function PadStr(TextStr:string; Flag:boolean; Num:integer):string;
var Line:string;                  { Current line of text }
 Buf:string;
 I:byte;
 fill301:byte;                    { Preserve data segment spacing }
 J:byte;
 Done:boolean;                    { Loop termination flag }
begin
 I:=length(TextStr);
 Buf:=TextStr;
 repeat
  J:=pos(#27,Buf);
  Done:=J<>0;
  if Done then begin
   dec(I,9);
   Buf:=copy(Buf,J+1,length(Buf)-J-1);
  end;
 until not Done;
 if I>Num then TextStr:=copy(TextStr,1,Num);
 Line:=copy(blanks,1,Num-I);
 if not Flag then PadStr:=TextStr+Line
 else PadStr:=Line+TextStr;
end;
{ UpStr - Up string }
function UpStr(TextStr:Str150):Str150;
var I:byte;
begin
 for I:=1 to length(TextStr) do TextStr[I]:=upcase(TextStr[I]);
 UpStr:=TextStr;
end;
{ IntToStr - Integer to string }
function IntToStr(Amt:longint):Str10;
var Line:Str10;                   { Current line of text }
begin
 str(Amt,Line);
 IntToStr:=Line;
end;
{ StrToInt - String to integer }
function StrToInt(TextStr:string):integer;
var I:integer;
 J:integer;
begin
 val(TextStr,J,I);
 if I<>0 then StrToInt:=-1
 else StrToInt:=J;
end;
{ TrimStr - Trim string }
function TrimStr(TextStr:Str80):Str80;
var I:integer;
begin
 TrimStr:='';
 I:=0;
 repeat
  inc(I);
 until (length(TextStr)<I) or (TextStr[I]<>' ');
 if length(TextStr)>=I then begin
  delete(TextStr,1,I-1);
  I:=length(TextStr)+1;
  repeat
   dec(I);
  until (I<1) or (TextStr[I]<>' ');
  TrimStr:=copy(TextStr,1,I);
 end;
end;
{ CenterLn - Center line }
procedure CenterLn(TextStr:Str80);
var I:byte;
begin
 for I:=1 to 39-length(TextStr) shr 1 do SendStr(' ');
 SendLn(TextStr);
end;
{ FileExists - File exists }
function FileExists(TextStr:Str80):boolean;
var TxtFile:text;                 { Text file handle }
begin
 assign(TxtFile,TextStr);
 {$I-}reset(TxtFile){$I+};
 if ioresult=0 then begin
  close(TxtFile);
  FileExists:=true;
 end
 else FileExists:=false;
end;
{ DeleteFileIfExists - Delete file if exists }
procedure DeleteFileIfExists(TextStr:Str80);
var BinFile:file;                 { Bin file handle }
begin
 if FileExists(TextStr) then begin
  assign(BinFile,TextStr);
  reset(BinFile,128);
  close(BinFile);
  erase(BinFile);
 end;
end;
{ PathMissing - Path missing }
function PathMissing(TextStr:Str80):boolean;
var TxtFile:text;                 { Text file handle }
 Found:boolean;                   { Indicates a matching entry }
 I:byte;
 J:byte;
 Line:Str80;                      { Current line of text }
begin
 TextStr:=UpStr(TextStr);
 Found:=false;
 Line:=TextStr;
 J:=0;
 I:=0;
 if (Line[2]=':') and (Line[3]<>'\') then Line:='Z:\A\Reall\Y\Ba\DPa\th\ToTe.st';
 while not Found do begin
  I:=pos('\',Line);
  if I>0 then begin
   J:=J+I;
   delete(Line,1,I);
  end
  else Found:=true;
 end;
 if J>0 then begin
  delete(TextStr,J+1,length(TextStr)-J);
  TextStr:=TextStr+'OOPATHT.EST';
  assign(TxtFile,TextStr);
  {$I-}rewrite(TxtFile){$I+};
  {$I-}close(TxtFile){$I+};
  if (ioresult<>0) and (TextStr<>'NONE') then PathMissing:=true
  else begin
   PathMissing:=false;
   {$I-}erase(TxtFile){$I+};
  end;
 end
 else PathMissing:=false;
end;
{ ShowFile - Show file }
procedure ShowFile(Num:byte; TextStr:Str80; Idx:byte; Flag:boolean; Mode:integer);
var I2:byte;
 TmpStr:string;
 Valid:boolean;                   { Valid }
 Done2:boolean;                   { Done2 }
 I3:integer;
 { Pause output until the caller acknowledges the page. }
 procedure PromptMore;
 var Key:char;                    { Result from upcase }
  Row:byte;                       { Row }
 begin
  SendStr(AnsiColor(5)+'(Yes/No/Cont)  é ');
  repeat
   Key:=upcase(GetKey);
  until (Key in [#13,'C','N','Y']) or (GameOverFlag or not CommCarrier);
  if Key=#13 then Key:='Y';
  SendStr(Key);
  for Row:=1 to 18 do begin
   PutChar(#8);
   PutChar(' ');
   PutChar(#8);
  end;
  case Key of
   'Y': begin
    I3:=0;
    TermLineFlags[5]:=0;
   end;
   'N': TermLineFlags[5]:=1;
   'C': Valid:=true;
  end;
  SendStr(AnsiColor(3));
 end;
begin
 if Num=1 then ClearScreen
 else SendCRLF;
 if not FileExists(TextStr) then SysopLog('Missing file '+TextStr+'!')
 else begin
  assign(WorkTextFile,TextStr);
  reset(WorkTextFile);
  I2:=0;
  Valid:=false;
  Done2:=false;
  SendStr(AnsiColor(3));
  if Idx=0 then begin
   I3:=0;
   repeat
    TermLineFlags[5]:=0;
    readln(WorkTextFile,TmpStr);
    inc(I3);
    if not Flag then SendLnAbort(TmpStr)
    else SendLn(TmpStr);
    if (I3=Mode) and ((TermLineFlags[5]=0) and ((TextStr<>'LOGON.ANS') and not Valid)) then PromptMore;
   until eof(WorkTextFile) or ((TermLineFlags[5]<>0) or not CommCarrier);
  end
  else
   repeat
    I3:=0;
    TmpStr:='               ';
    readln(WorkTextFile,TmpStr);
    if TmpStr[1]='{' then begin
     I2:=I2+1;
     if I2=Idx then begin
      I3:=0;
      repeat
       TermLineFlags[5]:=0;
       TmpStr:='                    ';
       readln(WorkTextFile,TmpStr);
       I3:=I3+1;
       if TmpStr[1]<>'{' then begin
        if not Flag then SendLnAbort(TmpStr)
        else SendLn(TmpStr);
        if (TermLineFlags[5]<>0) and Flag then TermLineFlags[5]:=0;
        if (I3=Mode) and ((TermLineFlags[5]=0) and ((pos('.ANS',TextStr)=0) and not Valid)) then PromptMore;
       end;
      until (TmpStr[1]='{') or ((TermLineFlags[5]<>0) or not CommCarrier);
      Done2:=true;
     end;
    end;
   until Done2 or eof(WorkTextFile);
  close(WorkTextFile);
 end;
end;
{ FindEmptyItemSlot - Find empty item slot }
procedure FindEmptyItemSlot;
var I:integer;
 Done:boolean;                    { Loop termination flag }
begin
 if player.f117=2 then I:=401
 else I:=301;
 Done:=false;
 repeat
  dec(I);
  if armptr[I]^.f0<>'0' then begin
   if player.f117=2 then BaseItemCount:=I
   else TotalItems:=I;
   Done:=true;
  end;
 until (I=1) or (((I=300) and (player.f117=2)) or Done);
 if not Done then
  if player.f117=2 then BaseItemCount:=300
  else TotalItems:=0;
end;
{ MinutesElapsed - Minutes elapsed }
function MinutesElapsed(Num:word; Idx:word; Mode:word; PosX:word; PosY:word; Col:word):longint;
begin
 MinutesElapsed:=(Num-PosX)*1440+(Idx-PosY)*60+(Mode-Col);
end;
{ FindPlayerByName - Find player by name }
function FindPlayerByName(Flag:boolean; TextStr:Str20):boolean;
var Done:boolean;                 { Loop termination flag }
 Line:Str20;                      { Current line of text }
 I:byte;
begin
 Done:=false;
 if not Flag then begin
  CurPlayerRec:=0;
  Line:=UpStr(TextStr);
  I:=0;
  repeat
   inc(I);
   if UpStr(r26[I].f0)=Line then begin
    CurPlayerRec:=I;
    Done:=true;
   end;
  until (I=TotalPlayers) or Done;
  FindPlayerByName:=Done;
 end
 else begin
  OpponentRecNum:=0;
  Line:=UpStr(TextStr);
  I:=0;
  repeat
   inc(I);
   if UpStr(r26[I].f0)=Line then begin
    OpponentRecNum:=I;
    Done:=true;
   end;
  until (I=TotalPlayers) or Done;
  FindPlayerByName:=Done;
 end;
end;
{ CheckTimeLeft - Check time left }
procedure CheckTimeLeft;
begin
 if not CommCarrier then exit;
 if GameOverFlag then exit;
 SyncSystemClock;
 DrawStatusBar;
 if TimeAllowedMin<=MinutesElapsed(CurJulianDay,today.hour,today.min,LoginJulianDay,LoginHour,LoginMinute) then begin
  if AnsiTermActive then SendTermCmd('$8');
  SendCRLF;
  SendStr(AnsiColor(2)+'Your watch is beeping...');
  Delay(1500);
  SendCRLF;
  SendCRLF;
  SendStr(AnsiColor(12));
  SendLn('You stare at your watch and quickly turn off the beeping alarm.  A voice');
  SendLn('transmits through the speaker near the top.');
  Delay(800);
  SendCRLF;
  SendStr(AnsiColor(15));
  if AnsiTermActive then SendTermCmd('$C');
  SendLn('"Your time has run out for now, but you will have another chance to');
  SendLn(' visit later..."');
  SendCRLF;
  Delay(800);
  SendLn(AnsiColor(12)+'The scratchy voice fades.');
  PausePrompt;
  GameOverFlag:=true;
 end
 else if player.f122[1]<1 then GameOverFlag:=true;
end;
{ WriteGameLog - Write game log }
procedure WriteGameLog(Ch:char; TextStr:Str80);
var Line:Str80;                   { Current line of text }
 Buf:Str20;
 I:byte;
begin
 BaseLogFile:='BASE'+IntToStr(CurBaseIdx)+'LG.OO';
 if TextStr[1]='$' then begin
  Buf:=BaseLogFile;
  delete(TextStr,1,1);
 end
 else Buf:=frontierfn;
 if FileExists(DataPath+Buf) then begin
  if Buf[1]='B' then begin
   assign(WorkTextFile,DataPath+Buf);
   append(WorkTextFile);
  end
  else begin
   assign(f_front,DataPath+Buf);
   reset(f_front);
  end;
 end
 else begin
  assign(WorkTextFile,DataPath+Buf);
  rewrite(WorkTextFile);
 end;
 GetDateTimeStr;
 if length(today.time)=6 then delete(today.time,4,3)
 else if length(today.time)=7 then delete(today.time,5,3)
 else delete(today.time,6,3);
 case Ch of
  '5': Line:='     '+TextStr;
  '9': Line:='       '+TextStr;
  'A': Line:='²²²±±±°°° '+player.f0+TextStr;
  'L': begin
   Line:=TextStr+' ('+today.time+' - '+today.date+')  ';
   if InterBbsMode then
    if LocalMode then Line:=Line+'Local Player'
    else Line:=Line+IntToStr(ModemBaudRate)+' baud';
  end;
  'N': Line:='þ '+TextStr;
  'O': Line:='þ (End '+today.date+')';
  'S': Line:=TextStr;
  'D': begin
   Line:='';
   for I:=1 to 72 do Line:=Line+'÷';
  end;
  else
   Line:=TextStr;
 end;
 r_front.f0:=Ch;
 r_front.f1:=Line;
 if Buf[1]='B' then begin
  writeln(WorkTextFile,Line);
  close(WorkTextFile);
 end
 else begin
  seek(f_front,FrontierCount);
  inc(FrontierCount);
  write(f_front,r_front);
  close(f_front);
 end;
end;
{ ShowPlayerStats - Show player stats }
procedure ShowPlayerStats(PlrRec:TPlayer; Num:byte; Flag:boolean);
var SlotList:array[1..2] of byte; { Slot list }
 ItemList:array[1..2] of byte;    { Item list }
 RankList:array[1..2] of integer; { Rank list }
 I:byte;
 J:byte;
 Amt:longint;                     { Amount under consideration }
begin
 if not AnsiTermActive then begin
  ClearScreen;
  TermLineFlags[5]:=0;
  I:=length(PlrRec.f0)+14;
  SendStrAbort(AnsiColor(Num));
  for J:=1 to I do SendStrAbort('Ä');
  SendLnAbort('¿');
  SendLnAbort(AnsiColor(11)+'Recruit   '+AnsiColor(3)+'é  '+AnsiColor(12)+PlrRec.f0+AnsiColor(Num)+' ³');
  for J:=1 to I do SendStrAbort('Í');
  SendStrAbort('Ï');
  for J:=77 downto I do SendStrAbort('Í');
  SendCRLF;
  I:=27;
  SendStrAbort(AnsiColor(11)+'Location  '+AnsiColor(3)+'é  '+AnsiColor(15));
  case PlrRec.f114 of
   0: SendStrAbort(PadStr('Complex',false,14));
   1..5: SendStrAbort(PadStr(IntToStr(PlrRec.f115)+','+IntToStr(PlrRec.f116)+','+IntToStr(PlrRec.f114),false,14));
   7,8: SendStrAbort(PadStr('Prison',false,14));
   10: SendStrAbort(PadStr('AFB',false,14));
   else
    SendStrAbort(PadStr('?????',false,14));
  end;
  for J:=1 to 2 do begin
   SlotList[J]:=PlrRec.f118[J];
   ItemList[J]:=PlrRec.f120[J];
   RankList[J]:=PlrRec.f122[J];
  end;
  if IsPlayerOnline('Project #7') then begin
   SlotList[1]:=RandByte(20)+80;
   ItemList[1]:=RandByte(20)+80;
   RankList[1]:=RandByte(20)+80;
   SlotList[2]:=SlotList[1];
   ItemList[2]:=ItemList[2];
   RankList[2]:=RankList[1];
  end;
  if PlrRec.f118[1]<>PlrRec.f119 then SendStrAbort(PadStr(AnsiColor(11)+'Strength   '+AnsiColor(3)+'é  '+AnsiColor(
   15)+
  IntToStr(SlotList[1])+' ('+IntToStr(SlotList[2])+')',false,I))
  else SendStrAbort(PadStr(AnsiColor(11)+'Strength   '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(SlotList[1]),false,
  I));
  SendLnAbort(AnsiColor(11)+'Radiation     '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(PlrRec.f130)+'%');
  SendStrAbort(PadStr(AnsiColor(11)+'Training  '+AnsiColor(3)+'é  '+AnsiColor(15)+PlrRec.f93,false,I));
  if PlrRec.f120[1]<>PlrRec.f121 then SendStrAbort(PadStr(AnsiColor(11)+'Dexterity  '+AnsiColor(3)+'é  '+AnsiColor(
   15)+
  IntToStr(ItemList[1])+' ('+IntToStr(ItemList[2])+')',false,I))
  else SendStrAbort(PadStr(AnsiColor(11)+'Dexterity  '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(ItemList[1]),false,
  I));
  SendStrAbort(AnsiColor(11)+'Hit Accuracy  '+AnsiColor(3)+'é  '+AnsiColor(15));
  if (Num=1) or (IsMonsterFight=true) then begin
   Amt:=PlrRec.f126[1];
   if PlrRec.f128>0 then SendLnAbort(IntToStr(Amt*100 div PlrRec.f128)+'%')
   else SendLnAbort('0%');
  end
  else SendLnAbort('??%');
  if PlrRec.f176>10 then J:=PlrRec.f176-10
  else J:=PlrRec.f176;
  if J=0 then SendStrAbort(PadStr(AnsiColor(11)+'Squadron  '+AnsiColor(3)+'é  '+AnsiColor(15)+'None',false,
  I))
  else SendStrAbort(PadStr(AnsiColor(11)+'Squadron  '+AnsiColor(3)+'é  '+AnsiColor(15)+'#'+IntToStr(J),false,
  I));
  SendStrAbort(PadStr(AnsiColor(11)+'Hit Pts    '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(RankList[1])+' ('+
  IntToStr(RankList[2])+')',false,I));
  SendStrAbort(AnsiColor(11)+'Bravery       '+AnsiColor(3)+'é  '+AnsiColor(15));
  Amt:=PlrRec.f87[1];
  if PlrRec.f89>0 then SendLnAbort(IntToStr(Amt*100 div PlrRec.f89)+'%'+AnsiColor(Num))
  else SendLnAbort('0%'+AnsiColor(Num));
  for J:=1 to 78 do SendStrAbort('Ä');
  SendCRLF;
  SendStrAbort(PadStr(AnsiColor(11)+'Crystals  '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(PlrRec.f77),false,I));
  SendStrAbort(PadStr(AnsiColor(11)+'Disease    '+AnsiColor(3)+'é  '+AnsiColor(15)+diseasenames[PlrRec.f131],false,
  I));
  if Num=1 then SendLnAbort(AnsiColor(11)+'Total Kills   '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(SessionKills)+
  AnsiColor(7)+'/'+AnsiColor(15)+IntToStr(PlrRec.f91))
  else SendLnAbort(AnsiColor(11)+'Total Kills   '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(PlrRec.f91));
  SendStrAbort(PadStr(AnsiColor(11)+'Exp. Pts  '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(PlrRec.f81),false,I));
  SendStrAbort(PadStr(AnsiColor(11)+'Level      '+AnsiColor(3)+'é  '+AnsiColor(15)+IntToStr(PlrRec.f85),false,I));
  SendStrAbort(AnsiColor(11)+'Hunger Level  '+AnsiColor(3)+'é  '+AnsiColor(15));
  if Num=1 then SendLn(IntToStr(GetRadiationStage))
  else SendLn('??');
  SendStr(AnsiColor(Num));
  for J:=1 to 78 do SendStrAbort('Í');
  SendCRLF;
  SendStrAbort(AnsiColor(11)+'Weapon    '+AnsiColor(3)+'é  ');
  if PlrRec.f132[1]>0 then begin
   SendStrAbort(AnsiColor(15)+handnames[PlrRec.f132[1]]);
   if (PlrRec.f132[1]>3) and (PlrRec.f132[1]<16) then begin
    SendStrAbort(AnsiColor(8)+'  ('+AnsiColor(7)+ammonames[PlrRec.f134]);
    SendLnAbort(', '+IntToStr(PlrRec.f136)+' Rds'+AnsiColor(8)+')');
   end
   else SendCRLF;
  end
  else SendLnAbort(AnsiColor(15)+'ú');
  SendStrAbort(AnsiColor(11)+'Weapon    '+AnsiColor(3)+'é  ');
  if PlrRec.f138[1]>0 then begin
   SendStrAbort(AnsiColor(15)+handnames[PlrRec.f138[1]]);
   if (PlrRec.f138[1]>3) and (PlrRec.f138[1]<16) then begin
    SendStrAbort(AnsiColor(8)+'  ('+AnsiColor(7)+ammonames[PlrRec.f140]);
    SendLnAbort(', '+IntToStr(PlrRec.f142)+' Rds'+AnsiColor(8)+')');
   end
   else SendCRLF;
  end
  else SendLnAbort(AnsiColor(15)+'ú');
  SendStr(AnsiColor(Num));
  for J:=1 to 78 do SendStrAbort('Ä');
  SendCRLF;
  SendStrAbort(AnsiColor(11)+'Armor     '+AnsiColor(3)+'é  ');
  if PlrRec.f144[1]>0 then SendLnAbort(AnsiColor(15)+armournames[PlrRec.f144[1]]+AnsiColor(8)+'  ('+AnsiColor(7)+
   IntToStr(
  PlrRec.f146)+' Hits'+AnsiColor(8)+')')
  else SendLnAbort(AnsiColor(15)+'ú');
  SendLnAbort(AnsiColor(11)+'Outfit    '+AnsiColor(3)+'é  '+AnsiColor(15)+suitnames[PlrRec.f148]+AnsiColor(Num));
  ShowEquipment(PlrRec,Num,true);
 end
 else begin
  SendTermCmd('!'+IntToStr(Num));
  SendStr(AnsiGotoXY(13,3)+AnsiColor(12)+PlrRec.f0);
  SendStr(AnsiGotoXY(13,5)+AnsiColor(15));
  case PlrRec.f114 of
   0: SendStr('Complex');
   1..5: SendStr(IntToStr(PlrRec.f115)+','+IntToStr(PlrRec.f116)+','+IntToStr(PlrRec.f114));
   7,8: SendStr('Prison');
   10: SendStr('AFB');
  end;
  for J:=1 to 2 do begin
   SlotList[J]:=PlrRec.f118[J];
   ItemList[J]:=PlrRec.f120[J];
   RankList[J]:=PlrRec.f122[J];
  end;
  if IsPlayerOnline('Project #7') then begin
   SlotList[1]:=RandByte(20)+80;
   ItemList[1]:=RandByte(20)+80;
   RankList[1]:=RandByte(20)+80;
   SlotList[2]:=SlotList[1];
   ItemList[2]:=ItemList[2];
   RankList[2]:=RankList[1];
  end;
  SendStr(AnsiGotoXY(41,5));
  if PlrRec.f118[1]<>PlrRec.f119 then SendStr(IntToStr(SlotList[1])+' ('+IntToStr(SlotList[2])+')')
  else SendStr(IntToStr(SlotList[1]));
  SendStr(AnsiGotoXY(71,5)+IntToStr(PlrRec.f130)+'%');
  SendStr(AnsiGotoXY(13,6)+PlrRec.f93);
  SendStr(AnsiGotoXY(41,6));
  if PlrRec.f120[1]<>PlrRec.f121 then SendStr(IntToStr(ItemList[1])+' ('+IntToStr(ItemList[2])+')')
  else SendStr(IntToStr(ItemList[1]));
  SendStr(AnsiGotoXY(71,6));
  if (Num=1) or (IsMonsterFight=true) then begin
   Amt:=PlrRec.f126[1];
   if PlrRec.f128>0 then SendStr(IntToStr(Amt*100 div PlrRec.f128)+'%')
   else SendStr('0%');
  end
  else SendStr('??%');
  if PlrRec.f176>10 then J:=PlrRec.f176-10
  else J:=PlrRec.f176;
  SendStr(AnsiGotoXY(13,7));
  if J=0 then SendStr('None')
  else SendStr('#'+IntToStr(J));
  SendStr(AnsiGotoXY(41,7)+IntToStr(RankList[1])+' ('+IntToStr(RankList[2])+')');
  SendStr(AnsiGotoXY(71,7));
  Amt:=PlrRec.f87[1];
  if PlrRec.f89>0 then SendStr(IntToStr(Amt*100 div PlrRec.f89)+'%')
  else SendStr('0%');
  SendStr(AnsiGotoXY(13,9)+IntToStr(PlrRec.f77));
  SendStr(AnsiGotoXY(41,9)+diseasenames[PlrRec.f131]);
  SendStr(AnsiGotoXY(71,9));
  if Num=1 then SendStr(IntToStr(SessionKills)+AnsiColor(7)+'/'+AnsiColor(15)+IntToStr(PlrRec.f91))
  else SendStr(IntToStr(PlrRec.f91));
  SendStr(AnsiGotoXY(13,10)+IntToStr(PlrRec.f81));
  SendStr(AnsiGotoXY(41,10)+IntToStr(PlrRec.f85));
  SendStr(AnsiGotoXY(71,10));
  if Num=1 then SendLn(IntToStr(GetRadiationStage))
  else SendLn('??');
  SendStr(AnsiGotoXY(13,12));
  if PlrRec.f132[1]>0 then begin
   SendStr(AnsiColor(15)+handnames[PlrRec.f132[1]]);
   if (PlrRec.f132[1]>3) and (PlrRec.f132[1]<16) then begin
    SendStr(AnsiColor(8)+'  ('+AnsiColor(7)+ammonames[PlrRec.f134]);
    SendLn(', '+IntToStr(PlrRec.f136)+' Rds'+AnsiColor(8)+')'+AnsiColor(15));
   end
   else SendCRLF;
  end
  else SendStr('ú');
  SendStr(AnsiGotoXY(13,13));
  if PlrRec.f138[1]>0 then begin
   SendStr(handnames[PlrRec.f138[1]]);
   if (PlrRec.f138[1]>3) and (PlrRec.f138[1]<16) then begin
    SendStr(AnsiColor(8)+'  ('+AnsiColor(7)+ammonames[PlrRec.f140]);
    SendLn(', '+IntToStr(PlrRec.f142)+' Rds'+AnsiColor(8)+')'+AnsiColor(15));
   end
   else SendCRLF;
  end
  else SendStr('ú');
  SendStr(AnsiGotoXY(13,15));
  if PlrRec.f144[1]>0 then SendLnAbort(armournames[PlrRec.f144[1]]+AnsiColor(8)+'  ('+AnsiColor(7)+IntToStr(
   PlrRec.f146)+' Hits'+
  AnsiColor(8)+')'+AnsiColor(15))
  else SendLnAbort('ú');
  SendStr(AnsiGotoXY(13,16)+suitnames[PlrRec.f148]+AnsiGotoXY(13,18));
  I:=MaxCarrySlots(PlrRec.f118[1]);
  for J:=1 to 4 do
   if PlrRec.f149[J]=6 then SendStr(itemnames[PlrRec.f149[J]]+' ('+IntToStr(PlrRec.f161[J])+')/')
   else SendStr(itemnames[PlrRec.f149[J]]+'/');
  SendStr(AnsiGotoXY(13,19));
  for J:=5 to 8 do
   if J<=I then
    if PlrRec.f149[J]=6 then SendStr(itemnames[PlrRec.f149[J]]+' ('+IntToStr(PlrRec.f161[J])+')/')
    else SendStr(itemnames[PlrRec.f149[J]]+'/');
  SendStr(AnsiGotoXY(13,20));
  for J:=9 to 12 do
   if J<=I then
    if PlrRec.f149[J]=6 then SendStr(itemnames[PlrRec.f149[J]]+' ('+IntToStr(PlrRec.f161[J])+')/')
    else SendStr(itemnames[PlrRec.f149[J]]+'/');
  SendStr(AnsiGotoXY(1,22));
 end;
 if Flag then PausePrompt;
end;
{ SelectPlayer - Select player }
procedure SelectPlayer(Num:byte; var TextStr:Str20);
var I:byte;
 J:byte;
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   TermLineFlags[5]:=0;
   SendCRLF;
   SendStr(AnsiColor(11));
   case Num of
    1: SendStr('Transfer crystals to who''s account?');
    2: SendStr('View which user?');
    3: SendStr('Steal crystals from whom?');
    4: SendStr('Wrestle which recruit?');
    5: SendStr('Send mail to whom?');
    6: SendStr('Edit which person?');
    7: SendStr('Switch owners to whom?');
    8: SendStr('What is the name of the recruit you are hunting?');
   end;
   SendStr(' (? for list)  é ');
   TextStr:=UpStr(ReadLineCRLF);
   TextStr:=TrimStr(TextStr);
   if TextStr='?' then begin
    ClearScreen;
    TermLineFlags[5]:=0;
    SendLn(AnsiColor(12)+'Active Recruits');
    SendLn(AnsiColor(1)+'~~~~~~~~~~~~~~~'+AnsiColor(3));
    if Num=5 then begin
     SendStrAbort(PadStr('ALL',false,24));
     SendStrAbort(PadStr('Complex',false,15));
     J:=1;
    end
    else J:=0;
    for I:=1 to TotalPlayers do
     if length(r26[I].f0)>0 then begin
      inc(J);
      if r26[I].f25=true then SendStrAbort(PadStr(r26[I].f0+' ('+AnsiColor(14)+'Å'+AnsiColor(3)+')',false,24))
      else SendStrAbort(PadStr(r26[I].f0,false,24));
      if r26[I].f24=0 then SendStrAbort(PadStr('Complex',false,15))
      else SendStrAbort(PadStr('Wasteland',false,15));
      if not odd(J) then SendCRLF;
     end;
    if odd(J) then SendCRLF;
   end;
  end;
 until (TextStr<>'?') or (not CommCarrier or GameOverFlag);
end;
{ SaveMapData - Save map data }
procedure SaveMapData(TextStr:Str80; Num:byte);
var I:byte;
 J:byte;
 BinFile:file;                    { Bin file handle }
 BufPtr:pointer;                  { Pointer to the buffer record }
 DataPtr:^char;                   { Pointer to the working char record }
 K:integer;
 Idx:word;                        { Selected entry number }
begin
 K:=750;
 getmem(BufPtr,K);
 if BufPtr=nil then halt(99)
 else begin
  assign(BinFile,DataPath+TextStr);
  reset(BinFile,1);
  seek(BinFile,(Num-1)*750);
  I:=1;
  J:=1;
  blockread(BinFile,BufPtr^,K,Idx);
  DataPtr:=BufPtr;
  while Idx<>0 do begin
   map[I][J]^:=DataPtr^;
   inc(I);
   if I=26 then begin
    I:=1;
    inc(J);
   end;
   dec(Idx);
   inc(longint(DataPtr),1);
  end;
  close(BinFile);
  freemem(BufPtr,K);
 end;
end;
{ LoadMapData - Load map data }
procedure LoadMapData(TextStr:Str80; Num:byte);
var I:byte;
 BinFile:file of char;            { Bin file handle }
 J:integer;
begin
 assign(BinFile,DataPath+TextStr);
 reset(BinFile);
 seek(BinFile,(Num-1)*750);
 for J:=1 to 30 do for I:=1 to 25 do write(BinFile,map[I][J]^);
 close(BinFile);
end;
{ HasItemType - Has item type }
function HasItemType(Num:byte):boolean;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 I:=0;
 repeat
  inc(I);
  if player.f149[I]=Num then Done:=true;
 until (MaxCarrySlots(player.f118[1])=I) or Done;
 if (Num=8) and player.f300 then Done:=true;
 HasItemType:=Done;
end;
{ LogBulletin - Log bulletin }
procedure LogBulletin(Ch:char; TextStr:Str40; NameStr:Str20; PathStr:Str20);
var Done:boolean;                 { Loop termination flag }
 I:integer;
 fill5A:byte;                     { Preserve data segment spacing }
begin
 GetDateTimeStr;
 assign(f_info,DataPath+informfn);
 reset(f_info);
 Done:=false;
 I:=-1;
 repeat
  inc(I);
  {$I-}seek(f_info,I){$I+};
  {$I-}read(f_info,r_info){$I+};
  if ioresult<>0 then begin
   Done:=true;
   r_info.f41:=NameStr;
   r_info.f62:=PathStr;
   r_info.f83:=Ch;
   r_info.f84:=today.time+' '+today.date;
   r_info.f0:=TextStr;
   seek(f_info,I);
   write(f_info,r_info);
  end;
 until Done;
 close(f_info);
end;
{ RemoveItemSlot - Remove item slot }
procedure RemoveItemSlot(Num:byte);
var I:byte;
begin
 I:=0;
 repeat
  inc(I);
  if player.f149[I]=Num then begin
   player.f149[I]:=0;
   I:=12;
  end;
 until I=12;
end;
{ CalcRegChecksum - Calc registration checksum }
function CalcRegChecksum(TextStr:Str80; Num:byte):Str80;
var Factor:real;                  { Factor }
 SlotList:array[1..14] of byte;   { Slot list }
 I:byte;
 J:byte;
 Line:Str80;                      { Current line of text }
 Buf:Str80;
begin
 case Num of
  1: Factor:=1.39;
  2: Factor:=1.89;
  3: Factor:=1.75;
 end;
 for J:=1 to length(TextStr) do if (TextStr[J+1+1]=TextStr[J]) and (TextStr[J+1+1]=TextStr[J+1]) then TextStr:='BBS';
 if length(TextStr)<5 then TextStr:='BBS';
 I:=length(TextStr);
 if I>12 then I:=12;
 TextStr:=UpStr(TextStr);
 for J:=1 to I do
  if (TextStr[J]>'@') and (TextStr[J]<'[') then SlotList[J]:=ord(TextStr[J])-64
  else SlotList[J]:=5;
 SlotList[I+1]:=0;
 Buf:='';
 for J:=1 to I do begin
  SlotList[J]:=round((SlotList[J]+SlotList[J+1])/Factor);
  while SlotList[J]>9 do
   if J>1 then SlotList[J]:=SlotList[J]-SlotList[J-1]
   else SlotList[J]:=SlotList[J]-5;
  str(SlotList[J],Line);
  Buf:=Buf+Line;
 end;
 if I<5 then Buf:='';
 CalcRegChecksum:=Buf;
end;
{ LoadPrisoners - Load prisoners }
procedure LoadPrisoners;
var I:byte;
begin
 assign(f_r24,DataPath+prisonfn);
 reset(f_r24);
 I:=0;
 repeat
  inc(I);
  seek(f_r24,I);
  read(f_r24,r_r24);
  if r_r24.f0=player.f0 then begin
   r_r24.f0:='';
   r_r24.f22:=0;
   seek(f_r24,I);
   write(f_r24,r_r24);
   I:=9;
  end;
 until I=9;
 close(f_r24);
end;
{ ShowCrystals - Show crystals }
procedure ShowCrystals;
begin
 SendCRLF;
 SendLn(AnsiColor(15)+'You have '+IntToStr(player.f77)+' crystals on hand.');
end;
{ LoadBankAccount - Load bank account }
procedure LoadBankAccount(TextStr:Str20; var BankRec:TInvent; var Num:byte);
var Found:boolean;                { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
begin
 BankRec.f0:='NOBODY';
 assign(f_inv,DataPath+bankfn);
 reset(f_inv);
 Found:=false;
 Ok:=false;
 Num:=1;
 while not Found and not Ok do begin
  seek(f_inv,Num);
  read(f_inv,BankRec);
  if BankRec.f0=TextStr then Found:=true
  else inc(Num);
  if Num=100 then Ok:=true;
 end;
 if not Found then BankRec.f0:='NOTFOUND';
 close(f_inv);
end;
{ SaveBankAccount - Save bank account }
procedure SaveBankAccount(BankRec:TInvent; Num:byte);
begin
 if (BankRec.f0=player.f0) or (BankRec.f0=player2.f0) then begin
  assign(f_inv,DataPath+bankfn);
  reset(f_inv);
  seek(f_inv,Num);
  write(f_inv,BankRec);
  close(f_inv);
 end;
end;
{ MaxCarrySlots - Maximum carry slots }
function MaxCarrySlots(Num:integer):byte;
begin
 if Num>=0 then
  case Num of
   0..14: MaxCarrySlots:=4;
   15..19: MaxCarrySlots:=5;
   20..24: MaxCarrySlots:=6;
   25..29: MaxCarrySlots:=7;
   30..34: MaxCarrySlots:=8;
   35..39: MaxCarrySlots:=9;
   40..44: MaxCarrySlots:=10;
   45..49: MaxCarrySlots:=11;
   else
    MaxCarrySlots:=12;
  end
 else MaxCarrySlots:=1;
end;
{ ToggleCombatMode - Toggle combat mode }
procedure ToggleCombatMode;
var Ch:char;                      { Input character or menu response }
begin
 TermLineFlags[5]:=0;
 if not player.f63 then ShowFile(1,TextFilePath+'COMBAT.ASC',1,false,22);
 SendCRLF;
 SendStr(AnsiColor(15)+'Your current combat setting is ');
 if player.f65 then SendLn('ACTION mode!')
 else SendLn('Stat/Random mode.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Do you want to switch modes?  é ');
 AskYesNo(Ch,'N');
 if Ch='Y' then begin
  player.f65:=not player.f65;
  SendCRLF;
  SendLn(AnsiColor(10)+'Combat modes switched!');
  PausePrompt;
 end;
end;
{ ShowPlayerWeapons - Show player weapons }
procedure ShowPlayerWeapons(PlrRec:TPlayer);
var I:byte;
begin
 SendLnAbort(AnsiColor(1)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 SendStrAbort(AnsiColor(14)+'1)  ');
 if PlrRec.f132[1]>0 then begin
  SendStrAbort(AnsiColor(15)+handnames[PlrRec.f132[1]]);
  if (PlrRec.f132[1]>3) and (PlrRec.f132[1]<16) then begin
   SendStrAbort(AnsiColor(8)+'  ('+AnsiColor(7)+ammonames[PlrRec.f134]);
   SendLnAbort(', '+IntToStr(PlrRec.f136)+' Rds'+AnsiColor(8)+')');
  end
  else SendCRLF;
 end
 else SendLnAbort(AnsiColor(15)+'ú');
 SendStrAbort(AnsiColor(14)+'2)  ');
 if PlrRec.f138[1]>0 then begin
  SendStrAbort(AnsiColor(15)+handnames[PlrRec.f138[1]]);
  if (PlrRec.f138[1]>3) and (PlrRec.f138[1]<16) then begin
   SendStrAbort(AnsiColor(8)+'  ('+AnsiColor(7)+ammonames[PlrRec.f140]);
   SendLnAbort(', '+IntToStr(PlrRec.f142)+' Rds'+AnsiColor(8)+')');
  end
  else SendCRLF;
 end
 else SendLnAbort(AnsiColor(15)+'ú');
 SendLnAbort(AnsiColor(1)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 SendStrAbort(AnsiColor(14)+'3)  ');
 if PlrRec.f144[1]>0 then SendLnAbort(AnsiColor(15)+armournames[PlrRec.f144[1]]+AnsiColor(8)+'  ('+AnsiColor(7)+
  IntToStr(
  PlrRec.f146)+' Hits'+AnsiColor(8)+')')
 else SendLnAbort(AnsiColor(15)+'ú');
 SendLnAbort(AnsiColor(14)+'4)  '+AnsiColor(15)+suitnames[PlrRec.f148]);
 SendLnAbort(AnsiColor(1)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 for I:=5 to MaxCarrySlots(PlrRec.f118[1])+4 do begin
  if I<10 then SendStrAbort(AnsiColor(14)+IntToStr(I)+')  ')
  else SendStrAbort(AnsiColor(14)+IntToStr(I)+') ');
  SendStrAbort(AnsiColor(15)+itemnames[PlrRec.f149[I-4]]);
  if PlrRec.f149[I-4]=6 then SendLnAbort(AnsiColor(7)+' ('+IntToStr(PlrRec.f161[I-4])+')')
  else SendLnAbort('');
 end;
 SendLnAbort(AnsiColor(1)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 SendLnAbort(AnsiColor(14)+'17) '+AnsiColor(15)+IntToStr(PlrRec.f77)+' water crystals');
 SendLnAbort(AnsiColor(1)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
end;
{ SetGenderPronouns - Set gender pronouns }
procedure SetGenderPronouns(Flag:boolean);
begin
 if not Flag then begin
  PronounHeCap:='He';
  PronounHe:='he';
  PronounHisCap:='His';
  PronounHis:='his';
  PronounHim:='him';
 end
 else begin
  PronounHeCap:='She';
  PronounHe:='she';
  PronounHisCap:='Her';
  PronounHis:='her';
  PronounHim:='her';
 end;
end;
{ CombineSkills - Combine skills }
function CombineSkills(Num:byte; Idx:byte):boolean;
begin
 if (Num>0) or (Idx>0) then begin
  if Num>10 then dec(Num,10)
  else if Idx>10 then dec(Idx,10);
  if Num=Idx then CombineSkills:=true
  else CombineSkills:=false;
 end
 else CombineSkills:=false;
end;
{ GetRadiationStage - Get radiation stage }
function GetRadiationStage:byte;
begin
 if (player.f173>=0) and (player.f173<HungerThreshold) then GetRadiationStage:=0
 else if (player.f173>=HungerThreshold) and (HungerThreshold+80>player.f173) then GetRadiationStage:=1
 else if (HungerThreshold+80<=player.f173) and (HungerThreshold+125>player.f173) then GetRadiationStage:=2
 else if (HungerThreshold+125<=player.f173) and (HungerThreshold+169>player.f173) then GetRadiationStage:=3
 else GetRadiationStage:=4;
end;
{ CountActiveBases - Count active bases }
function CountActiveBases:byte;
var I:byte;
 J:byte;
 K:byte;
 Idx:integer;                     { Selected entry number }
begin
 Idx:=0;
 J:=0;
 for I:=1 to TotalPlayers do begin
  seek(f_player,I);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   Idx:=player2.f85+Idx;
   inc(J);
  end;
 end;
 if (Idx>0) and (J>0) then K:=Idx div J
 else K:=0;
 CountActiveBases:=K;
end;
{ CalcHitChance - Calc hit chance }
procedure CalcHitChance(Num:byte; var Idx:byte; var Mode:byte);
var I:byte;
 J:byte;
 fill2:array[1..2] of byte;       { Preserve data segment spacing }
begin
 Idx:=100;
 J:=1;
 I:=0;
 repeat
  inc(I);
  if ord(map[J][I]^)=Num then begin
   Idx:=J;
   Mode:=I;
  end
  else begin
   repeat
    inc(J);
    if ord(map[J][I]^)=Num then begin
     Idx:=J;
     Mode:=I;
    end;
   until (J=25) or (Idx<>100);
   J:=1;
  end;
 until (I=30) or (Idx<>100);
 if (Idx=100) and (Num=99) then halt(20);
 if (Idx=100) and (Num=13) then halt(28);
end;
{ RunActionCombat - Run action combat }
function RunActionCombat(Flag:boolean):boolean;
var Line:string[100];             { Current line of text }
 I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 Num:byte;
 Code:integer;                    { Numeric result or status code }
 Tmp:integer;
 Slot:integer;                    { Slot }
 SlotList:array[1..2] of byte;    { Slot list }
 Done:boolean;                    { Loop termination flag }
 Ch:char;                         { Input character or menu response }
 PosX:integer;                    { Position x }
begin
 if HostCpuType=4 then I:=2
 else I:=1;
 if (CurMonsterIdx=300) or (IsMonsterFight=true) then Slot:=CombatSpeedDelay-I*round(player2.f85*2.3)
 else if CurMonsterIdx<11 then Slot:=CombatSpeedDelay-I*21
 else if CurMonsterIdx>=251 then Slot:=CombatSpeedDelay-I*15
 else Slot:=CombatSpeedDelay-I*(CurMonsterIdx div 10);
 if IsPlayerOnline('Project #10') then Slot:=CombatSpeedDelay-I;
 if Slot<8 then Slot:=8;
 for J:=1 to 2 do SlotList[J]:=99;
 PosX:=player.f120[1];
 if player.f148=2 then dec(PosX,round(player.f120[1]*0.1));
 if not Flag then Tmp:=round(PosX/15.0)
 else Tmp:=round(PosX/19.0);
 if Tmp>5 then Tmp:=5;
 if Tmp<2 then Tmp:=2;
 if Tmp>5 then Tmp:=5;
 Done:=false;
 SendCRLF;
 if (player.f91<1) and not player.f63 then begin
  SendStr(AnsiColor(7)+'Do you need instructions for Action Combat?  é ');
  AskYesNo(Ch,'N');
  SendCRLF;
  if Ch='Y' then begin
   ShowFile(1,TextFilePath+'COMBAT.ASC',2,true,22);
   PausePrompt;
   SendCRLF;
  end;
 end;
 Idx:=RandByte(3);
 SendLn(AnsiColor(11)+'Hit range in "'+ActionHitZone[Idx]+'"');
 SendCRLF;
 SendStr(AnsiColor(2));
 Line:='';
 J:=RandByte(3);
 K:=12;
 repeat
  if K=12 then begin
   for I:=1 to 12-Tmp-1 do Line:=Line+'ú';
  end
  else for I:=Tmp+1+1+Tmp to 12 do Line:=Line+'ú';
  for I:=K-Tmp to K+Tmp do Line:=Line+chr(J+64);
  if J=Idx then
   if SlotList[1]=99 then SlotList[1]:=K
   else SlotList[2]:=K;
  J:=J+1;
  if J>3 then J:=1;
  K:=K+12;
 until K=84;
 for I:=K-12+Tmp to 79 do Line:=Line+'ú';
 Delay(RandWord(1000)+600);
 SendStr(AnsiColor(2));
 Num:=0;
 I:=0;
 AbortKeyChar:=' ';
 TermLineFlags[5]:=0;
 repeat
  Delay(Slot);
  I:=I+1;
  Num:=Num+1;
  SendStr(Line[I]);
 until (TermLineFlags[5]<>0) or (Num>78);
 if not AnsiTermActive then Delay(player.f67 div 2);
 SendCRLF;
 I:=3;
 repeat
  I:=I-1;
  Code:=abs(SlotList[I]-Num);
  if Code>9 then Code:=9;
  Code:=Code-Tmp;
  if Code<1 then Done:=true;
 until Done or (I=1);
 if AnsiTermActive then
  if Done then
   case Flag of
    false: SendTermCmd('$B');
    true: SendTermCmd('$E');
   end
  else if not Flag then SendTermCmd('$O')
  else SendTermCmd('$X');
 RunActionCombat:=Done;
end;
{ DropExcessItems - Drop excess items }
procedure DropExcessItems(Num:byte);
var I:byte;
 J:byte;
 K:byte;
begin
 for K:=1 to MaxCarrySlots(Num) do begin
  I:=0;
  repeat
   inc(I);
   if player.f149[I]=0 then
    for J:=I to MaxCarrySlots(Num)-1 do begin
     player.f161[J]:=player.f161[J+1];
     player.f161[J+1]:=0;
     player.f149[J]:=player.f149[J+1];
     player.f149[J+1]:=0;
    end;
  until MaxCarrySlots(Num)=I;
 end;
end;
{ UpdatePlayerLevel - Update player level }
procedure UpdatePlayerLevel(Flag:boolean);
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
 I:integer;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
begin
 J:=player.f85;
 if (player.f81>=0) and (player.f81<ExpLevel1) then player.f85:=0;
 if (player.f81>=ExpLevel1) and (player.f81<ExpLevel2) then player.f85:=1;
 if (player.f81>=ExpLevel2) and (player.f81<ExpLevel3) then player.f85:=2;
 if (player.f81>=ExpLevel3) and (player.f81<ExpLevel4) then player.f85:=3;
 if (player.f81>=ExpLevel4) and (player.f81<ExpLevel5) then player.f85:=4;
 if (player.f81>=ExpLevel5) and (player.f81<ExpLevel6) then player.f85:=5;
 if (player.f81>=ExpLevel6) and (player.f81<ExpLevel7) then player.f85:=6;
 if (player.f81>=ExpLevel7) and (player.f81<ExpLevel8) then player.f85:=7;
 if (player.f81>=ExpLevel8) and (player.f81<ExpLevel9) then player.f85:=8;
 if (player.f81>=ExpLevel9) and (player.f81<ExpLevel10) then player.f85:=9;
 if (player.f81>=ExpLevel10) and (player.f81<ExpLevel11) then player.f85:=10;
 if (player.f81>=ExpLevel11) and (player.f81<ExpLevel12) then player.f85:=11;
 if (player.f81>=ExpLevel12) and (player.f81<ExpLevel13) then player.f85:=12;
 if (player.f81>=ExpLevel13) and (player.f81<ExpLevelMax) then player.f85:=13;
 if player.f81>=ExpLevelMax then player.f85:=13;
 player.f86:=player.f86-(J-player.f85);
 I:=player.f119;
 if player.f85>4 then K:=(J-player.f85)*8
 else K:=(J-player.f85)*5;
 for J:=1 to K do
  case RandByte(3) of
   1: begin
    if player.f119>2 then begin
     dec(player.f119);
     dec(player.f118[1]);
    end;
   end;
   2: begin
    if player.f121>2 then begin
     dec(player.f121);
     dec(player.f120[1]);
    end;
   end;
   3: begin
    if player.f124>2 then begin
     dec(player.f124);
     dec(player.f122[1]);
     if player.f122[1]<1 then player.f122[1]:=1;
    end;
   end;
  end;
 K:=MaxCarrySlots(I)-MaxCarrySlots(player.f119);
 if K>0 then begin
  DropExcessItems(lo(I));
  for Idx:=K downto 1 do
   if player.f149[MaxCarrySlots(player.f118[1])+Idx]<>0 then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'You must drop your '+itemnames[player.f149[MaxCarrySlots(player.f118[1])+Idx]]+
  ' due to loss of strength.');
    if player.f149[MaxCarrySlots(player.f118[1])+Idx]=6 then begin
     J:=13;
     repeat
      dec(J);
      if player.f161[J]>0 then begin
       player.f161[J]:=0;
       J:=1;
      end;
     until J=1;
    end;
    player.f149[MaxCarrySlots(player.f118[1])+Idx]:=0;
    Delay(1000);
   end;
 end;
 if Flag then player.f122[1]:=player.f124;
end;
{ IsPlayerOnline - Is player online }
function IsPlayerOnline(TextStr:Str20):boolean;
var Done:boolean;                 { Loop termination flag }
 I:byte;
begin
 Done:=false;
 I:=0;
 repeat
  inc(I);
  if player.projs[I].on and ((player.projs[I].n>0) and (projnames[r_r43.f21[I][1]]=TextStr)) then Done:=true;
 until Done or (I=11);
 IsPlayerOnline:=Done;
end;
{ ParseNumList - Parse number list }
procedure ParseNumList(TextStr:Str80; var SlotList:Tarray_1_20_of_byte);
var Line:Str20;                   { Current line of text }
 I:byte;
 J:byte;
 Amt:longint;                     { Amount under consideration }
 K:integer;
begin
 for K:=1 to 20 do SlotList[K]:=0;
 TextStr:=TrimStr(TextStr);
 TextStr:=TextStr+' ';
 I:=1;
 J:=0;
 Line:='';
 repeat
  inc(J);
  if TextStr[J]<>' ' then Line:=Line+TextStr[J]
  else begin
   val(Line,Amt,K);
   if K=0 then begin
    SlotList[I]:=lo(Amt);
    inc(I);
   end;
   Line:='';
  end;
 until J=length(TextStr);
end;
{ ShowEquipment - Show equipment }
procedure ShowEquipment(PlrRec:TPlayer; Num:byte; Flag:boolean);
var Found:boolean;                { Indicates a matching entry }
 I:byte;
 J:byte;
 K:byte;
 SlotList:array[1..3] of Str80;   { Slot list }
begin
 if Flag then begin
  SendStr(AnsiColor(Num));
  for K:=1 to 78 do SendStrAbort('Ä');
  SendCRLF;
 end;
 Found:=false;
 for J:=1 to 3 do SlotList[J]:='';
 J:=MaxCarrySlots(PlrRec.f118[1]);
 I:=1;
 for K:=1 to J do begin
  if PlrRec.f149[K]=6 then SlotList[I]:=SlotList[I]+itemnames[PlrRec.f149[K]]+' ('+IntToStr(PlrRec.f161[K])+')/'
  else SlotList[I]:=SlotList[I]+itemnames[PlrRec.f149[K]]+'/';
  if length(SlotList[I])>50 then begin
   SendStrAbort(AnsiColor(11)+'Equipment '+AnsiColor(3)+'é  ');
   SendLnAbort(AnsiColor(15)+SlotList[I]);
   inc(I);
   Found:=true;
  end
  else if (K=J) and Found then begin
   SendStrAbort(AnsiColor(11)+'Equipment '+AnsiColor(3)+'é  ');
   SendLnAbort(AnsiColor(15)+SlotList[I]);
  end;
 end;
 if not Found then begin
  SendStrAbort(AnsiColor(11)+'Equipment '+AnsiColor(3)+'é  ');
  SendLnAbort(AnsiColor(15)+SlotList[I]);
 end;
 if Flag then begin
  SendStr(AnsiColor(Num));
  for K:=1 to 78 do SendStrAbort('Í');
  SendCRLF;
 end;
end;
{ HasAnySlot - Has any slot }
function HasAnySlot(SlotList:Tarray_1_20_of_byte):boolean;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 I:=0;
 repeat
  inc(I);
  case SlotList[I] of
   1: if player.f132[1]>0 then Done:=true;
   2: if player.f138[1]>0 then Done:=true;
   3: if player.f144[1]>0 then Done:=true;
   4: if player.f148>0 then Done:=true;
   5..16: if player.f149[SlotList[I]-4]>0 then Done:=true;
   17: if player.f77>0 then Done:=true;
  end;
 until Done or (I=19);
 HasAnySlot:=Done;
end;
{ ExportFrontier - Export frontier }
procedure ExportFrontier;
var Found:boolean;                { Indicates a matching entry }
 I:word;
 TxtFile:text;                    { Text file handle }
begin
 if FileExists(DataPath+frontierfn) then begin
  assign(WorkTextFile,AsciiScorePath+'FRONTIER.ASC');
  rewrite(WorkTextFile);
  assign(TxtFile,AnsiScorePath+'FRONTIER.ANS');
  rewrite(TxtFile);
  assign(f_front,DataPath+'FRONTIER.OO');
  reset(f_front);
  FrontierCount:=filesize(f_front);
  Found:=AnsiEnabled;
  AnsiEnabled:=true;
  for I:=0 to FrontierCount-1 do begin
   seek(f_front,I);
   read(f_front,r_front);
   writeln(WorkTextFile,r_front.f1);
   case r_front.f0 of
    '5': write(TxtFile,AnsiColor(11));
    '9': write(TxtFile,AnsiColor(14));
    'A': write(TxtFile,AnsiColor(12));
    'L','O': write(TxtFile,AnsiColor(15));
    'N': write(TxtFile,AnsiColor(3));
    'S': write(TxtFile,AnsiColor(1));
    'D': write(TxtFile,AnsiColor(5));
    'Z': write(TxtFile,AnsiColor(10));
   end;
   writeln(TxtFile,r_front.f1);
  end;
  close(f_front);
  close(WorkTextFile);
  close(TxtFile);
  AnsiEnabled:=Found;
 end;
end;
{ CalcUpkeepCost - Calc upkeep cost }
function CalcUpkeepCost(Num:byte):longint;
begin
 case Num of
  0..4: CalcUpkeepCost:=0;
  5: CalcUpkeepCost:=5000;
  6: CalcUpkeepCost:=10000;
  7: CalcUpkeepCost:=25000;
  8: CalcUpkeepCost:=50000;
  9: CalcUpkeepCost:=80000;
  else
   CalcUpkeepCost:=125000;
 end;
end;
end.
