{ =========================================================================== }
{  MAINTOO.PAS                                                                }
{  Operation: Overkill II v1.20 - Daily & Per-Play Maintenance                }
{ =========================================================================== }
{$S-,I+,R-,B-,V-,G-}
program MAINTOO;
uses oocrt,dos,OOGLOBAL,OOFOSSIL,ASYNC,OOCOMM,OOANSI,OOIO,OODATE,OODISP,OOLIB,OOINIT,OOFAME,OOEXIT,MTCOLOR,OOMOVE,
  OOINVEN,MTPVP;
const
 ExitTrapActive:boolean=true;     { Exit trap active }
 ExitHaltCode:byte=0;             { Exit halt code }
var
 TaskLogX:byte;                   { Task log x }
 TaskLogY:byte;                   { Task log y }
 MapAllocX:integer;               { Map alloc x }
 MapAllocY:integer;               { Map alloc y }
 fill0FF8:array[1..2] of byte;    { Preserve data segment spacing }
 DailyMaintDue:boolean;           { Daily maintenance due }
procedure LogMaintTask(TextStr:Str80; var Num:byte; var Idx:byte); forward;
procedure MarkTaskDone(Num:byte; Idx:byte); forward;
procedure FindFreeBaseSlot; forward;
procedure ResetDailyCalls; forward;
procedure RunBankInterest; forward;
procedure CheckPlayerDecay; forward;
procedure HydriteAttackBases; forward;
procedure PostHydriteMessage; forward;
procedure HydriteRaidBank; forward;
procedure HydriteCaptureRecruit; forward;
procedure FeedNukem; forward;
procedure UpdateNukemStats; forward;
procedure RunNukemMaint; forward;
procedure UpdateWeatherReport; forward;
procedure TrimFrontierLog; forward;
{$F+}procedure MaintExitHandler(Num:byte); forward; {$F-}
procedure DrawMaintScreen; forward;
procedure ShowMaintBanner(TextStr:Str80); forward;
procedure ParseMaintArgs; forward;
procedure InitMaintSession; forward;
procedure CheckDailyMaintDue(var Flag:boolean); forward;
procedure RunDailyMaint; forward;
procedure RunPerPlayMaint; forward;
{ LogMaintTask - Log maintenance task }
procedure LogMaintTask(TextStr:Str80; var Num:byte; var Idx:byte);
begin
 Num:=WhereX;
 Idx:=WhereY;
 write('                                                                      ');
 GotoXY(Num,Idx);
 if AnsiEnabled then TextColor(14);
 write('  [');
 Num:=WhereX;
 Idx:=WhereY;
 write(' ');
 write('] ');
 if AnsiEnabled then SendStr(AnsiColor(15));
 SendLn(TextStr);
 GotoXY(Num,Idx);
end;
{ MarkTaskDone - Mark task done }
procedure MarkTaskDone(Num:byte; Idx:byte);
begin
 if AnsiEnabled then TextColor(10);
 GotoXY(Num,Idx);
 writeln('û');
end;
{ FindFreeBaseSlot - Find free base slot }
procedure FindFreeBaseSlot;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 I:=101;
 Done:=false;
 repeat
  dec(I);
  seek(f_player,I);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   TotalPlayers:=I;
   Done:=true;
  end;
 until (I=1) or Done;
