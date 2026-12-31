{ =========================================================================== }
{  OONEWS.PAS                                                                 }
{  Communications Post message board and Frontier News viewer                 }
{ =========================================================================== }
unit OONEWS;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
procedure ShowFrontierNews;
function EditMessageLines(var Num:byte; var SlotList:Tarray_1_20_of_string_80_):boolean;
procedure ClearAllMessages;
procedure PostNewMessage(Num:byte; Ch:char);
procedure DisplayMessage;
procedure CommPostLoop;
implementation
uses OOLIB,OODATE,OOIO,OOCOMM;
procedure DeleteCurrentMsg(var Num:integer); forward;
{ ShowFrontierNews - Show frontier news }
procedure ShowFrontierNews;
begin
 ExportFrontier;
 ClearScreen;
 if AnsiEnabled then ShowFile(0,AnsiScorePath+'FRONTIER.ANS',0,false,22)
 else ShowFile(0,AsciiScorePath+'FRONTIER.ASC',0,false,22);
 if TermLineFlags[5]=0 then PausePrompt;
end;
{ EditMessageLines - Edit message lines }
function EditMessageLines(var Num:byte; var SlotList:Tarray_1_20_of_string_80_):boolean;
var Ch:char;                      { Input character or menu response }
 fill2:byte;                      { Preserve data segment spacing }
 I:byte;
 Line:Str80;                      { Current line of text }
 Done:boolean;                    { Loop termination flag }
 Key:char;                        { Key }
 J:integer;
 K:integer;
 fill5C:array[1..2] of byte;      { Preserve data segment spacing }
 Choice:char;                     { Choice }
 Found:boolean;                   { Indicates a matching entry }
