{ =========================================================================== }
{  OOII.PAS                                                                   }
{  Operation: Overkill II v1.20 - Main BBS Door Program                       }
{ =========================================================================== }
{$S-,I+,R-,B-,V-,G-,F+}
{$M 16384,0,245360}
program OOII;
uses oocrt,dos,overlay,OOGLOBAL,OOFOSSIL,ASYNC,OOCOMM,OOANSI,OOIO,OODATE,OODISP,OOLIB,OOINIT,OOSTATUS,OONEWCHR,OOMOVE,
  OOLOGIN,OOFAME,OOEXIT,
  OONEWS,OOSQUAD,OODARTS,OOMEDIC,OOPERSON,OOBANK,OOINVEN,OOEVENT,OOTRADER,OOBASE,OOSUPPLY,OOSHIP,OOSTORE,OOCOMP,
  OOWEAPON,OOSPOILS,OOFIGHT,OOPRISON,OOENDING,
  OOHALL,OOGUARD;
{$O OOGUARD}
{$O OOENDING}
{$O OOPRISON}
{$O OOFIGHT}
{$O OOSPOILS}
{$O OOWEAPON}
{$O OOSTORE}
{$O OOSHIP}
{$O OOSUPPLY}
{$O OOBASE}
{$O OOTRADER}
{$O OOEVENT}
{$O OOBANK}
{$O OOPERSON}
{$O OOMEDIC}
{$O OODARTS}
{$O OOSQUAD}
{$O OOEXIT}
{$O OOFAME}
{$O OOLOGIN}
{$O OONEWCHR}
{$O OOSTATUS}
{$O OOINIT}
{$F-}
const
 ExitTrapActive:boolean=true;     { Exit trap active }
 ExitHaltCode:byte=0;             { Exit halt code }
var
 BaseAlarmTriggered:boolean;      { Base alarm triggered }
{$F+}procedure GameExitHandler(Num:byte); forward; {$F-}
procedure StartCombatEncounter; forward;
procedure ShowEncounterIntro(Num:byte); forward;
function PromptCombatChallenge(var Flag:boolean):boolean; forward;
procedure UseEquipmentMenu; forward;
procedure ViewRecruitInfo; forward;
procedure BaseRadioLoop; forward;
procedure BaseTechLoop; forward;
procedure BaseBarracksLoop; forward;
procedure BaseStorageLoop; forward;
procedure BaseControlLoop; forward;
procedure RunBaseLoop; forward;
procedure RunMissileLaunch; forward;
procedure ZFrameComputerMenu; forward;
procedure RunMissileSiloLoop; forward;
procedure InvestigateCamp; forward;
procedure EnterNearbyBase; forward;
procedure RunWastelandLoop; forward;
procedure RunCommPostLoop; forward;
procedure RunBarracksLoop; forward;
procedure VisitGateGuard; forward;
procedure RunHeadquartersLoop(var Done:boolean); forward;
procedure RunComplexLoop; forward;
procedure RunPrisonLoop; forward;
procedure RunAfbLoop; forward;
procedure RunTransportShipLoop; forward;
procedure MainGameLoop; forward;
procedure ParseGameArgs; forward;
procedure LoadSoundConfig; forward;
{$F+}
{ Run the game's termination cleanup. }
procedure GameExitHandler(Num:byte);
var I:integer;
 J:integer;
begin
 if ExitTrapActive then begin
  exitproc:=@GameExitHandler;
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
{ Set up the combatants and begin the encounter. }
procedure StartCombatEncounter;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 CombatEnded:=false;
 OpponentFled:=false;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then begin
    if player.f117<>6 then SendTermCmd('t'+player2.f0+'_0')
    else SendTermCmd('t'+player2.f0+'_1');
   end
   else begin
    SendLn(AnsiColor(15)+'Sighting : '+AnsiColor(13)+player2.f0);
    SendCRLF;
    SendLn(AnsiColor(11)+'-[L]  '+AnsiColor(3)+'Long-Range Combat');
    SendLn(AnsiColor(11)+'-[H]  '+AnsiColor(3)+'Hand-to-Hand Combat');
    if player.f117<>6 then begin
     SendLn(AnsiColor(11)+'-[R]  '+AnsiColor(3)+'Run like hell!');
     SendLn(AnsiColor(11)+'-[F]  '+AnsiColor(3)+'Full Surrender');
    end;
    SendCRLF;
    SendLn(AnsiColor(11)+'-[C]  '+AnsiColor(5)+'Check status');
    SendLn(AnsiColor(11)+'-[V]  '+AnsiColor(5)+'View opponent');
    SendCRLF;
    SendLn(AnsiColor(11)+'-[M]  '+AnsiColor(7)+'Toggle Combat Modes');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Combat>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in ['!','?','C','F','H','L'..'M','R','V']) or (not CommCarrier or GameOverFlag);
   SendLn(Ch);
   if IsPlayerOnline('Project #4') then begin
    SendCRLF;
    SendLn(AnsiColor(2)+'Your eyes narrow and your teeth grind against each other as this opponent');
    SendLn('looks to be an easy kill.  You become uncontrollably enraged and charge');
    SendLn('beserkly at your target!');
    Delay(player.f67*2);
    Ch:='H';
   end;
   case Ch of
    'M': ToggleCombatMode;
    'L': begin
     RunRangedCombat(1);
     if player2.f122[1]<1 then ShowCombatOutcome(true,1);
     if player.f122[1]<1 then ShowCombatOutcome(false,1);
    end;
    'R': begin
     if player.f117<>6 then HandleCombatChoice(false)
     else Ch:='*';
    end;
    'F': begin
     if player.f117<>6 then begin
      OfferSurrender(false,I);
      if I=0 then Ch:='*';
     end
     else Ch:='*';
    end;
    'C': ShowPlayerStats(player,1,true);
    'V': ShowPlayerStats(player2,4,true);
    '!': PageSysop;
   end;
  end;
 until (Ch in ['F','H','L','R']) or (not CommCarrier or GameOverFlag);
 if not GameOverFlag and ((player.f122[1]>0) and ((player2.f122[1]>0) and not CombatEnded)) then begin
  if (Ch<>'L') and EnemyHasRangedWpn then begin
   RunRangedCombat(0);
   if player2.f122[1]<1 then ShowCombatOutcome(true,1);
   if player.f122[1]<1 then ShowCombatOutcome(false,1);
  end;
  if player.f122[1]>0 then begin
   RunMeleeCombat;
   if not OpponentFled and not CombatEnded then
    if player.f122[1]<1 then ShowCombatOutcome(false,0)
    else if player2.f122[1]<1 then ShowCombatOutcome(true,0);
  end;
 end;