end;
{ ResetDailyCalls - Reset daily calls }
procedure ResetDailyCalls;
var I:byte;
begin
 LogMaintTask('Resetting calls-per-day',TaskLogX,TaskLogY);
 for I:=1 to TotalPlayers do begin
  seek(f_player,I);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   player2.f70:=0;
   seek(f_player,I);
   write(f_player,player2);
  end;
 end;
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{ RunBankInterest - Run bank interest }
procedure RunBankInterest;
var I:byte;
 J:byte;
 K:byte;
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 Idx:byte;                        { Selected entry number }
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
begin
 WriteGameLog('N','Storage Bank calculations');
 LogMaintTask('Storage Bank calculations',TaskLogX,TaskLogY);
 TextColor(3);
 WriteGameLog('5','Calculating Interest');
 for I:=1 to TotalPlayers do begin
  seek(f_player,I);
  read(f_player,player2);
  LoadBankAccount(player2.f0,r_inv,Idx);
  if (r_inv.f0='NOBODY') and (player2.f177>0) then begin
   Found:=false;
   Ok:=false;
   K:=1;
   while not Found and not Ok do begin
    assign(f_inv,DataPath+bankfn);
    reset(f_inv);
    seek(f_inv,K);
    read(f_inv,r_inv);
    if r_inv.f0='NOBODY' then Found:=true
    else K:=K+1;
    if K=100 then Ok:=true;
    close(f_inv);
   end;
   if not Ok then begin
    Idx:=K;
    r_inv.f0:=player2.f0;
    r_inv.f21:=0;
    r_inv.f25:=0;
    r_inv.f26:=0;
    r_inv.f27:=0;
    r_inv.f28:=0;
    r_inv.f32:=0;
    r_inv.f36:=0;
    r_inv.f38:=true;
   end;
  end;
  if player2.f177>0 then begin
   Amt:=player2.f177 div 16;
   player2.f177:=player2.f177+Amt;
   if player2.f177>1000000 then player2.f177:=1000000;
   r_inv.f28:=r_inv.f28+Amt;
   r_inv.f38:=false;
  end;
  if player2.f181>0 then begin
   if r_inv.f36<0 then begin
    Total:=round(r_inv.f21*0.75);
    r_inv.f32:=r_inv.f32+Total;
    r_inv.f21:=r_inv.f21+Total;
    r_inv.f38:=false;
    if r_inv.f21>1000000 then r_inv.f21:=1000000;
    if r_inv.f36>=-4 then begin
     if player2.f177>=1 then begin
      if player2.f177>=r_inv.f21 then begin
       player2.f177:=player2.f177-r_inv.f21;
       r_inv.f21:=0;
       r_inv.f26:=r_inv.f26+1;
       WriteGameLog('9','Loan for '+player2.f0+' was paid in full with from savings');
      end
      else begin
       r_inv.f21:=r_inv.f21-player2.f177;
       player2.f177:=0;
       WriteGameLog('9','Loan for '+player2.f0+' was partially paid from savings');
      end;
      if (player2.f176>0) and (r_inv.f21>0) then begin
       if player2.f176>10 then J:=player2.f176-10
       else J:=player2.f176;
       assign(f_r57,DataPath+squadronfn);
       reset(f_r57);
       seek(f_r57,J);
       read(f_r57,r_r57);
       if r_r57.f53>0 then
        if r_r57.f53>=r_inv.f21 then begin
         r_r57.f53:=r_r57.f53-r_inv.f21;
         r_inv.f21:=0;
         r_inv.f26:=r_inv.f26+1;
         WriteGameLog('9','Loan for '+player2.f0+' was paid in full with Squadron funds');
        end
        else begin
         r_inv.f21:=r_inv.f21-r_r57.f53;
         r_r57.f53:=0;
         WriteGameLog('9','Loan for '+player2.f0+' was partially paid with Squadron funds');
        end;
       seek(f_r57,J);
       write(f_r57,r_r57);
       close(f_r57);
      end;
     end;
     if r_inv.f21>0 then begin
      K:=0;
      if r_inv.f27=player.f132[1] then K:=1
      else if r_inv.f27=player.f138[1] then K:=2
      else if r_inv.f27=player.f144[1] then K:=3;
      if K>0 then begin
       r_inv.f21:=r_inv.f21-5000;
       if r_inv.f21<0 then begin
        r_inv.f21:=0;
        WriteGameLog('9','Loan for '+player2.f0+' was fully paid with collateral');
       end
       else WriteGameLog('9','Loan for '+player2.f0+' was partially paid by collateral');
       case K of
        1: for J:=1 to 3 do player.f132[J]:=0;
        2: for J:=1 to 3 do player.f138[J]:=0;
        3: for J:=1 to 2 do player.f144[J]:=0;
       end;
      end;
     end;
    end;
   end;
   Amt:=r_inv.f21 div 5;
   r_inv.f21:=r_inv.f21+Amt;
   r_inv.f32:=r_inv.f32+Amt;
   if r_inv.f21>1000000 then r_inv.f21:=1000000;
   player2.f181:=r_inv.f21;
   r_inv.f38:=false;
  end;
  if (player2.f181>0) or (player2.f177>0) then begin
   seek(f_player,I);
   write(f_player,player2);
   SaveBankAccount(r_inv,Idx);
  end;
 end;
 WriteGameLog('5','Calculating Loan Fines');
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{ CheckPlayerDecay - Check player decay }
procedure CheckPlayerDecay;
var I:byte;
begin
 for I:=1 to 100 do begin
  seek(f_player,I);
  read(f_player,player2);
  if length(player2.f0)>0 then begin
   if (player2.f114>0) and ((player2.f117<>2) and ((player2.f117<>3) and ((player2.f122[1]<=0) and (
  CurJulianDay-player2.f71[1]>=4)))) then begin
    player2.f115:=0;
    player2.f116:=0;
    player2.f114:=0;
    player2.f117:=0;
    WriteGameLog('5',player2.f0+' -- Scraped from wastelands');
   end;
   if (player2.f122[1]<=0) and (player2.f122[1]<>-10) then player2.f122[1]:=-10;
   player2.f301:=0;
   seek(f_player,I);
   write(f_player,player2);
  end;
 end;