begin
 I:=0;
 Num:=1;
 Done:=false;
 for K:=1 to 20 do SlotList[K]:=blanks;
 SyncSystemClock;
 K:=TimeAllowedMin-MinutesElapsed(CurJulianDay,today.hour,today.min,LoginJulianDay,LoginHour,LoginMinute);
 SendCRLF;
 SendLn(AnsiColor(15)+'You have 20 lines and '+IntToStr(K)+' minute(s) to complete your message.');
 SendCRLF;
 SendLn(AnsiColor(10)+'( '+AnsiColor(12)+'.? '+AnsiColor(10)+'for help on any line )');
 SendLn('( '+AnsiColor(12)+'.S '+AnsiColor(10)+'to save this message )');
 SendCRLF;
 SendStr(AnsiColor(3));
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   Found:=false;
   if Num>20 then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'Message is full!'+AnsiColor(3));
    SendCRLF;
    I:=1;
    Num:=20;
   end
   else I:=0;
   SendStr('>');
   PauseOnInput:=true;
   Line:=ReadLineCRLF;
   PauseOnInput:=false;
   if length(Line)=2 then begin
    Ch:=Line[1];
    if (Ch='.') or (Ch='/') then begin
     Found:=true;
     Ch:=upcase(Line[2]);
     case Ch of
      'S': begin
       SendCRLF;
       if Num>0 then begin
        SendLn(AnsiColor(12)+'Saving...'+AnsiColor(3));
        Delay(500);
        Done:=true;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(143)+'Blank transmission.'+AnsiColor(3));
        Done:=true;
        Ch:='Q';
       end;
      end;
      'E': begin
       SendCRLF;
       TermLineFlags[5]:=0;
       K:=0;
       repeat
        inc(K);
        SendStr(PadStr(IntToStr(K),true,2)+' ');
        SendLn(SlotList[K]);
       until (Num=K) or (K=20);
       SendCRLF;
       K:=ReadNumber('Edit which line?  é ');
       if (K>0) and (Num>=K) then begin
        SendCRLF;
        SendLn('Old line:');
        SendCRLF;
        SendLn('>'+SlotList[K]);
        SendCRLF;
        SendLn('Enter new line:');
        SendCRLF;
        SendStr('>');
        Line:=ReadLineCRLF;
        if length(Line)>0 then SlotList[K]:=Line;
       end;
       SendCRLF;
       SendLn(AnsiColor(12)+'Continue...'+AnsiColor(3));
       SendCRLF;
      end;
      'D': begin
       SendCRLF;
       TermLineFlags[5]:=0;
       K:=0;
       repeat
        inc(K);
        SendStr(PadStr(IntToStr(K),true,2)+' ');
        SendLn(SlotList[K]);
       until (Num=K) or (K=20);
       SendCRLF;
       J:=ReadNumber('Delete which line?  é ');
       if (J>0) and (Num>=J) then begin
        SendCRLF;
        SendLn(IntToStr(J)+') '+SlotList[J]);
        SendCRLF;
        SendStr('Delete (Y/N)?  é ');
        AskYesNo(Key,'N');
        if Key='Y' then begin
         while Num>J do begin
          SlotList[J]:=SlotList[J+1];
          inc(J);
         end;
         dec(Num);
        end;
       end
       else SendLn(chr(LineFeedChar)+'Line not found.');
       SendCRLF;
       SendLn(AnsiColor(12)+'Continue...'+AnsiColor(3));
       SendCRLF;
      end;
      'L': begin
       SendCRLF;
       TermLineFlags[5]:=0;
       K:=0;
       repeat
        inc(K);
        SendStr(PadStr(IntToStr(K),true,2)+' ');
        SendLn(SlotList[K]);
       until (Num=K) or (K=20);
       SendCRLF;
      end;
      'Q': begin
       SendCRLF;
       SendStr('Quit message?  é ');
       AskYesNo(Choice,'N');
       if Choice='Y' then begin
        Done:=true;
        SendCRLF;
        SendLn(AnsiColor(12)+'Message aborted.'+AnsiColor(3));
        SendCRLF;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(12)+'Continue...'+AnsiColor(3));
        SendCRLF;
       end;
      end;
      '?': begin
       SendCRLF;
       SendLn(AnsiColor(15)+'Editor Help');
       SendLn(AnsiColor(7)+'~~~~~~~~~~~');
       SendLn(AnsiColor(14)+'( .S /S  : Save Msg    )');
       SendLn('( .Q /Q  : Abort Msg   )');
       SendLn('( .E /E  : Edit Line   )');
       SendLn('( .D /D  : Delete Line )');
       SendLn('( .L /L  : List Msg    )');
       SendCRLF;
       SendLn(AnsiColor(12)+'Continue...'+AnsiColor(3));
       SendCRLF;
      end;
      else
       SendCRLF;
       SendLn(AnsiColor(12)+'Type .? for editing help.'+AnsiColor(3));
       SendCRLF;
     end;
    end;
   end;
   if not Found then begin
    SlotList[Num]:=Line;
    inc(Num);
   end;
  end
  else begin
   Done:=true;
   Ch:='S';
  end;
 until Done or (GameOverFlag or not CommCarrier);
 if Done and (Ch='S') then EditMessageLines:=true
 else EditMessageLines:=false;
end;
{ ClearAllMessages - Clear all messages }
procedure ClearAllMessages;
var I:byte;
 J:byte;
 BinFile:file of TMsgF;           { Bin file handle }
 MsgRec:TMsgF;                    { Message record }
begin
 SendCRLF;
 SendStr(AnsiColor(12)+'Clearing Messages..');
 for I:=1 to TotalPlayers do begin
  seek(f_player,I);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   if player2.f69>=10 then dec(player2.f69,10)
   else player2.f69:=0;
   seek(f_player,I);
   write(f_player,player2);
  end;
 end;
 assign(BinFile,DataPath+'TEMPMSGF.OO');
 rewrite(BinFile);
 MsgRec.f0:='';
 MsgRec.f41:='';
 MsgRec.f62:=0;
 MsgRec.f63:='';
 MsgRec.f84:=0;
 for J:=1 to 20 do MsgRec.f85[J]:='';
 write(BinFile,MsgRec);
 if TotalCommMsgs>1 then
  for I:=10 to 50 do begin
   seek(f_msgf,I);
   read(f_msgf,r_msgf);
   seek(BinFile,I-9);
   write(BinFile,r_msgf);
  end;
 close(BinFile);
 close(f_msgf);
 erase(f_msgf);
 rename(BinFile,DataPath+messagesfn);
 assign(f_msgf,DataPath+messagesfn);
 reset(f_msgf);
 dec(TotalCommMsgs,9);
 SendLn('.');
 dec(CurMsgIndex,9);
 dec(player.f69,9);
 SendCRLF;