end;
{ ShowEncounterIntro - Show encounter intro }
procedure ShowEncounterIntro(Num:byte);
var Line:Str2;                    { Current line of text }
begin
 SetGenderPronouns(player2.f66);
 SendCRLF;
 if Num=1 then begin
  SendLn(AnsiColor(2)+'As the smoke from the duroplast explosion clears, '+player2.f0+' rushes');
  SendLn('out from the blown doorway!  Determined to defend the base, '+PronounHe+' draws');
  SendLn(PronounHis+' weapons as '+PronounHe+' spots you shuffling through your pack for more');
  SendLn('duroplast!');
 end
 else if Num=2 then begin
  SendLn(AnsiColor(12)+'As you approach the base, you hear a profane yell as '+player2.f0+' rushes');
  SendLn('from the doorway with weapons loaded and ready to defend the base!');
 end
 else SendLn(AnsiColor(11)+PronounHeCap+' reluctantly accepts the challenge and you both step outside the base.');
 PausePrompt;
 IsMonsterFight:=true;
 OpponentObjName:=player2.f0;
 OpponentSubjName:=player2.f0;
 CombatEnded:=false;
 OpponentFled:=false;
 StartCombatEncounter;
 player.f117:=1;
 if player2.f122[1]<1 then begin
  player2.f117:=1;
  player2.f122[1]:=-10;
  r26[OpponentRecNum].f24:=1;
  r26[OpponentRecNum].f25:=true;
  FindNearbyPlayer;
  if player2.f0=bases[CurBaseIdx].f32 then begin
   SendLn(AnsiColor(15)+'You have killed the owner and taken over this Base!');
   WriteGameLog('N','Killed owner and took over '+bases[CurBaseIdx].f0);
   LogBulletin(#9,bases[CurBaseIdx].f0,player2.f0,player.f0);
   bases[CurBaseIdx].f32:=player.f0;
   bases[CurBaseIdx].f54:=0;
   Line:='';
   repeat
    SendCRLF;
    SendLn(AnsiColor(9)+'                             .. ');
    SendStr(AnsiColor(11)+'Enter a 2 character code.  é ');
    Line:=UpStr(ReadLineCRLF);
   until (length(Line)>0) or (not CommCarrier or GameOverFlag);
   if length(Line)>0 then bases[CurBaseIdx].f29:=Line;
  end;
 end
 else begin
  HealPlayer2Field;
  if CombatEnded then FindPlayerSlotByName(player2.f0);
 end;
 seek(f_player,OpponentRecNum);
 write(f_player,player2);
end;
{ PromptCombatChallenge - Prompt combat challenge }
function PromptCombatChallenge(var Flag:boolean):boolean;
var I:integer;
 Ch:char;                         { Input character or menu response }
begin
 PromptCombatChallenge:=false;
 if player.f122[1]<=0 then exit;
 if MonsterActivity<=0 then exit;
 case MonsterActivity of
  1: I:=45;
  2: I:=25;
  3: I:=65;
  4: I:=85;
  5: I:=105;
 end;
 if HasItemType(3) then I:=I div 3;
 if HasItemType(5) then I:=I*3;
 if (player.f115=PrisonExitX) and ((player.f116=PrisonExitY) and ((player.f114=3) and ((player.f117=1) and (r_r33.f22>0))))
  then 
  I:=2000;
 if map[player.f115][player.f116]^=#19 then
  if not Flag then I:=2000
  else Flag:=false;
 if I>=RandWord(1000) then begin
  IsMonsterFight:=false;
  SpawnRandomMonster;
  if CurMonsterIdx<=0 then exit;
  OpponentObjName:='the '+player2.f0;
  OpponentSubjName:='The '+player2.f0;
  SetGenderPronouns(player2.f66);
  if CurMonsterIdx=2 then begin
   OpponentObjName:=player2.f0;
   OpponentSubjName:=player2.f0;
   if PromptFinalSwitch then begin
    SendStr(AnsiColor(15)+'Do you want to challenge him?  é ');
    AskYesNo(Ch,'N');
    if Ch='Y' then begin
     SendCRLF;
     SendLn(AnsiColor(11)+'You swallow hard, and your mouth suddenly goes dry as you accept Overkill''s');
     SendLn('challenge.  Let the final battle begin...');
     PausePrompt;
     StartCombatEncounter;
     if player2.f122[1]<1 then ShowVictoryStory;
    end;
   end;
  end
  else StartCombatEncounter;
  if player2.f122[1]<1 then begin
   CheckMonsterSpoils;
   if CurMonsterIdx=4 then dec(r_r33.f22);
   if CurMonsterIdx=300 then Flag:=true;
  end;
  PromptCombatChallenge:=true;
  ClearMonsterRecord;
  NeedRedrawMap:=true;
 end;
end;
{ UseEquipmentMenu - Use equipment menu }
procedure UseEquipmentMenu;
var Ch:char;                      { Input character or menu response }
 Line:Str20;                      { Current line of text }
 I:byte;
 J:byte;
 K:byte;
begin
 repeat
  CheckTimeLeft;
  TermLineFlags[5]:=0;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(9)+'Equipment:');
   SendLnAbort(AnsiColor(1)+'~~~~~~~~~'+AnsiColor(15));
   if HasItemType(1) then SendLnAbort('1)  Eat Rations');
   if HasItemType(2) then SendLnAbort('2)  Use Hemp Rope');
   if HasItemType(3) then SendLnAbort('3)  Silencer manual');
   if HasItemType(4) then SendLnAbort('4)  Use Transmitter');
   if HasItemType(5) then SendLnAbort('5)  Summoner manual');
   if HasItemType(6) then SendLnAbort('6)  Use MedPack');
   if HasItemType(7) then SendLnAbort('7)  Install Thumpers');
   if HasItemType(8) then SendLnAbort('8)  Galacticom Manual');
   if HasItemType(9) then SendLnAbort('9)  Gasmask Manual');
   if HasItemType(10) then SendLnAbort('10) Use Duroplast');
   if HasItemType(11) then SendLnAbort('11) Use Aerial Scan');
   if HasItemType(12) then SendLnAbort('12) Use VacPack');
   if HasItemType(13) then SendLnAbort('13) Activate Telegrasp');
   if HasItemType(14) then SendLnAbort('14) Use Red key');
   if HasItemType(15) then SendLnAbort('15) Use Blue key');
   if HasItemType(16) then SendLnAbort('16) Use Green key');
   if HasItemType(17) then SendLnAbort('17) Use Techkit');
   if HasItemType(22) then SendLnAbort('22) Use Code key');
   if HasItemType(23) then SendLnAbort('23) Activate Alien Device');
   if HasItemType(24) then SendLnAbort('24) Use Trikorder');
   if HasItemType(25) then SendLnAbort('25) Use Remote Control');
   if HasItemType(27) then SendLnAbort('27) Use Floppy Disk');
   if HasItemType(30) then SendLnAbort('30) Use Lazer key');
   if HasItemType(31) then SendLnAbort('31) Install Landmine');
   if HasItemType(32) then SendLnAbort('32) Activate Zimmer');
   if (player.f132[1]=17) or (player.f138[1]=17) then SendLnAbort('33) Use Shovel');
   SendLnAbort('99) Shift Pack Items');
   SendCRLF;
   J:=ReadNumber(AnsiColor(11)+'Use which item?  é ');
   if J=99 then begin
    DropExcessItems(player.f118[1]);
    SendCRLF;
    SendLn(AnsiColor(10)+'Your arranged backpack now appears as:'+AnsiColor(1));
    SendCRLF;
    ShowEquipment(player,1,true);
    PausePrompt;
   end;
   if HasItemType(J) or (J=33) then
    case J of
     1: UseGeigerCounter;
     2: begin
      CheckLowHealthWarn(9,false);
      if DescendSinkhole then J:=0;
      SendCRLF;
     end;
     3: begin
      ShowFile(1,TextFilePath+'INVNTORY.ASC',23,false,22);
      PausePrompt;
     end;
     4: UseTransmitter;
     5: begin
      ShowFile(1,TextFilePath+'INVNTORY.ASC',25,false,22);
      PausePrompt;
     end;
     6: HealFromMedPack;
     7: DeployThumper(J);
     8: begin
      ShowFile(1,TextFilePath+'INVNTORY.ASC',28,false,22);
      PausePrompt;
     end;
     9: begin
      ShowFile(1,TextFilePath+'INVNTORY.ASC',29,false,22);
      PausePrompt;
     end;
     10: begin
      if player.f117<>2 then begin
       if player.f114<=5 then begin
        ClearScreen;
        SendLn(AnsiColor(14)+'Duroplast can be used to disable base security systems, destroy base');
        SendLn('structures, disintegrate equipment on the wastelands, or to enable');
        SendLn('an entrance into other structures.');
        SendCRLF;
        SendLn('For this sector, you may use duroplast on the following:');
        SendCRLF;
        SendLn(AnsiColor(15)+'0)  Nothing');
        if CountGroundItems(player.f115,player.f116,player.f117) then SendLn('1)  Equipment');
        if CheckBaseDefenses(player.f115,player.f116,player.f114) then SendLn('2)  Base');
        if (player.f115=PrisonExitX) and ((player.f116=PrisonExitY) and ((player.f114=3) and (player.f117=1))) then SendLn(
  '3)  Hydrite Prison');
        if NearLockedDoor then SendLn('4)  Locked AFB Door');
        SendCRLF;
        K:=ReadNumber(AnsiColor(9)+'-<Use Duroplast>  é ');
        if (K>0) and (K<5) then
         case K of
          1: begin
           if CountGroundItems(player.f115,player.f116,player.f117) then
            if (player.f117=4) and (map[player.f115][player.f116]^<>#24) then ShowAlert(
  'You may only use duroplast for items on a sector of a concrete floor.')
            else begin
             ClearScreen;
             PickupNearbyItem(0);
             BlowUpGroundItems;
            end;
          end;
          2: begin
           if player.f117<>2 then begin
            if CheckBaseDefenses(player.f115,player.f116,player.f114) then begin
             I:=2;
             ClearScreen;
             SendLn(AnsiColor(13)+'Base Status:');
             SendLn(AnsiColor(5)+'~~~~~~~~~~~');
             SendLn(AnsiColor(10)+'Name      :[ '+AnsiColor(15)+bases[CurBaseIdx].f0);
             SendLn(AnsiColor(10)+'Security  :[ '+AnsiColor(15)+IntToStr(bases[CurBaseIdx].f24)+'%');
             SendLn(AnsiColor(10)+'Structure :[ '+AnsiColor(15)+IntToStr(bases[CurBaseIdx].f27)+'%');
             SendCRLF;
             if bases[CurBaseIdx].f24<1 then SendLn(AnsiColor(15)+
  'Base security completely disabled.  Structure is vulnerable.')
             else SendLn(AnsiColor(11)+'Base security is intact at '+IntToStr(bases[CurBaseIdx].f24)+'%.');
             SendCRLF;
             SendStr(AnsiColor(9)+'Use duroplast against this base?  é ');
             AskYesNo(Ch,'N');
             if Ch='Y' then
              if not IsPlayer2Alive then begin
               GetTopPlayerName(Line);
               if (length(Line)>0) and FindPlayerByName(true,Line) then begin
                seek(f_player,OpponentRecNum);
                read(f_player,player2);
               end;
               if not AttemptAidPlayer(3) then begin
                DetonateDuroplast(I);
                if (I=99) and (length(Line)>0) then begin
                 HealPlayer2Field;
                 ShowEncounterIntro(1);
                end;
               end
               else J:=0;
              end
              else DetonateDuroplast(I);
            end
            else ShowAlert('No bases found in this sector.');
           end
           else ShowAlert('You may not use duroplast from inside a Base structure.');
          end;
          3: if (player.f115=PrisonExitX) and ((player.f116=PrisonExitY) and ((player.f114=3) and ((player.f117=1) and 
  BlastPrisonWall))) then J:=0;
          4: if NearLockedDoor then BlastAfbDoor;
         end;
       end
       else if player.f114=8 then begin
        SendCRLF;
        SendLn(AnsiColor(12)+'Using duroplast from inside the Hydrite Prison is not suggested.  Due to');
        SendLn('the narrow hallways, the explosion could kill you and other nearby parties.');
        PausePrompt;
       end
       else if (player.f114=7) and BlastBaseWall then begin
        J:=0;
        player.f114:=8;
        player.f117:=3;
       end;
      end
      else ShowAlert('You can not use duroplast from inside a Base.');
     end;
     11: ScanLocalArea('A',player.f115,player.f116,true,player.f117);
     12: UseRopeClimb;
     13: if UseDuroplast then J:=0;
     14..16: if PickPrisonLock(J) then J:=0;
     17: UseAntiRadPill;
     22: if UseKeyCard then J:=0;
     23: PlantAlienDevice;
     24: ScanLocalArea('T',player.f115,player.f116,true,player.f117);
     25: begin
      if UseShipAccess then begin
       EnterUndergroundLab;
       J:=0;
      end;
     end;
     27: begin
      SendCRLF;
      if player.f117=5 then begin
       SendLn(AnsiColor(3)+'The 3.5" floppy disk fits into the same size drive of the Z-Frame');
       SendLn('computer.');
      end
      else SendLn(AnsiColor(3)+'The floppy disk looks worn and useless, covered with radiation spots.');
      PausePrompt;
     end;
     30: begin
      SendCRLF;
      SendLn(AnsiColor(3)+'The lazer key is an oddly shaped hexagon passcard with a strip of magnetic');
      SendLn('metal through its middle.  From your guess, it wouldn''t be used to insert');
      SendLn('into a card slot, but rather a laser scanning device.');
      PausePrompt;
     end;
     31: PlantLandmine;
     32: if UseScannerField then J:=0;
     33: if UseSpecialTool then J:=0;
    end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
{ ViewRecruitInfo - View recruit info }
procedure ViewRecruitInfo;
var I:byte;
 Line:Str20;                      { Current line of text }
 Ch:char;                         { Input character or menu response }
 Key:char;                        { Key }
 Found:boolean;                   { Indicates a matching entry }
