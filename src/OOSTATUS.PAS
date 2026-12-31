{ =========================================================================== }
{  OOSTATUS.PAS                                                               }
{  Gate status report, Sysop paging, and online Help menu                     }
{ =========================================================================== }
unit OOSTATUS;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure PageSysop;
procedure ShowHelpMenu;
procedure ShowGateStatus;
implementation
uses OOLIB,OODISP,OODATE,OOIO,OOCOMM;
{ ShowGateStatus - Display wasteland gate status report for current session }
procedure ShowGateStatus;
var I:byte;
begin
 ClearScreen;
 SyncSystemClock;
 I:=MinutesElapsed(CurJulianDay,today.hour,today.min,LoginJulianDay,LoginHour,LoginMinute);
 SendLn(AnsiColor(3)+'The service guard at the wasteland gate posts a report.');
 SendCRLF;
 SendLn(AnsiColor(6)+'Time upon entering :[ '+AnsiColor(15)+today.date);
 SendLn(AnsiColor(6)+'Time remaining     :[ '+AnsiColor(15)+IntToStr(TimeAllowedMin-I)+' min.');
 SendCRLF;
 SendStr(AnsiColor(6)+'Monster activity   :[ '+AnsiColor(15));
 case MonsterActivity of
  0: SendLn('Not active');
  1: SendLn('Hibernating');
  2: SendLn('Stirring');
  3: SendLn('Roaming');
  4: SendLn('Traveling');
  5: SendLn('Feeding');
 end;
 SendLn(AnsiColor(6)+'Total kills today  :[ '+AnsiColor(15)+IntToStr(SessionKills));
 SendCRLF;
 SendLn(AnsiColor(6)+'Crystals on hand   :[ '+AnsiColor(15)+IntToStr(player.f77));
 SendLn(AnsiColor(6)+'Hit Point status   :[ '+AnsiColor(15)+IntToStr(player.f122[1])+'  ('+IntToStr(
  player.f124)+')');
 SendLn(AnsiColor(6)+'Radiation factor   :[ '+AnsiColor(15)+IntToStr(player.f130)+'%');
 SendCRLF;
 SendLn(AnsiColor(6)+'Complex Location   :[ '+AnsiColor(15)+IntToStr(ComplexX)+','+IntToStr(ComplexY)+',1');
 if not player.f63 then SendLn(chr(LineFeedChar)+AnsiColor(3)+
  '(To return immediately to the Complex, move directly south.)');
end;
{ PageSysop - Sound local speaker alert to page the Sysop if within hours }
procedure PageSysop;
var I:byte;
 J:byte;
begin
 SendCRLF;
 if TermLineFlags[6]=0 then begin
  J:=0;
  if (SysopPageStartHr<today.hour) and (SysopPageEndHr>today.hour) then J:=1;
  if (SysopPageStartHr=today.hour) and (SysopPageStartMin<=today.min) then J:=1;
  if (SysopPageEndHr=today.hour) and (SysopPageEndMin>=today.min) then J:=1;
  if J=1 then begin
   for J:=1 to 2 do begin
    for I:=1 to 5 do begin
     Sound(800);
     Delay(30);
     Sound(500);
     Delay(30);
    end;
    NoSound;
   end;
   SendLn(AnsiColor(15)+'The Sysop has been notified of your presence.');
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(15)+'The Sysop is not available at this time.');
  end;
 end
 else SendLn(AnsiColor(12)+'The Sysop is not available.');
 TermLineFlags[6]:=1;
 PausePrompt;
end;
{ ShowHelpMenu - Display online help topics and game documentation files }
procedure ShowHelpMenu;
var I:byte;
begin
 repeat
  I:=0;
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('h')
   else begin
    SendLnAbort(AnsiColor(11)+'Help Information:');
    SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~~~~'+AnsiColor(15));
    SendLnAbort('-[1]  Scenario');
    SendLnAbort('-[2]  Character');
    SendLnAbort('-[3]  Complex');
    SendLnAbort('-[4]  Wastelands');
    SendLnAbort('-[5]  Bases');
    SendLnAbort('-[6]  Action Combat');
    SendLnAbort('');
    SendLnAbort('-[7]  Bulletin Info');
    SendLnAbort('-[8]  Logon News Info');
    SendLnAbort('');
    SendLnAbort('-[0]  Exit');
    SendCRLF;
   end;
   I:=ReadNumber(AnsiColor(9)+'Infofile #  é ');
   if (I>0) and (I<9) then begin
    case I of
     1: begin
      if AnsiEnabled then ShowFile(1,TextFilePath+'SCENARIO.ANS',0,false,22)
      else ShowFile(1,TextFilePath+'SCENARIO.ASC',0,false,22);
     end;
     2: begin
      if AnsiEnabled then ShowFile(1,TextFilePath+'CHARINFO.ANS',0,false,22)
      else ShowFile(1,TextFilePath+'CHARINFO.ASC',0,false,22);
     end;
     3: begin
      if AnsiEnabled then ShowFile(1,TextFilePath+'COMPLEX.ANS',0,false,22)
      else ShowFile(1,TextFilePath+'COMPLEX.ASC',0,false,22);
     end;
     4: begin
      if AnsiEnabled then ShowFile(1,TextFilePath+'WASTELND.ANS',0,false,22)
      else ShowFile(1,TextFilePath+'WASTELND.ASC',0,false,22);
     end;
     5: begin
      if AnsiEnabled then ShowFile(1,TextFilePath+'BASE.ANS',0,false,22)
      else ShowFile(1,TextFilePath+'BASE.ASC',0,false,22);
     end;
     6: ShowFile(1,TextFilePath+'COMBAT.ASC',2,true,22);
     7: begin
      if FileExistsDisp(DataPath+'BULLETIN.ASC') then ShowFile(1,TextFilePath+'BULLETIN.ASC',0,false,22)
      else if FileExistsDisp(TextFilePath+'WHATSNEW.TXT') then ShowFile(1,TextFilePath+'WHATSNEW.TXT',0,false,22)
      else if FileExistsDisp('WHATSNEW.TXT') then ShowFile(1,'WHATSNEW.TXT',0,false,22)
      else begin
       SendLn(AnsiColor(14));
       CenterLn('No information available from HX-Force Headquarters.');
      end;
     end;
     8: begin
      if FileExistsDisp(NewsPath+'NEWS.ASC') then ShowFile(0,NewsPath+'NEWS.ASC',0,false,22)
      else begin
       SendLn(AnsiColor(14));
       CenterLn('No news from HX-Force Headquarters.');
      end;
     end;
    end;
    PausePrompt;
   end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
end.
