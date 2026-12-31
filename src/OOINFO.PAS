{ =========================================================================== }
{  OOINFO.PAS                                                                 }
{  Operation: Overkill II v1.20 - BBS Drop File Converter                     }
{ =========================================================================== }
{$S+,I+,R-,B-,V-,G-}
program ooinfo;
uses oocrt;
type
 TRec_0_1CCD_108=record f0:string[10]; { +0x00 unknown }
   f11:char; { +0x0B unknown }
   x12:array[1..1] of byte; { +0x0C reserved span }
   f13:array[1..5] of char; { +0x0D unknown }
   f18:array[1..5] of { +0x12 array data }
  char; x23:array[1..61] of byte; { +0x17 reserved span }
   f84:array[1..25] of char; { +0x54 unknown }
   f109:integer; { +0x6D unknown }
   x111:array[1..14] of byte; { +0x6F reserved span }
   f125:char;  { +0x7D unknown }
  x126:array[1..2] of byte; { +0x7E reserved span }
   end;
 TRec_0_2E73_1B08=record f0:string[56]; { +0x00 unknown }
   f57:integer; { +0x39 unknown }
   x59:array[1..96] of byte; { +0x3B reserved span }
   f155:string; { +0x9B unknown }
   x411:array[1..280] of byte;  { +0x19B reserved span }
  f691:byte; { +0x2B3 unknown }
   x692:array[1..1] of byte; { +0x2B4 reserved span }
   f693:boolean; { +0x2B5 unknown }
   f694:boolean; { +0x2B6 unknown }
   f695:integer; { +0x2B7 unknown }
   x697:array[1..12] of byte; { +0x2B9 reserved span }
   f709:byte;  { +0x2C5 unknown }
  x710:array[1..6148] of byte; { +0x2C6 reserved span }
   end;
 TRec_0_2E73_1C08=record f0:string[80]; { +0x00 unknown }
   f81:string[46]; { +0x51 unknown }
   end;
 Str80=string[80];
 Str25=string[25];
var
 DropFile:text;                       { Input BBS drop file text handle }
 DropPath:string[80];                 { Directory containing BBS drop file }
 NodeStr:string[4];                   { BBS node number string }
 BbsTypeCode:byte;                    { Numeric BBS drop-file format code }
 DataDirPath:string[80];              { Output directory for BBSINFO.OO }
 DropLineBuf:string[80];              { Scratch line buffer for drop file }
 ValErrCode:integer;                  { Numeric conversion error code }
 IsConfigPathArg:boolean;             { True if param 1 is a config filename }
 CallerName:string[80];               { Caller name extracted from drop file }
 CallerComPort:byte;                  { COM port number (0 = local mode) }
 CallerBaudRate:longint;              { Connect baud rate (0 = local mode) }
 CallerTimeLeft:integer;              { Caller minutes remaining on BBS }
 CallerAnsiFlag:char;                 { Y = ANSI graphics, N = ASCII only }
{ Print the command line options for OOINFO. }
procedure ShowInfoUsage;
var Buf:string;
 I:integer;
 J:integer;