begin
 Line:='';
 if player.f117=0 then SelectPlayer(2,Line)
 else begin
  ShowBaseRoster(Found,true);
  if Found then begin
   SendCRLF;
   SendStr(AnsiColor(9)+'View which recruit?  é ');
   Line:=UpStr(ReadLineCRLF);
  end
  else PausePrompt;
 end;
 if length(Line)<=0 then exit;
 if Line<>player.f0 then begin
  if FindPlayerByName(true,Line) then begin
   seek(f_player,OpponentRecNum);
   read(f_player,player2);
   I:=0;
   if (player2.f117=player.f117) and (player.f117=0) then I:=1
   else if (player2.f117=player.f117) and ((player2.f115=player.f115) and ((player2.f116=player.f116) and (
    player2.f114=
  player.f114))) then I:=1;
   if I=1 then begin
    IsMonsterFight:=true;
    SetGenderPronouns(player2.f66);
    repeat
     CheckTimeLeft;
     if not GameOverFlag then begin
      TermLineFlags[5]:=0;
      ClearScreen;
      SendLn(AnsiColor(15)+'View Recruit: '+AnsiColor(7)+'[ '+AnsiColor(14)+player2.f0+' '+AnsiColor(7)+']');
      SendLn(AnsiColor(4)+'~~~~~~~~~~~~'+AnsiColor(10));
      if player.f117<>0 then SendLn('-[A]  Attack '+player2.f0+'!');
      if CombineSkills(player.f176,player2.f176) then SendLn('-[B]  Borrow '+player2.f0+'''s Items')
      else if player.f117<>0 then SendLn('-[S]  Steal from '+player2.f0);
      SendLn('-[G]  Give Items to '+player2.f0);
      SendLn('');
      SendLn('-[C]  Check Your Status');
      SendLn('-[V]  View '+player2.f0+'''s Status');
      SendCRLF;
      SendStr(AnsiColor(9)+'-<View>  é ');
      repeat
       Key:=upcase(GetKey);
      until (Key in [#13,'!','*','?','A'..'C','G','S','V']) or (not CommCarrier or GameOverFlag);
      if Key=#13 then Key:='*';
      SendLn(Key);
      case Key of
       'A': begin
        if player.f117<>0 then begin
         if not AttemptAidPlayer(1) then begin
          TermLineFlags[5]:=0;
          HealPlayer2Field;
          ShowPlayerStats(player2,4,false);
          if player2.f122[1]>0 then begin
           SendCRLF;
           SendStr(AnsiColor(10)+'Do you want to attack '+player2.f0+'?  é ');
           AskYesNo(Ch,'N');
           if Ch='Y' then begin
            ShowEncounterIntro(3);
            Key:='*';
           end;
          end
          else ShowAlert(player2.f0+' is a little stiff under the collar.');
         end;
        end
        else ShowAlert('The regulations of the Complex prevent any humans from battling inside.');
       end;
       'B','S': begin
        if CombineSkills(player.f176,player2.f176) then begin
         BorrowOrStealItem(Key);
         if Key='*' then PausePrompt;
        end
        else if player.f117<>0 then begin
         if not AttemptAidPlayer(1) then begin
          BorrowOrStealItem(Key);
          if Key='#' then begin
           CombatEnded:=false;
           OpponentFled:=false;
           IsMonsterFight:=true;
           OpponentObjName:=player2.f0;
           OpponentSubjName:=player2.f0;
           ClearScreen;
           RunMeleeCombat;
           if not CombatEnded and not OpponentFled then
            if player.f122[1]<1 then ShowCombatOutcome(false,0)
            else if player2.f122[1]<1 then ShowCombatOutcome(true,0);
           if player2.f122[1]>0 then begin
            if CombatEnded then FindPlayerSlotByName(player2.f0);
            Key:='*';
            player.f117:=1;
            HealPlayer2Field;
           end
           else begin
            player2.f122[1]:=-10;
            r26[OpponentRecNum].f25:=true;
            Key:='?';
           end;
          end;
         end;
        end
        else ShowAlert('The regulations of the Complex prevent any humans from stealing items.');
       end;
       'G': GiveItemToPlayer(false);
       'V': ShowPlayerStats(player2,4,true);
       'C': ShowPlayerStats(player,1,true);
       '!': PageSysop;
      end;
     end;
    until (Key='*') or (GameOverFlag or not CommCarrier);
    seek(f_player,OpponentRecNum);
    write(f_player,player2);
   end
   else ShowAlert('That recruit is presently stationed in the wastelands.');
  end
  else ShowAlert('That person is not on our recruit listing.');
 end
 else ShowAlert('Please use the C)heck command to view your own status.');
end;
{ BaseRadioLoop - Base radio loop }
procedure BaseRadioLoop;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   BaseRadioMenu(Ch);
   if Ch in ['E','P','R'] then begin
    SendCRLF;
    SendLn(AnsiColor(13)+'You access the Base transmitter bolted into the wall.');
    PausePrompt;
   end;
   case Ch of
    'F': ShowFrontierNews;
    'R': begin
     assign(f_msgf,DataPath+messagesfn);
     reset(f_msgf);
     CommPostLoop;
     close(f_msgf);
    end;
    'P': begin
     assign(f_msgf,DataPath+messagesfn);
     reset(f_msgf);
     PostNewMessage(CurBaseIdx+5,'P');
     close(f_msgf);
    end;
    'S': begin
     assign(f_mail,DataPath+emailfn);
     reset(f_mail);
     ComposePrivateMail(0,CurBaseIdx+1+1);
     close(f_mail);
    end;
    'E': EmailMenu;
    '!': PageSysop;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ BaseTechLoop - Base tech loop }
procedure BaseTechLoop;
var Ch:char;                      { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=true;
 if ((player.f0=bases[CurBaseIdx].f32) or CombineSkills(player.f176,bases[CurBaseIdx].f54)) and ((player.f176>0) or (
  player.f0=
  bases[CurBaseIdx].f32)) then Found:=false;
 ClearScreen;
 SendLn(AnsiColor(14)+'As you approach the doorway to the Control Room, a voice booms out');
 SendLn('from a tiny speaker above the doorway: '+AnsiColor(12));
 SendCRLF;
 TypeSlow('"ACTIVATING VISUAL RECOGNITION SYSTEMS."');
 SendCRLF;
 Delay(player.f67);
 SendCRLF;
 SendStr(AnsiColor(4));
 TypeSlow('[SCANNING............]');
 SendCRLF;
 Delay(player.f67);
 if Found then begin
  SendCRLF;
  SendStr(AnsiColor(12));
  TypeSlow('"INTRUDER ALERT!  ACCESS TO CONTROL ROOM DENIED!"');
  SendCRLF;
  PausePrompt;
 end
 else begin
  SendCRLF;
  SendStr(AnsiColor(15));
  TypeSlow('"INDIVIDUAL RECOGNIZED AND VERIFIED.  ENTRY PERMITTED."');
  SendCRLF;
  SendCRLF;
  SendStr(AnsiColor(14));
  SendLn('A sustained hissing sound echoes as the Control Room door slides opens.');
  PausePrompt;
  repeat
   TermLineFlags[5]:=0;
   CheckTimeLeft;
   if not GameOverFlag then begin
    BaseControlMenu(Ch);
    case Ch of
     'C': BaseSecurityMenu;
     'L': ViewBaseLog;
     'E': if (bases[CurBaseIdx].f32=player.f0) or (player.f176=bases[CurBaseIdx].f54+10) then VisitBaseSilo;
     'D': SelfDestructBase;
     '!': PageSysop;
    end;
   end;
  until (Ch='*') or ((player.f117<>2) or (GameOverFlag or not CommCarrier));
 end;
end;
{ BaseBarracksLoop - Base barracks loop }
procedure BaseBarracksLoop;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   BaseTechMenu(Ch);
   if Ch<>'*' then
    case Ch of
     'C': ShowPlayerStats(player,1,true);
     'T': begin
      if bases[CurBaseIdx].f53 then SelectTelepodDest
      else ShowAlert('This Base does not have a telepod constructed.');
     end;
     'D': UseBaseDecon;
     'B': UseBaseTelepod;
     'I': begin
      ClearScreen;
      ShowHelpMenu;
     end;
     'S': begin
      if bases[CurBaseIdx].f26=4 then begin
       if ((player.f0=bases[CurBaseIdx].f32) or CombineSkills(player.f176,bases[CurBaseIdx].f54)) and ((player.f176>0) or (
  player.f0=bases[CurBaseIdx].f32)) then ScanLocalArea('T',player.f115,player.f116,true,1);
      end
      else ShowAlert('A Base scanner is only accompanied with a Zaxtron Accelerator defense.');
     end;
     '!': PageSysop;
    end;
  end;
 until (Ch='*') or ((player.f117<>2) or (GameOverFlag or not CommCarrier));
end;
{ BaseStorageLoop - Base storage loop }
procedure BaseStorageLoop;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   BaseStorageMenu(Ch);
   if Ch<>'*' then
    case Ch of
     'P': PickupNearbyItem(1);
     'D': DropItemMenu;
     'I': begin
      PickupNearbyItem(0);
      PausePrompt;
     end;
     'C': ShowPlayerStats(player,1,true);
     '!': PageSysop;
    end;
  end;
 until (Ch='*') or ((player.f117<>2) or (GameOverFlag or not CommCarrier));
end;
{ BaseControlLoop - Base control loop }
procedure BaseControlLoop;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   BaseMainHallMenu(Ch);
   case Ch of
    'C': BaseTechLoop;
    'S': BaseStorageLoop;
    'R': BaseRadioLoop;
    'T': BaseBarracksLoop;
    '!': PageSysop;
    '*': LogoffFromBase;
   end;
  end;
 until (Ch='B') or ((player.f117<>2) or (GameOverFlag or not CommCarrier));
end;
{ RunBaseLoop - Run base loop }
procedure RunBaseLoop;
var Ch:char;                      { Input character or menu response }
 fill1:byte;                      { Preserve data segment spacing }
 fill2:byte;                      { Preserve data segment spacing }
 Found:boolean;                   { Indicates a matching entry }
begin
 LoadBaseStorage;
 FindEmptyItemSlot;
 WriteGameLog('B','$~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~');
 WriteGameLog('L','$Base Entry: '+player.f0);
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag and (player.f117=2) then begin
   BaseBarracksMenu(Ch);
   case Ch of
    'A': AdjustSpecsMenu;
    'C': ShowPlayerStats(player,1,true);
    '*': BaseControlLoop;
    'R': begin
     ShowBaseRoster(Found,true);
     PausePrompt;
    end;
    'V': ViewRecruitInfo;
    'U': UseEquipmentMenu;
    'W': begin
     SendCRLF;
     SendStr(AnsiColor(11)+'Entering the wastelands? (Y/n)  é ');
     AskYesNo(Ch,'Y');
     if Ch='Y' then begin
      player.f117:=1;
      Ch:='W';
     end;
     NeedRedrawMap:=true;
    end;
    '!': PageSysop;
   end;
  end;
 until (Ch='W') or ((player.f117<>2) or (GameOverFlag or not CommCarrier));
 if not GameOverFlag then player.f117:=1;
 SaveBaseStorage;
 FindEmptyItemSlot;
end;
{ RunMissileLaunch - Run missile launch }
procedure RunMissileLaunch;
var Ch:char;                      { Input character or menu response }
 SlotList:Tarray_1_5_of_byte;     { Slot list }
 Found:boolean;                   { Indicates a matching entry }
 I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 Num:byte;
begin
 SendCRLF;
 SendStr(AnsiColor(6));
 TypeSlow('Accessing missile operations:');
 SendStr(AnsiColor(134)+'Û'+AnsiColor(6));
 Delay(3000);
 SendCRLF;
 Found:=false;
 for Idx:=1 to 5 do SlotList[Idx]:=0;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ShowMissileTargets(SlotList);
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'!','*','?','E','L']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'E': begin
     PromptLaunchCode(SlotList,Found);
     if MissileTick>=19 then Ch:='*';
    end;
    'L': begin
     if Found then begin
      ClearScreen;
      PromptUplinkCoords(I,J);
      if (I>0) and (J>0) then begin
       ScanLocalArea('S',I,J,false,1);
       CalcMissileAccuracy(Num,I,J);
       Delay(1000);
       SendStr(AnsiColor(14)+AnsiGotoXY(24,20));
       if Num<=45 then Idx:=10
       else Idx:=30;
       if AnsiTermActive then SendTermCmd('$3');
       for K:=1 to Idx do begin
        SendStr('.');
        Delay(200);
       end;
       case Num of
        1..45: begin
         SendStr(AnsiColor(4)+'<SSSSSSHHHLLUUUP!>');
         SendCRLF;
         SendCRLF;
         SendLn(AnsiColor(7)+'The missile harmlessly punctures into the ground because its warhead is');
         SendLn('old and useless.');
         WriteGameLog('N','Launched an unarmed missile at ('+IntToStr(I)+','+IntToStr(J)+','+IntToStr(
  player.f114)+')');
        end;
        46..50: begin
         if AnsiTermActive then SendTermCmd('$2');
         SendStr(AnsiColor(4)+'<SSSSHHHHBOOOOOOOOOM!>');
         SendCRLF;
         SendCRLF;
         SendLn(AnsiColor(14)+'The missile rocket boosters prematurely detach away from the warhead as the');
         SendLn('missile reaches the brim of the silo.  You have a split second to glance up');
         SendLn('and see the scorching rocket boosters about to incarcerate you into a pile');
         SendLn('of smoldering lifelessness!!!  No wonder these missile silos have been');
         SendLn('abandoned long ago...');
         player.f122[1]:=-1;
         SyncSystemClock;
         player.f216:=CurJulianDay;
         player.f117:=1;
         WriteGameLog('N','KILLED when a missile warhead exploded prematurely!!');
         CheckMissileHitBase(player.f115,player.f116,0);
         CreateBlastCrater(player.f115,player.f116,true);
        end;
        51..100: begin
         if AnsiTermActive then SendTermCmd('$2');
         SendStr(AnsiColor(15)+'<BOOOOOOOOOOOOM!>');
         Delay(300);
         WriteGameLog('N','Launched an armed missile at ('+IntToStr(I)+','+IntToStr(J)+','+IntToStr(player.f114)+
  ')');
         CreateBlastCrater(I,J,false);
         AnimateMissileLaunch;
        end;
       end;
       for Idx:=1 to 5 do r_r33.f28[Idx]:=RandByte(26);
       Found:=false;
       for Idx:=1 to 5 do SlotList[Idx]:=0;
       PausePrompt;
      end;
     end
     else begin
      SendCRLF;
      SendStr(AnsiColor(12));
      TypeSlow('Launch code is inactive.  Access denied to launch warhead.');
      SendCRLF;
      PausePrompt;
     end;
    end;
   end;
  end;
 until (Ch='*') or (not HasItemType(27) or (GameOverFlag or not CommCarrier));
end;
{ ZFrameComputerMenu - Z frame computer menu }
procedure ZFrameComputerMenu;
var Ch:char;                      { Input character or menu response }
 I:byte;
 J:byte;
begin
 ShowComputerIntro;
 if not HasItemType(27) then exit;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLn(AnsiColor(10)+'Z-Frame Computer');
   SendLn(AnsiColor(2)+'~~~~~~~~~~~~~~~~');
   SendLn(AnsiColor(3)+'-[E]  Environment Report');
   SendLn('-[L]  Mission Log');
   SendLn('-[M]  Missile Operation');
   SendLn('-[S]  Satellite Uplink');
   SendLn('-[*]  Shutdown');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<Z-Frame>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'!','*','?','E','L'..'M','S']) or (GameOverFlag or not CommCarrier);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'E': ShowWeatherReport;
    'L': ViewMissionQuotes;
    'M': begin
     RunMissileLaunch;
     if not HasItemType(27) then begin
      Ch:='*';
      MissileTick:=0;
     end
     else if MissileTick>=19 then MissileTick:=0;
    end;
    'S': begin
     ClearScreen;
     PromptUplinkCoords(I,J);
     if (I>0) and (J>0) then ScanLocalArea('S',I,J,true,1);
    end;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ RunMissileSiloLoop - Run missile silo loop }
