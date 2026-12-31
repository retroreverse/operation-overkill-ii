{ =========================================================================== }
{  OOPERSON.PAS                                                               }
{  Recruit Chambers: personal specs, trainer, and roster lists                }
{ =========================================================================== }
unit OOPERSON;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure RecruitChambersMenu(var Ch:char);
procedure TerminateCharacter;
procedure AdjustSpecsMenu;
procedure SetCombatDelay;
implementation
uses OOLIB,OODISP,OODATE,OOIO,OOCOMM;
procedure ToggleAnsiTerm; forward;
procedure ChangeAccessCode; forward;
procedure SetCombatQuote; forward;
procedure ShowMorgueList; forward;
procedure ShowActiveRecruits; forward;
procedure ShowLevelProgress; forward;
procedure VisitTrainer; forward;
{ ToggleAnsiTerm - Toggle ANSI ANSIterm }
procedure ToggleAnsiTerm;
begin
 if not AnsiTermActive then begin
  SendCRLF;
  SendLn(AnsiColor(15)+'Activate your Overkill Ansiterm now and press return.');
  AnsiTermActive:=true;
  PausePrompt;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(3)+'The Overkill Ansiterm has been disabled.');
  AnsiTermActive:=false;
  PausePrompt;
 end;
end;
{ ChangeAccessCode - Change access code }
procedure ChangeAccessCode;
var Line:Str10;                   { Current line of text }
 Ch:char;                         { Input character or menu response }
