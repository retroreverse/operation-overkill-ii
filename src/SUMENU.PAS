{ =========================================================================== }
{  SUMENU.PAS                                                                 }
{  Setup menu definitions, field editors, and map generator                   }
{ =========================================================================== }
unit SUMENU;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL,SUGLOB;
function CheckDirExists(TextStr:string; Num:byte):boolean;
function CheckFileExists(TextStr:Str80):boolean;
function CheckIntRange(TextStr:Str80):boolean;
function CheckLongRange(TextStr:Str80):boolean;
procedure InitSetupMenus;
procedure PickDirectory(var TextStr:Str80);
function EditStringField(Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte; Row:integer; TextStr:string;
 NameStr:string):string;
function EditIntField(ColX:byte; RowY:byte; BoxFg:byte; BoxBg:byte; FldFg:byte; FldBg:byte;
  minval:longint; maxval:longint; Width:byte; 
  Prompt:string; deflt:longint):longint;
procedure PickFromList(ColX:byte; RowY:byte; ItemCnt:byte; Items:Tarray_1_10_of_string_20_;
  BoxFg:byte; BoxBg:byte; HiFg:byte; HiBg:byte;
 var 
  OutVal:Str80);                  { Out value }
procedure GenerateMapFiles;
procedure WriteDoorBatch;
procedure FlushKeyBuffer;
implementation
uses SUINST,MISCTTT5,LISTTTT5,SUHELP,OOLIB,READTTT5,STRNTTT5,WINTTT5;
procedure ParseRangeStr(TextStr:string; Num:byte; var Idx:byte; var Mode:byte; var PosX:byte); forward;
procedure ShowProgressBar(Num:byte; Idx:byte; Amt:longint; Cost:longint); forward;
{ ParseRangeStr - Parse range string }
procedure ParseRangeStr(TextStr:string; Num:byte; var Idx:byte; var Mode:byte; var PosX:byte);
var Found:boolean;                { Indicates a matching entry }
 Line:Str80;                      { Current line of text }
 Buf:Str80;
begin
 Idx:=70;
 Mode:=70;
 PosX:=70;
 Found:=true;
 if Num<=0 then exit;
 if Num>=5 then exit;
 Line:=TextStr;
 if pos(':',Line)>0 then begin
  delete(Line,pos(':',Line),length(Line)-pos(':',Line)+1);
  Idx:=Str_to_Int(Line);
  Line:=Strip('L','0',Line);
  if (Idx=0) and (length(Line)>0) then Found:=false;
  if Found then
   if (Num=1) or (Num=2) then begin
    Line:=TextStr;
    delete(Line,1,pos(':',Line));
    if pos(':',Line)=0 then Found:=false
    else begin
     Buf:=Line;
     delete(Line,pos(':',Line),length(Line)-pos(':',Line)+1);
     Mode:=Str_to_Int(Line);
     Line:=Strip('L','0',Line);
     if (Mode=0) and (length(Line)>0) then Found:=false;
     if Found then begin
      delete(Buf,1,pos(':',Buf));
      if pos(':',Buf)>0 then Found:=false
      else begin
       PosX:=Str_to_Int(Buf);
       Buf:=Strip('L','0',Buf);
       if (PosX=0) and (length(Buf)>0) then Found:=false;
      end;
     end;
    end;
   end
   else begin
    Line:=TextStr;
    delete(Line,1,pos(':',Line));
    if pos(':',Line)>0 then Found:=false
    else begin
     Mode:=Str_to_Int(Line);
     Line:=Strip('L','0',Line);
     if (Mode=0) and (length(Line)>0) then Found:=false;
    end;
   end;
 end
 else Found:=false;
 if not Found then begin
  Idx:=99;
  Mode:=99;
  PosX:=99;
 end;
end;
{ CheckDirExists - Check direction exists }
function CheckDirExists(TextStr:string; Num:byte):boolean;
var Found:boolean;                { Indicates a matching entry }
 I:byte;
 J:byte;
 K:byte;
begin
 Found:=true;
 TextStr:=Strip('B',' ',TextStr);
 if (Num>0) and (Num<5) then begin
  ParseRangeStr(TextStr,Num,I,J,K);
  if (I=99) or ((J=99) or (K=99)) then Found:=false
  else begin
   case Num of
    1,3: if (I<0) or (I>12) then Found:=false;
    2,4: if (I<0) or (I>23) then Found:=false;
   end;
   if Found and ((J<0) or (J>59)) then Found:=false;
   if Found and ((Num<3) and ((K<0) or (K>59))) then Found:=false;
  end;
  CheckDirExists:=Found;
 end
 else CheckDirExists:=false;
end;
{ CheckFileExists - Check file exists }
function CheckFileExists(TextStr:Str80):boolean;
begin
 if not FileExists(TextStr) then CheckFileExists:=false
 else CheckFileExists:=true;
end;
{ CheckIntRange - Check integer range }
function CheckIntRange(TextStr:Str80):boolean;
var I:integer;
 Line:string;                     { Current line of text }
begin
 I:=Str_to_Int(TextStr);
 if I=0 then begin
  Line:=Strip('L','0',TextStr);
  if length(Line)<1 then CheckIntRange:=true
  else CheckIntRange:=false;
 end
 else if (I<0) or (I>255) then CheckIntRange:=false
 else CheckIntRange:=true;