procedure RunMissileSiloLoop;
var Ch:char;                      { Input character or menu response }
 fill1:byte;                      { Preserve data segment spacing }
 fill2:byte;                      { Preserve data segment spacing }
 Found:boolean;                   { Indicates a matching entry }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag and (player.f117=5) then begin
   ClearScreen;
   SendLn(AnsiColor(15)+'Missilo Silo'); { (sic) original spelling 'Missilo Silo' }
   SendLn(AnsiColor(7)+'~~~~~~~~~~~~');
   SendLn(AnsiColor(14)+'-[A]  Adjust Specs');
   SendLn('-[C]  Check Status');
   SendLn('-[R]  Silo Roster');
   SendLn('-[S]  Sleep in Silo');
   SendLn('-[U]  Use Equipment');
   SendLn('-[V]  View Silo Recruit');
   SendLn('-[Z]  Z-Frame Computer Room');
   SendCRLF;
   SendLn('-[W]  Return to Wastelands');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<Silo>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in ['!','*','?','A','C','R'..'S','U'..'W','Z']) or (GameOverFlag or not CommCarrier);
   SendLn(Ch);
   case Ch of
    'A': AdjustSpecsMenu;
    'C': ShowPlayerStats(player,1,true);
    'Z': ZFrameComputerMenu;
    'S','*': LogoffFromBase;
    'R': begin
     ShowBaseRoster(Found,true);
     PausePrompt;
    end;
    'V': ViewRecruitInfo;
    'U': UseEquipmentMenu;
    'W': begin
     SendCRLF;
     SendStr(AnsiColor(11)+'Entering the wastelands? (Y/n)  é ');
     AskYesNo(Ch,'Y');
     if Ch='Y' then begin
      player.f117:=1;
      Ch:='W';
     end;
    end;
    '!': PageSysop;
   end;
  end;
 until (Ch='W') or ((player.f117<>5) or (GameOverFlag or not CommCarrier));
end;
{ InvestigateCamp - Investigate camp }
procedure InvestigateCamp;
var I:byte;
 Ch:char;                         { Input character or menu response }
 J:byte;
 fill3:byte;                      { Preserve data segment spacing }