begin
 SendCRLF;
 SendStr(AnsiColor(15)+'Requesting new Access Code?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 SendCRLF;
 SendLn(AnsiColor(1)+'                               ..........');
 SendStr(AnsiColor(11)+'Enter your new Access Code.  é ');
 Line:=UpStr(ReadLineCRLF);
 if length(Line)>0 then begin
  player.f52:=Line;
  SendCRLF;
  SendLn(AnsiColor(14)+'Password change accepted.');
  PausePrompt;
 end;
end;
{ TerminateCharacter - Terminate character }
procedure TerminateCharacter;
var Line:string[70];              { Current line of text }
 Ch:char;                         { Input character or menu response }
 I:integer;
begin
 SendCRLF;
 SendStr(AnsiColor(15)+'Requesting termination?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 SendCRLF;
 SendLn(AnsiColor(11)+'State your last request (60 chars max).');
 SendCRLF;
 SendStr('é ');
 Line:=ReadLineCRLF;
 SendCRLF;
 if (player.f114=7) and (player.f117=3) then begin
  SendLn(AnsiColor(12)+'You tire of the Hydrite Prison and resurrecting sounds like the only hope');
  SendLn('of returning to the Complex.  You walk over to the wall and pull the cover');
  SendLn('off of the Transmitter.  You break the wires and set them into the back of');
  SendLn('your mouth.  With the flick of the wrist, you switch on the Transmitter,');
  SendLn('resulting in an instantaneous, electrifying death.');
  SendCRLF;
  Delay(3000);
  SendLn('The Hydrites drag your rotting body back out into the wastelands and leave');
  SendLn('you for the vultures.');
  player.f122[1]:=-1;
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
  player.f115:=PrisonExitX;
  player.f116:=PrisonExitY;
  player.f117:=1;
  player.f114:=3;
  WriteGameLog('N','Commited suicide in the Hydrite Prison!!');
  PausePrompt;
 end
 else begin
  SendLn(AnsiColor(12)+'You set a laser to your head, turn on the power, and a red beam forms.');
  SendLn('The laser beam quickly carves a hole in your temple and pierces through');
  SendLn('your cranium.');
  WriteGameLog('N','Committed suicide!!');
  player.f122[1]:=-1;
  PausePrompt;
 end;
 if length(Line)>0 then WriteGameLog('N','"'+Line+'"');
 SyncSystemClock;
 player.f216:=CurJulianDay;
 GameOverFlag:=true;
end;
{ SetCombatDelay - Set combat delay }
procedure SetCombatDelay;
var I:integer;
begin
 ClearScreen;
 SendLn(AnsiColor(10)+'The Combat Delay is the amount of time paused AFTER each text line during');
 SendLn('the combat sequences.');
 SendCRLF;
 SendLn(AnsiColor(14)+'If you want the combat sequences to proceed faster, lower this value.  The');
 SendLn('default value is 1000 and a value of 1 will have no delay. This does not affect');
 SendLn('the rate of the Action Combat');
 SendCRLF;
 SendLn(AnsiColor(13)+'Combat Delay  é '+IntToStr(player.f67));
 SendCRLF;
 I:=ReadNumber(AnsiColor(9)+'Enter your desired combat delay (0 for no change).  é ');
 SendCRLF;
 if I>2000 then I:=2000;
 if I>0 then begin
  player.f67:=I;
  SendLn(AnsiColor(14)+'Combat delay has now been set to '+IntToStr(player.f67)+'.');
  PausePrompt;
 end;
end;
{ SetCombatQuote - Set combat quote }
procedure SetCombatQuote;
var Line:Str80;                   { Current line of text }
begin
 ClearScreen;
 SendLn(AnsiColor(14)+'Your "quote" line is displayed during combat when other players are');
 SendLn('battling you.  (Use "%name%" to similate your opponents name!)');
 SendCRLF;
 SendLn(AnsiColor(15)+'Your current quote line is:');
 SendCRLF;
 if length(player.f218)=0 then SendLn(AnsiColor(5)+'"'+AnsiColor(13)+'<Nothing>'+AnsiColor(5)+'"')
 else SendLn(AnsiColor(5)+'"'+AnsiColor(13)+player.f218+AnsiColor(5)+'"');
 SendCRLF;
 SendLn(AnsiColor(14)+'Enter a new quote line now, or enter ''*'' to retain old quote line:');
 SendCRLF;
 SendStr(AnsiColor(7)+'>'+AnsiColor(15));
 Line:=ReadLineCRLF;
 if Line[1]<>'*' then begin
  if length(Line)>0 then Line[1]:=upcase(Line[1]);
  SendCRLF;
  player.f218:=Line;
  SendLn(AnsiColor(14)+'Your new quote line has been saved!');
  PausePrompt;
 end;
end;
{ AdjustSpecsMenu - Adjust specifications menu }
procedure AdjustSpecsMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('c')
   else begin
    SendLnAbort(AnsiColor(13)+'Adjust Specifications:');
    SendLnAbort(AnsiColor(5)+'~~~~~~~~~~~~~~~~~~~~~');
    SendLnAbort(AnsiColor(10)+'-[A]  Ansi Color On/Off');
    SendLnAbort('-[C]  Combat Action/Stat-Random');
    SendLnAbort('-[D]  Disable/Enable Ansiterm');
    SendLnAbort('-[E]  Expert Menus On/Off');
    SendLnAbort('-[F]  Fight-Text Delay Change');
    SendLnAbort('-[P]  Password Change');
    SendLnAbort('-[Q]  Quote for Combat');
    SendLnAbort('-[S]  Scanner Scroll/Stationary');
    SendLnAbort('-[T]  Terminate Yourself');
    SendCRLF;
    SendLnAbort('-[*]  Exit');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Specs>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'!','*','?','A','C'..'F','P'..'Q','S'..'T']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'A': begin
     SendCRLF;
     AnsiEnabled:=not AnsiEnabled;
     if AnsiEnabled then SendLn(AnsiColor(12)+'ANSI color now ON!')
     else SendLn(AnsiColor(3)+'ANSI color now OFF!');
     PausePrompt;
    end;
    'C': ToggleCombatMode;
    'D': ToggleAnsiTerm;
    'P': ChangeAccessCode;
    'Q': SetCombatQuote;
    'E': begin
     SendCRLF;
     player.f63:=not player.f63;
     if player.f63 then SendLn(AnsiColor(12)+'Expert level now ON!')
     else SendLn(AnsiColor(15)+'Expert level now OFF!');
     PausePrompt;
    end;
    'S': begin
     SendCRLF;
     player.f64:=not player.f64;
     if player.f64 then SendLn(AnsiColor(12)+'Infrared Scanner now set to "stationary".')
     else SendLn(AnsiColor(15)+'Infrared Scanner now set to "scroll".');
     PausePrompt;
    end;
    'T': TerminateCharacter;
    'F': SetCombatDelay;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ ShowMorgueList - Show morgue list }
procedure ShowMorgueList;
var I:byte;
 J:byte;
begin
 I:=0;
 ClearScreen;
 SendLn(AnsiColor(14)+'The Morgue:');
 SendLn(AnsiColor(2)+'~~~~~~~~~~');
 SendLn(AnsiColor(15)+'The following is a listing of the recently deceased:');
 SendCRLF;
 SendStr(AnsiColor(7));
 for J:=1 to TotalPlayers do
  if (length(r26[J].f0)>0) and (r26[J].f25=true) then begin
   SendStr(PadStr(r26[J].f0,false,30));
   if r26[J].f23=0 then SendLn('Complex')
   else SendLn('Wasteland');
   inc(I);
  end;
 SendCRLF;
 SendLn(AnsiColor(6)+'Total body count : '+IntToStr(I));
 PausePrompt;