end;
{ CheckLongRange - Check long range }
function CheckLongRange(TextStr:Str80):boolean;
var Amt:longint;                  { Amount under consideration }
 Line:string;                     { Current line of text }
begin
 Amt:=Str_to_Long(TextStr);
 if Amt=0 then begin
  Line:=Strip('L','0',TextStr);
  if length(Line)<1 then CheckLongRange:=true
  else CheckLongRange:=false;
 end
 else CheckLongRange:=true;
end;
{ InitSetupMenus - Initialize setup menus }
procedure InitSetupMenus;
begin
 menus[0].title:='Main Configuration/Overkill 1.20';
 menus[0].count:=3;
 menus[0].x:=22;
 menus[0].y:=8;
 menus[0].width:=36;
 menus[0].valwidth:=0;
 menus[0].item[1]:='     System Information';
 menus[0].item[2]:='      Game Information';
 menus[0].item[3]:='     Player Information';
 menus[0].value[1]:='NONE';
 menus[0].fg:=15;
 menus[0].bg:=1;
 menus[0].hifg:=14;
 menus[0].hibg:=13;
 menus[1].title:='System Information/Overkill 1.20';
 menus[1].count:=16;
 menus[1].x:=9;
 menus[1].y:=4;
 menus[1].width:=32;
 menus[1].valwidth:=30;
 menus[1].item[1]:='BBS Name';
 menus[1].item[2]:='OOII Registration Code';
 menus[1].item[3]:='';
 menus[1].item[4]:='BBS Type';
 menus[1].item[5]:='Path to BBS';
 menus[1].item[6]:='Path to Ansi Bulletins';
 menus[1].item[7]:='Path to Ascii Bulletins';
 menus[1].item[8]:='Bulletin Pause String';
 menus[1].item[9]:='Multi-Node Operation?';
 menus[1].item[10]:='Video Mode';
 menus[1].item[11]:='Comm Support';
 menus[1].item[12]:='Fight Delay';
 menus[1].item[13]:='Path to Game Data Files';
 menus[1].item[14]:='Path to Game Text Files';
 menus[1].item[15]:='Path to NEWS.ASC File';
 menus[1].item[16]:='Path to BANNED.DAT File';
 menus[1].value[1]:='BBS';
 menus[1].value[2]:='NONE';
 menus[1].value[3]:='NONE';
 menus[1].value[4]:='REMOTEACCESS';
 menus[1].value[5]:='\BBS\';
 menus[1].value[6]:='\BBS\';
 menus[1].value[7]:='\BBS\';
 menus[1].value[8]:='NONE';
 menus[1].value[9]:='NO';
 menus[1].value[10]:='DIRECT';
 menus[1].value[11]:='NORMAL';
 menus[1].value[12]:='42';
 menus[1].value[13]:='\OOII\';
 menus[1].value[14]:='\OOII\';
 menus[1].value[15]:='\OOII\';
 menus[1].value[16]:='\OOII\';
 menus[1].fg:=15;
 menus[1].bg:=2;
 menus[1].hifg:=14;
 menus[1].hibg:=0;
 menus[2].title:='Game Information/Overkill 1.20';
 menus[2].count:=13;
 menus[2].x:=13;
 menus[2].y:=6;
 menus[2].width:=35;
 menus[2].valwidth:=17;
 menus[2].item[1]:='Complex Name';
 menus[2].item[2]:='Map File Name';
 menus[2].item[3]:='Minutes per Game Play';
 menus[2].item[4]:='Plays per Day';
 menus[2].item[5]:='Minutes Between Plays';
 menus[2].item[6]:='Total Minutes per Day';
 menus[2].item[7]:='Chat Hours';
 menus[2].item[8]:='Min Level for Kidnapping';
 menus[2].item[9]:='Days Before Deleted From Game';
 menus[2].item[10]:='Oracle Threshold Point';
 menus[2].item[11]:='Length of Frontier Log';
 menus[2].item[12]:='Game Status';
 menus[2].item[13]:='Min. Avg. Level for Attacks';
 menus[2].value[1]:='ZZEXLIA';
 menus[2].value[2]:='VIDLAND.MAP';
 menus[2].value[3]:='35';
 menus[2].value[4]:='3';
 menus[2].value[5]:='240';
 menus[2].value[6]:='120';
 menus[2].value[7]:='16:00 - 22:00';
 menus[2].value[8]:='4';
 menus[2].value[9]:='21';
 menus[2].value[10]:='30';
 menus[2].value[11]:='150';
 if SetupAborted then menus[2].value[12]:='First Install'
 else menus[2].value[12]:='In Progress';
 menus[2].value[13]:='4';
 menus[2].fg:=15;
 menus[2].bg:=3;
 menus[2].hifg:=15;
 menus[2].hibg:=0;
 menus[3].title:='Player Information/Overkill 1.20';
 menus[3].count:=8;
 menus[3].x:=12;
 menus[3].y:=7;
 menus[3].width:=36;
 menus[3].valwidth:=20;
 menus[3].item[1]:='Max Bases per Player';
 menus[3].item[2]:='Max Game Plays in Gaming Room';
 menus[3].item[3]:='Turns Until Hungry';
 menus[3].item[4]:='Starting Stats Total';
 menus[3].item[5]:='Starting Crystals';
 menus[3].item[6]:='Starting Long Range Weapon';
 menus[3].item[7]:='Starting Hand to Hand Weapon';
 menus[3].item[8]:='Starting Armor';
 menus[3].value[1]:='10';
 menus[3].value[2]:='10';
 menus[3].value[3]:='90';
 menus[3].value[4]:='60';
 menus[3].value[5]:='4000';
 menus[3].value[6]:='NIL';
 menus[3].value[7]:='NIL';
 menus[3].value[8]:='NIL';
 menus[3].fg:=15;
 menus[3].bg:=5;
 menus[3].hifg:=15;
 menus[3].hibg:=0;
