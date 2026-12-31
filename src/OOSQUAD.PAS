{ =========================================================================== }
{  OOSQUAD.PAS                                                                }
{  Private electronic mail and squadron mass mail                             }
{ =========================================================================== }
unit OOSQUAD;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure ComposePrivateMail(Num:byte; Idx:byte);
procedure EmailMenu;
implementation
uses OONEWS,OOLIB,OODISP,OOIO,OOCOMM;
procedure SendSquadMassMail; forward;
procedure DeleteEmailRecord(var Num:integer); forward;
procedure ReadEmailLoop; forward;
{ SendSquadMassMail - Send squadron mass mail }
procedure SendSquadMassMail;
var Line:Str20;                   { Current line of text }
 I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 SlotList:Tarray_1_20_of_string_80_; { Slot list }
begin
 CheckTimeLeft;
 if GameOverFlag then exit;
 if player.f176>10 then J:=player.f176-10
 else J:=player.f176;
 I:=0;
 Idx:=0;
 repeat
  inc(Idx);
  seek(f_player,Idx);
  read(f_player,player2);
  if (length(player2.f0)>0) and ((player2.f176>0) and ((player2.f0<>player.f0) and ((player2.f176=J) or (
   player2.f176=
  J+10)))) then inc(I);
 until (I>0) or (Idx=TotalPlayers);
 if I>0 then begin
  ClearScreen;
  SendLn(AnsiColor(15)+'Sending private messages to Squadron #'+IntToStr(J)+'.');
  SendCRLF;
  SendLn(AnsiColor(4)+'           [....................]');
  SendStr(AnsiColor(3)+'Subject  é ');
  Line:=ReadLineCRLF;
  if length(Line)>0 then begin
   K:=0;
   if EditMessageLines(K,SlotList) then begin
    I:=0;
    repeat
     inc(I);
     seek(f_player,I);
     read(f_player,player2);
     if (length(player2.f0)>0) and ((player2.f176>0) and ((player2.f0<>player.f0) and ((player2.f176=J) or (
  player2.f176=J+10)))) then begin
      r_mail.f0:=player2.f0;
      r_mail.f21:=player.f0;
      r_mail.f42:=Line;
      r_mail.f63:=today.time+' '+today.date;
      r_mail.f104:=50;
      r_mail.f105:=K;
      for Idx:=1 to K do r_mail.f108[Idx]:=SlotList[Idx];
      seek(f_mail,TotalEmails);
      write(f_mail,r_mail);
      inc(TotalEmails);
     end;
    until I=TotalPlayers;
    SendCRLF;
    SendLn('Message sent to all Squadron members.');
    PausePrompt;
   end;
  end;
 end
 else ShowAlert('There are no other members in your Squadron.');
end;
{ ComposePrivateMail - Compose private mail }
procedure ComposePrivateMail(Num:byte; Idx:byte);
var Line:Str20;                   { Current line of text }
 Buf:Str20;
 I:integer;
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
 SlotList:Tarray_1_20_of_string_80_; { Slot list }
 fill684:array[1..44] of byte;    { Preserve data segment spacing }
begin
 CheckTimeLeft;
 if GameOverFlag then exit;
 Buf:='';
 Found:=false;
 if Idx=1 then begin
  if Num=1 then Buf:=r_mail.f21;
  Found:=true;
  if Num=3 then begin
   Found:=false;
   SelectPlayer(5,Buf);
   if (length(Buf)>0) and (FindPlayerByName(true,Buf) or (Buf='ALL')) then Found:=true;
  end;
 end
 else if Idx=2 then begin
  Buf:=player2.f0;
  Found:=true;
 end
 else if Idx>=3 then begin
  SendCRLF;
  TermLineFlags[5]:=0;
  SendLn(AnsiColor(10)+'Base Roster');
  SendLn(AnsiColor(2)+'~~~~~~~~~~~'+AnsiColor(15));
  SendLnAbort('ALL');
  for I:=1 to TotalPlayers do if (r26[I].f0<>player.f0) and ((r26[I].f21=player.f115) and ((
   r26[I].f22=player.f116) 
  and ((r26[I].f23=player.f114) and ((r26[I].f24=2) and (length(r26[I].f0)>0))))) then SendLnAbort(AnsiColor(
   15)+
  r26[I].f0);
  SendCRLF;
  SendStr(AnsiColor(9)+'Send a message to whom?  é ');
  Buf:=UpStr(ReadLineCRLF);
  if length(Buf)>0 then
   if Buf<>'ALL' then begin
    if FindPlayerByName(true,Buf) then begin
     if (r26[OpponentRecNum].f0<>player.f0) and ((r26[OpponentRecNum].f21=player.f115) and ((
      r26[OpponentRecNum].f22=player.f116) and ((
  r26[OpponentRecNum].f23=player.f114) and (r26[OpponentRecNum].f24=2)))) then Found:=true
     else ShowAlert('That person is not in the Base.');
    end
    else ShowAlert('That person is not on the recruiting list.');
   end
   else Found:=true;
 end;
 if not Found then exit;
 SendStr(AnsiColor(6));
 if Idx=2 then begin
  SendCRLF;
  SendLn('You pick up a burning stick from the dying campfire and begin to scratch');
  SendLn('a message into the musty sand.');
  PausePrompt;
 end
 else if Idx>=3 then begin
  SendCRLF;
  SendLn('You find a white pebble and begin writing the message on the Base floor.');
  PausePrompt;
 end;
 ClearScreen;
 SendLn(AnsiColor(15)+'Sending private message to '+Buf+'.');
 SendCRLF;
 SendLn(AnsiColor(4)+'           [..................]');
 SendStr(AnsiColor(3)+'Subject  é ');
 Line:=ReadLineCRLF;
 if length(Line)<=0 then exit;
 J:=0;
 if not EditMessageLines(J,SlotList) then exit;
 r_mail.f0:=Buf;
 r_mail.f21:=player.f0;
 r_mail.f42:=Line;
 r_mail.f63:=today.time+' '+today.date;
 r_mail.f104:=Idx;
 r_mail.f105:=J;
 for I:=1 to J do r_mail.f108[I]:=SlotList[I];
 seek(f_mail,TotalEmails);
 write(f_mail,r_mail);
 inc(TotalEmails);
 SendCRLF;
 SendLn('Message complete.');
 PausePrompt;
