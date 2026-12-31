{ =========================================================================== }
{  OOEXIT.PAS                                                                 }
{  Clean game shutdown, file saving, and all-time record checks               }
{ =========================================================================== }
unit OOEXIT;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure ShutdownGame;
procedure UnlockOtherNode;
procedure ResetShipState;
implementation
uses OOFAME,OOLIB,OODISP,OODATE,OOIO;
procedure SaveAndFreeItems; forward;
procedure SaveBases; forward;
procedure SaveWeapons; forward;
procedure SaveSupplyData; forward;
procedure SavePlayerOnExit; forward;
procedure RecordAllTimeBest(Num:byte); forward;
procedure CheckAllTimeRecords; forward;
{ SaveAndFreeItems - Save and free items }
procedure SaveAndFreeItems;
var I:integer;
begin
 if GameInitialized then begin
  assign(f_items,DataPath+itemsfn);
  reset(f_items);
  for I:=1 to 300 do begin
   seek(f_items,I);
   write(f_items,armptr[I]^);
  end;
  close(f_items);
 end;
 if ItemsAllocated then for I:=1 to 400 do freemem(armptr[I],13);
end;
{ SaveBases - Save bases }
procedure SaveBases;
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 fill2:array[1..40] of byte;      { Preserve data segment spacing }
 fill2A:byte;                     { Preserve data segment spacing }
begin
 assign(f_base,DataPath+basesfn);
 reset(f_base);
 for I:=1 to 40 do begin
  seek(f_base,I);
  write(f_base,bases[I]);
 end;
 close(f_base);
end;
{ SaveWeapons - Save weapons }
procedure SaveWeapons;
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
  if r_wpn.f0=2 then begin
   r_wpn.dmg[1]:=0;
   r_wpn.dmg[2]:=0;
   r_wpn.dmg[3]:=0;
  end;
  seek(f_wpn,I);
  write(f_wpn,r_wpn);
 end;
 close(f_wpn);
end;
{ SaveSupplyData - Save supply data }
procedure SaveSupplyData;
begin
 assign(f_r54,DataPath+supplyfn);
 rewrite(f_r54);
 write(f_r54,r_r54);
 close(f_r54);
end;
{ SavePlayerOnExit - Save player on exit }
procedure SavePlayerOnExit;
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 fill2:Tarray_1_4_of_byte;        { Preserve data segment spacing }
begin
 if not UnlimitedSupply then SaveSupplyData;
 SyncSystemClock;
 player.f175:=MaxBarTurns;
 player.f71[1]:=CurJulianDay;
 player.f73:=today.hour;
 player.f75:=today.min;
 player.f301:=player.f301+MinutesElapsed(CurJulianDay,today.hour,today.min,LoginJulianDay,LoginHour,LoginMinute);
 inc(player.f70);
 if player.f128>1000 then begin
  player.f128:=player.f128 div 10;
  player.f126[1]:=player.f126[1] div 10;
 end;
 if (player.f122[1]<-1) and (player.f216<>CurJulianDay) then begin
  player.f122[1]:=-1;
  player.f216:=CurJulianDay;
 end;
 if (player.f117=0) and (player.f77+player.f177-CalcUpkeepCost(player.f86)>=0) then begin
  dec(player.f77,CalcUpkeepCost(player.f86));
  if player.f77<0 then begin
   inc(player.f177,player.f77);
   player.f77:=0;
  end;
 end;
 for I:=1 to 11 do player.projs[I].n:=0;
 player.f118[1]:=player.f119;
 player.f120[1]:=player.f121;
 UpdatePlayerLevel(false);
 WriteGameLog(' ',' ');
 WriteGameLog('O','');
 seek(f_player,CurPlayerRec);
 write(f_player,player);
 close(f_player);
end;
{ UnlockOtherNode - Unlock other node }
procedure UnlockOtherNode;
begin
 SysopLog('Unlocking other node.');
 if FileExistsDisp(DataPath+'OONODE.DAT') then begin
  assign(WorkTextFile,DataPath+'OONODE.DAT');
  reset(WorkTextFile);
  close(WorkTextFile);
  erase(WorkTextFile);
 end;
