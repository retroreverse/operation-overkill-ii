{ =========================================================================== }
{  OOHALL.PAS                                                                 }
{  Complex and player base navigation menus                                   }
{ =========================================================================== }
unit OOHALL;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
procedure MainHallMenu(var Ch:char);
procedure BarracksMenu(var Ch:char);
procedure HeadquartersMenu(var Ch:char);
procedure CommPostMenu(var Ch:char);
procedure ShowComplexHelp;
procedure BaseMainHallMenu(var Ch:char);
procedure BaseBarracksMenu(var Ch:char);
procedure BaseStorageMenu(var Ch:char);
procedure BaseTechMenu(var Ch:char);
procedure BaseControlMenu(var Ch:char);
procedure BaseRadioMenu(var Ch:char);
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
{ MainHallMenu - Main hall menu }
procedure MainHallMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('A')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Main Hall .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[B]  Barracks');
   SendLn('-[C]  Communications');
   SendLn('-[H]  Head Quarters');
   SendLn('-[*]  Logoff');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'CMENUS.ANS',1,false,22)
  else ShowFile(1,TextFilePath+'CMENUS.ASC',1,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Main Hall>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in ['!','*','?','B'..'C','H'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in ['!','*','?','B'..'C','H']) or (GameOverFlag or not CommCarrier);
 SendLn(Ch);
end;
{ BarracksMenu - Barracks menu }
procedure BarracksMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('B')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Barracks .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[B]  Bank Storage');
   SendLn('-[C]  Check Status');
   SendLn('-[G]  Games Room');
   SendLn('-[R]  Recruit Chambers');
   SendLn('-[S]  Sentry Post');
   SendLn('-[W]  Wastelands');
   SendLn('-[*]  Back to Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'CMENUS.ANS',2,false,22)
  else ShowFile(1,TextFilePath+'CMENUS.ASC',2,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Barracks>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','B'..'C','G','R'..'S','W'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','B'..'C','G','R'..'S','W']) or (not CommCarrier or GameOverFlag);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ HeadquartersMenu - Headquarters menu }
procedure HeadquartersMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('C')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. HeadQuarters .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[I]  Info Cabinet');
   SendLn('-[M]  Medical Center');
   SendLn('-[R]  Records Room');
   SendLn('-[S]  Supply Room');
   SendLn('-[T]  Teams/Squadrons');
   SendLn('-[*]  Back to Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'CMENUS.ANS',4,false,22)
  else ShowFile(1,TextFilePath+'CMENUS.ASC',4,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<H.Q.>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','I','M','R'..'T'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','I','M','R'..'T']) or (not CommCarrier or GameOverFlag);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ CommPostMenu - Communications post menu }
procedure CommPostMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('D')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Comm. Post .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[E]  E-Mail');
   SendLn('-[F]  Frontier Log');
   SendLn('-[P]  Post a Message');
   SendLn('-[R]  Read Messages');
   SendLn('-[*]  Back to Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'CMENUS.ANS',3,false,22)
  else ShowFile(1,TextFilePath+'CMENUS.ASC',3,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Comm. Post>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','E'..'F','P','R'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','E'..'F','P','R']) or (not CommCarrier or GameOverFlag);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ ShowComplexHelp - Show complex help }
procedure ShowComplexHelp;
begin
 ClearScreen;
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 SendLn(AnsiColor(14)+'Hydrite Prison');
 SendLn(AnsiColor(6)+'~~~~~~~~~~~~~~'+AnsiColor(10));
 SendLn('-[C]  Check Status');
 SendLn('-[P]  Post Complex message');
 SendLn('-[R]  Receive Complex messages');
 SendLn('-[S]  Commit Suicide');
 SendLn('-[U]  Use Equipment');
 SendCRLF;
 SendLn('-[*]  Logoff');
end;
{ BaseMainHallMenu - Base main hall menu }
procedure BaseMainHallMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('F')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Base Main Hall .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[B]  Barracks');
   SendLn('-[C]  Control Room');
   SendLn('-[R]  Radio Room');
   SendLn('-[S]  Storage Bins');
   SendLn('-[T]  Technical Center');
   SendLn('-[*]  Logoff');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'BMENUS.ANS',1,false,22)
  else ShowFile(1,TextFilePath+'BMENUS.ASC',1,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Base Main Hall>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in ['!','*','?','B'..'C','R'..'T'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in ['!','*','?','B'..'C','R'..'T']) or (GameOverFlag or not CommCarrier);
 SendLn(Ch);
end;
{ BaseBarracksMenu - Base barracks menu }
procedure BaseBarracksMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('G')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Base Barracks .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[A]  Adjust User Specs');
   SendLn('-[C]  Check Status');
   SendLn('-[R]  Base Roster');
   SendLn('-[U]  Use Equipment');
   SendLn('-[V]  View/Attack Recruit');
   SendLn('-[W]  Wastelands');
   SendLn('-[*]  To Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'BMENUS.ANS',2,false,22)
  else ShowFile(1,TextFilePath+'BMENUS.ASC',2,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Base Barracks>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','A','C','R','U'..'W'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','A','C','R','U'..'W']) or (GameOverFlag or not CommCarrier);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ BaseStorageMenu - Base storage menu }