end;
{ DeleteEmailRecord - Delete email record }
procedure DeleteEmailRecord(var Num:integer);
var BinFile:file of TMail;        { Bin file handle }
 fill80:array[1..1728] of byte;   { Preserve data segment spacing }
 I:byte;
 J:byte;
begin
 assign(BinFile,DataPath+'TEMPMAIL.OO');
 rewrite(BinFile);
 I:=0;
 for J:=0 to TotalEmails-1 do
  if J<>Num then begin
   seek(f_mail,J);
   read(f_mail,r_mail);
   seek(BinFile,J-I);
   write(BinFile,r_mail);
  end
  else inc(I);
 close(BinFile);
 close(f_mail);
 erase(f_mail);
 rename(BinFile,DataPath+emailfn);
 assign(f_mail,DataPath+emailfn);
 reset(f_mail);
 dec(TotalEmails);
 dec(Num);
 SendCRLF;
 SendLn('Message deleted.');
 PausePrompt;
end;
{ ReadEmailLoop - Read email loop }
procedure ReadEmailLoop;
var Ch:char;                      { Input character or menu response }
 I:integer;
 J:byte;
 Key:char;                        { Key }
begin
 I:=-1;
 repeat
  inc(I);
  seek(f_mail,I);
  read(f_mail,r_mail);
  if ((r_mail.f0=player.f0) or (r_mail.f0='ALL')) and ((r_mail.f104=1) or (r_mail.f104=50)) then begin
   ClearScreen;
   SendStr(AnsiColor(12)+'E-Mail');
   if r_mail.f104=50 then SendLn(AnsiColor(7)+' ('+AnsiColor(15)+'Squadron Mass Mail'+AnsiColor(7)+')')
   else SendCRLF;
   SendLn(AnsiColor(4)+'~~~~~~');
   SendLn(AnsiColor(11)+'-From    [: '+AnsiColor(13)+r_mail.f21);
   SendLn(AnsiColor(11)+'-Date    [: '+AnsiColor(13)+r_mail.f63);
   SendLn(AnsiColor(11)+'-Subject [: '+AnsiColor(13)+r_mail.f42+AnsiColor(3));
   SendCRLF;
   TermLineFlags[5]:=0;
   for J:=1 to r_mail.f105 do SendLnAbort(r_mail.f108[J]);
   SendCRLF;
   SendStr(AnsiColor(10)+'<A>gain   <R>eply   <D>elete   <C>ontinue   <Q>uit  -[: ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','A','C'..'D','Q'..'R']) or (not CommCarrier or GameOverFlag);
   SendLn(Ch);
   case Ch of
    'A': dec(I);
    'R': begin
     if r_mail.f104=50 then begin
      SendCRLF;
      SendStr(AnsiColor(9)+'Reply to your entire Squadron?  é ');
      AskYesNo(Key,'Y');
      if Key='Y' then SendSquadMassMail
      else ComposePrivateMail(1,1);
     end
     else ComposePrivateMail(1,1);
     SendStr(AnsiColor(12)+'Delete message replied to?  é ');
     AskYesNo(Key,'N');
     if Key='Y' then DeleteEmailRecord(I);
    end;
    'D': DeleteEmailRecord(I);
   end;
  end;
 until (TotalEmails-1=I) or ((Ch='Q') or (not CommCarrier or GameOverFlag));
end;
{ EmailMenu - Email menu }
procedure EmailMenu;
var Ch:char;                      { Input character or menu response }
begin
 assign(f_mail,DataPath+emailfn);
 reset(f_mail);
 repeat
  ClearScreen;
  CheckTimeLeft;
  if not GameOverFlag then begin
   if AnsiTermActive then SendTermCmd('g'+IntToStr(player.f176))
   else begin
    SendLn(AnsiColor(15)+'Electronic-Mail');
    SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~~'+AnsiColor(11));
    if player.f176>0 then SendLn(AnsiColor(14)+'-[M]  Mass Mail to Squadron'+chr(LineFeedChar)+AnsiColor(11));
    SendLn('-[R]  Read E-Mail');
    SendLn('-[S]  Send E-Mail');
    SendCRLF;
    SendLn('-[*]  Back to Comm. Post');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<E-Mail>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','?','M','R'..'S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'M': if player.f176>0 then SendSquadMassMail;
    'R': ReadEmailLoop;
    'S': ComposePrivateMail(3,1);
   end;
  end;
 until (Ch='*') or (not CommCarrier or GameOverFlag);
 close(f_mail);
end;
end.