end;
{ ResetShipState - Reset ship state }
procedure ResetShipState;
begin
 assign(f_r33,DataPath+shipfn);
 rewrite(f_r33);
 r_r33.f13:=0;
 r_r33.f14:=0;
 r_r33.f15:=0;
 r_r33.f17:=0;
 r_r33.f19:=0;
 write(f_r33,r_r33);
 close(f_r33);
end;
{ RecordAllTimeBest - Record all time best }
procedure RecordAllTimeBest(Num:byte);
begin
 SendStr(AnsiColor(12)+'All Time Record for ');
 case Num of
  1: begin
   r_r1022.f0:=player.f81;
   r_r1022.f4:=player.f0;
   SendLn('Experience!');
  end;
  2: begin
   r_r1022.f50:=player.f85;
   r_r1022.f51:=player.f0;
   SendLn('Level!');
  end;
  3: begin
   r_r1022.f25:=player.f77+player.f177;
   r_r1022.f29:=player.f0;
   SendLn('Crystals!');
  end;
  4: begin
   r_r1022.f72:=player.f91;
   r_r1022.f74:=player.f0;
   SendLn('Kills!');
  end;
  5: begin
   r_r1022.f139:=player.f124;
   r_r1022.f141:=player.f0;
   SendLn('Hit Points!');
  end;
  6: begin
   r_r1022.f95:=player.f119;
   r_r1022.f96:=player.f0;
   SendLn('Strength!');
  end;
  7: begin
   r_r1022.f117:=player.f121;
   r_r1022.f118:=player.f0;
   SendLn('Dexterity!');
  end;
 end;
end;
{ CheckAllTimeRecords - Check all time records }
procedure CheckAllTimeRecords;
begin
 if length(player.f0)<=0 then exit;
 assign(f_r1022,DataPath+famefn);
 reset(f_r1022);
 read(f_r1022,r_r1022);
 SendCRLF;
 if player.f81>r_r1022.f0 then RecordAllTimeBest(1);
 if player.f85>r_r1022.f50 then RecordAllTimeBest(2);
 if player.f77+player.f177>r_r1022.f25 then RecordAllTimeBest(3);
 if player.f91>r_r1022.f72 then RecordAllTimeBest(4);
 if player.f124>r_r1022.f139 then RecordAllTimeBest(5);
 if player.f119>r_r1022.f95 then RecordAllTimeBest(6);
 if player.f121>r_r1022.f117 then RecordAllTimeBest(7);
 seek(f_r1022,0);
 write(f_r1022,r_r1022);
 close(f_r1022);
end;
{ ShutdownGame - Save all game state, release heap memory, and unlock node }
procedure ShutdownGame;
var I:integer;
 J:integer;
begin
 if MapAllocated then for J:=1 to 30 do for I:=1 to 25 do freemem(map[I][J],1);
 SaveAndFreeItems;
 if GameInitialized then begin
  if SessionKills>0 then WriteGameLog('N','Kills : '+IntToStr(SessionKills));
  if (player.f0<>'DEAD') and (length(player.f0)<>0) then begin
   ShowPlayerStats(player,1,false);
   ExportTopTenFiles;
   CheckAllTimeRecords;
  end;
  SaveBases;
  SaveWeapons;
  if (player.f0<>'DEAD') and (length(player.f0)<>0) then SavePlayerOnExit;
  ResetShipState;
  ExportFrontier;
  SendLn(AnsiColor(12)+'Back to Reality...'+AnsiColor(7));
  if AnsiTermActive then begin
   SendTermCmd('\');
   Delay(2000);
  end;
  if not MultiNodeLock then CloseModem;
  I:=WhereX;
  J:=WhereY;
  if ShowStatusBar then Window(1,25,80,25)
  else Window(1,24,80,25);
  ClrScr;
  Window(1,1,80,25);
  GotoXY(lo(I),lo(J));
 end;
 if MultiNodeLock then UnlockOtherNode;
 TextColor(7);
end;
end.