procedure BaseStorageMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('H')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Base Storage Bins .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[C]  Check Status');
   SendLn('-[I]  Inventory');
   SendLn('-[D]  Drop Items');
   SendLn('-[P]  Pickup Items');
   SendLn('-[*]  Return to Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'BMENUS.ANS',4,false,22)
  else ShowFile(1,TextFilePath+'BMENUS.ASC',4,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Base Storage>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','C'..'D','I','P'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','C'..'D','I','P']) or (GameOverFlag or not CommCarrier);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ BaseTechMenu - Base tech menu }
procedure BaseTechMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('I')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Base Tech Center .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[B]  Base Range Finder');
   SendLn('-[C]  Check Status');
   SendLn('-[D]  Decontamination Chamber');
   SendLn('-[I]  Information Cabinet');
   if (bases[CurBaseIdx].f26=4) and (((player.f0=bases[CurBaseIdx].f32) or ((bases[CurBaseIdx].f54=player.f176) or (
    player.f176-10=
  bases[CurBaseIdx].f54))) and ((player.f176>0) or (player.f0=bases[CurBaseIdx].f32))) then SendLn(
   '-[S]  Scan Base Area');
   if bases[CurBaseIdx].f53 then SendLn('-[T]  Telepod :[ '+AnsiColor(14)+'Active'+AnsiColor(3))
   else SendLn('-[T]  Telepod :[ None');
   SendLn('-[*]  Back to Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'BMENUS.ANS',6,false,22)
  else ShowFile(1,TextFilePath+'BMENUS.ASC',6,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Base Tech Center>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','B'..'D','I','S'..'T'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','B'..'D','I','S'..'T']) or (GameOverFlag or not CommCarrier);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ BaseControlMenu - Base control menu }
procedure BaseControlMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('J')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Base Control Room .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[C]  Configure Base/Status');
   if player.f0=bases[CurBaseIdx].f32 then SendLn('-[D]  Destruction of Base');
   if (player.f0=bases[CurBaseIdx].f32) or (player.f176-10=bases[CurBaseIdx].f54) then SendLn('-[E]  Exile Recruit');
   SendLn('-[L]  View Base Log');
   SendLn('-[*]  Back to Main Hall');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'BMENUS.ANS',3,false,22)
  else ShowFile(1,TextFilePath+'BMENUS.ASC',3,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Base Control Room>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','C'..'E','L'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','C'..'E','L']) or (GameOverFlag or not CommCarrier);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
{ BaseRadioMenu - Base radio menu }
procedure BaseRadioMenu(var Ch:char);
var Found:boolean;                { Indicates a matching entry }
begin
 TermLineFlags[5]:=0;
 AbortKeyChar:=' ';
 if AnsiTermActive then SendTermCmd('K')
 else begin
  if player.f63 then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'[. Base Radio Room .]'+AnsiColor(3));
   SendLn('');
   SendLn('-[E]  E-Mail from Complex');
   SendLn('-[F]  View Complex Log');
   SendLn('-[P]  Post Complex Message');
   SendLn('-[R]  Receive Complex Messages');
   SendLn('-[S]  Send Base Message');
   SendLn('-[*]  Return to Base Menu');
  end
  else if AnsiEnabled then ShowFile(1,TextFilePath+'BMENUS.ANS',5,false,22)
  else ShowFile(1,TextFilePath+'BMENUS.ASC',5,false,22);
  SendCRLF;
 end;
 SendStr(AnsiColor(9)+'-<Base Radio Room>  é ');
 Found:=false;
 if TermLineFlags[5]<>0 then begin
  Ch:=upcase(AbortKeyChar);
  if Ch in [#13,'!','*','?','E'..'F','P','R'..'S'] then Found:=true;
 end;
 if not Found then
  repeat
   Ch:=upcase(GetKey);
  until (Ch in [#13,'!','*','?','E'..'F','P','R'..'S']) or (GameOverFlag or not CommCarrier);
 if Ch=#13 then Ch:='*';
 SendLn(Ch);
end;
end.