end;
{ DeleteCurrentMsg - Delete current message }
procedure DeleteCurrentMsg(var Num:integer);
var BinFile:file of TMsgF;        { Bin file handle }
 fill80:array[1..1706] of byte;   { Preserve data segment spacing }
 I:byte;
 J:byte;
begin
 assign(BinFile,DataPath+'TEMPMSGF.OO');
 rewrite(BinFile);
 dec(player.f69);
 I:=0;
 if TotalCommMsgs>0 then
  for J:=0 to TotalCommMsgs-1 do
   if J<>Num-1 then begin
    seek(f_msgf,J);
    read(f_msgf,r_msgf);
    seek(BinFile,J-I);
    write(BinFile,r_msgf);
   end
   else inc(I);
 close(BinFile);
 close(f_msgf);
 erase(f_msgf);
 rename(BinFile,DataPath+messagesfn);
 assign(f_msgf,DataPath+messagesfn);
 reset(f_msgf);
 dec(TotalCommMsgs);
 dec(Num);
 for J:=1 to TotalPlayers do begin
  seek(f_player,J);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   if player2.f69>0 then dec(player2.f69)
   else player2.f69:=0;
   seek(f_player,J);
   write(f_player,player2);
  end;
 end;
end;
{ PostNewMessage - Post new message }
procedure PostNewMessage(Num:byte; Ch:char);
var Line:Str20;                   { Current line of text }
 fill16:array[1..42] of byte;     { Preserve data segment spacing }
 I:byte;
 fill41:byte;                     { Preserve data segment spacing }
 J:byte;
 SlotList:Tarray_1_20_of_string_80_; { Slot list }
begin
 ClearScreen;
 SendLn(AnsiColor(4)+'           [....................]');
 SendStr(AnsiColor(11)+'Subject  é ');
 if Ch='R' then begin
  Line:=r_msgf.f63;
  if pos('RE:',Line)=0 then insert('RE:',Line,1);
  SendLn(AnsiColor(10)+Line);
 end
 else Line:=ReadLineCRLF;
 if length(Line)<=0 then exit;
 if not EditMessageLines(I,SlotList) then exit;
 GetDateTimeStr;
 r_msgf.f0:=today.time+' '+today.date;
 r_msgf.f41:=player.f0;
 r_msgf.f62:=Num;
 r_msgf.f63:=Line;
 r_msgf.f84:=I;
 for J:=1 to I do r_msgf.f85[J]:=SlotList[J];
 seek(f_msgf,TotalCommMsgs);
 write(f_msgf,r_msgf);
 inc(TotalCommMsgs);
 if TotalCommMsgs=51 then ClearAllMessages;
end;
{ DisplayMessage - Display message }
procedure DisplayMessage;
var I:byte;
begin
 TermLineFlags[5]:=0;
 seek(f_msgf,CurMsgIndex);
 read(f_msgf,r_msgf);
 ClearScreen;
 SendLn(AnsiColor(9)+'-From   [: '+AnsiColor(11)+r_msgf.f41);
 SendStr(AnsiColor(9)+'-Source [: '+AnsiColor(11));
 case r_msgf.f62 of
  0: SendLn(ComplexName);
  1..5: SendLn('Transmitter');
  6..45: begin
   if length(bases[r_msgf.f62-5].f0)>0 then SendLn(bases[r_msgf.f62-5].f0)
   else SendLn('<Destroyed Base>');
  end;
  99: SendLn('Hydrite Prison');
 end;
 SendLn(AnsiColor(9)+'-Date   [: '+AnsiColor(11)+r_msgf.f0);
 SendLn(AnsiColor(9)+'-Msg #  [: '+AnsiColor(11)+IntToStr(CurMsgIndex));
 SendLn(AnsiColor(9)+'-Subj.  [: '+AnsiColor(11)+r_msgf.f63);
 SendCRLF;
 SendStr(AnsiColor(3));
 for I:=1 to r_msgf.f84 do SendLnAbort(r_msgf.f85[I]);
end;
{ CommPostLoop - Communications post loop }
procedure CommPostLoop;
var I:integer;
 Line:string[4];                  { Current line of text }
 Done:boolean;                    { Loop termination flag }
 Ch:char;                         { Input character or menu response }
 Key:char;                        { Key }