end;
{ ShowActiveRecruits - Show active recruits }
procedure ShowActiveRecruits;
var I:byte;
 J:byte;
begin
 I:=0;
 ClearScreen;
 SendLn(AnsiColor(12)+'Active Recruits');
 SendLn(AnsiColor(1)+'~~~~~~~~~~~~~~~'+AnsiColor(3));
 TermLineFlags[5]:=0;
 for J:=1 to TotalPlayers do
  if length(r26[J].f0)>0 then begin
   inc(I);
   if r26[J].f25=true then SendStrAbort(PadStr(r26[J].f0+' ('+AnsiColor(14)+'Å'+AnsiColor(3)+')',false,24))
   else SendStrAbort(PadStr(r26[J].f0,false,24));
   if r26[J].f23=0 then SendStrAbort(PadStr('Complex',false,15))
   else SendStrAbort(PadStr('Wasteland',false,15));
   if I mod 2=0 then SendLnAbort('');
  end;
 SendCRLF;
 SendCRLF;
 SendLn(AnsiColor(11)+'Total Recruits : '+IntToStr(I));
 PausePrompt;
end;
{ ShowLevelProgress - Show level progress }
procedure ShowLevelProgress;
var Amt:longint;                  { Amount under consideration }
 Total:longint;                   { Running total }
 I:byte;
begin
 I:=player.f85+1;
 SendCRLF;
 SendLn(AnsiColor(10)+'Mouse scribbles a few calculations on a pad of recycled paper and');
 SendLn('scratches his head in thought.'+AnsiColor(14));
 SendCRLF;
 SendStr('"Your current level is '+AnsiColor(15)+IntToStr(player.f85)+AnsiColor(14)+', and you have ');
 SendLn(AnsiColor(15)+IntToStr(player.f81)+AnsiColor(14)+' experience points.');
 SendCRLF;
 case I of
  1: Total:=ExpLevel1;
  2: Total:=ExpLevel2;
  3: Total:=ExpLevel3;
  4: Total:=ExpLevel4;
  5: Total:=ExpLevel5;
  6: Total:=ExpLevel6;
  7: Total:=ExpLevel7;
  8: Total:=ExpLevel8;
  9: Total:=ExpLevel9;
  10: Total:=ExpLevel10;
  11: Total:=ExpLevel11;
  12: Total:=ExpLevel12;
  13: Total:=ExpLevel13;
  14: Total:=ExpLevelMax;
 end;
 SendStr('Level '+AnsiColor(15)+IntToStr(I)+AnsiColor(14)+' requires '+AnsiColor(15)+IntToStr(Total));
 SendLn(AnsiColor(14)+' experience points.');
 SendCRLF;
 Amt:=Total-player.f81;
 SendStr(AnsiColor(14)+'You have '+AnsiColor(15)+IntToStr(Amt)+AnsiColor(14));
 SendLn(' experience points to go until the next level, '+player.f93+'."');
 PausePrompt;
end;
{ VisitTrainer - Visit trainer }
procedure VisitTrainer;
var Ch:char;                      { Input character or menu response }
 fill1:byte;                      { Preserve data segment spacing }
 fill2:Tarray_1_4_of_byte;        { Preserve data segment spacing }