end;
{ PickDirectory - Pick directory }
procedure PickDirectory(var TextStr:Str80);
begin
 SaveScreen(4);
 LTTT.X:=30;
 LTTT.Y:=9;
 LTTT.Lines:=9;
 LTTT.BoxType:=2;
 LTTT.BoxFCol:=15;
 LTTT.BoxBCol:=4;
 LTTT.BacCol:=4;
 LTTT.NorFCol:=15;
 LTTT.HiFCol:=14;
 LTTT.HiBCol:=0;
 LTTT.AllowEsc:=true;
 LTTT.End_Chars:=[#13,#27,'…'];
 Show_List(topics,30,13);
 if (L_Pick<>13) and (L_Char<>#27) then TextStr:=topics[L_Pick];
 RestoreScreen(4);
 DisposeScreen(4);
end;
{ EditStringField - Edit string field }
function EditStringField(Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte; Row:integer; TextStr:string;
 NameStr:string):string;
var Line:Str80;                   { Current line of text }
begin
 SaveScreen(4);
 RTTT.FCol:=PosY;
 RTTT.BCol:=Col;
 RTTT.PFcol:=Mode;
 RTTT.PBCol:=PosX;
 RTTT.BoxFCol:=Mode;
 RTTT.BoxBCol:=PosX;
 Line:=NameStr;
 if Row<0 then begin
  Row:=abs(Row);
  Read_String_Upper(Num,Idx,lo(Row),TextStr,1,Line);
  while length(Line)<1 do Read_String_Upper(Num,Idx,lo(Row),TextStr,1,Line);
  TextStr:=Upper(TextStr);
 end
 else begin
  Read_String(Num,Idx,lo(Row),TextStr,1,Line);
  while length(Line)<1 do Read_String(Num,Idx,lo(Row),TextStr,1,Line);
  TextStr:=Upper(TextStr);
 end;
 EditStringField:=Strip('B',' ',Line);
 RestoreScreen(4);
 DisposeScreen(4);
end;
{ EditIntField - Edit integer field }
function EditIntField(ColX:byte; RowY:byte; BoxFg:byte; BoxBg:byte; FldFg:byte; FldBg:byte;
  minval:longint; maxval:longint; Width:byte; 
  Prompt:string; deflt:longint):longint;
var Amt2:longint;                 { Amt2 }
begin
 SaveScreen(4);
 RTTT.FCol:=FldFg;
 RTTT.BCol:=FldBg;
 RTTT.PFcol:=BoxFg;
 RTTT.PBCol:=BoxBg;
 RTTT.BoxFCol:=BoxFg;
 RTTT.BoxBCol:=BoxBg;
 RTTT.Msg_FCol:=142;
 RTTT.Msg_BCol:=0;
 RTTT.Msg_Line:=24;
 Amt2:=deflt;
 Read_LongInt(ColX,RowY,Width,Prompt,1,Amt2,minval,maxval);
 EditIntField:=Amt2;
 RestoreScreen(4);
 DisposeScreen(4);
end;
{ PickFromList - Pick from list }
procedure PickFromList(ColX:byte; RowY:byte; ItemCnt:byte; Items:Tarray_1_10_of_string_20_;
  BoxFg:byte; BoxBg:byte; HiFg:byte; HiBg:byte;
 var 
  OutVal:Str80);                  { Out value }
begin
 SaveScreen(4);
 LTTT.X:=ColX;
 LTTT.Y:=RowY;
 if ItemCnt<4 then LTTT.Lines:=ItemCnt
 else LTTT.Lines:=4;
 LTTT.BoxType:=2;
 LTTT.BoxFCol:=BoxFg;
 LTTT.BoxBCol:=BoxBg;
 LTTT.BacCol:=BoxBg;
 LTTT.NorFCol:=BoxFg;
 LTTT.HiFCol:=HiFg;
 LTTT.HiBCol:=HiBg;
 LTTT.AllowEsc:=true;
 LTTT.End_Chars:=[#13,#27,'…'];
 Show_List(Items,20,ItemCnt);
 if L_Char<>#27 then OutVal:=Items[L_Pick];
 RestoreScreen(4);
 DisposeScreen(4);
end;
{ ShowProgressBar - Show progress bar }
procedure ShowProgressBar(Num:byte; Idx:byte; Amt:longint; Cost:longint);
var I:byte;
 Factor:real;                     { Factor }
 J:byte;
begin
 if Cost=0 then begin
  GotoXY(Num,Idx);
  for I:=1 to 50 do write('°');
  GotoXY(Num+20,Idx-1);
  write('[  0%]');
 end
 else begin
  Factor:=Cost/Amt;
  J:=trunc(50.0*Factor);
  GotoXY(Num,Idx);
  TextColor(14);
  for I:=1 to J do write('Û');
  GotoXY(Num+21,Idx-1);
  write(trunc(Factor*100.0):3);
  Delay(25);
 end;
end;
{ GenerateMapFiles - Generate map files }
procedure GenerateMapFiles;
var Done:boolean;                 { Loop termination flag }
 I:byte;
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 J:byte;
 K:byte;
 Cost:longint;                    { Cost }
 fill10:array[1..82] of byte;     { Preserve data segment spacing }
 fill62:byte;                     { Preserve data segment spacing }
 Rec:searchrec;                   { Record }
 BinFile:file;                    { Bin file handle }
 Idx:word;                        { Selected entry number }
 Num:word;
 Code:word;                       { Numeric result or status code }
 Tmp:word;
 Slot:word;                       { Slot }
 PosX:word;                       { Position x }
 PosY:word;                       { Position y }
 I2:word;
 I3:word;
begin
 randomize;
 DrawShadowBox(12,8,65,15,15,1,2);
 TextColor(15);
 TextBackground(1);
 GotoXY(12,10);
 write('Ì');
 for I:=13 to 64 do write('Í');
 write('¹');
 GotoXY(24,9);
 TextColor(14);
 write('Operation: Overkill v1.20 Setup');
 TextColor(15);
 GotoXY(14,11);
 if SetupAborted then ConfirmAction:=true;
 if ConfirmAction then begin
  write('Resetting : ');
  J:=26;
 end
 else begin
  write('Checking For : ');
  J:=29;
 end;
 ShowProgressBar(14,13,100,0);
 K:=11;
 if ConfirmAction then begin
  FindFirst(DataPath+'*.OO',32,Rec);
  while doserror=0 do begin
   assign(f_any,DataPath+Rec.name);
   rewrite(f_any,128);
   close(f_any);
   erase(f_any);
   FindNext(Rec);
  end;
 end;
 Cost:=0;
 GotoXY(J,K);
 TextColor(14);
 write('Ship Data File                     ');
 if not FileExists(DataPath+shipfn) or ConfirmAction then begin
  assign(f_r33,DataPath+shipfn);
  rewrite(f_r33);
  r_r33.p1.x:=RandByte(23)+1;
  r_r33.p1.y:=RandByte(28)+1;
  r_r33.p1.z:=2;
  r_r33.p2.x:=RandByte(23)+1;
  r_r33.p2.y:=RandByte(28)+1;
  r_r33.p2.z:=5;
  r_r33.p3.x:=RandByte(23)+1;
  r_r33.p3.y:=RandByte(28)+1;
  r_r33.p3.z:=RandByte(5);
  r_r33.p4.x:=RandByte(23)+1;
  r_r33.p4.y:=RandByte(28)+1;
  r_r33.p4.z:=RandByte(5);
  r_r33.f12:=0;
  r_r33.f13:=0;
  r_r33.f14:=0;
  r_r33.f15:=0;
  r_r33.f17:=0;
  r_r33.f19:=0;
  r_r33.f21:=0;
  r_r33.f22:=2;
  r_r33.f23:=0;
  r_r33.f24:=0;
  r_r33.f25:=lo(day);
  r_r33.f26:=0;
  for Amt:=1 to 5 do r_r33.f28[word(Amt)]:=RandByte(26);
  write(f_r33,r_r33);
  ShowProgressBar(14,13,47015,Cost+36);
  close(f_r33);
 end;
 Cost:=Cost+36;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 TextColor(14);
 write('Overkill Data File                 ');
 if not FileExists(DataPath+overkillfn) or ConfirmAction then begin
  assign(f_r65,DataPath+overkillfn);
  rewrite(f_r65);
  r_r65.f0:=true;
  r_r65.f1:=true;
  r_r65.f2:=true;
  r_r65.f3:='';
  r_r65.f24:='';
  write(f_r65,r_r65);
  ShowProgressBar(14,13,47015,Cost+65);
  close(f_r65);
 end;
 Cost:=Cost+65;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 TextColor(14);
 write('Control File                       ');
 if not FileExists(DataPath+controlfn) or ConfirmAction then begin
  assign(f_r43,DataPath+controlfn);
  rewrite(f_r43);
  r_r43.f0:=RandByte(2)+27;
  r_r43.f1:=RandByte(3);
  for Amt:=1 to 9 do r_r43.f2[word(Amt)]:=RandByte(3)+13;
  if FileExists(DataPath+monstersfn) then begin
   assign(f_r631,DataPath+monstersfn);
   reset(f_r631);
   seek(f_r631,0);
   read(f_r631,r_r631);
   for Amt:=1 to 5 do MonsterCntLvl1[word(Amt)]:=r_r631.f45[word(Amt)];
   Total:=0;
   repeat
    inc(Total,1);
    repeat
     case word(Total) of
      1: Amt:=RandByte(MonsterCntLvl1[1])+10;
      2: Amt:=RandByte(MonsterCntLvl2)+50;
      3: Amt:=RandByte(MonsterCntLvl3)+100;
      4: Amt:=RandByte(MonsterCntLvl4)+150;
      5: Amt:=RandByte(MonsterCntLvl5)+200;
     end;
     seek(f_r631,Amt);
     read(f_r631,r_r631);
    until not r_r631.f59 and (length(r_r631.f0)>0);
    r_r43.f11[word(Total)]:=word(Amt);
   until Total=5;
   close(f_r631);
  end;
  for Amt:=1 to 11 do begin
   r_r43.f21[word(Amt)][1]:=0;
   r_r43.f21[word(Amt)][2]:=0;
  end;
  for Amt:=1 to 11 do
   repeat
    I:=RandByte(11);
    Total:=0;
    Done:=true;
    repeat
     inc(Total,1);
     if r_r43.f21[word(Total)][1]=I then Done:=false;
    until (Total=11) or not Done;
    if Done then r_r43.f21[word(Amt)][1]:=I;
   until Done;
  for Amt:=1 to 11 do
   repeat
    I:=RandByte(11);
    Total:=0;
    Done:=true;
    repeat
     inc(Total,1);
     if r_r43.f21[word(Total)][2]=I then Done:=false;
    until (Total=11) or not Done;
    if Done then r_r43.f21[word(Amt)][2]:=I;
   until Done;
  write(f_r43,r_r43);
  ShowProgressBar(14,13,47015,Cost+43);
  close(f_r43);
 end;
 Cost:=Cost+43;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Nukem Data File                   ');
 if not FileExists(DataPath+nukemfn) or ConfirmAction then begin
  assign(f_wpn,DataPath+nukemfn);
  rewrite(f_wpn);
  for Amt:=0 to 30 do begin
   r_wpn.f0:=0;
   r_wpn.f1:=0;
   r_wpn.f2:=0;
   r_wpn.f3:=0;
   r_wpn.dmg[1]:=0;
   r_wpn.dmg[2]:=0;
   r_wpn.dmg[3]:=0;
   if Amt=0 then begin
    r_wpn.f0:=4;
    r_wpn.f1:=RandByte(24);
    r_wpn.f2:=RandByte(29);
    r_wpn.f3:=RandByte(5);
   end;
   seek(f_wpn,Amt);
   write(f_wpn,r_wpn);
  end;
  close(f_wpn);
 end;
 Cost:=Cost+310;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Prison Data File                 ');
 if not FileExists(DataPath+prisonfn) or ConfirmAction then begin
  assign(f_r24,DataPath+prisonfn);
  rewrite(f_r24);
  for Amt:=1 to 9 do begin
   r_r24.f0:='';
   r_r24.f21:=chr(Amt+64);
   r_r24.f22:=0;
   seek(f_r24,Amt);
   write(f_r24,r_r24);
  end;
  close(f_r24);
 end;
 Cost:=Cost+240;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Squadrons Record File             ');
 if not FileExists(DataPath+squadronfn) or ConfirmAction then begin
  assign(f_r57,DataPath+squadronfn);
  rewrite(f_r57);
  r_r57.f0:='';
  r_r57.f21:='';
  r_r57.f42:='';
  r_r57.f53:=0;
  for Amt:=1 to 10 do begin
   seek(f_r57,Amt);
   ShowProgressBar(14,13,47015,Cost+627);
   write(f_r57,r_r57);
  end;
  close(f_r57);
 end;
 Cost:=Cost+627;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Bank Records File                 ');
 if not FileExists(DataPath+bankfn) or ConfirmAction then begin
  assign(f_inv,DataPath+bankfn);
  r_inv.f0:='NOBODY';
  r_inv.f21:=0;
  r_inv.f25:=0;
  r_inv.f26:=0;
  r_inv.f27:=0;
  r_inv.f28:=0;
  r_inv.f32:=0;
  r_inv.f36:=0;
  r_inv.f38:=true;
  if FileExists(DataPath+bankfn) then begin
   reset(f_inv);
   for Amt:=0 to 100 do begin
    seek(f_inv,Amt);
    read(f_inv,r_inv);
    r_inv.f21:=0;
    r_inv.f27:=0;
    r_inv.f28:=0;
    r_inv.f32:=0;
    r_inv.f36:=0;
    r_inv.f38:=true;
    seek(f_inv,Amt);
    write(f_inv,r_inv);
   end;
  end
  else begin
   rewrite(f_inv);
   for Amt:=0 to 100 do begin
    seek(f_inv,Amt);
    write(f_inv,r_inv);
   end;
  end;
  close(f_inv);
 end;
 Cost:=Cost+3939;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Hall-Of-Fame Data File            ');
 if not FileExists(DataPath+famefn) then begin
  assign(f_r1022,DataPath+famefn);
  rewrite(f_r1022);
  r_r1022.f0:=0;
  r_r1022.f4:='';
  r_r1022.f25:=0;
  r_r1022.f29:='';
  r_r1022.f50:=0;
  r_r1022.f51:='';
  r_r1022.f72:=0;
  r_r1022.f74:='';
  r_r1022.f95:=0;
  r_r1022.f96:='';
  r_r1022.f117:=0;
  r_r1022.f118:='';
  r_r1022.f139:=0;
  r_r1022.f141:='';
  r_r1022.f162:=0;
  r_r1022.f166:='';
  r_r1022.f187:=0;
  r_r1022.f191:='';
  for Amt:=1 to 10 do r_r1022.f212[word(Amt)]:='';
  write(f_r1022,r_r1022);
  close(f_r1022);
 end;
 Cost:=Cost+1022;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Bases Data File                   ');
 if not FileExists(DataPath+basesfn) or ConfirmAction then begin
  assign(f_base,DataPath+basesfn);
  rewrite(f_base);
  r_base.f0:='';
  r_base.f21:=0;
  r_base.f22:=0;
  r_base.f23:=0;
  r_base.f24:=0;
  r_base.f27:=0;
  r_base.f29:='';
  r_base.f32:='';
  r_base.f53:=false;
  r_base.f54:=0;
  r_base.f26:=0;
  for Amt:=1 to 40 do begin
   seek(f_base,Amt);
   if Amt mod 5=0 then ShowProgressBar(14,13,47015,Amt*56+Cost);
   write(f_base,r_base);
  end;
  close(f_base);
 end;
 Cost:=Cost+2255;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Items Data File                   ');
 if not FileExists(DataPath+itemsfn) or ConfirmAction then begin
  assign(f_items,DataPath+itemsfn);
  rewrite(f_items);
  r_arm.f0:='0';
  r_arm.f1:=0;
  r_arm.f5:=0;
  r_arm.f6:=0;
  r_arm.f7:=0;
  r_arm.f8:=1;
  r_arm.f9:=0;
  r_arm.f11:=0;
  for Amt:=1 to 300 do begin
   seek(f_items,Amt);
   if Amt mod 10=0 then ShowProgressBar(14,13,47015,Amt*13+Cost);
   write(f_items,r_arm);
  end;
  close(f_items);
 end;
 Cost:=Cost+3913;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('E-Mail Messages File              ');
 if not FileExists(DataPath+emailfn) or ConfirmAction then begin
  assign(f_mail,DataPath+emailfn);
  rewrite(f_mail);
  r_mail.f0:='';
  r_mail.f21:='';
  r_mail.f42:='';
  r_mail.f63:='';
  r_mail.f104:=0;
  r_mail.f105:=0;
  r_mail.f106:=0;
  for Total:=1 to 20 do r_mail.f108[word(Total)]:='';
  write(f_mail,r_mail);
  close(f_mail);
 end;
 Cost:=Cost+1728;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Inform Data File                  ');
 if not FileExists(DataPath+informfn) or ConfirmAction then begin
  assign(f_info,DataPath+informfn);
  rewrite(f_info);
  r_info.f41:='';
  r_info.f62:='';
  r_info.f83:=#0;
  r_info.f0:='';
  r_info.f84:='';
  write(f_info,r_info);
  close(f_info);
 end;
 Cost:=Cost+125;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Users Data File                   ');
 if not FileExists(DataPath+userfn) or ConfirmAction then begin
  assign(f_player,DataPath+userfn);
  rewrite(f_player);
  player.f0:='';
  player.f21:='';
  player.f52:='';
  player.f63:=false;
  player.f64:=true;
  player.f65:=true;
  player.f66:=false;
  player.f67:=900;
  player.f69:=1;
  player.f70:=0;
  for Total:=1 to 3 do player.f71[word(Total)]:=0;
  player.f77:=Str_to_Long(menus[3].value[5]);
  player.f81:=0;
  player.f85:=0;
  player.f86:=0;
  player.f93:='';
  player.f114:=0;
  player.f115:=0;
  player.f116:=0;
  player.f117:=0;
  for Total:=1 to 2 do begin
   player.f118[word(Total)]:=0;
   player.f120[word(Total)]:=0;
   player.f122[word(Total)]:=0;
  end;
  for Total:=1 to 2 do player.f126[word(Total)]:=0;
  player.f130:=0;
  for Total:=1 to 3 do player.f87[word(Total)]:=0;
  for Total:=1 to 11 do begin
   player.projs[word(Total)].on:=false;
   player.projs[word(Total)].n:=0;
  end;
  player.f131:=0;
  for Total:=1 to 3 do begin
   player.f132[word(Total)]:=0;
   player.f138[word(Total)]:=0;
  end;
  for Total:=0 to 7 do
   if menus[3].value[6]=Upper(handnames[word(Total)]) then begin
    player.f132[1]:=I;
    case I of
     0,1,2,3: player.f134:=0;
     4,5: player.f134:=2;
     6: player.f134:=3;
    end;
    if I>3 then player.f136:=50;
   end;
  for Total:=0 to 15 do
   if menus[3].value[7]=Upper(handnames[word(Total)]) then begin
    player.f138[1]:=I;
    case I of
     8,9: player.f140:=1;
     10,11: player.f140:=2;
     12,13: player.f140:=3;
    end;
    if I>3 then player.f142:=50;
   end;
  for Total:=1 to 2 do player.f144[word(Total)]:=0;
  for Total:=0 to 5 do
   if menus[3].value[8]=Upper(armournames[word(Total)]) then begin
    player.f144[1]:=I;
    case I of
     0: player.f146:=0;
     1: player.f146:=50;
     2: player.f146:=85;
     3: player.f146:=110;
     4: player.f146:=150;
    end;
   end;
  for Total:=1 to 12 do player.f149[word(Total)]:=0;
  player.f148:=0;
  for Total:=1 to 12 do player.f161[word(Total)]:=0;
  player.f173:=0;
  player.f175:=10;
  player.f176:=0;
  player.f177:=0;
  player.f181:=0;
  for Total:=1 to 9 do player.f185[word(Total)]:=0;
  player.f216:=0;
  player.f218:='';
  player.f299:=false;
  player.f300:=false;
  player.f301:=0;
  player.f303:=0;
  player.f305:=0;
  for Amt:=0 to 100 do begin
   ShowProgressBar(14,13,47015,Amt*310+Cost);
   write(f_player,player);
  end;
  player.f0:='GATE GUARD';
  player.f21:='CYBERVEX III';
  player.f52:='UNKNOWN›ž';
  player.f63:=false;
  player.f64:=true;
  player.f65:=true;
  player.f66:=false;
  player.f67:=900;
  player.f69:=1;
  player.f70:=0;
  for Total:=1 to 3 do player.f71[word(Total)]:=0;
  player.f77:=Str_to_Long(menus[3].value[5]);
  player.f81:=0;
  player.f85:=3;
  player.f86:=3;
  player.f93:='CyberVex III';
  player.f114:=0;
  player.f115:=0;
  player.f116:=0;
  for Total:=1 to 2 do begin
   player.f118[word(Total)]:=35;
   player.f120[word(Total)]:=35;
   player.f122[word(Total)]:=35;
  end;
  for Total:=1 to 2 do player.f126[word(Total)]:=100;
  player.f130:=0;
  player.f87[1]:=10;
  player.f89:=10;
  player.f91:=0;
  for Total:=1 to 11 do begin
   player.projs[word(Total)].on:=false;
   player.projs[word(Total)].n:=0;
  end;
  if FileExists(DataPath+'TOURNEY.OO') then begin
   assign(BinFile,'OW1.DOS');
   GetFAttr(BinFile,I3);
   if I3 and 2<>0 then player.projs[1].on:=true;
  end;
  player.f131:=0;
  for Total:=1 to 3 do begin
   player.f132[word(Total)]:=0;
   player.f138[word(Total)]:=0;
  end;
  for Total:=0 to 7 do
   if (menus[3].value[7]=Upper(handnames[word(Total)])) or ((menus[3].value[7]='NIL') and (Total=0)) then begin
    player.f132[1]:=word(Total);
    case word(Total) of
     0,1,2,3: player.f134:=0;
     4,5: player.f134:=2;
     6: player.f134:=3;
    end;
    if Total>3 then player.f136:=50;
   end;
  if player.f132[1]<4 then begin
   player.f132[1]:=4;
   player.f134:=2;
   player.f136:=100;
  end;
  for Total:=8 to 15 do
   if (menus[3].value[6]=Upper(handnames[word(Total)])) or ((menus[3].value[6]='NIL') and (Total=0)) then begin
    player.f138[1]:=word(Total);
    case word(Total) of
     0: player.f140:=0;
     8,9: player.f140:=1;
     10,11: player.f140:=2;
     12,13: player.f140:=3;
    end;
    if Total>3 then player.f142:=50;
   end;
  if player.f138[1]<10 then begin
   player.f138[1]:=10;
   player.f140:=2;
   player.f142:=100;
  end;
  for Total:=1 to 2 do player.f144[word(Total)]:=0;
  for Total:=0 to 5 do
   if (menus[3].value[8]=Upper(armournames[word(Total)])) or ((menus[3].value[8]='NIL') and (Total=0)) then begin
    player.f144[1]:=word(Total);
    case word(Total) of
     0: player.f146:=0;
     1: player.f146:=50;
     2: player.f146:=85;
     3: player.f146:=110;
     4: player.f146:=150;
    end;
   end;
  if player.f144[1]<3 then begin
   player.f144[1]:=3;
   player.f146:=100;
  end;
  for Total:=1 to 12 do player.f149[word(Total)]:=0;
  for Total:=1 to 12 do player.f161[word(Total)]:=0;
  player.f149[1]:=24;
  player.f149[2]:=6;
  player.f161[2]:=8;
  player.f148:=0;
  player.f173:=0;
  player.f175:=10;
  player.f176:=0;
  player.f177:=0;
  player.f181:=0;
  player.f117:=0;
  for Total:=1 to 9 do player.f185[word(Total)]:=0;
  player.f216:=0;
  player.f218:='';
  player.f299:=false;
  player.f300:=false;
  player.f301:=0;
  player.f303:=0;
  player.f305:=0;
  seek(f_player,0);
  write(f_player,player);
  close(f_player);
  writeln;
 end;
 Cost:=Cost+31007;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Messages File                   ');
 if not FileExists(DataPath+messagesfn) or ConfirmAction then begin
  assign(f_msgf,DataPath+messagesfn);
  rewrite(f_msgf);
  r_msgf.f0:='';
  r_msgf.f41:='';
  r_msgf.f62:=0;
  r_msgf.f63:='';
  r_msgf.f84:=0;
  for Total:=1 to 20 do r_msgf.f85[word(Total)]:='';
  write(f_msgf,r_msgf);
  close(f_msgf);
 end;
 Cost:=Cost+1705;
 ShowProgressBar(14,13,47015,Cost);
 GotoXY(J,K);
 write('Frontier Log Record File          ');
 if not FileExists(DataPath+frontierfn) or ConfirmAction then begin
  GetTime(Slot,PosX,PosY,I2);
  GetDate(Idx,Num,Code,Tmp);
  assign(f_front,DataPath+frontierfn);
  rewrite(f_front);
  r_front.f0:='N';
  r_front.f1:='[[ Frontier Log initialized on '+IntToStr(Num)+'/'+IntToStr(Code)+'/'+IntToStr(Idx)+' - '+
  IntToStr(Slot)+':'+IntToStr(PosX)+' ]]';
  write(f_front,r_front);
  if FileExists(DataPath+'TOURNEY.OO') then begin
   assign(BinFile,'OW1.DOS');
   GetFAttr(BinFile,I3);
   if I3 and 2<>0 then begin
    r_front.f0:='N';
    r_front.f1:='TOURNAMENT GAME OFFICIALLY INITIALIZED';
    seek(f_front,2);
    write(f_front,r_front);
   end;
  end;
  close(f_front);
 end;
 GotoXY(J,K);
 write('Supply Room Inventory File        ');
 if not FileExists(DataPath+supplyfn) then begin
  assign(f_r54,DataPath+supplyfn);
  rewrite(f_r54);
  for Amt:=1 to 15 do r_r54.f0[word(Amt)]:=0;
  for Amt:=1 to 12 do r_r54.f15[word(Amt)]:=0;
  for Amt:=1 to 2 do r_r54.f47[word(Amt)]:=0;
  for Amt:=1 to 5 do r_r54.f49[word(Amt)]:=0;
  write(f_r54,r_r54);
  close(f_r54);
 end;
 ShowProgressBar(14,13,47015,47015);
 DrawShadowBox(20,18,58,20,15,1,1);
 GotoXY(24,19);
 write('Data File Verification Complete');
 Delay(2000);
 RestoreScreen(2);
end;
{ WriteDoorBatch - Write door batch }
procedure WriteDoorBatch;
var Line:string;                  { Current line of text }
 Buf:string;
 I:byte;
 J:byte;
 K:byte;
 TmpStr:Str80;
begin
 assign(WorkTextFile,'OOIIDOOR.BAT');
 rewrite(WorkTextFile);
 Line:='OOSETUP.EXE';
 Line:=FExpand(Line);
 Buf:=File_Directory(Line);
 writeln(WorkTextFile,'CD',Buf);
 Line:=menus[1].value[5];
 Buf:=File_Directory(Line);
 I:=0;
 repeat
  I:=I+1;
 until (Strip('B',' ',menus[1].value[4])=Strip('B',' ',topics[I])) or (I>13);
 case I of
  5,10,11: begin
   if ConfigFileName='OOCONFIG.DAT' then writeln(WorkTextFile,'OOINFO ',I,' ',Line,' 1')
   else writeln(WorkTextFile,'OOINFO '+ConfigFileName+' ',I,' ',Line,' 1');
  end;
  1..4,6..8,12: begin
   if ConfigFileName='OOCONFIG.DAT' then writeln(WorkTextFile,'OOINFO ',I,' ',Line)
   else writeln(WorkTextFile,'OOINFO '+ConfigFileName+' ',I,' ',Line);
  end;
  9: begin
   DrawShadowBox(9,3,71,5,14,1,1);
   TextColor(14);
   TextBackground(1);
   GotoXY(11,4);
   write('Please select the COM Port for your GT Power System...');
   picks[1]:='COM 1';
   picks[2]:='COM 2';
   picks[3]:='COM 3';
   picks[4]:='COM 4';
   PickFromList(36,12,4,picks,15,1,14,1,TmpStr);
   for J:=1 to 4 do if picks[J]=TmpStr then K:=J;
   if ConfigFileName='OOCONFIG.DAT' then writeln(WorkTextFile,'OOINFO ',I,' ',Line,' ',K)
   else writeln(WorkTextFile,'OOINFO '+ConfigFileName+' ',I,' ',Line,' ',K);
  end;
 end;
 if ConfigFileName='OOCONFIG.DAT' then begin
  writeln(WorkTextFile,'MAINTOO');
  writeln(WorkTextFile,'OOII');
 end
 else begin
  writeln(WorkTextFile,'MAINTOO '+ConfigFileName);
  writeln(WorkTextFile,'OOII '+ConfigFileName);
 end;
 writeln(WorkTextFile,'CD',Buf);
 close(WorkTextFile);
 msg[1]:='Since  this is a fresh  installation  of Operation: Overkill, a batch';
 msg[2]:='file for your BBS Type has been created and placed in this directory.';
 msg[3]:='This file (OOIIDOOR.BAT) may need some modifications before used with';
 msg[4]:='your BBS.  Therefore, it is recommended that  you examine the  manual';
 msg[5]:='for OOINFO before using this batch file.';
 msg[6]:='  ';
 msg[7]:='If you find that your BBS system is not supported by Operation:';
 msg[8]:='Overkill, the author may be able to assist you.';
 msg[9]:='';
 msg[10]:='';
 if menus[1].value[8]='YES' then begin
  msg[9]:='Also, additional batch files will need to be  created for each node';
  msg[10]:='of your system.  OOSETUP can only generate one of these batch files.';
 end;
 ShowPopupMsg(msg,'[ OVERKILL BATCH FILE CREATED ]');
end;
{ FlushKeyBuffer - Flush key buffer }
procedure FlushKeyBuffer;
var Regs:registers;               { Regs }
begin
 Regs.ax:=3078;
 Regs.dx:=255;
 Intr(33,Regs);
end;
end.