begin
 ClrScr;
 TextColor(9);
 writeln('ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
 for J:=1 to 20 do writeln('³                                                                           ³');
 write('ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
 Window(3,3,79,22);
 TextColor(10);
 writeln('                          [[ HELP FOR OOINFO ]]');
 TextColor(15);
 writeln;
 writeln('  OOINFO <BBS type #> <Directory of BBS Drop-file> <NODE # (optional)>');
 TextColor(14);
 writeln;
 writeln('1 - SFDOORS.DAT  (SpitFire)            7 - CHAIN.TXT    (WWIV)');
 writeln('2 - DOOR.SYS     (Gap,Wildcat!,VBBS)   8 - INFO.BBS     (Phoenix)');
 writeln('3 - GTUSER.BBS   (!GTPower 16.x)       9 - GTUSER.BBS   (!GT Power 15.1)');
 writeln('4 - PCBOARD.SYS  (PCBoard 14.5)       10 - DORINFOx.DEF (*RemoteAccess)');
 writeln('5 - DORINFOx.DEF (*RBBS)              11 - DORINFOx.DEF (*QuickBBS)');
 writeln('6 - CALLINFO.BBS (WildCat! 2.x)       12 - CONFIG.SL2   (SearchLight)');
 writeln;
 TextColor(15);
 write('Type a number key for a specified batch file example: ');
 readln(Buf);
 val(Buf,J,I);
 if I<>0 then begin
  writeln;
  TextColor(12);
  writeln('Invalid option.');
  Window(1,1,80,25);
  GotoXY(1,23);
  halt;
 end;
 writeln;
 TextColor(11);
 writeln('CD\OOII');
 case J of
  1: writeln('OOINFO 1 \SPITFIRE\');
  2: writeln('OOINFO 2 \WILDCAT3\');
  3: writeln('OOINFO 3 \GTPOWER15\ 1   ''1 for Com1, 2 for Com2');
  4: writeln('OOINFO 4 \PCBOARD\');
  5: writeln('OOINFO 5 \RBBS\ 1');
  6: writeln('OOINFO 6 \WILDCAT2\');
  7: writeln('OOINFO 7 \WWIV\');
  8: writeln('OOINFO 8 \PHOENIX\');
  9: writeln('OOINFO 9 \GTPOWER16\ 1   ''1 for Com1, 2 for Com2');
  10: writeln('OOINFO 10 \REMOTEA\ 1');
  11: writeln('OOINFO 11 \QUICKBBS\ 1');
  12: writeln('OOINFO 12 \SLIGHT\');
 end;
 writeln('MAINTOO');
 writeln('OOII');
 writeln;
 TextColor(15);
 writeln(' Consult the OOINFO documentation for further details on each parameter.');
 Window(1,1,80,25);
 GotoXY(1,23);
 halt;
end;
{ InfoFatalError - Info fatal error }
procedure InfoFatalError(Num:byte);
var Buf:string[80];
begin
 writeln;
 Buf:=paramstr(1);
 if (length(Buf)>0) and ((Buf[2]='?') or (Buf[1]='?')) then Num:=5;
 TextColor(14);
 case Num of
  1: writeln('Error: Lacking parameter values.');
  2: writeln('Error: Invalid BBS type.');
  3: writeln('Error: Invalid Node number.');
  4: writeln('Error: BBS information file not found with given directory.');
  5: ShowInfoUsage;
 end;
 writeln;
 TextColor(15);
 if Num<>5 then begin
  writeln('Consult OOINFO.DOC for more details on each parameter or use the command');
  writeln('line of "OOINFO ?" for quick help.');
 end;
 Delay(2000);
 halt;
end;
{ InfoUpStr - Info up string }
function InfoUpStr(TextStr:Str80):Str80;
var I:integer;
begin
 for I:=1 to length(TextStr) do TextStr[I]:=upcase(TextStr[I]);
 InfoUpStr:=TextStr;
end;
{ InfoStrToLong - Info string to long }
function InfoStrToLong(TextStr:Str25):longint;
var Amt:longint;                  { Amount under consideration }
 I:integer;
begin
 val(TextStr,Amt,I);
 InfoStrToLong:=Amt;
 if I<>0 then writeln('STI Error: "'+TextStr+'" at ',I);
end;
{ InfoPathMissing - Info path missing }
function InfoPathMissing(TextStr:Str80):boolean;
var TxtFile:text;                 { Text file handle }
 Found:boolean;                   { Indicates a matching entry }
 I:byte;
 J:byte;
 Buf:Str80;
begin
 TextStr:=InfoUpStr(TextStr);
 Found:=false;
 Buf:=TextStr;
 J:=0;
 I:=0;
 if (Buf[2]=':') and (Buf[3]<>'\') then Buf:='Z:\A\Reall\Y\Ba\DPa\th\ToTe.st';
 while not Found do begin
  I:=pos('\',Buf);
  if I>0 then begin
   J:=J+I;
   delete(Buf,1,I);
  end
  else Found:=true;
 end;
 if J>0 then begin
  delete(TextStr,J+1,length(TextStr)-J);
  TextStr:=TextStr+'OOPATHT.EST';
  assign(TxtFile,TextStr);
  {$I-}rewrite(TxtFile){$I+};
  {$I-}close(TxtFile){$I+};
  if (ioresult<>0) and (TextStr<>'NONE') then InfoPathMissing:=true
  else begin
   InfoPathMissing:=false;
   {$I-}erase(TxtFile){$I+};
  end;
 end
 else InfoPathMissing:=false;
end;
{ InfoTrimStr - Info trim string }
function InfoTrimStr(TextStr:Str80):Str80;
var I:integer;
begin
 InfoTrimStr:='';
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
  InfoTrimStr:=copy(TextStr,1,I);
 end;
end;
{ InfoStripComment - Info strip comment }
function InfoStripComment(TextStr:Str80):Str80;
var Buf:string;
begin
 Buf:=TextStr;
 Buf:=InfoTrimStr(Buf);
 if Buf[1]='|' then Buf:='NOPE'
 else begin
  if pos('|',Buf)>0 then delete(Buf,pos('|',Buf),length(Buf)-pos('|',Buf)+1);
  Buf:=InfoTrimStr(Buf);
  if length(Buf)<1 then Buf:='NOPE';
 end;
 InfoStripComment:=Buf;
end;
{ InfoReadConfig - Info read config }
procedure InfoReadConfig;
var TxtFile:text;                 { Text file handle }
 I:byte;
 Buf:Str80;
 TmpStr:Str80;
 Found:boolean;                   { Indicates a matching entry }
begin
 IsConfigPathArg:=false;
 if paramcount<2 then InfoFatalError(1);
 TmpStr:=paramstr(1);
 if not (TmpStr[1] in ['1'..'9']) then IsConfigPathArg:=true
 else TmpStr:='OOCONFIG.DAT';
 TmpStr:=InfoUpStr(TmpStr);
 assign(TxtFile,TmpStr);
 {$I-}reset(TxtFile){$I+};
 if ioresult<>0 then begin
  writeln;
  TextColor(140);
  write(TmpStr);
  TextColor(14);
  writeln(' configuration file not found!');
  TextColor(15);
  halt;
 end
 else begin
  I:=0;
  while not eof(TxtFile) do begin
   inc(I);
   Found:=false;
   while not eof(TxtFile) and not Found do begin
    readln(TxtFile,Buf);
    Buf:=InfoStripComment(Buf);
    if Buf<>'NOPE' then Found:=true;
   end;
   case I of
    10: begin
     if Buf[1]='D' then directvideo:=true
     else directvideo:=false;
    end;
    32: DataDirPath:=Buf;
   end;
  end;
 end;
 if InfoPathMissing(DataDirPath+'TEST.FIL') then begin
  writeln;
  TextColor(12);
  writeln('Invalid Data Path found in '+TmpStr+'.');
  halt;
 end;
end;
{ ReadSpitfireDrop - Read spitfire drop }
procedure ReadSpitfireDrop;
var I:byte;
 Buf:string[1];
begin
 writeln('SpitFire');
 assign(DropFile,DropPath+'SFDOORS.DAT');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 for I:=1 to 10 do
  case I of
   2: readln(DropFile,CallerName);
   5: readln(DropFile,CallerBaudRate);
   6: readln(DropFile,CallerComPort);
   7: readln(DropFile,CallerTimeLeft);
   10: readln(DropFile,Buf);
   else
    readln(DropFile,DropLineBuf);
  end;
 if CallerBaudRate=0 then CallerComPort:=0;
 if Buf[1]='T' then CallerAnsiFlag:='Y';
 close(DropFile);
end;
{ ReadDoorSysDrop - Read door sys drop }
procedure ReadDoorSysDrop;
var I:byte;
 Buf:Str80;
 TmpStr:string[8];
 J:integer;
begin
 writeln('DOOR.SYS BBS');
 assign(DropFile,DropPath+'DOOR.SYS');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 for I:=1 to 20 do
  case I of
   1: readln(DropFile,TmpStr);
   2: readln(DropFile,CallerBaudRate);
   10: readln(DropFile,CallerName);
   19: readln(DropFile,CallerTimeLeft);
   20: begin
    readln(DropFile,Buf);
    if Buf='GR' then CallerAnsiFlag:='Y';
   end;
   else
    readln(DropFile,Buf);
  end;
 close(DropFile);
 J:=pos(':',TmpStr);
 if J>0 then delete(TmpStr,J,1);
 delete(TmpStr,1,3);
 TmpStr:=InfoTrimStr(TmpStr);
 CallerComPort:=InfoStrToLong(TmpStr);
end;
{ ReadGTPower16Drop - Read gt power 16 drop }
procedure ReadGTPower16Drop;
var Buf:string;
 TmpStr:string[5];
 I:byte;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Num:integer;
 NameStr:Str25;                   { Name text }
 MsgStr:Str25;                    { Message text }
 WorkStr:string[1];               { Work text }
 OutStr:string[5];                { Out text }
 S2:Str80;
 fill19E:byte;                    { Preserve data segment spacing }
begin
 writeln('GT-Power 16.0');
 assign(DropFile,DropPath+'GTUSER.BBS');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 readln(DropFile,Buf);
 close(DropFile);
 TmpStr:=NodeStr;
 I:=0;
 NameStr:='';
 MsgStr:='';
 OutStr:='';
 J:=0;
 K:=0;
 for Idx:=1 to length(Buf) do
  if (copy(Buf,Idx,1)=' ') and (copy(Buf,Idx+1,1)<>' ') then begin
   inc(I);
   case I of
    1: begin
     Num:=0;
     repeat
      inc(Num);
      inc(Idx);
      WorkStr:=copy(Buf,Idx,Num);
      if WorkStr<>' ' then NameStr:=NameStr+WorkStr;
     until WorkStr=' ';
     dec(Idx);
    end;
    2: begin
     Num:=0;
     repeat
      inc(Num);
      inc(Idx);
      WorkStr:=copy(Buf,Idx,Num);
      if WorkStr<>' ' then MsgStr:=MsgStr+WorkStr;
     until WorkStr=' ';
     dec(Idx);
    end;
    4: begin
     Num:=0;
     repeat
      inc(Num);
      inc(Idx);
      WorkStr:=copy(Buf,Idx,Num);
      if WorkStr<>',' then OutStr:=OutStr+WorkStr;
     until (WorkStr=',') or (WorkStr=' ');
     dec(Idx);
    end;
    5: begin
     Num:=0;
     S2:='';
     repeat
      inc(Num);
      inc(Idx);
      WorkStr:=copy(Buf,Idx,Num);
      if WorkStr<>' ' then S2:=S2+WorkStr;
     until WorkStr=' ';
     if S2='ANSI' then CallerAnsiFlag:='Y';
     dec(Idx);
    end;
    7: begin
     Num:=0;
     S2:='';
     repeat
      inc(Num);
      inc(Idx);
      WorkStr:=copy(Buf,Idx,Num);
      if WorkStr<>' ' then S2:=S2+WorkStr;
     until WorkStr=' ';
     J:=InfoStrToLong(S2);
     dec(Idx);
    end;
    8: begin
     Num:=0;
     S2:='';
     repeat
      inc(Num);
      inc(Idx);
      WorkStr:=copy(Buf,Idx,Num);
      if WorkStr<>' ' then S2:=S2+WorkStr;
     until WorkStr=' ';
     K:=InfoStrToLong(S2);
     dec(Idx);
    end;
   end;
  end;
 CallerComPort:=InfoStrToLong(TmpStr);
 if OutStr='LOCAL' then CallerComPort:=0
 else CallerBaudRate:=InfoStrToLong(OutStr);
 if J>K then CallerTimeLeft:=K
 else CallerTimeLeft:=J;
 CallerName:=NameStr+' '+MsgStr;
end;
{ ReadPCBoardDrop - Read pc board drop }
procedure ReadPCBoardDrop;
var Buf:string[5];
 TmpStr:string[1];
 BinFile:file of TRec_0_1CCD_108; { Bin file handle }
 Rec:TRec_0_1CCD_108;             { Record }
 NameStr:Str80;                   { Name text }
 MsgStr:string[5];                { Message text }
 I:integer;
begin
 writeln('PC-Board 14.5');
 assign(BinFile,DropPath+'PCBOARD.SYS');
 {$I-}reset(BinFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 read(BinFile,Rec);
 NameStr:=Rec.f84;
 I:=0;
 repeat
  inc(I);
 until (length(NameStr)<I) or (NameStr[I]<>' ');
 if length(NameStr)>=I then begin
  delete(NameStr,1,I-1);
  I:=length(NameStr)+1;
  repeat
   dec(I);
  until (I<1) or (NameStr[I]<>' ');
  CallerName:=copy(NameStr,1,I);
 end;
 CallerTimeLeft:=Rec.f109;
 Buf:='';
 MsgStr:=Rec.f13;
 TmpStr:=Rec.f125;
 CallerComPort:=InfoStrToLong(TmpStr);
 CallerAnsiFlag:=Rec.f11;
 I:=0;
 repeat
  inc(I);
 until (length(MsgStr)<I) or (MsgStr[I]<>' ');
 if length(MsgStr)>=I then begin
  delete(MsgStr,1,I-1);
  I:=length(MsgStr)+1;
  repeat
   dec(I);
  until (I<1) or (MsgStr[I]<>' ');
  Buf:=copy(MsgStr,1,I);
 end;
 MsgStr:='';
 MsgStr:=Rec.f18;
 if (InfoUpStr(Buf)='LOCAL') or (InfoUpStr(MsgStr)='LOCAL') then begin
  Buf:='0';
  CallerComPort:=0;
 end;
 CallerBaudRate:=InfoStrToLong(Buf);
 close(BinFile);
end;
{ ReadDorinfoDrop - Read dorinfo drop }
procedure ReadDorinfoDrop(Ch:char);
var I:byte;
 Buf:string[8];
 TmpStr:Str25;
 NameStr:Str25;                   { Name text }
 J:byte;
 K:integer;
begin
 case Ch of
  'R': writeln('RBBS');
  'A': writeln('RemoteAccess');
  'Q': writeln('QuickBBS');
 end;
 assign(DropFile,DropPath+'DORINFO'+NodeStr+'.DEF');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 Buf:='';
 for I:=1 to 12 do
  case I of
   4: readln(DropFile,Buf);
   5: readln(DropFile,CallerBaudRate);
   7: readln(DropFile,TmpStr);
   8: readln(DropFile,NameStr);
   10: readln(DropFile,J);
   12: readln(DropFile,CallerTimeLeft);
   else
    readln(DropFile,DropLineBuf);
  end;
 close(DropFile);
 if Ch='R' then begin
  if J=2 then CallerAnsiFlag:='Y';
 end
 else if J=1 then CallerAnsiFlag:='Y';
 if (Ch='A') and (J=3) then CallerAnsiFlag:='Y';
 K:=pos(':',Buf);
 if K>0 then delete(Buf,K,1);
 delete(Buf,1,3);
 Buf:=InfoTrimStr(Buf);
 CallerComPort:=InfoStrToLong(Buf);
 CallerName:=TmpStr+' '+NameStr;
end;
{ ReadWildcatDrop - Read wildcat drop }
procedure ReadWildcatDrop;
var line:byte;                    { Line }
 port:string[8];                  { Result from InfoTrimStr }
 baud:Str25;                      { Baud }
 color:string[5];                 { Color }
 I:integer;
begin
 writeln('WildCat!');
 assign(DropFile,DropPath+'CALLINFO.BBS');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 for line:=1 to 31 do
  case line of
   1: readln(DropFile,CallerName);
   5: readln(DropFile,CallerTimeLeft);
   6: readln(DropFile,color);
   28: readln(DropFile,baud);
   29: readln(DropFile,port);
   31: readln(DropFile,CallerBaudRate);
   else
    readln(DropFile,DropLineBuf);
  end;
 close(DropFile);
 I:=pos(':',port);
 if I>0 then delete(port,I,1);
 delete(port,1,3);
 port:=InfoTrimStr(port);
 CallerComPort:=InfoStrToLong(port);
 if InfoUpStr(baud)='LOCAL' then CallerComPort:=0;
 if InfoUpStr(color)='COLOR' then CallerAnsiFlag:='Y';
end;
{ ReadChainTxtDrop - Read chain txt drop }
procedure ReadChainTxtDrop;
var line:byte;                    { Line }
 remote:char;                     { Remote }
 secs:real;                       { Secs }
 mins:longint;                    { Result from round }
 baud:string[5];                  { Baud }
 ansi:byte;                       { ANSI }
begin
 writeln('WWIV BBS');
 assign(DropFile,DropPath+'CHAIN.TXT');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 for line:=1 to 21 do
  case line of
   3: readln(DropFile,CallerName);
   14: readln(DropFile,ansi);
   15: readln(DropFile,remote);
   16: readln(DropFile,secs);
   20: readln(DropFile,baud);
   21: readln(DropFile,CallerComPort);
   else
    readln(DropFile,DropLineBuf);
  end;
 mins:=round(secs);
 mins:=mins div 60;
 if baud='KB' then CallerComPort:=0
 else CallerBaudRate:=InfoStrToLong(baud);
 if remote<>'1' then CallerComPort:=0;
 CallerTimeLeft:=word(mins);
 if ansi=1 then CallerAnsiFlag:='Y'
 else CallerAnsiFlag:='N';
 close(DropFile);
end;
{ ReadPhoenixDrop - Read phoenix drop }
procedure ReadPhoenixDrop;
var I:byte;
 Buf:string[1];
begin
 writeln('Phoenix BBS');
 assign(DropFile,DropPath+'INFO.BBS');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 for I:=1 to 8 do
  case I of
   1: readln(DropFile,CallerName);
   2: readln(DropFile,CallerBaudRate);
   3: readln(DropFile,CallerComPort);
   5: begin
    readln(DropFile,DropLineBuf);
    if InfoUpStr(DropLineBuf)='TRUE' then CallerComPort:=0;
   end;
   7: readln(DropFile,CallerTimeLeft);
   8: readln(DropFile,Buf);
   else
    readln(DropFile,DropLineBuf);
  end;
 if Buf[1]='T' then CallerAnsiFlag:='Y';
 close(DropFile);
end;
{ ReadGTPower15Drop - Read gt power 15 drop }
procedure ReadGTPower15Drop;
var I:integer;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Num:byte;
 Found:boolean;                   { Indicates a matching entry }
 Buf:Str25;
 TmpStr:Str25;
 NameStr:string[1];               { Name text }
 MsgStr:string[5];                { Message text }
 WorkStr:string[5];               { Work text }
 OutStr:Str80;                    { Out text }
begin
 writeln('GT-Power 15.1');
 assign(DropFile,DropPath+'GTUSER.BBS');
 {$I-}reset(DropFile){$I+};
 if ioresult<>0 then InfoFatalError(4);
 readln(DropFile,DropLineBuf);
 close(DropFile);
 MsgStr:=NodeStr;
 Found:=false;
 Num:=0;
 Buf:='';
 TmpStr:='';
 WorkStr:='';
 J:=0;
 I:=0;
 for K:=1 to length(DropLineBuf) do if (copy(DropLineBuf,K,1)=' ') and (copy(DropLineBuf,K+1,1)<>' ') then inc(Num);
 if Num=8 then Found:=true
 else Found:=false;
 Num:=0;
 for K:=1 to length(DropLineBuf) do
  if (copy(DropLineBuf,K,1)=' ') and (copy(DropLineBuf,K+1,1)<>' ') then begin
   inc(Num);
   case Num of
    1: begin
     Idx:=0;
     repeat
      inc(Idx);
      inc(K);
      NameStr:=copy(DropLineBuf,K,Idx);
      if NameStr<>' ' then Buf:=Buf+NameStr;
     until NameStr=' ';
     dec(K);
    end;
    2: begin
     if not Found then begin
      Idx:=0;
      repeat
       inc(Idx);
       inc(K);
       NameStr:=copy(DropLineBuf,K,Idx);
       if NameStr<>' ' then TmpStr:=TmpStr+NameStr;
      until NameStr=' ';
      dec(K);
     end
     else begin
      TmpStr:='';
      dec(K);
     end;
    end;
    4: begin
     Idx:=0;
     repeat
      inc(Idx);
      inc(K);
      NameStr:=copy(DropLineBuf,K,Idx);
      if NameStr<>' ' then WorkStr:=WorkStr+NameStr;
     until NameStr=' ';
     dec(K);
    end;
    5: begin
     Idx:=0;
     OutStr:='';
     repeat
      inc(Idx);
      inc(K);
      NameStr:=copy(DropLineBuf,K,Idx);
      if NameStr<>' ' then OutStr:=OutStr+NameStr;
     until NameStr=' ';
     if OutStr='ANSI' then CallerAnsiFlag:='Y';
     dec(K);
    end;
    7: begin
     Idx:=0;
     OutStr:='';
     repeat
      inc(Idx);
      inc(K);
      NameStr:=copy(DropLineBuf,K,Idx);
      if NameStr<>' ' then OutStr:=OutStr+NameStr;
     until NameStr=' ';
     I:=InfoStrToLong(OutStr);
     dec(K);
    end;
    8: begin
     Idx:=0;
     OutStr:='';
     repeat
      inc(Idx);
      inc(K);
      NameStr:=copy(DropLineBuf,K,Idx);
      if NameStr<>' ' then OutStr:=OutStr+NameStr;
     until NameStr=' ';
     J:=InfoStrToLong(OutStr);
     dec(K);
    end;
   end;
  end;
 CallerComPort:=InfoStrToLong(MsgStr);
 if InfoUpStr(WorkStr)='LOCAL' then CallerComPort:=0
 else CallerBaudRate:=InfoStrToLong(WorkStr);
 if I>J then CallerTimeLeft:=J
 else CallerTimeLeft:=I;
 CallerName:=Buf+' '+TmpStr;
end;
{ ReadSearchLightDrop - Read search light drop }
procedure ReadSearchLightDrop;
var fill0:array[1..62] of byte;   { Preserve data segment spacing }
 Rec:TRec_0_2E73_1B08;            { Record }
 BinFile:file of TRec_0_2E73_1B08; { Bin file handle }
 Data:TRec_0_2E73_1C08;           { Data }
 TmpFile:file of TRec_0_2E73_1C08;
begin
 writeln('SearchLight BBS');
 filemode:=66;
 assign(BinFile,DropPath+'CONFIG.SL2');
 {$I-}reset(BinFile){$I+};
 if ioresult<>0 then begin
  TextColor(12);
  writeln;
  writeln(DropPath+'CONFIG.SL2 not found.');
  Sound(1000);
  Delay(100);
  NoSound;
  Delay(5000);
  writeln;
  InfoFatalError(4);
 end;
 read(BinFile,Rec);
 close(BinFile);
 CallerComPort:=Rec.f709;
 case Rec.f691 of
  0: CallerBaudRate:=110;
  1: CallerBaudRate:=150;
  2: CallerBaudRate:=300;
  3: CallerBaudRate:=600;
  4: CallerBaudRate:=1200;
  5: CallerBaudRate:=2400;
  6: CallerBaudRate:=4800;
  7: CallerBaudRate:=9600;
  8: CallerBaudRate:=19200;
  9: CallerBaudRate:=38400;
  10: CallerBaudRate:=7200;
  11: CallerBaudRate:=12000;
  12: CallerBaudRate:=14400;
  13: CallerBaudRate:=16800;
  else
   CallerBaudRate:=1;
 end;
 CallerTimeLeft:=Rec.f695;
 if Rec.f693 and Rec.f694 then CallerAnsiFlag:='Y';
 assign(TmpFile,Rec.f155+'NODES.SL2');
 {$I-}reset(TmpFile){$I+};
 if ioresult<>0 then begin
  TextColor(12);
  writeln;
  writeln(Rec.f155+'NODES.SL2 not found.');
  Sound(1500);
  Delay(100);
  NoSound;
  Delay(5000);
  writeln;
  InfoFatalError(4);
 end;
 seek(TmpFile,Rec.f57);
 read(TmpFile,Data);
 close(TmpFile);
 CallerName:=Data.f81;
end;
begin
 checksnow:=false;
 ClrScr;
 TextColor(10);
 writeln;
 writeln('              ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
 writeln('              ³  OOINFO.EXE -- BBS to OOII Conversion Program  ³');
 writeln('              ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
 writeln;
 TextColor(2);
 writeln('        Used in conjunction with Operation: Overkill II version 1.20');
 writeln;
 TextColor(7);
 writeln('      Copyright (c) 1990-2001 Dustin Nulf, Bryan Turner, Michael Montague');
 writeln('                              All Rights Reserved');
 writeln;
 TextColor(1);
 writeln('ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 writeln;
 InfoReadConfig;
 BbsTypeCode:=0;
 DropPath:='';
 NodeStr:='';
 DropLineBuf:='';
 ValErrCode:=0;
 CallerName:='';
 CallerComPort:=0;
 CallerBaudRate:=0;
 CallerTimeLeft:=0;
 CallerAnsiFlag:='N';
 if (paramcount<2) and not IsConfigPathArg then InfoFatalError(1)
 else if (paramcount<3) and IsConfigPathArg then InfoFatalError(1);
 if not IsConfigPathArg then DropLineBuf:=paramstr(1)
 else DropLineBuf:=paramstr(2);
 val(DropLineBuf,BbsTypeCode,ValErrCode);
 if (ValErrCode<>0) and (BbsTypeCode>12) then InfoFatalError(2);
 if not IsConfigPathArg then begin
  DropPath:=paramstr(2);
  NodeStr:=paramstr(3);
 end
 else begin
  DropPath:=paramstr(3);
  NodeStr:=paramstr(4);
 end;
 TextColor(15);
 write('BBS Software : ');
 case BbsTypeCode of
  1: ReadSpitfireDrop;
  2: ReadDoorSysDrop;
  3: ReadGTPower16Drop;
  4: ReadPCBoardDrop;
  5: ReadDorinfoDrop('R');
  6: ReadWildcatDrop;
  7: ReadChainTxtDrop;
  8: ReadPhoenixDrop;
  9: ReadGTPower15Drop;
  10: ReadDorinfoDrop('A');
  11: ReadDorinfoDrop('Q');
  12: ReadSearchLightDrop;
 end;
 CallerName:=InfoUpStr(CallerName);
 writeln;
 TextColor(11);
 writeln('Full Name => '+CallerName);
 write('Com Port  => ',CallerComPort);
 if CallerComPort=0 then writeln('  (LOCAL MODE)')
 else writeln;
 write('Baud Rate => ',CallerBaudRate);
 if (CallerBaudRate=14400) or ((CallerBaudRate=12000) or (CallerBaudRate=16800)) then begin
  writeln(' (Changed to 19200)');
  CallerBaudRate:=19200;
 end
 else writeln;
 writeln('Time Left => ',CallerTimeLeft);
 writeln('Color     => '+CallerAnsiFlag);
 writeln;
 TextColor(13);
 write('Creating '+DataDirPath+'BBSINFO.OO... ');
 assign(DropFile,DataDirPath+'BBSINFO.OO');
 rewrite(DropFile);
 writeln(DropFile,CallerName);
 writeln(DropFile,CallerComPort);
 writeln(DropFile,CallerBaudRate);
 writeln(DropFile,CallerTimeLeft);
 writeln(DropFile,CallerAnsiFlag);
 close(DropFile);
 write('Complete!');
 Delay(500);
 writeln;
 TextColor(15);
end.