begin
 if player.f64 and ((player.f117=1) or (player.f117=4)) then begin
  MarkTermLines(9,TermCursorRow);
  ClearTermLines;
  SendStr(AnsiGotoXY(1,9));
 end;
 ShowNearbyCamps;
 inc(TermCursorRow,2);
 SendCRLF;
 I:=ReadNumber(AnsiColor(10)+'Investigate which camp?  é ');
 if (I>=1) and (I<=100) then begin
  seek(f_player,I);
  read(f_player,player2);
  OpponentRecNum:=I;
  if (length(player2.f0)>0) and ((player2.f115=player.f115) and ((player2.f116=player.f116) and ((player2.f114=
  player.f114) and ((player2.f117<>2) and ((player2.f117=player.f117) and (player2.f0<>player.f0)))))) then begin
   SetGenderPronouns(player2.f66);
   if not AttemptAidPlayer(1) then begin
    SendLn(AnsiColor(13));
    if (player.f117=4) or (player.f117=3) then SendLn('You crouch to the floor and slowly snake your way toward '+
  player2.f0+'.')
    else begin
     SendLn('You quietly hide behind a tumbleweed, watching '+player2.f0+'''s camp from');
     SendLn('a distance.');
    end;
    SendCRLF;
    if player2.f122[1]>0 then begin
     SendStr(AnsiColor(15));
     if (player.f117=4) or (player.f117=3) then SendLn(PronounHeCap+' shifts restlessly in '+PronounHis+
  ' sleep, proving to be alive.')
     else SendLn('A smoldering campfire shows recent activity from '+PronounHis+' campsite.');
    end
    else begin
     SendStr(AnsiColor(14));
     SendStr('By the smell of it, '+PronounHe+'''s been dead for '+IntToStr(CurJulianDay-player2.f216));
     if CurJulianDay-player2.f216=1 then SendLn(' day.')
     else SendLn(' days.');
    end;
    HealPlayer2Field;
    PausePrompt;
    repeat
     CheckTimeLeft;
     if not GameOverFlag then begin
      ClearScreen;
      if AnsiTermActive then begin
       if CombineSkills(player.f176,player2.f176) then J:=0
       else J:=1;
       SendTermCmd('u'+player2.f0+'_'+IntToStr(player2.f122[1])+'_'+IntToStr(J));
      end
      else begin
       SendLn(AnsiColor(15)+'Camp :[ '+AnsiColor(10)+player2.f0+AnsiColor(15)+' ]:'+AnsiColor(4));
       for J:=1 to length(player2.f0)+10 do SendStr('~');
       SendCRLF;
       SendStr(AnsiColor(3));
       if player2.f122[1]>0 then SendLn('-[A]  Attack recruit');
       SendLn('-[L]  Leave a message');
       SendLn('');
       if CombineSkills(player.f176,player2.f176) then SendLn('-[B]  Borrow camper''s items')
       else SendLn('-[S]  Steal camper''s items');
       SendLn('-[G]  Give camper items');
       SendLn('');
       SendLn('-[V]  View '+player2.f0);
       SendLn('-[C]  Check your status');
       SendLn('');
       SendLn('-[D]  Drop your items');
       SendLn('-[P]  Pick up Items');
       SendCRLF;
       SendLn('-[*]  Leave campsite');
       SendCRLF;
       SendStr(AnsiColor(9)+'-<Camp>  é ');
      end;
      repeat
       Ch:=upcase(GetKey);
      until (Ch in [#13,'!','*','?','A'..'E','G','L','P','S','V']) or (not CommCarrier or GameOverFlag);
      if Ch=#13 then Ch:='*';
      if (Ch='B') and not CombineSkills(player.f176,player2.f176) then Ch:='S';
      SendLn(Ch);
      case Ch of
       'A': begin
        if player2.f122[1]>0 then begin
         SendCRLF;
         SendStr(AnsiColor(12)+'Do you want to attack '+player2.f0+'?  é ');
         AskYesNo(Ch,'N');
         if Ch='Y' then begin
          IsMonsterFight:=true;
          OpponentObjName:=player2.f0;
          OpponentSubjName:=player2.f0;
          StartCombatEncounter;
          if player2.f122[1]>0 then begin
           if CombatEnded then FindPlayerSlotByName(player2.f0);
           HealPlayer2Field;
           Ch:='*';
          end
          else begin
           player2.f122[1]:=-10;
           r26[OpponentRecNum].f25:=true;
          end;
          if player.f122[1]<1 then Ch:='*';
         end;
        end;
       end;
       'L': begin
        assign(f_mail,DataPath+emailfn);
        reset(f_mail);
        ComposePrivateMail(0,2);
        close(f_mail);
       end;
       'P': begin
        NeedRedrawMap:=true;
        PickupNearbyItem(1);
       end;
       'D': DropItemMenu;
       'B','S': begin
        BorrowOrStealItem(Ch);
        if Ch='#' then begin
         CombatEnded:=false;
         OpponentFled:=false;
         IsMonsterFight:=true;
         OpponentObjName:=player2.f0;
         OpponentSubjName:=player2.f0;
         ClearScreen;
         RunMeleeCombat;
         if not CombatEnded and not OpponentFled then
          if player.f122[1]<1 then ShowCombatOutcome(false,0)
          else if player2.f122[1]<1 then ShowCombatOutcome(true,0);
         if player2.f122[1]>0 then begin
          if CombatEnded then FindPlayerSlotByName(player2.f0);
          Ch:='*';
          HealPlayer2Field;
         end
         else begin
          player2.f122[1]:=-10;
          r26[OpponentRecNum].f25:=true;
          Ch:='?';
         end;
        end;
       end;
       'G': GiveItemToPlayer(false);
       'V': ShowPlayerStats(player2,4,true);
       'C': ShowPlayerStats(player,1,true);
       '!': PageSysop;
      end;
     end;
    until (Ch='*') or (GameOverFlag or not CommCarrier);
    seek(f_player,OpponentRecNum);
    write(f_player,player2);
    NeedRedrawMap:=true;
   end;
  end;
 end;
 if not NeedRedrawMap then begin
  MarkTermLines(9,TermCursorRow);
  ClearTermLines;
 end;
end;
{ EnterNearbyBase - Enter nearby base }
procedure EnterNearbyBase;
var I:byte;
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 Ch:char;                         { Input character or menu response }
 Line:Str20;                      { Current line of text }
begin
 CurBaseIdx:=0;
 if player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
 if CheckBaseDefenses(player.f115,player.f116,player.f114) then begin
  if player.f117<>2 then begin
   NeedRedrawMap:=true;
   ClearScreen;
   SendLn(AnsiColor(14)+'Entering Base...');
   SendCRLF;
   Found:=false;
   ShowBaseStatus;
   if bases[CurBaseIdx].f32='UNKNOWN' then ShowBaseGreeting;
   if bases[CurBaseIdx].f32=player.f0 then Found:=true;
   if bases[CurBaseIdx].f24=0 then
    if bases[CurBaseIdx].f54>0 then begin
     if not CombineSkills(player.f176,bases[CurBaseIdx].f54) then begin
      ShowBaseRoster(Ok,false);
      if Ok then begin
       if not IsPlayer2Alive then begin
        GetTopPlayerName(Line);
        if length(Line)>0 then begin
         if FindPlayerByName(true,Line) then begin
          seek(f_player,OpponentRecNum);
          read(f_player,player2);
          if not AttemptAidPlayer(2) then begin
           HealPlayer2Field;
           ShowEncounterIntro(2);
           if player2.f122[1]<1 then Found:=true;
           exit;
          end
          else exit;
         end;
        end
        else Found:=true;
       end
       else Found:=true;
      end
      else Found:=true;
     end
     else Found:=true;
    end
    else if FindPlayerByName(true,bases[CurBaseIdx].f32) then begin
     seek(f_player,OpponentRecNum);
     read(f_player,player2);
     if (player2.f0<>player.f0) and ((player2.f115=player.f115) and ((player2.f116=player.f116) and ((player2.f114=
  player.f114) and ((player2.f117=2) and (length(player2.f0)>0))))) then begin
      if not AttemptAidPlayer(2) then begin
       HealPlayer2Field;
       ShowEncounterIntro(2);
      end;
      Found:=false;
      exit;
     end
     else Found:=true;
    end
    else Found:=true;
   if not Found then PromptBaseAccess(Found)
   else PausePrompt;
   if Found then player.f117:=2;
  end;
 end
 else if (player.f115=PrisonExitX) and ((player.f116=PrisonExitY) and ((player.f114=3) and (player.f117=1))) then begin
  if r_r33.f24=1 then begin
   NeedRedrawMap:=true;
   SendCRLF;
   SendLn(AnsiColor(2)+'With the Prison door still smoldering from its recent dismantle, you');
   SendLn('carefully make your way through the cindering doorway.');
   SaveMapData('PRISONS.MAP',r_r43.f1);
   CalcHitChance(15,I,J);
   if I<>100 then begin
    player.f115:=I;
    player.f116:=J;
    player.f114:=8;
    player.f117:=3;
    PausePrompt;
   end
   else begin
    inc(TermCursorRow,5);
    SendCRLF;
    SendLn(AnsiColor(12)+'After searching the parameter of the building, you are unable to find');
    SendLn('an entrance.');
    WriteGameLog('N','No entrance found to the Hydrite Prison!');
    SaveMapData(WorldMapFile,player.f114);
    PausePrompt;
   end;
  end
  else begin
   inc(TermCursorRow,6);
   SendCRLF;
   SendLn(AnsiColor(3)+'The door to the Hydrite Prison feels secure as you search for an opening');
   SendLn('device.  The material on the door feels odd to the touch, almost like stone,');
   SendLn('but also like hard clay; possibly penetrable.');
   PausePrompt;
  end;
 end
 else if map[player.f115][player.f116]^=#9 then begin
  inc(TermCursorRow,6);
  SendCRLF;
  SendLn(AnsiColor(10)+'A small power stature building stands abandoned in the midst of the');
  SendLn('wastelands.  Its entrance offers no device to toggle, but a thin slot on');
  SendLn('the right side of the door could trigger the Airforce base''s entry.');
  PausePrompt;
 end
 else if map[player.f115][player.f116]^=#10 then begin
  NeedRedrawMap:=true;
  SendCRLF;
  SendLn(AnsiColor(2)+'The house of the ghost (as the HX Force described the devastating nuclear');
  SendLn('war), stands erect in this sector of the wastelands.  Its structure is');
  SendLn('heavily corroded with rust, and the missile silo''s entrance is plagued');
  SendLn('with cirze holes from past infiltrations.  Using your weapon, you slowly');
  SendLn('push open the silo entrance door...');
  player.f117:=5;
  PausePrompt;
 end
 else if IsAdjacent(PrisonExitX,PrisonExitY) and (player.f114=3) then begin
  inc(TermCursorRow,5);
  SendCRLF;
  SendLn(AnsiColor(10)+'The Hydrites would find your base and destroy it immediately if you were to');
  SendLn('build one so close to their stronghold.');
  PausePrompt;
 end
 else if IsAdjacent(ComplexX,ComplexY) and (player.f114=1) then begin
  inc(TermCursorRow,5);
  SendCRLF;
  SendLn(AnsiColor(10)+'The guard from '+ComplexName+'''s gate waves you off and demands you');
  SendLn('go elsewhere to build a base.');
  PausePrompt;
 end
 else if CountTotalBases=40 then begin
  inc(TermCursorRow,4);
  SendCRLF;
  SendLn(AnsiColor(12)+'There is already a maximum of '+IntToStr(40)+' bases built.');
  PausePrompt;
 end
 else if not IsSafeTerrain(player.f115,player.f116) then begin
  inc(TermCursorRow,5);
  SendCRLF;
  SendLn(AnsiColor(10)+'After surveying the area, you decide that this location is not suitable');
  SendLn('for building a base due to the unstable terrain.');
  PausePrompt;
 end
 else if CountOwnedBases(player.f0)>=MaxBasesPerUser then begin
  inc(TermCursorRow,6);
  SendCRLF;
  SendLn(AnsiColor(10)+'Base Constructors Inc. informs you have already built the maximum number');
  SendLn('of bases that you are allowed.  If you wish to build another, you will');
  SendLn('need to give up a current base or find another base.');
  PausePrompt;
 end
 else begin
  inc(TermCursorRow,6);
  SendCRLF;
  SendLn(AnsiColor(12)+'No base found in this sector.  Initial construction costs 100,000 crystals.');
  ShowCrystals;
  SendCRLF;
  SendStr(AnsiColor(9)+'Do you want to build a Base?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then
   if player.f77-100000<0 then begin
    inc(TermCursorRow,4);
    SendCRLF;
    SendLn(AnsiColor(12)+'You can''t afford the construction cost.');
    PausePrompt;
   end
   else begin
    dec(player.f77,100000);
    ConstructNewBase;
    player.f117:=2;
    NeedRedrawMap:=true;
   end;
 end;
end;
{ RunWastelandLoop - Run wasteland loop }
procedure RunWastelandLoop;
var Found:boolean;                { Indicates a matching entry }
 fill1:byte;                      { Preserve data segment spacing }
 Ch:char;                         { Input character or menu response }
 Ok:boolean;                      { Result of the current operation }
 I:byte;
 Rec:set of char;                 { Record }
begin
 I:=0;
 Ok:=false;
 NeedRedrawMap:=true;
 repeat
  Rec:=[#13,'!','%','*','1'..'9','?','A'..'E','I','L','N','P','R','S','U','W'];
  if player.f117=4 then Rec:=Rec-['B'];
  CheckTimeLeft;
  TermLineFlags[5]:=0;
  if not GameOverFlag then begin
   if TermCursorRow>=25 then NeedRedrawMap:=true
   else if I>0 then begin
    MarkTermLines(15,TermCursorRow);
    ClearTermLines;
   end;
   if (player.f115=ComplexX) and ((player.f116=ComplexY) and ((player.f114=1) and (player.f117=1))) then begin
    PromptReturnComplex;
    if player.f117=0 then break;
   end;
   if player.f117=1 then begin
    RandomStepPos(StormMinX,StormMinY,true);
    if player.f114=r_r33.p1.z then MoveRoamingEntity(true,r_r33.p1)
    else MoveRoamingEntity(false,r_r33.p1);
    if player.f114=r_r33.p2.z then MoveRoamingEntity(true,r_r33.p2)
    else MoveRoamingEntity(false,r_r33.p2);
   end;
   if player.f64 then begin
    TermCursorRow:=15;
    DrawLocalMap;
    if (ord(map[player.f115][player.f116]^)<>I) or NeedRedrawMap then DescribeCurrentTile(I,NeedRedrawMap);
    CheckStormWeather;
    CheckShipEncounter;
    NeedRedrawMap:=false;
   end;
   if TermLineFlags[8]<>0 then CheckRadiationTick;
   if player.f117=1 then begin
    CheckThumperArea;
    MeetWastelandOracle;
    MeetWastelandTrader;
   end;
   if not player.f64 then begin
    DescribeCurrentTile(I,false);
    CheckStormWeather;
    CheckShipEncounter;
   end;
   if not player.f64 and not player.f63 then begin
    ShowNearbyCamps;
    if CountGroundItems(player.f115,player.f116,player.f117) then PickupNearbyItem(2);
   end
   else if not player.f64 then ShowNearbyNotice;
   ApplyRadiationDmg;
   UpdateHungerState;
   if (player.f114>=1) and (player.f114<=5) then RunRandomEvent;
   ApplyDiseaseTick(1);
   if not player.f64 then DrawStatusHud;
   CheckLowHealthWarn(10,true);
   if r_r33.f15>0 then begin
    ShowShipArrival(Found);
    if Found then
     if player.f117=6 then break
     else if player.f64 then begin
      PausePrompt;
      ClearScreen;
      TermCursorRow:=15;
      NeedRedrawMap:=true;
      DrawLocalMap;
      NeedRedrawMap:=false;
      I:=0;
      DescribeCurrentTile(I,true);
     end;
   end;
   if not PromptCombatChallenge(Ok) then begin
    if player.f122[1]>0 then begin
     if player.f64 then SendStr(AnsiGotoXY(1,14)+AnsiColor(15)+'é ')
     else begin
      SendCRLF;
      SendStr(AnsiColor(15)+'é ');
     end;
     repeat
      Ch:=upcase(GetKey);
     until (Ch in Rec) or (not CommCarrier or GameOverFlag);
     if ((player.f131=9) or IsPlayerOnline('Project #5')) and (Ch in ['1'..'4','6'..'9','E','N','S','W']) then
      CheckPsychoEncounter(
  Ch)
     else SendLn(DirShortName(Ch));
     case Ch of
      'N','S','E','W','1','2','3','4','6','7','8','9': TryMoveDir(Ch,player.f115,player.f116);
      'U': UseEquipmentMenu;
      'P': begin
       PickupNearbyItem(1);
       if not NeedRedrawMap and player.f64 then DescribeCurrentTile(I,true);
      end;
      'D': DropItemMenu;
      #13,'5','L': begin
       if not player.f64 then begin
        I:=99;
        DescribeCurrentTile(I,false);
        ShowNearbyCamps;
        PickupNearbyItem(0);
        PausePrompt;
       end;
       if player.f114=r_r33.p1.z then MoveRoamingEntity(true,r_r33.p1)
       else MoveRoamingEntity(false,r_r33.p1);
       if player.f114=r_r33.p2.z then MoveRoamingEntity(true,r_r33.p2)
       else MoveRoamingEntity(false,r_r33.p2);
      end;
      'C': ShowPlayerStats(player,1,true);
      'I': begin
       InvestigateCamp;
       if not NeedRedrawMap then DescribeCurrentTile(I,true);
      end;
      'B': EnterNearbyBase;
      '*': SetUpFieldCamp;
      'A': AdjustSpecsMenu;
      '%': ShowAssistHelp;
      'R': NeedRedrawMap:=true;
      '!': PageSysop;
      '?': begin
       if AnsiTermActive then SendTermCmd('E')
       else if AnsiEnabled then ShowFile(1,TextFilePath+'CMENUS.ANS',5,false,22)
       else ShowFile(1,TextFilePath+'CMENUS.ASC',5,false,22);
       PausePrompt;
      end;
     end;
     if Ch in ['?','A','C'..'D','R','U'] then
      if player.f64 then NeedRedrawMap:=true
      else ClearScreen;
    end;
   end
   else CheckLowHealthWarn(3,false);
  end;
 until ((player.f117<>1) and (player.f117<>4)) or (GameOverFlag or not CommCarrier);
end;
{ RunCommPostLoop - Run communications post loop }
procedure RunCommPostLoop;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   CommPostMenu(Ch);
   case Ch of
    'R': begin
     assign(f_msgf,DataPath+messagesfn);
     reset(f_msgf);
     CommPostLoop;
     close(f_msgf);
    end;
    'P': begin
     assign(f_msgf,DataPath+messagesfn);
     reset(f_msgf);
     PostNewMessage(0,'P');
     close(f_msgf);
    end;
    'E': EmailMenu;
    'F': ShowFrontierNews;
    '!': PageSysop;
   end;
  end;
 until (Ch='*') or ((Ch=#13) or (not CommCarrier or GameOverFlag));
end;
{ RunBarracksLoop - Run barracks loop }
procedure RunBarracksLoop;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   HeadquartersMenu(Ch);
   case Ch of
    'I': begin
     ClearScreen;
     ShowHelpMenu;
    end;
    'M': HospitalMenu;
    'S': SupplyRoomMenu;
    'R': HallOfFameMenu;
    'T': begin
     assign(f_r57,DataPath+squadronfn);
     reset(f_r57);
     SquadronsMenu;
     close(f_r57);
    end;
    '!': PageSysop;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ VisitGateGuard - Visit gate guard }
procedure VisitGateGuard;
var Ch:char;                      { Input character or menu response }
begin
 ClearScreen;
 seek(f_player,0);
 read(f_player,player2);
 OpponentRecNum:=0;
 Ch:='%';
 if player2.f122[1]=player2.f124 then begin
  SendLn(AnsiColor(13)+'Standing just inside the entry way, the Gate Guard glances over at you');
  SendLn('as you approach him.  He nods in gesture and continues to monitor the');
  SendLn('Complex terrain surrounding '+ComplexName+'.');
 end
 else if player2.f122[1]>0 then begin
  SendLn(AnsiColor(14)+'Leaning against the wall just inside the entry way, the Gate Guard cringes');
  SendLn('as he attempts to patch up the wounds of a recent Hydrite attack.  A beaten');
  SendLn('but noble glance draws your sympathy to him.  The Gate Guard continues to');
  SendLn('apply his medical kit to his wounds.');
 end
 else begin
  SendLn(AnsiColor(3)+'As you approach the entry way, expecting a valiant nod from the Gate Guard,');
  SendLn('you are greeted only by the eerie silence of the vacant Sentry Post.  The');
  SendLn('cold and desolate entry way beacons for unwanted creatures to enter the');
  SendLn('Complex.');
 end;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   if Ch<>'%' then ClearScreen
   else SendCRLF;
   TermLineFlags[5]:=0;
   if AnsiTermActive then SendTermCmd('f'+IntToStr(player2.f122[1]))
   else begin
    SendLnAbort(AnsiColor(15)+'Sentry Post'+AnsiColor(4));
    SendLnAbort('~~~~~~~~~~~'+AnsiColor(11));
    if player2.f122[1]>0 then begin
     SendLnAbort('-[O]  Offer Guard Items');
     SendLnAbort('');
     SendLnAbort('-[V]  View Gate Guard');
     SendLnAbort('-[U]  Upgrade Gate Guard');
    end
    else SendLnAbort('-[R]  Requisition New Guard');
    SendLnAbort('-[C]  Check Your Status');
    SendLnAbort('');
    SendLnAbort('-[*]  Return to Barracks');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Sentry Post>  é ');
   end;
   if player2.f122[1]>0 then
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'!','*','?','C','O','U'..'V']) or (not CommCarrier or GameOverFlag)
   else
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'!','*','?','C','R']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'C': ShowPlayerStats(player,1,true);
    'O': GiveItemToPlayer(true);
    'R': BuyNewGateGuard(player2);
    'V': ShowPlayerStats(player2,4,true);
    'U': UpgradeGateGuard(player2);
    '!': PageSysop;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
 seek(f_player,0);
 write(f_player,player2);
end;
{ RunHeadquartersLoop - Run headquarters loop }
procedure RunHeadquartersLoop(var Done:boolean);
var Ch:char;                      { Input character or menu response }
 Key:char;                        { Key }
 Choice:char;                     { Choice }
begin
 LeavingComplex:=false;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   BarracksMenu(Ch);
   case Ch of
    'B': StorageBankMenu;
    'C': ShowPlayerStats(player,1,true);
    'G': begin
     BarlonTavernMenu;
     CheckRadiationTick;
    end;
    'S': VisitGateGuard;
    'W': begin
     ShowGateStatus;
     SendCRLF;
     SendStr(AnsiColor(11)+'Enter the wastelands (Y/n)?  é ');
     AskYesNo(Key,'Y');
     if Key='Y' then begin
      Done:=true;
      player.f114:=1;
      player.f115:=ComplexX;
      player.f116:=ComplexY-1;
      LeavingComplex:=true;
      player.f117:=1;
     end;
    end;
    'R': begin
     repeat
      CheckTimeLeft;
      if not GameOverFlag then begin
       RecruitChambersMenu(Choice);
       case Choice of
        'U': UseEquipmentMenu;
        'V': ViewRecruitInfo;
       end;
      end;
     until (Choice='*') or (not CommCarrier or GameOverFlag);
    end;
    '!': PageSysop;
   end;
  end;
 until (Ch='*') or (not CommCarrier or (GameOverFlag or Done));
end;
{ RunComplexLoop - Run complex loop }
procedure RunComplexLoop;
var Ch:char;                      { Input character or menu response }
 Key:char;                        { Key }
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 if GameOverFlag then exit;
 CheckRadiationTick;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   if not LeavingComplex then MainHallMenu(Ch)
   else Ch:='B';
   case Ch of
    'B': RunHeadquartersLoop(Done);
    'C': RunCommPostLoop;
    'H': RunBarracksLoop;
    '!': PageSysop;
    '*': begin
     if player.f86>4 then begin
      SendCRLF;
      SendStr(AnsiColor(11)+'Your rent for staying in the Complex is '+AnsiColor(15)+IntToStr(CalcUpkeepCost(
  player.f86))+AnsiColor(11));
      SendLn(' water crystals, and you');
      SendLn('have '+AnsiColor(15)+IntToStr(player.f77+player.f177)+AnsiColor(11)+' crystals available.');
     end;
     SendCRLF;
     SendStr(AnsiColor(10)+'Return to the BBS?  é ');
     AskYesNo(Key,'N');
     if Key='Y' then begin
      if player.f77+player.f177-CalcUpkeepCost(player.f86)>=0 then begin
       player.f114:=0;
       player.f117:=0;
      end
      else begin
       player.f114:=1;
       player.f117:=1;
       player.f115:=ComplexX;
       player.f116:=ComplexY-1;
      end;
      GameOverFlag:=true;
     end;
    end;
   end;
  end;
 until GameOverFlag or (not CommCarrier or Done);
 if not GameOverFlag and (player.f117<>0) then begin
  CheckLowHealthWarn(1,false);
  CheckLowHealthWarn(2,false);
 end;
end;
{ RunPrisonLoop - Run prison loop }
procedure RunPrisonLoop;
var Ch:char;                      { Input character or menu response }
 Key:char;                        { Key }
 I:byte;
 J:byte;
 fill4:byte;                      { Preserve data segment spacing }
begin
 CalcHitChance(15,I,J);
 ClearScreen;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(14)+'Hydrite Prison');
   SendLnAbort(AnsiColor(6)+'~~~~~~~~~~~~~~');
   SendLnAbort(AnsiColor(10)+'C)heck      U)se Equipment');
   SendLnAbort('D)rop Item  P)ick up Item');
   CheckCompassDir;
   ShowNearbyCamps;
   if CountGroundItems(player.f115,player.f116,player.f117) then PickupNearbyItem(0);
   ShowPrisonRoomDesc;
   UpdateHungerState;
   ApplyDiseaseTick(0);
   if TermLineFlags[8]<>0 then CheckRadiationTick;
   if (RandByte(100)<=10) and (r_r65.f0 and (MonsterActivity>0)) then begin
    SendCRLF;
    SendLn(AnsiColor(14)+'Before you know it, a Hydrite Soldier pounces on you and wrestles you to the');
    SendLn('ground.  You kick him away and quickly draw your weapons.');
    CombatEnded:=false;
    OpponentFled:=false;
    IsMonsterFight:=false;
    SpawnRandomMonster;
    OpponentObjName:='the '+player2.f0;
    OpponentSubjName:='The '+player2.f0;
    SetGenderPronouns(player2.f66);
    CombatEnded:=false;
    OpponentFled:=false;
    PausePrompt;
    ClearScreen;
    RunMeleeCombat;
    if not CombatEnded then begin
     if player.f122[1]<1 then begin
      ShowCombatOutcome(false,0);
      GameOverFlag:=true;
     end
     else if player2.f122[1]<1 then begin
      ShowCombatOutcome(true,0);
      CheckMonsterSpoils;
     end;
    end
    else GameOverFlag:=true;
    ClearMonsterRecord;
   end
   else if player.f122[1]>0 then begin
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Hydrite Prison>  é ');
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'!','*','1'..'9','?','A','C'..'E','I','L','N','P','S','U','W']) or (GameOverFlag or not CommCarrier);
    if Ch=#13 then Ch:='5';
    PrintDirName(Ch);
    case Ch of
     'N','S','E','W','9','3','1','7','1','2','4','5','6','8': TryMoveDir(Ch,player.f115,player.f116);
     'U': UseEquipmentMenu;
     'D': DropItemMenu;
     'P': PickupNearbyItem(1);
     '!': PageSysop;
     'C': ShowPlayerStats(player,1,true);
     'I': InvestigateCamp;
     '*': SetUpFieldCamp;
     'A': AdjustSpecsMenu;
     '?': NeedRedrawMap:=true;
    end;
    if (player.f115=I) and ((player.f116=J) and ((player.f114=8) and not GameOverFlag)) then begin
     SendCRLF;
     SendStr(AnsiColor(14)+'Do you want to exit the Prison?  é ');
     AskYesNo(Key,'N');
     if Key='Y' then begin
      SendCRLF;
      SendLn(AnsiColor(2)+'You scurry back into the wastelands, cautiously watching over your shoulder');
      SendLn('for any sniping Hydrites.');
      player.f115:=PrisonExitX;
      player.f116:=PrisonExitY;
      player.f114:=3;
      player.f117:=1;
      SaveMapData(WorldMapFile,3);
      PausePrompt;
     end;
    end;
   end;
  end;
 until (player.f117<>3) or (GameOverFlag or not CommCarrier);
end;
{ RunAfbLoop - Run AFB loop }
procedure RunAfbLoop;
var Ch:char;                      { Input character or menu response }
 I:integer;
 Key:char;                        { Key }
 J:byte;
begin
 Key:='Z';
 I:=9;
 assign(f_r24,DataPath+prisonfn);
 reset(f_r24);
 J:=0;
 repeat
  inc(J);
  seek(f_r24,J);
  read(f_r24,r_r24);
  if player.f0=r_r24.f0 then begin
   Key:=r_r24.f21;
   I:=r_r24.f22;
   J:=9;
  end;
 until J=9;
 close(f_r24);
 ClearScreen;
 SendLn(AnsiColor(13)+'As you come to, you rub your head where a painful knot has formed.  A');
 SendLn('little dazed, you stand up to find yourself imprisoned in a small room.');
 SendLn('Bolted to the far wall is a cobweb infested transmitter.  A small buzzing');
 SendLn('noise emits from the ceiling:');
 Delay(player.f67*2);
 if CurJulianDay<I then begin
  SendCRLF;
  SendStr(AnsiColor(2));
  if HasItemType(8) then begin
   SendLn('"Human, we''ll keep you here for only '+IntToStr(I-CurJulianDay)+' days.  We''re just waiting for');
   SendLn('your HX friends to arrive in attempt to save you.  It''ll be a fun ambush,');
   SendLn('scumflick."');
  end
  else begin
   SendLn('"Heeroa, wef keaple jawk slurf '+IntToStr(I-CurJulianDay)+' ajaiz.  Hoolf splurk shad whorah');
   SendLn('ferj yew HachXes amogas a cumrf inf atata a sabej youfre.  Eutslf phend asg,');
   SendLn('scumfbling."');
  end;
  SendCRLF;
  SendLn(AnsiColor(13)+'The voice crackles to a halt.');
  PausePrompt;
 end;
 if CurJulianDay>=I then ShowPrisonArrival
 else
  repeat
   CheckTimeLeft;
   if not GameOverFlag then begin
    ShowComplexHelp;
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Cell ['+AnsiColor(14)+Key+AnsiColor(9)+']>  é ');
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'!','*','?','C','P','R'..'S','U']) or (GameOverFlag or not CommCarrier);
    if Ch=#13 then Ch:='?';
    SendLn(Ch);
    if Ch in ['P','R'] then begin
     SendCRLF;
     SendLn(AnsiColor(13)+'You access the Base transmitter bolted into the wall.');
     PausePrompt;
    end;
    case Ch of
     'C': ShowPlayerStats(player,1,true);
     'R': begin
      assign(f_msgf,DataPath+messagesfn);
      reset(f_msgf);
      CommPostLoop;
      close(f_msgf);
     end;
     'P': begin
      assign(f_msgf,DataPath+messagesfn);
      reset(f_msgf);
      PostNewMessage(99,'P');
      close(f_msgf);
     end;
     'U': UseEquipmentMenu;
     'S': TerminateCharacter;
     '!': PageSysop;
     '*': begin
      SendCRLF;
      SendStr(AnsiColor(10)+'Return to the BBS?  é ');
      AskYesNo(Ch,'N');
      if Ch='Y' then begin
       SendCRLF;
       SendLn(AnsiColor(6)+'A long, sleepless night is ahead of you as you can only hope for a rescue');
       SendLn('attempt by your fellow survivors.  However, your reliance upon them is');
       SendLn('questionable...');
       PausePrompt;
       GameOverFlag:=true;
      end
      else Ch:='?';
     end;
    end;
   end;
  until (Ch='*') or ((player.f117=1) or (((player.f117=3) and (player.f114=8)) or (GameOverFlag or not CommCarrier)));
end;
{ RunTransportShipLoop - Run transport ship loop }
procedure RunTransportShipLoop;
var SlotList:Tarray_1_4_of_byte;  { Slot list }
 ItemList:Tarray_0_4_of_boolean;  { Item list }
 I:byte;
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
begin
 for I:=0 to 4 do ItemList[I]:=true;
 ShuffleShipDoors(SlotList);
 Ok:=false;
 J:=0;
 assign(f_r65,DataPath+overkillfn);
 reset(f_r65);
 read(f_r65,r_r65);
 close(f_r65);
 if not r_r65.f1 then ItemList[1]:=false;
 if not r_r65.f2 then ItemList[4]:=false;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   Found:=true;
   for I:=1 to 4 do if (ItemList[I]=true) and not Ok then Found:=false;
   if Found then J:=5;
   EnterShipDeckRoom(J,ord(ItemList[J]));
   if player.f117=6 then
    case J of
     0: begin
      if ItemList[J]=true then begin
       I:=0;
       repeat
        inc(I);
        IsMonsterFight:=false;
        CurMonsterIdx:=101;
        SpawnRandomMonster;
        ClearOpponentGear;
        player2.f87[1]:=100;
        player2.f89:=100;
        OpponentObjName:='the '+player2.f0;
        OpponentSubjName:='The '+player2.f0;
        SetGenderPronouns(player2.f66);
        if I=1 then StartCombatEncounter
        else RunMeleeCombat;
        ClearMonsterRecord;
        if (player.f122[1]>0) and ((I<5) and not GameOverFlag) then begin
         Delay(1000);
         SendCRLF;
         SendLn(AnsiColor(2)+'There is no time for celebration as another guard moves in to attack!');
         Delay(1000);
         PausePrompt;
        end;
       until (I=5) or (GameOverFlag or ((player.f122[1]<1) or not CommCarrier));
       if player.f122[1]>0 then begin
        if not GameOverFlag then begin
         Delay(1000);
         SendCRLF;
         SendLn(AnsiColor(10)+'As the last Hydrite falls to your feet, you grab your pack for supplies');
         SendLn('before more Hydrites investigate the battle noise.');
         Delay(1000);
         ItemList[0]:=false;
         PausePrompt;
         UseEquipmentMenu;
         EnterShipDeckRoom(J,ord(ItemList[J]));
        end
        else break;
       end
       else begin
        player.f117:=1;
        break;
       end;
      end;
      PromptShipDoor(J,SlotList,ItemList);
     end;
     1: begin
      if ItemList[J]=true then begin
       IsMonsterFight:=false;
       CurMonsterIdx:=6;
       SpawnRandomMonster;
       player2.f87[1]:=100;
       player2.f89:=100;
       OpponentObjName:='the '+player2.f0;
       OpponentSubjName:='The '+player2.f0;
       SetGenderPronouns(player2.f66);
       StartCombatEncounter;
       ClearMonsterRecord;
       if (player.f122[1]>0) and not GameOverFlag then begin
        Delay(1000);
        SendCRLF;
        SendLn(AnsiColor(10)+'A light goes off in your head: "Overkill won''t take too kind to the slaying');
        SendLn('of his queen.  Pity, pity...," you smirk as you wipe your weapons clean.');
        SendLn('You cautiously walk over to the slain Hydrite Queen and place your long-');
        SendLn('range barrel over her left black eye, which is still open.  You wince as a');
        SendLn('greenish blood drips down her lifeless tongue.  Assured that she is dead,');
        SendLn('you make your way back into the loading dock room.');
        Delay(1000);
        ItemList[J]:=false;
        assign(f_r65,DataPath+overkillfn);
        reset(f_r65);
        read(f_r65,r_r65);
        r_r65.f1:=false;
        WriteGameLog('N','Defeated the Hydrite Queen!!');
        seek(f_r65,0);
        write(f_r65,r_r65);
        close(f_r65);
        PausePrompt;
        UseEquipmentMenu;
       end
       else begin
        if player.f122[1]<1 then player.f117:=1;
        break;
       end;
      end;
      J:=0;
     end;
     2: begin
      if ItemList[J]=true then begin
       I:=0;
       repeat
        inc(I);
        case I of
         1..3: CurMonsterIdx:=163;
         4..6: CurMonsterIdx:=106;
         7..8: CurMonsterIdx:=101;
        end;
        IsMonsterFight:=false;
        SpawnRandomMonster;
        ClearOpponentGear;
        player2.f87[1]:=100;
        player2.f89:=100;
        OpponentObjName:='the '+player2.f0;
        OpponentSubjName:='The '+player2.f0;
        SetGenderPronouns(player2.f66);
        if I=1 then StartCombatEncounter
        else RunMeleeCombat;
        ClearMonsterRecord;
        if (player.f122[1]>0) and not GameOverFlag then begin
         Delay(1000);
         SendCRLF;
         case I of
          1,2: SendLn(AnsiColor(2)+'Before you have time to heal, the Hydrite Soldiers release another Beserker!');
          3..5: SendLn(AnsiColor(2)+'The H''dryzoid robots lock onto you as their target and draw their weapons!');
          6: SendLn(AnsiColor(2)+'After applying his Hydranian poison, the first Hydrite Soldier charges!');
          7: SendLn(AnsiColor(2)+'In desperation, the last Hydrite Soldier screams for help and then attacks!');
         end;
         Delay(1000);
         if I<8 then PausePrompt;
        end
        else begin
         if player.f122[1]<1 then player.f117:=1;
         exit;
        end;
       until (I=8) or (GameOverFlag or not CommCarrier);
       if player.f122[1]>0 then begin
        if not GameOverFlag then begin
         Delay(1000);
         SendLn(AnsiColor(10)+'Exhausted, you set your backpack on top of a medical slab after clearing all');
         SendLn('the Beserker entrails from the table.  Without haste, you search through your');
         SendLn('pack for supplies.');
         Delay(1000);
         ItemList[J]:=false;
         PausePrompt;
         UseEquipmentMenu;
        end
        else break;
       end
       else begin
        player.f117:=1;
        break;
       end;
      end;
      J:=0;
     end;
     3: begin
      if ItemList[J]=true then begin
       IsMonsterFight:=false;
       CurMonsterIdx:=3;
       SpawnRandomMonster;
       ClearOpponentGear;
       player2.f87[1]:=100;
       player2.f89:=100;
       OpponentObjName:='the '+player2.f0;
       OpponentSubjName:='The '+player2.f0;
       SetGenderPronouns(player2.f66);
       StartCombatEncounter;
       ClearMonsterRecord;
       if (player.f122[1]>0) and not GameOverFlag then begin
        Delay(1000);
        SendCRLF;
        SendLn(AnsiColor(10)+'The ship jerks to the left as the Hydrite Captain lunges for the controls,');
        SendLn('and you strike him for the final blow!  Off balance, you slam into a pipe');
        SendLn('and lose your breath.  The Hydrite Captain rolls off of the controls and');
        SendLn('crashes onto a hydraulic pipe, where he ceases to move.  Gasping for breath,');
        SendLn('you gain your footing and manually disengage the takeoff procedure.  The');
        SendLn('ship''s power shuts down to a minimum and safely plants itself back to');
        SendLn('earth.');
        Delay(1000);
        ItemList[J]:=false;
        PausePrompt;
        UseEquipmentMenu;
       end
       else begin
        if player.f122[1]<1 then player.f117:=1;
        break;
       end;
      end;
      J:=0;
     end;
     4: begin
      if ItemList[J]=true then begin
       IsMonsterFight:=false;
       CurMonsterIdx:=5;
       SpawnRandomMonster;
       ClearOpponentGear;
       player2.f89:=100;
       player2.f89:=100;
       OpponentObjName:='the '+player2.f0;
       OpponentSubjName:='The '+player2.f0;
       SetGenderPronouns(player2.f66);
       StartCombatEncounter;
       ClearMonsterRecord;
       if (player.f122[1]>0) and not GameOverFlag then begin
        Delay(1000);
        SendCRLF;
        SendLn(AnsiColor(10)+'"Overkill''s prized robot guard, now out of commission." you spit as you');
        SendLn('wipe the blood from your mouth.  You drop your weapons and run over to the');
        SendLn('cell that ZZilen is in.  His thumbless hand twitches for a few moments and');
        SendLn('then ceases.  You drop your head and fall to your knees.');
        SendCRLF;
        SendLn(AnsiColor(7)+'"This old man has died for the people of the world, and his reward is');
        SendLn('betrayal..." you grimace.  Carefully, you close his eyelids and rest his');
        SendLn('head on the floor.  "I shall not forget you, ZZilen."');
        ItemList[J]:=false;
        Delay(1000);
        assign(f_r65,DataPath+overkillfn);
        reset(f_r65);
        read(f_r65,r_r65);
        r_r65.f2:=false;
        seek(f_r65,0);
        write(f_r65,r_r65);
        close(f_r65);
        PausePrompt;
        UseEquipmentMenu;
       end
       else begin
        if player.f122[1]<1 then player.f117:=1;
        break;
       end;
      end;
      J:=0;
     end;
     5: begin
      IsMonsterFight:=false;
      CurMonsterIdx:=2;
      SpawnRandomMonster;
      player2.f89:=100;
      player2.f89:=100;
      OpponentObjName:=player2.f0;
      OpponentSubjName:=player2.f0;
      SetGenderPronouns(player2.f66);
      StartCombatEncounter;
      ClearMonsterRecord;
      if (player.f122[1]>0) and not GameOverFlag then begin
       Delay(1000);
       RunOverkillEnding;
       ItemList[J]:=false;
      end
      else begin
       if player.f122[1]<1 then player.f117:=1;
       break;
      end;
      J:=0;
     end;
    end;
  end;
 until (player.f117<>6) or (GameOverFlag or not CommCarrier);
end;
{ MainGameLoop - Top-level state machine dispatching by player location }
procedure MainGameLoop;
begin
 while not GameOverFlag do
  case player.f117 of
   0: RunComplexLoop;
   1: begin
    NeedRedrawMap:=true;
    RunWastelandLoop;
   end;
   2: RunBaseLoop;
   5: RunMissileSiloLoop;
   4: RunWastelandLoop;
   3: begin
    if player.f114=7 then RunAfbLoop
    else RunPrisonLoop;
   end;
   6: RunTransportShipLoop;
  end;
end;
{ ParseGameArgs - Parse game command-line arguments }
procedure ParseGameArgs;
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
{ LoadSoundConfig - Load sound config }
procedure LoadSoundConfig;
var I:integer;
 J:byte;
 Line:string[4];                  { Current line of text }
begin
 assign(WorkTextFile,'SOUNDPKG.CFG');
 {$I-}reset(WorkTextFile){$I+};
 if ioresult<>0 then exit;
 J:=0;
 while not eof(WorkTextFile) do begin
  inc(J);
  readln(WorkTextFile,Line);
  Line:=UpStr(Line);
  case J of
   1: begin
    val(TrimStr(Line),SoundIrq,I);
    if I<>0 then halt(46);
   end;
   2: if (Line[1]='Y') and not LocalMode then SoundFxEnabled:=true;
   3: if (Line[1]='Y') and LocalMode then SoundFxEnabled:=true;
   4: begin
    if length(Line)>0 then begin
     val(TrimStr(Line),SoundBasePort,I);
     if I<>0 then halt(49);
    end
    else SoundBasePort:=220;
   end;
  end;
 end;
 close(WorkTextFile);
 if SoundFxEnabled then begin
  SysopLog('Sound FX active');
  AnsiTermActive:=true;
  InitSoundFx;
 end;
end;
begin
 checksnow:=false;
 checkbreak:=false;
 Window(1,1,80,25);
 ClrScr;
 TextColor(15);
 writeln('One moment...');
 writeln;
 TextColor(3);
 randomize;
 if paramcount>0 then
  for ComplexX:=1 to paramcount do
   if pos('/XMS',UpStr(paramstr(ComplexX)))>0 then ComplexY:=1
   else if pos('/EMS',UpStr(paramstr(ComplexX)))>0 then ComplexY:=2;
 OvrInit('OOII.OVR');
 if ComplexY=1 then begin
  if ovrresult<>0 then
   case ovrresult of
    -4: halt(27);
    -7: SysopLog('No XMS Detected');
    -8: SysopLog('Insufficient XMS');
   end
  else SysopLog('XMS Driver Utilized');
 end
 else if ComplexY=2 then begin
  OvrInitEMS;
  case ovrresult of
   -4: halt(27);
   -5: SysopLog('No EMS Driver Detected');
   -6: SysopLog('No EMS Memory Found');
   0: SysopLog('EMS Driver Utilized');
  end;
 end;
 SavedExitProc:=exitproc;
 GameExitHandler(1);
 ParseGameArgs;
 LoadSoundConfig;
 if FileExists('BMENUS.PIX') and (FileExists('CMENUS.PIX') and FileExists('LOGONS.PIX')) then AnsiTermActive:=true;
 HostCpuType:=CpuType;
 InitEnvironment;
 VerifyDataFiles;
 VerifyMaintDate;
 LoadAllDataFiles;
 InitGameSession(IsNewPlayer);
 if IsNewPlayer and not GameOverFlag then CreateNewCharacter;
 if not GameOverFlag then begin
  RunPlayerLogin;
  if player.f117=2 then BaseAlarmTriggered:=CheckBaseDefenses(player.f115,player.f116,player.f114);
  if player.f114=0 then LeavingComplex:=false
  else LeavingComplex:=true;
  MainGameLoop;
 end;
end.
