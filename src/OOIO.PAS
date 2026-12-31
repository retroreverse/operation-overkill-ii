{ =========================================================================== }
{  OOIO.PAS                                                                   }
{  Dual local/remote I/O, ANSI helpers, sysop keys, and chat                  }
{ =========================================================================== }
unit OOIO;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
procedure CloseModem;
procedure OpenModem;
function GetKey:char;
procedure PutChar(Ch:char);
procedure SendCRLF;
function ReadLine:Str150;
procedure SendStr(TextStr:Str150);
function ReadLineCRLF:Str150;
procedure SendLn(TextStr:Str150);
procedure SendLnAbort(TextStr:Str150);
procedure SendStrAbort(TextStr:Str150);
procedure TypeSlow(TextStr:Str150);
procedure ClearScreen;
function ReadNumber(TextStr:Str150):longint;
procedure PausePrompt;
procedure AskYesNo(var Ch:char; Key:char);
procedure ReadPassword(var TextStr:Str20; Num:byte);
procedure SysopChat;
procedure ShowAlert(TextStr:Str150);
function AnsiColor(Num:byte):Str20;
function AnsiLeft(Num:byte):Str10;
function AnsiRight(Num:byte):Str10;
function AnsiGotoXY(Num:byte; Idx:byte):Str10;
procedure ClearPlayerSlot;
procedure DrawStatusBar;
procedure SysopLog(TextStr:Str150);
procedure HandleSysopKey(Num:integer);
procedure ClearTermLines;
procedure MarkTermLines(Num:byte; Idx:byte);
implementation
uses OOANSI,OOCOMM;
procedure DesqViewPause; forward;
procedure YieldTimeSlice; forward;
procedure EditBackspace; forward;
procedure EditTab; forward;
procedure SendStrRaw(TextStr:Str150); forward;
const debugkeys=false; { disabled developer hot keys }
{ Flush and close the modem port for a remote session. }
procedure CloseModem;
begin
 if not LocalMode then begin
  CommFlush;
  CommClose;
 end;
end;
{ OpenModem - Open modem }
procedure OpenModem;
begin
 if not LocalMode then begin
  CommOpen(ComPortNum);
  CommSetBaud(ModemBaudRate);
 end;
end;
{ DesqViewPause - Desq view pause }
procedure DesqViewPause;
var Regs:registers;               { Regs }
begin
 Regs.ax:=4096;
 Intr(21,Regs);
end;
{ YieldTimeSlice - Yield time slice }
procedure YieldTimeSlice;
var fill0:Tarray_1_20_of_byte;    { Preserve data segment spacing }
begin
 case MultitaskerType of
  0: begin
  end;
  1: DesqViewPause;
  2: begin
  end;
 end;