begin
 ClearScreen;
 SendLn(AnsiColor(11)+'As you enter the side-door from the Recruit Chambers, a skrawny little man');
 SendStr('by the name of Mouse scurries to greet you, ');
 if player.f85=player.f86 then begin
  SendLn('"Hello again!"');
  ShowLevelProgress;
 end
 else begin
  SendLn('"Which attribute wouldja like');
  SendLn('to excel in?"');
  SendCRLF;
  repeat
   SendLn(AnsiColor(15)+'Your Current Attributes:');
   SendLn(AnsiColor(8)+'~~~~~~~~~~~~~~~~~~~~~~~');
   SendStr(AnsiColor(10)+'Strength    :[ '+AnsiColor(11));
   SendStr(PadStr(IntToStr(player.f118[1]),false,3));
   SendLn('  ('+IntToStr(player.f119)+')');
   SendStr(AnsiColor(10)+'Dexterity   :[ '+AnsiColor(11));
   SendStr(PadStr(IntToStr(player.f120[1]),false,3));
   SendLn('  ('+IntToStr(player.f121)+')');
   SendStr(AnsiColor(10)+'Hit Points  :[ '+AnsiColor(11));
   SendStr(PadStr(IntToStr(player.f122[1]),false,3));
   SendLn('  ('+IntToStr(player.f124)+')');
   SendCRLF;
   SendLn(AnsiColor(12)+'Choose one of the following options:'+AnsiColor(3));
   SendCRLF;
   SendLn('-[S]  Increase your Strength   by 4');
   SendLn('-[D]  Increase your Dexterity  by 4');
   SendLn('-[H]  Increase your Hit Points by 4');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<Training>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in ['D','H','S']) or (not CommCarrier or GameOverFlag);
   SendLn(Ch);
   case Ch of
    'S': begin
     inc(player.f118[1],4);
     inc(player.f119,4);
    end;
    'D': begin
     inc(player.f120[1],4);
     inc(player.f121,4);
    end;
    'H': begin
     inc(player.f124,4);
     inc(player.f122[1],4);
    end;
   end;
   if CommCarrier and not GameOverFlag then player.f86:=player.f86+1;
   ClearScreen;
   SendLn(AnsiColor(14)+'"Ahh, yes, ye seem ta be ready, recruit!" Mouse exclaims as he hands');
   SendLn('you a bulky training suit.  With a flick of a switch, a hologram of a');
   SendLn('dreaded Hydrite appears before you as the lights dim.');
   Delay(2000);
   SendCRLF;
   SendLn('After several rounds of simulated combat, the lights return to normal and');
   SendLn('you shed the training suit.  Your training has been completed.');
   if player.f86>4 then begin
    PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(10)+'With the fighting experience you''ve gained, encounters with creatures');
    SendStr('on map level');
    case player.f86 of
     5..6: SendStr(AnsiColor(140)+' 1');
     7..8: SendStr('s '+AnsiColor(140)+'1 '+AnsiColor(10)+'and '+AnsiColor(140)+'2');
     9: SendStr('s '+AnsiColor(140)+'1, 2, '+AnsiColor(10)+'and '+AnsiColor(140)+'3');
     10..15: SendStr('s '+AnsiColor(140)+'1, 2, 3, '+AnsiColor(10)+'and '+AnsiColor(140)+'4');
    end;
    SendLn(AnsiColor(10)+' will have low experience and water crystal values.');
   end;
   if player.f86<=4 then begin
    inc(player.f77,2000);
    SendCRLF;
    SendLn(AnsiColor(15)+'As a token of congratulations, the Complex bestows you 2000 crystals.');
   end;
   if player.f86>4 then begin
    SendCRLF;
    SendLn(AnsiColor(11)+'Your current ranking has gained the attention of the Complex officials.  In');
    SendLn('order to promote terrain mapping and territory exploration, the Complex');
    SendLn('will now require a lodging fee for your stay inside the barracks.  Your');
    SendStr('current fee per stay is : '+AnsiColor(140)+IntToStr(CalcUpkeepCost(player.f86)));
    SendLn(AnsiColor(11)+' crystals.');
   end;
   if player.f85=player.f86 then ShowLevelProgress
   else begin
    PausePrompt;
    ClearScreen;
   end;
  until (player.f85=player.f86) or (GameOverFlag or not CommCarrier);
 end;
end;
{ RecruitChambersMenu - Recruit chambers menu }
procedure RecruitChambersMenu(var Ch:char);
var Key:char;                     { Result from upcase }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('b')
   else begin
    SendLnAbort(AnsiColor(15)+'Recruit Chambers');
    SendLnAbort(AnsiColor(4)+'~~~~~~~~~~~~~~~~'+AnsiColor(11));
    SendLnAbort('-[A]  Adjust Specs');
    SendLnAbort('-[C]  Check Status');
    SendLnAbort('-[M]  Morgue Listing');
    SendLnAbort('-[R]  Roster Status');
    SendLnAbort('-[T]  Training Room');
    SendLnAbort('-[U]  Use Equipment');
    SendLnAbort('-[V]  View Recruit');
    SendCRLF;
    SendLnAbort('-[*]  Exit to Barracks');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Chambers>  é ');
   end;
   if TermLineFlags[5]<>0 then Key:=upcase(AbortKeyChar)
   else
    repeat
     Key:=upcase(GetKey);
    until (Key in [#13,'*','A','C','M','R','T'..'V']) or (not CommCarrier or GameOverFlag);
   if Key=#13 then Key:='*';
   SendLn(Key);
   case Key of
    'C': ShowPlayerStats(player,1,true);
    'M': ShowMorgueList;
    'R': ShowActiveRecruits;
    'T': VisitTrainer;
    'A': AdjustSpecsMenu;
    'U': begin
     Ch:='U';
     Key:='*';
    end;
    'V': begin
     Key:='*';
     Ch:='V';
    end;
    '*': Ch:='*';
   end;
  end
  else player.f114:=0;
 until (Key='*') or (GameOverFlag or not CommCarrier);
end;
end.