end;
{ HydriteAttackBases - Hydrite attack bases }
procedure HydriteAttackBases;
var I:byte;
begin
 assign(f_base,DataPath+basesfn);
 reset(f_base);
 for I:=1 to 40 do begin
  seek(f_base,I);
  read(f_base,r_base);
  if length(r_base.f0)>0 then begin
   randomize;
   if RandByte(100)<=20 then begin
    if r_base.f24>0 then begin
     dec(r_base.f24,RandByte(12)+7);
     if r_base.f24>0 then LogBulletin(#12,r_base.f0,r_base.f32,'Hydrites')
     else begin
      r_base.f24:=0;
      LogBulletin(#13,r_base.f0,r_base.f32,'Hydrites');
     end;
     WriteGameLog('9','Hydrites attack security on a base! : '+r_base.f0);
    end
    else if r_base.f27>0 then begin
     dec(r_base.f27,RandByte(10)+7);
     if r_base.f27<1 then r_base.f27:=1;
     LogBulletin(#12,r_base.f0,r_base.f32,'Hydrites');
     WriteGameLog('9','Hydrites attack structure on a base! : '+r_base.f0);
    end;
    seek(f_base,I);
    write(f_base,r_base);
   end;
  end;
 end;
 close(f_base);
end;
{ PostHydriteMessage - Post Hydrite message }
procedure PostHydriteMessage;
var fill0:array[1..4] of byte;    { Preserve data segment spacing }
 fill4:byte;                      { Preserve data segment spacing }
 I:byte;
begin
 LogMaintTask('Checking Hydrite transmissions',TaskLogX,TaskLogY);
 if (RandByte(100)<=20) and (TotalCommMsgs<=45) then begin
  assign(f_msgf,DataPath+messagesfn);
  reset(f_msgf);
  TotalCommMsgs:=filesize(f_msgf);
  r_msgf.f85[1]:='';
  r_msgf.f85[3]:='';
  assign(f_str,quotesfn);
  reset(f_str);
  I:=RandByte(26);
  seek(f_str,I);
  read(f_str,r_str);
  r_msgf.f85[2]:=r_str;
  close(f_str);
  GetDateTimeStr;
  r_msgf.f0:=today.time+' '+today.date;
  r_msgf.f41:='Hydrites';
  r_msgf.f62:=1;
  r_msgf.f63:='<Translated>';
  r_msgf.f84:=3;
  seek(f_msgf,TotalCommMsgs);
  write(f_msgf,r_msgf);
  inc(TotalCommMsgs);
  close(f_msgf);
 end;
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{ HydriteRaidBank - Hydrite raid bank }
procedure HydriteRaidBank;
var I:byte;
 J:word;
 Line:Str80;                      { Current line of text }
begin
 LogMaintTask('The Hydrites rush into the Storage Bank!',TaskLogX,TaskLogY);
 WriteGameLog('5','The Hydrites rush into the Storage Bank!');
 J:=0;
 for I:=1 to TotalPlayers do begin
  seek(f_player,I);
  read(f_player,player2);
  if (length(player2.f0)>0) and ((player2.f122[1]>0) and (player2.f177>65535)) then begin
   J:=RandWord(65535);
   dec(player2.f177,J);
   Line:=IntToStr(J)+' Crystals';
   WriteGameLog('9','The Hydrites steal '+IntToStr(J)+' crystals from '+player2.f0+'!');
   LogBulletin('<',Line,player2.f0,'The Hydrites');
   seek(f_player,I);
   write(f_player,player2);
  end;
 end;
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{ HydriteCaptureRecruit - Hydrite capture recruit }
procedure HydriteCaptureRecruit;
var Done:boolean;                 { Loop termination flag }
 I:byte;
 Found:boolean;                   { Indicates a matching entry }
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
begin
 LogMaintTask('The Hydrites are looking for a recruit to capture!',TaskLogX,TaskLogY);
 K:=RandByte(2);
 for J:=1 to K do begin
  I:=0;
  Found:=false;
  repeat
   inc(I);
   OpponentRecNum:=RandByte(TotalPlayers);
   seek(f_player,OpponentRecNum);
   read(f_player,player2);
   if (length(player2.f0)>0) and ((player2.f122[1]>0) and ((player2.f117=0) and (player2.f85>=MaxRangedWpnId))) then
    if player2.f119 div 3>=RandByte(100) then begin
     Found:=true;
     player2.f114:=3;
     player2.f117:=1;
     player2.f115:=PrisonExitX;
     player2.f116:=PrisonExitY;
     WriteGameLog('5',player2.f0+' escaped while being taken to the Hydrite Prison!');
     seek(f_player,OpponentRecNum);
     write(f_player,player2);
     LogBulletin(#28,'',player2.f0,'');
    end
    else begin
     Found:=true;
     assign(f_r24,DataPath+prisonfn);
     reset(f_r24);
     Done:=false;
     Idx:=0;
     repeat
      inc(Idx);
      seek(f_r24,Idx);
      read(f_r24,r_r24);
      if length(r_r24.f0)=0 then begin
       WriteGameLog('5',player2.f0+' kidnapped and taken to the Hydrite Prison!');
       Done:=true;
       r_r24.f0:=player2.f0;
       r_r24.f22:=player2.f85 shr 1+CurJulianDay;
       player2.f117:=3;
       player2.f114:=7;
       LoadControlData;
       SaveMapData('PRISONS.MAP',r_r43.f1);
       CalcHitChance(Idx+1+1,player2.f115,player2.f116);
      end;
     until Done or (Idx=9);
     if Done then begin
      seek(f_r24,Idx);
      write(f_r24,r_r24);
      seek(f_player,OpponentRecNum);
      write(f_player,player2);
      LogBulletin(#26,'',player2.f0,'');
     end;
     close(f_r24);
    end;
  until Found or (I=TotalPlayers);
  MarkTaskDone(TaskLogX,TaskLogY);
  if Found then
   if Done then LogMaintTask(player2.f0+' is captured and taken to their prison!',TaskLogX,TaskLogY)
   else LogMaintTask(player2.f0+' is captured, but escapes near the prison!',TaskLogX,TaskLogY);
  MarkTaskDone(TaskLogX,TaskLogY);
 end;
end;
{ FeedNukem - Feed Nukem }
procedure FeedNukem;
var I:byte;
begin
 LogMaintTask('Feeding Nukem',TaskLogX,TaskLogY);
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
 end;
 close(f_wpn);
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{ UpdateNukemStats - Update Nukem stats }
procedure UpdateNukemStats;
var I:byte;
begin
 assign(f_wpn,DataPath+nukemfn);
 reset(f_wpn);
 for I:=0 to 30 do begin
  r_wpn.f0:=wpns[I].f0;
  r_wpn.f1:=wpns[I].f1;
  r_wpn.f2:=wpns[I].f2;
  r_wpn.f3:=wpns[I].f3;
  r_wpn.dmg:=wpns[I].dmg;
  seek(f_wpn,I);
  write(f_wpn,r_wpn);
 end;
 close(f_wpn);
end;
{ RunNukemMaint - Run Nukem maintenance }
procedure RunNukemMaint;
var I:byte;
 J:byte;
 K:integer;
 Idx:byte;                        { Selected entry number }
 Num:integer;
begin
 FeedNukem;
 if RandByte(100)<=80 then begin
  K:=1000;
  Idx:=100;
  for I:=1 to 30 do
   if (wpns[I].f1>0) and ((wpns[I].f2>0) and (wpns[I].f0=1)) then begin
    Num:=CalcDistance(wpns[I].f1,wpns[I].f2,ThumperTargetX,ThumperTargetY);
    Num:=abs(ThumperTargetZ-wpns[I].f3)*5+Num;
    if Num<K then begin
     K:=Num;
     Idx:=I;
    end;
   end;
  if K<1000 then begin
   ThumperTargetX:=wpns[Idx].f1;
   ThumperTargetY:=wpns[Idx].f2;
   ThumperTargetZ:=wpns[Idx].f3;
   for J:=Idx to 29 do wpns[J]:=wpns[J+1];
   TempByte2:=0;
   TempByte3:=0;
   TempByte4:=0;
   TempByte1:=0;
   TempInt1:=0;
   TempInt2:=0;
   TempInt3:=0;
  end;
 end;
 UpdateNukemStats;
end;
{ UpdateWeatherReport - Update weather report }
procedure UpdateWeatherReport;
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
begin
 LogMaintTask('Tracking Weather Report',TaskLogX,TaskLogY);
 WriteGameLog('N','Tracking Weather Report');
 r_r33.p1.z:=2;
 TextColor(10);
 SaveMapData(WorldMapFile,r_r33.p1.z);
 repeat
  r_r33.p1.x:=RandByte(23)+1;
  r_r33.p1.y:=RandByte(28)+1;
 until IsPassableTile(r_r33.p1.x,r_r33.p1.y);
 r_r33.p2.z:=5;
 SaveMapData(WorldMapFile,r_r33.p2.z);
 repeat
  r_r33.p2.x:=RandByte(23)+1;
  r_r33.p2.y:=RandByte(28)+1;
 until IsPassableTile(r_r33.p2.x,r_r33.p2.y);
 r_r33.p4.z:=RandByte(5);
 SaveMapData(WorldMapFile,r_r33.p4.z);
 repeat
  r_r33.p4.x:=RandByte(23)+1;
  r_r33.p4.y:=RandByte(28)+1;
 until IsPassableTile(r_r33.p4.x,r_r33.p4.y);
 r_r33.f12:=0;
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{ TrimFrontierLog - Trim frontier log }
procedure TrimFrontierLog;
var I:integer;
 J:integer;
 Rec:TRec_0_1BEE_56;              { Record }
 BinFile:file of TRec_0_1BEE_56;  { Bin file handle }
begin
 WriteGameLog('N','Resizing Frontier Log');
 LogMaintTask('Resizing Frontier Log',TaskLogX,TaskLogY);
 assign(f_front,DataPath+frontierfn);
 reset(f_front);
 FrontierCount:=filesize(f_front);
 if FrontierCount>MaxFrontierLines then begin
  assign(BinFile,DataPath+'FRONTIER.NEW');
  rewrite(BinFile);
  I:=-1;
  for J:=FrontierCount-MaxFrontierLines to FrontierCount-1 do begin
   inc(I);
   seek(f_front,J);
   read(f_front,r_front);
   Rec.f0:=r_front.f0;
   Rec.f1:=r_front.f1;
   seek(BinFile,I);
   write(BinFile,Rec);
  end;
  close(BinFile);
  close(f_front);
  erase(f_front);
  rename(BinFile,DataPath+frontierfn);
  FrontierCount:=MaxFrontierLines;
 end
 else close(f_front);
 MarkTaskDone(TaskLogX,TaskLogY);
end;
{$F+}
{ Clean up when the maintenance program terminates. }
procedure MaintExitHandler(Num:byte);
var I:integer;
 J:integer;
begin
 if ExitTrapActive then begin
  exitproc:=@MaintExitHandler;
  ExitTrapActive:=false;
  ExitHaltCode:=Num;
 end
 else begin
  exitproc:=SavedExitProc;
  IgnoreCarrier:=true;
  if exitcode<>26 then NodeLockedOk:=true;
  if erroraddr=nil then begin
   if exitcode=0 then begin
    if ExitHaltCode=1 then begin
     J:=WhereX;
     I:=WhereY;
     Window(1,25,80,25);
     TextBackground(1);
     TextColor(3);
     GotoXY(66,1);
     write('¯ Normal Exit');
     ClrEol;
     Window(1,1,80,24);
     GotoXY(lo(J),lo(I));
     TextColor(CurAnsiColor);
     TextBackground(0);
    end;
   end
   else begin
    writeln;
    writeln('Halt Code = ',exitcode);
    case exitcode of
     19: writeln(DataPath+WorldMapFile+' not found or error occured.'); { (sic) original spelling 'occured' }
     20: writeln('The Complex not found on Map 1.  Check maps!');
     21: writeln(DataPath+'BBSINFO.OO file not found!  Refer to the manual.');
     22: writeln('Invalid System Date');
     23: writeln(DataPath+'AFBS.MAP file not found or error occured.');
     24: writeln(DataPath+' file not found.  Run OOSETUP!');
     25: begin
      writeln;
      SysopLog('Lost Carrier!');
      LocalMode:=true;
      GameOverFlag:=true;
      WriteGameLog('Z','Dropped carrier!');
     end;
     26: writeln('Aborting due to Multinode play.');
     27: writeln('Error Loading OVERLAY file.  Check for OOII.OVR and memory available!');
     28: writeln('The Hydrite Prison not found on Map 3.  Check maps!');
     29: writeln('Run maintenance program MAINTOO!');
     30: begin
     end;
     31: writeln(DataPath+'PRISONS.MAP file missing!');
     32: writeln('Invalid data file path of ',DataPath);
     33: writeln('DESC.DAT file missing!');
     34: writeln('Invalid textfile path of ',TextFilePath);
     35: writeln(quotesfn+' file missing!');
     36: writeln(DataPath+monstersfn+' file missing!');
     37: begin
     end;
     38: begin
     end;
     39: begin
     end;
     40: begin
     end;
     41: writeln('Error loading Player Quasar!  Delete USERFILE.OO and rerun OOSETUP!');
     42: begin
     end;
     43: begin
     end;
     44: begin
     end;
     45: begin
      writeln(DataPath+'SOUNDPKG.CFG not found for specifying local');
      writeln('sound package.');
     end;
     46: writeln('Invalid setting for the Soundblaster IRQ value in '+DataPath+'SOUNDPKG.CFG.');
     47: writeln('OOIIFX.DRV file not found.  Check the local sound package.');
     48: writeln('SOUND.FX file not found.  Check the sound package zip.');
     49: writeln('Invalid setting for the Soundblaster port base addressvalue in '+DataPath+'SOUNDPKG.CFG.');
     50: writeln(ConfigFileName+' not found.  Run "OOSETUP '+ConfigFileName+'"');
     51: writeln('Too many lines found in '+ConfigFileName+'.  Run OOSETUP!');
     52: begin
     end;
     53: writeln('Not enough information found in '+ConfigFileName+'.  Run OOSETUP!');
     54: writeln('Error In Combat Speed field in OOSETUP.');
     55: writeln('Error in Minutes Per Play field in OOSETUP.');
     56: writeln('Error in Plays Per Day field in OOSETUP.');
     57: writeln('Error in Total Minutes Per Day field in OOSETUP.');
     58: writeln('Error in Start Chat Hour field in OOSETUP.');
     59: writeln('Error in End Chat Hour field in OOSETUP.');
     60: writeln('Error in Kidnap Level field in OOSETUP.');
     61: writeln('Error in Inactive Players Wait field in OOSETUP.');
     62: writeln('Error in Oracle Threshold field in OOSETUP.');
     63: writeln('Error in Frontier MaxLines field in OOSETUP.');
     64: writeln('Error in Maximum Bases Per Player field in OOSETUP.');
     65: writeln('Error in Plays in Games Room field in OOSETUP.');
     66: writeln('Error in Starting Hunger field in OOSETUP.');
     67: writeln('Error in Starting Stats field in OOSETUP.');
     68: writeln('Error in Starting Crystals field in OOSETUP.');
     69: writeln('Error in Starting LR Weapon field in OOSETUP.');
     70: writeln('Error in Starting HTH Weapon field in OOSETUP.');
     71: writeln('Error in Starting Armor field in OOSETUP.');
     72: writeln('Error in Minutes Between Play field in OOSETUP.');
     73: begin
     end;
     74: begin
     end;
     75: writeln('Soundblaster Error: Voice card fails. Check SOUNDPKG.CFG for settings.');
     76: writeln('Soundblaster Error: I/O read/write fails. Check SOUNDPKG.CFG for settings.');
     77: writeln('Soundblaster Error: Unrecognized IRQ ',SoundIrq,' setting. Check SOUNDPKG.CFG for settings.');
     78: begin
     end;
     79: writeln('Insufficient memory to load Sound FX.');
     80: writeln('The ANSI bulletins path is invalid.  Check OOSETUP.');
     81: writeln('The ASCII bulletins path is invalid.  Check OOSETUP.');
     82: writeln('Error in Minimum Average Player Level field.  Check OOSETUP.');
     83: begin
     end;
     84: begin
     end;
    end;
   end;
  end
  else begin
   writeln;
   if MultiNodeLock then UnlockOtherNode;
   writeln('Run Time Error!');
   write('Exitcode = ',exitcode,' : ');
   writeln;
   case exitcode of
    1: writeln('Invalid function number');
    2: writeln('File not found');
    3: writeln('Path not found');
    4: writeln('Too many open files');
    5: writeln('File access denied');
    6: writeln('Invalid file handle');
    12: writeln('Invalid file access code');
    15: writeln('Invalid drive number');
    18: writeln('No more files');
    100: writeln('Disk read error');
    101: writeln('Disk write error');
    102: writeln('File not assigned');
    103: writeln('File not open');
    104: writeln('File not open for input');
    105: writeln('File not open for output');
    106: writeln('Invalid numeric format');
    150: writeln('Disk is write-protected');
    151: writeln('Bad drive request struct length');
    152: writeln('Drive not ready');
    156: writeln('Disk seek error');
    157: writeln('Unknown media type');
    158: writeln('Sector Not Found');
    160: writeln('Device write fault');
    161: writeln('Device read fault');
    162: writeln('Hardware failure');
    200: writeln('Division by zero');
    201: writeln('Range check error');
    202: writeln('Stack overflow error');
    203: writeln('Heap overflow error');
    204: writeln('Invalid pointer operation');
    205: writeln('Floating point overflow');
    206: writeln('Floating point underflow');
    207: writeln('Invalid floating point operation');
    208: writeln('Overlay manager not installed');
    209: writeln('Overlay file read error');
    213: writeln('Collection index out of range');
    214: writeln('Collection overflow error');
    215: writeln('Arithmetic overflow error');
    216: writeln('General Protection fault');
    else
     writeln('Unknown Error');
   end;
  end;
  erroraddr:=nil;
  if NodeLockedOk then
   case ExitHaltCode of
    1: ShutdownGame;
    2: begin
     if MapAllocated then
      for I:=1 to 30 do
       for J:=1 to 25 do begin
        if map[J][I]<>nil then freemem(map[J][I],1);
        map[J][I]:=nil;
       end;
     if ItemsAllocated then
      for I:=1 to 400 do begin
       if armptr[I]<>nil then freemem(armptr[I],13);
       armptr[I]:=nil;
      end;
     if MultiNodeLock then UnlockOtherNode;
    end;
    else
     writeln('Traperror! ERROR = ',ExitHaltCode);
   end;
  if SoundFxEnabled and SoundFxLoaded then ShutdownSoundFx;
 end;
end;
{$F-}
{ Paint the maintenance utility's status display. }
procedure DrawMaintScreen;
var I:byte;
 J:byte;
 Line:string[3];                  { Current line of text }
begin
 ClearScreen;
 TextColor(RandByte(15));
 Line:='';
 for J:=1 to 3 do Line:=Line+chr(RandByte(3)+175);
 for J:=1 to 22 do begin
  for I:=1 to 26 do write(Line);
  writeln;
 end;
 DrawMaintBox(3,2,76,22,'LM','BL');
 Window(5,2,75,20);
 GotoXY(3,1);
 TextColor(14);
 writeln('[ MAINTOO -- Maintenance for Operation: Overkill v1.20 ]');
 writeln;
end;
{ ShowMaintBanner - Show maintenance banner }
procedure ShowMaintBanner(TextStr:Str80);
begin
 Window(5,4,75,20);
 GotoXY(1,1);
 if AnsiEnabled then SendStr(AnsiColor(11));
 SendLn('                                                                  ');
 GotoXY(1,1);
 TypeSlow(TextStr);
 SendCRLF;
 SendCRLF;
 Window(5,6,75,20);
 ClrScr;
end;
{ ParseMaintArgs - Parse maintenance command-line arguments }
procedure ParseMaintArgs;
var Line:Str80;                   { Current line of text }
begin
 if paramcount<=0 then exit;
 Line:=UpStr(paramstr(1));
 if (Line<>'LOCAL') and (Line<>'L') then begin
  ConfigFileName:=Line;
  SysopLog('Using "'+ConfigFileName+'" configuration file');
  Line:=UpStr(paramstr(2));
  if (Line='LOCAL') or (Line='L') then LocalMode:=true;
 end
 else begin
  LocalMode:=true;
  SysopLog('Local mode');
 end;
end;
{ InitMaintSession - Initialize maintenance session }
procedure InitMaintSession;
begin
 DailyMaintDue:=false;
 GameInitialized:=false;
 AnsiEnabled:=true;
 ParseMaintArgs;
 LoadConfig;
 if not LocalMode then
  if FileExistsDisp(DataPath+'BBSINFO.OO') then ReadBbsInfo
  else begin
   LocalMode:=true;
   AnsiEnabled:=true;
  end;
 if UseFossilDriver then CommUseFossil
 else CommUseAsync;
 OpenModem;
 SendCRLF;
 if MultiNodeLock then LockNodeFile
 else NodeLockedOk:=true;
 if not NodeLockedOk then halt(26);
 VerifyDataFiles;
 for MapAllocY:=1 to 30 do for MapAllocX:=1 to 25 do getmem(map[MapAllocX][MapAllocY],1);
 MapAllocated:=true;
 for MapAllocY:=1 to 400 do getmem(armptr[MapAllocY],13);
 ItemsAllocated:=true;
end;
{ CheckDailyMaintDue - Check daily maintenance due }
procedure CheckDailyMaintDue(var Flag:boolean);
var fill0:byte;                   { Preserve data segment spacing }
begin
 SyncSystemClock;
 GetDateTimeStr;
 Flag:=false;
 LoadShipData;
 Flag:=r_r33.f25<>day;
 if UpStr(paramstr(2))='DAILY' then begin
  Flag:=true;
  AnsiEnabled:=true;
 end;
end;
{ RunDailyMaint - Execute daily maintenance tasks (interest, raids, Nukem, logs) }
procedure RunDailyMaint;
begin
 ShowMaintBanner('  [[ Daily Maintenance for '+today.longdate+' ]]');
 player.f0:='';
 WriteGameLog('S',' ');
 WriteGameLog('A','Running DAILY MAINTENANCE for Operation: Overkill');
 WriteGameLog('A','For the day of '+today.longdate);
 WriteGameLog('S',' ');
 if FileExistsDisp(DataPath+frontierfn) then TrimFrontierLog;
 ResetDailyCalls;
 inc(r_r33.f26);
 seek(f_player,0);
 read(f_player,player);
 if player.f122[1]>0 then begin
  LogMaintTask('The Gate Guard is going to the Supply Room',TaskLogX,TaskLogY);
  GuardVisitSupply;
  MarkTaskDone(TaskLogX,TaskLogY);
 end;
 if CheckGuardAlive and (r_r33.f26>=3) then begin
  if player.f122[1]>0 then begin
   LogMaintTask('The Hydrites are attacking the Gate Guard!!',TaskLogX,TaskLogY);
   RunHydriteRaid;
   MarkTaskDone(TaskLogX,TaskLogY);
  end;
  if player.f122[1]<1 then begin
   WriteGameLog('N','The Hydrites throw open the Complex doorway and storm in!');
   LogMaintTask('The Hydrites throw open the Complex doorway and storm in!',TaskLogX,TaskLogY);
   MarkTaskDone(TaskLogX,TaskLogY);
   HydriteRaidBank;
   HydriteCaptureRecruit;
   HydriteAttackBases;
   LogMaintTask('The Hydrites are raiding the Supply Room!',TaskLogX,TaskLogY);
   MarkTaskDone(TaskLogX,TaskLogY);
  end;
 end;
 RunBankInterest;
 r_r33.f22:=3;
 PostHydriteMessage;
 r_r33.f24:=0;
 UpdateWeatherReport;
 CheckPlayerDecay;
 WriteGameLog('S',' ');
 player.f0:='';
 WriteGameLog('A','DAILY MAINTENANCE COMPLETE ');
 WriteGameLog('S',' ');
end;
{ RunPerPlayMaint - Execute per-session maintenance and reset transport ship state }
procedure RunPerPlayMaint;
begin
 r_r33.f25:=lo(day);
 ResetShipState;
end;
begin
 checksnow:=false;
 checkbreak:=false;
 randomize;
 SavedExitProc:=exitproc;
 MaintExitHandler(2);
 InitMaintSession;
 CheckDailyMaintDue(DailyMaintDue);
 DrawMaintScreen;
 if DailyMaintDue then begin
  LoadAllDataFiles;
  FindFreeBaseSlot;
  RunDailyMaint;
 end;
 ShowMaintBanner('  [[ Initiating Per-Play Maintenance ]]');
 RunNukemMaint;
 if DailyMaintDue then RunPerPlayMaint;
 ExportFrontier;
 ShowMaintBanner('  [[ Maintenance Complete ]]');
 CloseModem;
 TextBackground(0);
 TextColor(15);
 Delay(200);
 ClrScr;
 Window(1,1,80,25);
 GotoXY(1,24);
 ClrEol;
 GotoXY(1,25);
 ClrEol;
 GotoXY(1,23);
end.