end;
{ GetKey - Get key }
function GetKey:char;
var Ch:char;                      { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
 Done:boolean;                    { Loop termination flag }
 I:integer;
 Ok:boolean;                      { Result of the current operation }
 J:integer;
 K:integer;
 Valid:boolean;                   { Valid }
begin
 J:=0;
 K:=120;
 Ch:=#0;
 Valid:=false;
 Found:=false;
 repeat
  GetTime(today.hour,today.min,today.sec,today.sec100);
  I:=today.sec+K;
  if I>=60 then dec(I,60);
  Ok:=false;
  Done:=false;
  repeat
   GetTime(today.hour,today.min,today.sec,today.sec100);
   if today.sec=I then Ok:=true;
   Found:=KeyPressed;
   if CommCharAvail or (Found or (not CommCarrier or Ok)) then Done:=true;
   if not Done then YieldTimeSlice;
  until Done;
  if not CommCarrier or Ok then begin
   if J>1 then GameOverFlag:=true;
   if Ok then inc(J);
   Ch:=#13;
  end
  else begin
   J:=0;
   if Found then begin
    Ch:=ReadKey;
    if Ch<>#0 then Valid:=false
    else begin
     Ch:=ReadKey;
     Valid:=true;
    end;
    if (Ch>':') and ((Ch<'r') and Valid) then begin
     HandleSysopKey(ord(Ch));
     Ch:=#27;
     StatusBarHidden:=true;
    end
    else if ((Ch<#27) and not (Ch in [#8..#9,#13,#24])) or ((Ch>'~') and (Ch<>'ž')) then Ch:='.';
   end
   else begin
    CommReadChar(Ch);
    if ((Ch<#27) and not (Ch in [#8..#9,#13,#24])) or ((Ch>'~') and ((Ch<>'ž') and (Ch<>'™'))) then Ch:='.';
    if Ch='™' then AnsiTermActive:=true;
   end;
  end;
 until Ch<>#0;
 GetKey:=Ch;
end;
{ PutChar - Put character }
procedure PutChar(Ch:char);
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
begin
 if CommCarrier then CommSendChar(Ch);
 if (CommCharAvail or KeyPressed) and not InLineInput then begin
  TermLineFlags[5]:=1;
  AbortKeyChar:=GetKey;
 end;
 AnsiWriteChar(Ch);
end;
{ EditBackspace - Edit backspace }
procedure EditBackspace;
begin
 if length(LineInputBuf)>0 then begin
  inc(BackspaceCount);
  dec(LineInputBuf[0]);
  PutChar(#8);
  PutChar(' ');
  PutChar(#8);
 end;
end;
{ EditTab - Edit tab }
procedure EditTab;
var I:byte;
 Ch:char;                         { Input character or menu response }
begin
 for I:=1 to 5 do
  if length(LineInputBuf)<78 then begin
   Ch:=' ';
   inc(LineInputBuf[0]);
   LineInputBuf[length(LineInputBuf)]:=Ch;
   PutChar(Ch);
  end;
end;
{ SendCRLF - Send crlf }
procedure SendCRLF;
begin
 PutChar(#13);
 PutChar(#10);
end;
{ ReadLine - Read line }
function ReadLine:Str150;
var I:integer;
 Ch:char;                         { Input character or menu response }
 Done:boolean;                    { Loop termination flag }
 fill4:array[1..6] of byte;       { Preserve data segment spacing }
 J:integer;
 K:integer;
begin
 Done:=false;
 InLineInput:=true;
 LineInputBuf:='';
 BackspaceCount:=0;
 if length(QueuedInput)>0 then begin
  LineInputBuf:=QueuedInput;
  QueuedInput:='';
  if not PauseOnInput then Done:=true;
  J:=0;
  repeat
   inc(J);
   PutChar(LineInputBuf[J]);
  until length(LineInputBuf)=J;
 end;
 if not Done then begin
  I:=0;
  repeat
   StatusBarHidden:=false;
   Ch:=GetKey;
   case Ch of
    #27: begin
     if (TermLineFlags[7]<>0) and not StatusBarHidden then begin
      Done:=true;
      TermLineFlags[7]:=0;
     end;
    end;
    #13: Done:=true;
    #24: while length(LineInputBuf)>0 do EditBackspace;
    #9: EditTab;
    #8: EditBackspace;
    else
     if (length(LineInputBuf)-I<76) and (length(LineInputBuf)<100) then begin
      inc(LineInputBuf[0]);
      LineInputBuf[length(LineInputBuf)]:=Ch;
      PutChar(Ch);
     end;
     if length(LineInputBuf)-I>=76 then begin
      K:=length(LineInputBuf)+1;
      repeat
       dec(K);
      until (LineInputBuf[K]=' ') or (K<55);
      if K>=55 then begin
       if length(LineInputBuf)<>K then begin
        QueuedInput:=copy(LineInputBuf,K+1,length(LineInputBuf)-K);
        for J:=K+1 to length(LineInputBuf) do PutChar(#8);
        for J:=K+1 to length(LineInputBuf) do PutChar(' ');
       end;
       LineInputBuf[0]:=chr(K-1);
       Done:=true;
      end;
     end;
   end;
  until Done or (GameOverFlag or not CommCarrier);
 end;
 InLineInput:=false;
 ReadLine:=LineInputBuf;
end;
{ SendStrRaw - Send string raw }
procedure SendStrRaw(TextStr:Str150);
var I:byte;
 Ch:char;                         { Input character or menu response }
 J:integer;
begin
 J:=length(TextStr);
 if J<>0 then begin
  I:=0;
  repeat
   if (CommCharAvail or KeyPressed) and PauseOnInput then begin
    Ch:=GetKey;
    if Ch>#27 then begin
     inc(LineInputBuf[0]);
     if length(LineInputBuf)>100 then LineInputBuf[0]:='d';
     LineInputBuf[length(LineInputBuf)]:=Ch;
    end;
   end
   else begin
    inc(I);
    PutChar(TextStr[I]);
   end;
  until I=J;
 end;
end;
{ SendStr - Send string }
procedure SendStr(TextStr:Str150);
var fill98:array[1..10] of byte;  { Preserve data segment spacing }
begin
 SendStrRaw(TextStr);
end;
{ ReadLineCRLF - Read line crlf }
function ReadLineCRLF:Str150;
begin
 ReadLineCRLF:=ReadLine;
 SendStr(#13#10);
end;
{ SendLn - Send line }
procedure SendLn(TextStr:Str150);
var fill98:array[1..2] of byte;   { Preserve data segment spacing }
begin
 SendStr(TextStr);
 SendCRLF;
end;
{ SendLnAbort - Send line abort }
procedure SendLnAbort(TextStr:Str150);
begin
 if (TermLineFlags[5]=0) or (AbortKeyChar<>' ') then SendLn(TextStr);
end;
{ SendStrAbort - Send string abort }
procedure SendStrAbort(TextStr:Str150);
begin
 if (TermLineFlags[5]=0) or (AbortKeyChar<>' ') then SendStr(TextStr);
end;
{ TypeSlow - Type slow }
procedure TypeSlow(TextStr:Str150);
var I:byte;
begin
 SendStr('Û');
 Delay(90);
 SendStr(#8);
 for I:=1 to length(TextStr) do begin
  SendStr(TextStr[I]+'Û');
  Delay(20);
  if I=length(TextStr) then Delay(90);
  SendStr(#8);
 end;
 SendStr(' '#8);
end;
{ ClearScreen - Clear screen }
procedure ClearScreen;
begin
 SendLn(#27'[0m'#27'[2J');
 ClrScr;
end;
{ ReadNumber - Read number }
function ReadNumber(TextStr:Str150):longint;
var Done:boolean;                 { Loop termination flag }
 Ch:char;                         { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
 I:integer;
 J:integer;
 Line:Str10;                      { Current line of text }
begin
 Done:=false;
 if length(QueuedInput)>0 then begin
  val(QueuedInput,Amt,J);
  if J=0 then begin
   QueuedInput:='';
   Done:=true;
  end
  else if J=1 then Done:=false
  else begin
   val(copy(QueuedInput,1,J-1),Amt,I);
   Done:=true;
   delete(QueuedInput,1,J);
  end;
  if Done then begin
   str(Amt,Line);
   SendLn(TextStr+Line);
  end;
 end;
 if not Done then begin
  LineInputBuf:='';
  SendStr(TextStr);
  InLineInput:=true;
  repeat
   Ch:=GetKey;
   if Ch in [#8,#13,#24,'0'..'9'] then
    case Ch of
     #27: begin
     end;
     #8: EditBackspace;
     #13: Done:=true;
     #24: while length(LineInputBuf)>0 do EditBackspace;
     else
      inc(LineInputBuf[0]);
      if length(LineInputBuf)>8 then begin
       LineInputBuf:='0';
       Done:=true;
      end
      else LineInputBuf[length(LineInputBuf)]:=Ch;
      PutChar(Ch);
    end;
  until Done or (GameOverFlag or not CommCarrier);
  if length(LineInputBuf)=0 then begin
   LineInputBuf:='0';
   PutChar('0');
  end;
  SendCRLF;
  InLineInput:=false;
  val(LineInputBuf,Amt,J);
 end;
 if Amt<0 then Amt:=0;
 ReadNumber:=Amt;
end;
{ PausePrompt - Pause prompt }
procedure PausePrompt;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 if not GameOverFlag then begin
  SendCRLF;
  SendStr('<Cr>: ');
  Ch:=upcase(GetKey);
  for I:=1 to 6 do begin
   PutChar(#8);
   PutChar(' ');
   PutChar(#8);
  end;
 end;
end;
{ AskYesNo - Ask yes no }
procedure AskYesNo(var Ch:char; Key:char);
begin
 repeat
  Ch:=upcase(GetKey);
 until (Ch in [#13,'*','N','Y']) or (not CommCarrier or GameOverFlag);
 if Ch=#13 then Ch:=Key;
 if Ch='Y' then SendLn('Yes')
 else SendLn('No');
end;
{ ReadPassword - Read password }
procedure ReadPassword(var TextStr:Str20; Num:byte);
var Ch:char;                      { Input character or menu response }
begin
 TextStr:='';
 InLineInput:=true;
 repeat
  Ch:=GetKey;
  if Ch<>#13 then
   if Ch=#8 then begin
    if length(TextStr)>0 then begin
     SendStr(#8' '#8);
     TextStr:=copy(TextStr,1,length(TextStr)-1);
    end;
   end
   else if length(TextStr)<Num then begin
    TextStr:=TextStr+upcase(Ch);
    SendStr('‘');
   end;
 until (Ch=#13) or (GameOverFlag or not CommCarrier);
 InLineInput:=false;
 SendCRLF;
end;
{ SysopChat - Sysop chat }
procedure SysopChat;
var Line:Str150;                  { Current line of text }
 Found:boolean;                   { Indicates a matching entry }
 Buf:Str150;
 fill130:byte;                    { Preserve data segment spacing }
begin
 NeedRedrawMap:=true;
 if TermLineFlags[7]<>0 then exit;
 if not LocalMode then begin
  TermLineFlags[5]:=0;
  SendCRLF;
  GetTime(today.hour,today.min,today.sec,today.sec100);
  writeln;
  SysopLog('Sysop:  Press ESC to exit chat-mode!');
  SendCRLF;
  SendLn(AnsiColor(12)+'Your watch transmits a scratchy voice:');
  SendCRLF;
  SendStr(AnsiColor(11));
  TermLineFlags[6]:=0;
  TermLineFlags[7]:=1;
  Buf:=LineInputBuf;
  Found:=InLineInput;
  InLineInput:=true;
  PauseOnInput:=true;
  repeat
   Line:=ReadLineCRLF;
  until (TermLineFlags[7]=0) or (not CommCarrier or GameOverFlag);
  PauseOnInput:=false;
  InLineInput:=Found;
  LineInputBuf:=Buf;
  TermLineFlags[5]:=0;
  AbortKeyChar:=' ';
  SendCRLF;
  SendCRLF;
  SendLn(AnsiColor(12)+'The voice fades out of transmission.');
  SendStr(AnsiColor(11));
  SendCRLF;
  writeln;
  SysopLog('Sysop Note: You may need to press <Enter> or "?" now to redisplay');
  SysopLog('            the previous menu to the user online.');
  writeln;
  if InLineInput then SendStr(LineInputBuf);
 end
 else begin
  writeln;
  SysopLog('Can''t chat in local mode!');
  writeln;
  Delay(1000);
 end;
end;
{ ShowAlert - Show alert }
procedure ShowAlert(TextStr:Str150);
begin
 SendCRLF;
 SendLn(AnsiColor(12)+TextStr);
 PausePrompt;
 TermLineFlags[5]:=0;
end;
{ AnsiColor - ANSI color }
function AnsiColor(Num:byte):Str20;
var Line:Str20;                   { Current line of text }
begin
 Line:='';
 if AnsiEnabled then begin
  CurAnsiColor:=Num;
  if Num=16 then Num:=random(15)+1;
  if Num>100 then begin
   dec(Num,128);
   Line:='5;';
  end
  else Line:='0;';
  if (Num<16) and (Num>7) then begin
   dec(Num,8);
   Line:=Line+'1;';
  end
  else Line:='0;'+Line;
  case Num of
   0: Line:=Line+'30';
   1: Line:=Line+'34';
   2: Line:=Line+'32';
   3: Line:=Line+'36';
   4: Line:=Line+'31';
   5: Line:=Line+'35';
   6: Line:=Line+'33';
   7: Line:=Line+'37';
  end;
  Line:=Line+'m';
  AnsiColor:=#27'['+Line;
 end
 else AnsiColor:='';
end;
{ AnsiLeft - ANSI left }
function AnsiLeft(Num:byte):Str10;
var Line:Str10;                   { Current line of text }
begin
 str(Num,Line);
 AnsiLeft:=#27'['+Line+'D';
end;
{ AnsiRight - ANSI right }
function AnsiRight(Num:byte):Str10;
var Line:Str10;                   { Current line of text }
begin
 str(Num,Line);
 AnsiRight:=#27'['+Line+'C';
end;
{ AnsiGotoXY - ANSI goto xy }
function AnsiGotoXY(Num:byte; Idx:byte):Str10;
var Line:Str80;                   { Current line of text }
 Buf:Str80;
begin
 Line:=#27'[';
 str(Idx,Buf);
 Line:=Line+Buf;
 str(Num,Buf);
 Line:=Line+';'+Buf+'f';
 AnsiGotoXY:=Line;
end;
{ ClearPlayerSlot - Clear player slot }
procedure ClearPlayerSlot;
var I:byte;
begin
 r26[CurPlayerRec].f0:='';
 r26[CurPlayerRec].f21:=0;
 r26[CurPlayerRec].f22:=0;
 r26[CurPlayerRec].f23:=0;
 r26[CurPlayerRec].f24:=0;
 r26[CurPlayerRec].f25:=true;
 seek(f_player,CurPlayerRec);
 read(f_player,player);
 player.f0:='';
 player.f21:='';
 player.f52:='';
 player.f63:=false;
 player.f64:=true;
 player.f65:=true;
 player.f66:=false;
 player.f67:=1000;
 player.f69:=1;
 player.f70:=0;
 for I:=1 to 3 do player.f71[I]:=0;
 player.f77:=0;
 player.f81:=0;
 player.f85:=0;
 player.f86:=0;
 for I:=1 to 3 do player.f87[I]:=0;
 player.f93:='';
 player.f114:=0;
 player.f115:=0;
 player.f116:=0;
 for I:=1 to 2 do begin
  player.f118[I]:=0;
  player.f120[I]:=0;
  player.f122[I]:=0;
  player.f126[I]:=0;
 end;
 player.f130:=0;
 player.f131:=0;
 for I:=1 to 3 do begin
  player.f132[I]:=0;
  player.f138[I]:=0;
 end;
 for I:=1 to 2 do player.f144[I]:=0;
 for I:=1 to 12 do player.f149[I]:=0;
 player.f148:=0;
 for I:=1 to 12 do player.f161[I]:=0;
 player.f173:=0;
 player.f175:=10;
 player.f176:=0;
 player.f177:=0;
 player.f181:=0;
 player.f117:=0;
 for I:=1 to 9 do player.f185[I]:=0;
 player.f216:=0;
 player.f218:='';
 player.f299:=false;
 player.f300:=false;
 for I:=1 to 11 do begin
  player.projs[I].on:=false;
  player.projs[I].n:=0;
 end;
 player.f301:=0;
 player.f303:=0;
 player.f305:=0;
 seek(f_player,CurPlayerRec);
 write(f_player,player);
end;
{ DrawStatusBar - Draw status bar }
procedure DrawStatusBar;
var I:byte;
 J:byte;
 K:integer;
 Line:Str20;                      { Current line of text }
begin
 I:=WhereX;
 J:=WhereY;
 if ShowStatusBar then begin
  Window(1,25,80,25);
  TextColor(12);
  TextBackground(1);
  ClrEol;
  K:=TimeAllowedMin-((CurJulianDay-LoginJulianDay)*1440+(today.hour-LoginHour)*60+(today.min-LoginMinute));
  str(K,Line);
  write('Time '+Line);
  TextColor(10);
  if SysopOverride then write('  OVERRIDE');
  if TermLineFlags[6]<>0 then begin
   TextColor(132);
   write('  CHAT?');
   TextColor(11);
  end;
  write('  On : '+player.f0+' ('+player.f21+')');
  if AnsiTermActive then begin
   TextColor(15);
   GotoXY(70,1);
   write('(Ansiterm)');
  end;
  Window(1,1,80,24);
 end
 else if TermLineFlags[7]=0 then begin
  Window(1,24,80,25);
  TextColor(14);
  TextBackground(1);
  ClrScr;
  writeln('  F1: Status ³   F3: Time-1 ³   F4: Time+1  ³    F5: Chat     ³ F7: Shell');
  write('A-F1: Sound  ³ A-F6: Eject  ³ A-F8: Lockout ³ A-F10: Override ³');
  Window(1,1,80,23);
 end;
 GotoXY(I,J);
 TextColor(CurAnsiColor);
 TextBackground(0);
end;
{ SysopLog - Sysop log }
procedure SysopLog(TextStr:Str150);
begin
 TextColor(11);
 if length(TextStr)>0 then writeln('¯ '+TextStr)
 else writeln;
 if not AnsiEnabled then TextColor(3)
 else TextColor(CurAnsiColor);
end;
{ HandleSysopKey - Handle Sysop key }
procedure HandleSysopKey(Num:integer);
var I:byte;
 J:byte;
 Ch:char;                         { Input character or menu response }
 TxtFile:text;                    { Text file handle }
 K:integer;
 now:TClockStr;                   { Now }
 fill11A:array[1..2] of byte;     { Preserve data segment spacing }
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 Line:string;                     { Current line of text }
 Buf:string;
 TmpStr:Str10;
 NameStr:Str10;                   { Name text }
 fill33C:array[1..18] of byte;    { Preserve data segment spacing }
 fill34E:byte;                    { Preserve data segment spacing }
begin
 case Num of
  59: begin
   I:=WhereX;
   J:=WhereY;
   ShowStatusBar:=not ShowStatusBar;
   Window(1,24,80,25);
   ClrScr;
   Window(1,1,80,23);
   GotoXY(I,J);
  end;
  61: dec(TimeAllowedMin);
  62: inc(TimeAllowedMin);
  63: SysopChat;
  64: if debugkeys then begin writeln('Memavail = ',memavail);
  end;
  65: begin
   if InterBbsMode then begin
    writeln;
    writeln;
    TextColor(12);
    SysopLog('You may not drop to DOS in an interBBS game!');
   end
   else begin
    SendCRLF;
    SendCRLF;
    SendLn(AnsiColor(12)+'The Sysop has dropped to DOS... One moment, please.'+AnsiColor(7));
    if not LocalMode and not MultiNodeLock then CommClose;
    {$I-}getdir(0,Line){$I+};
    GetTime(today.hour,today.min,today.sec,today.sec100);
    SwapVectors;
    Window(1,25,80,25);
    ClrEol;
    Window(1,1,80,25);
    ClrScr;
    SysopLog('Type EXIT to return to Operation: Overkill');
    TextColor(7);
    Exec(GetEnv('COMSPEC'),'');
    {$I-}getdir(0,Buf){$I+};
    if Line<>Buf then {$I-}chdir(Line){$I+};
    SwapVectors;
    if doserror=8 then begin
     writeln;
     SysopLog('Not enough memory available to drop to DOS!');
     Delay(2000);
    end;
    now.date:=' ';
    today.date:=' ';
    GetTime(now.hour,now.min,now.sec,now.sec100);
    K:=now.hour;
    str(K:2,TmpStr);
    str(now.min,NameStr);
    if length(NameStr)<2 then NameStr:='0'+NameStr;
    now.date:=TmpStr+':'+NameStr;
    GetTime(today.hour,today.min,today.sec,today.sec100);
    K:=today.hour;
    str(K:2,TmpStr);
    str(today.min,NameStr);
    if length(NameStr)<2 then NameStr:='0'+NameStr;
    today.date:=TmpStr+':'+NameStr;
    Amt:=today.hour*60+today.min;
    Total:=now.hour*60+now.min;
    if Amt<=Total then K:=Total-Amt
    else K:=Total+1440-Amt;
    inc(TimeAllowedMin,K);
    assign(f_front,DataPath+'FRONTIER.OO');
    reset(f_front);
    FrontierCount:=filesize(f_front);
    r_front.f0:='Z';
    r_front.f1:='þþþþ Sysop shelled to DOS from '+today.date+' to '+now.date;
    seek(f_front,FrontierCount);
    inc(FrontierCount);
    write(f_front,r_front);
    close(f_front);
    if not LocalMode then begin
     if UseFossilDriver then CommUseFossil
     else CommUseAsync;
     OpenModem;
    end;
    Window(1,1,80,24);
    ClrScr;
    SendCRLF;
    SendLn(AnsiColor(12)+'Now returning control to you.');
    writeln;
    SysopLog('Sysop Note: You may need to press <Enter> or "?" now to redisplay');
    SysopLog('            the previous menu to the user online.');
    writeln;
   end;
  end;
  104: begin
   if not SoundFxEnabled then begin
    if SoundFxLoaded then begin
     SysopLog('Sound FX enabled.');
     SoundFxEnabled:=true;
    end
    else SysopLog('Sound FX must be initialized upon startup.');
   end
   else begin
    SysopLog('Sound FX disabled.');
    SoundFxEnabled:=false;
   end;
  end;
  108: if debugkeys then begin if SysopOverride then SysopLog('Monsters turned OFF.') else SysopLog('Monsters turned ON.');
  end;
  109: begin
   SendCRLF;
   SendCRLF;
   Delay(1000);
   SendLn(AnsiColor(12)+'The Sysop needs the system.');
   halt;
  end;
  111: begin
   if length(player.f0)<1 then begin
    writeln;
    SysopLog('You must wait until they have entered the game before banning the player');
    SysopLog('from the game.');
    writeln;
   end
   else begin
    writeln;
    writeln;
    SysopLog('Are you POSITIVE you want to ban this player?');
    writeln;
    write('(Y/N?) ');
    Ch:=ReadKey;
    Ch:=upcase(Ch);
    writeln(Ch);
    if Ch='Y' then begin
     GameOverFlag:=true;
     player.f122[1]:=0;
     SendCRLF;
     SendStr(AnsiColor(12));
     SendLn('YOU HAVE BEEN BANNED FROM THIS GAME!');
     writeln;
     SysopLog('Name added to BANNED.DAT!');
     assign(TxtFile,'BANNED.DAT');
     {$I-}reset(TxtFile){$I+};
     if ioresult<>0 then rewrite(TxtFile)
     else append(TxtFile);
     writeln(TxtFile,player.f21);
     close(TxtFile);
     ClearPlayerSlot;
    end;
   end;
  end;
  112: begin
  end;
  113: SysopOverride:=not SysopOverride;
  104: begin
  end;
 end;
 DrawStatusBar;
end;
{ ClearTermLines - Clear ANSIterm lines }
procedure ClearTermLines;
var I:byte;
begin
 if player.f64 and ((player.f117=1) or ((player.f117=4) or (player.f117=2))) then
  for I:=9 to 25 do
   if TermLineFlags[I]=1 then begin
    if player.f117<>2 then SendStr(AnsiGotoXY(1,I)+#27'[K');
    TermLineFlags[I]:=0;
   end;
end;
{ MarkTermLines - Mark ANSIterm lines }
procedure MarkTermLines(Num:byte; Idx:byte);
var I:byte;
begin
 for I:=Num to Idx do if (I>=9) and (I<=25) then TermLineFlags[I]:=1;
end;
end.