begin
 I:=TotalCommMsgs-player.f69;
 if I<0 then I:=0;
 ClearScreen;
 SendLn(AnsiColor(15)+'Reading messages in the Communications Post.');
 SendCRLF;
 SendLn(AnsiColor(11)+'New Messages   :[ '+AnsiColor(12)+IntToStr(I));
 SendLn(AnsiColor(11)+'Last Msg Read  :[ '+AnsiColor(12)+IntToStr(player.f69-1));
 SendCRLF;
 SendStr(AnsiColor(10));
 if I>0 then SendStr('Press <Enter> for NEW messages or enter message number (#1-'+IntToStr(TotalCommMsgs-1)+')  é ')
 else SendStr('Enter message number (#1-'+IntToStr(TotalCommMsgs-1)+')  é ');
 Line:=ReadLineCRLF;
 if length(Line)>0 then begin
  if Line[1]='-' then Line:='Q';
  if Line='0' then Line:='';
 end;
 Done:=false;
 CurMsgIndex:=player.f69;
 if length(Line)<>0 then begin
  I:=0;
  val(Line,CurMsgIndex,I);
  if I<>0 then begin
   SendLn(chr(LineFeedChar)+AnsiColor(12)+'Aborted!');
   Delay(1000);
  end
  else if CurMsgIndex<51 then Done:=true
  else Done:=false;
 end
 else if I>0 then Done:=true
 else Done:=false;
 if CurMsgIndex=0 then CurMsgIndex:=1;
 if not Done then exit;
 repeat
  if CurMsgIndex<51 then
   if TotalCommMsgs-1>=CurMsgIndex then begin
    seek(f_msgf,CurMsgIndex);
    read(f_msgf,r_msgf);
    if length(r_msgf.f0)=0 then Ch:='Q'
    else begin
     DisplayMessage;
     inc(CurMsgIndex);
    end;
   end
   else Ch:='Q';
  repeat
   if Ch<>'Q' then begin
    SendCRLF;
    SendStr(AnsiColor(10)+'<A>gain  <C>hange Msg #  <N>ext  <P>ost  <R>eply  <Q>uit  ');
    if SysopOverride then SendStr(AnsiColor(12)+'<D>elete Msg  '+AnsiColor(10));
    SendStr('é ');
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'!','*','?','A','C'..'D','N','P'..'R']) or (not CommCarrier or GameOverFlag);
    if Ch=#13 then Ch:='N';
    SendLn(Ch);
    SendCRLF;
   end;
   case Ch of
    '?': begin
     SendLn(AnsiColor(14)+'A)gain       -- Read previous message');
     SendLn('C)hange Msg# -- Read a different message number (1-50)');
     SendLn('N)ext        -- Read next message');
     SendLn('P)ost        -- Write a message');
     SendLn('R)eply       -- Reply to current message');
     SendLn('Q)uit        -- Exit back to Comm. Post');
     PausePrompt;
    end;
    'A': if CurMsgIndex>1 then CurMsgIndex:=CurMsgIndex-1;
    'D': begin
     if SysopOverride then begin
      SendStr(AnsiColor(12)+'Delete this message?  é ');
      AskYesNo(Key,'N');
      if Key='Y' then DeleteCurrentMsg(CurMsgIndex);
     end;
    end;
    'Q': Done:=false;
    '*': Done:=false;
    'R','P': begin
     if player.f117=2 then PostNewMessage(CurBaseIdx+5,Ch)
     else if player.f117=3 then PostNewMessage(99,Ch)
     else PostNewMessage(player.f114,Ch);
     if (Ch='R') and (CurMsgIndex>1) then CurMsgIndex:=CurMsgIndex-1;
    end;
    'C': begin
     I:=ReadNumber(AnsiColor(11)+'Enter new message # to begin reading (1-50)  é ');
     SendCRLF;
     if TotalCommMsgs<I then ShowAlert('The highest message number is '+IntToStr(TotalCommMsgs-1)+'.')
     else if (I>0) and (I<51) then CurMsgIndex:=I
     else ShowAlert('Invalid message range!');
    end;
   end;
  until (Ch<>'P') or (not CommCarrier or GameOverFlag);
  if Ch<>'Q' then player.f69:=lo(CurMsgIndex);
 until not Done or (not CommCarrier or GameOverFlag);
end;
end.
