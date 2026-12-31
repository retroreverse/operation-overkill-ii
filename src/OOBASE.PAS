{ =========================================================================== }
{  OOBASE.PAS                                                                 }
{  Player-owned base construction, security, and telepods                     }
{ =========================================================================== }
unit OOBASE;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
function CheckBaseDefenses(Num:byte; Idx:byte; Mode:byte):boolean;
procedure TriggerBaseAlarm;
procedure ShowBaseStatus;
procedure ShowBaseRoster(var Flag:boolean; Enabled:boolean);
procedure VisitBaseSilo;
procedure ViewBaseLog;
procedure UseBaseDecon;
procedure UseBaseTelepod;
procedure SelfDestructBase;
procedure LogoffFromBase;
procedure BaseSecurityMenu;
procedure LoadBaseStorage;
procedure SaveBaseStorage;
procedure SelectTelepodDest;
function CountTotalBases:byte;
function CountOwnedBases(TextStr:Str80):byte;
procedure ConstructNewBase;
procedure ShowBaseGreeting;
procedure PromptBaseAccess(var Flag:boolean);
implementation
uses OOMOVE,OOLIB,OODISP,OOIO,OOCOMM;
function BaseNameInUse(TextStr:Str20):boolean; forward;
procedure CheckBaseShields; forward;
procedure CreateBaseBinFile(TextStr:Str80); forward;
procedure CheckTelepodTarget(TmpStr:Str20; Num:byte; Idx:byte; Mode:byte; PosX:byte); forward;
procedure AnimateTeleport; forward;
{ CountOwnedBases - Count owned bases }
function CountOwnedBases(TextStr:Str80):byte;
var I:byte;
 J:byte;
begin
 I:=0;
 for J:=1 to 40 do if bases[J].f32=TextStr then inc(I);
 CountOwnedBases:=I;
end;
{ CheckBaseDefenses - Check base defenses }
function CheckBaseDefenses(Num:byte; Idx:byte; Mode:byte):boolean;
var I:byte;
 fill2:array[1..44] of byte;      { Preserve data segment spacing }
 Done:boolean;                    { Loop termination flag }
begin
 I:=0;
 Done:=false;
 repeat
  inc(I);
  if (bases[I].f21=Num) and ((bases[I].f22=Idx) and (bases[I].f23=Mode)) then begin
   CurBaseIdx:=I;
   Done:=true;
  end;
 until (I=40) or Done;
 CheckBaseDefenses:=Done;
end;
{ TriggerBaseAlarm - Trigger base alarm }
procedure TriggerBaseAlarm;
var I:integer;
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 J:byte;
 fill5:byte;                      { Preserve data segment spacing }
 K:byte;
 Idx:byte;                        { Selected entry number }
begin
 Found:=75-player.f85>RandByte(100);
 WriteGameLog('B','$*************************************************************************');
 if bases[CurBaseIdx].f26>0 then begin
  if bases[CurBaseIdx].f26=1 then WriteGameLog('B','$-- someone attempted invalid access to '+bases[CurBaseIdx].f0)
  else WriteGameLog('B','$-- someone triggered base defenses of '+bases[CurBaseIdx].f0);
 end
 else WriteGameLog('B','$$-- someone attempted invalid access to '+bases[CurBaseIdx].f0);
 if bases[CurBaseIdx].f26>0 then
  case bases[CurBaseIdx].f26 of
   1: begin
    SendCRLF;
    SendLn(AnsiColor(15)+'A large hatch opens above the huge base door.');
    Delay(600);
    SendCRLF;
    SendLn('A large electrified sphere surveys the surrounding base area.');
    Delay(500);
    SendCRLF;
    SendLn(AnsiColor(14)+'You don''t like the looks of this, so you start to run.');
    Delay(700);
    SendCRLF;
    if AnsiTermActive then SendTermCmd('$N');
    SendLn(AnsiColor(12)+'<BBOOOOOOOOOOOOOM!>');
    SendCRLF;
    Delay(500);
    SendLn(AnsiColor(3)+'The blast knocks you completely off your feet and lands you 20');
    SendLn('feet away.');
    dec(player.f122[1],RandInt(15)+6);
    if player.f122[1]<1 then player.f122[1]:=1;
    WriteGameLog('B','$-- Target was hit by the base Plasma Cannon');
   end;
   2: begin
    SendCRLF;
    SendLn(AnsiColor(15)+'Several small sprinklers rise out of the roof and spray the surrounding');
    SendLn('area with a murky green liquid!');
    SendCRLF;
    SendLn(AnsiColor(2)+'A blotch of the liquid attaches onto your face and slithers down your');
    SendLn('throat!');
    Delay(700);
    SendCRLF;
    player.f131:=RandByte(9);
    SendStr(AnsiColor(14)+'You feel terribly ill...');
    if player.f185[player.f131]>0 then begin
     player.f185[player.f131]:=0;
     SendStr('Your '+diseasenames[player.f131]+' vaccination is no longer effective.');
    end;
    SendCRLF;
    WriteGameLog('B','$-- Target was hit by the Spore Sprayer and infected with '+diseasenames[player.f131]);
   end;
   3: begin
    SendCRLF;
    SendLn(AnsiColor(15)+'A massive blue and green barrel starts to rumble as it rises from the roof');
    SendLn('of the base.');
    Delay(700);
    SendCRLF;
    SendLn('Wisely, you burst into a sprint, hoping to dodge the base Cannon.');
    Delay(800);
    SendCRLF;
    if AnsiTermActive then SendTermCmd('$N');
    SendLn(AnsiColor(14)+' <ZZZZZzzztttt.....KABOOOOOMMM!>');
    SendCRLF;
    SendLn(AnsiColor(12)+'You can feel the pain of the hit as well as the intense amount');
    SendLn('of radiation that explodes against you!');
    SendCRLF;
    SendLn(AnsiColor(5)+'As you flop through the air, you think "Maybe I shouldn''t have messed');
    SendStr('with that base..."');
    Delay(700);
    SendLn(AnsiColor(13)+'<WHUMP!>');
    dec(player.f122[1],RandInt(15)+7);
    if player.f122[1]<1 then player.f122[1]:=1;
    inc(player.f130,RandByte(15)+25);
    WriteGameLog('B','$-- Target was hit by the Gamma-Radix Cannon');
   end;
   4: begin
    SendCRLF;
    if AnsiTermActive then SendTermCmd('$N');
    SendLn(AnsiColor(15)+'<ZZaaaaaaaaaaaaaaaaaaappp!>');
    Delay(700);
    SendCRLF;
    SendLn(AnsiColor(12)+'An absorbing energy field surrounds you and prevents you from moving.');
    SendLn('A hovering camera emerges from the roof and floats around you.');
    SendCRLF;
    for I:=1 to 4 do begin
     SendStr(AnsiColor(4)+'<CLICK!>');
     Delay(RandWord(500)+500);
     SendStr(AnsiColor(14)+'<CLICK!>');
    end;
    SendCRLF;
    SendCRLF;
    SendLn(AnsiColor(15)+'The bright camera light blinds you and you can''t focus your eyes anymore.');
    SendLn('Bright orange and yellow spots appear and you feel as though you are');
    SendLn('shrinking and moving at the same time.');
    Delay(700);
    dec(player.f122[1],RandInt(20)+9);
    if (player.f144[1]>0) and (player.f146>0) then begin
     dec(player.f146,RandInt(20)+10);
     if player.f146<2 then player.f146:=1;
    end;
    if player.f122[1]<1 then player.f122[1]:=1;
    inc(player.f130,RandByte(10)+5);
    Ok:=false;
    while not Ok do begin
     K:=player.f114;
     case RandByte(3) of
      1: if player.f114>=2 then K:=player.f114-1;
      2: begin
      end;
      3: if player.f114<=4 then K:=player.f114+1;
     end;
     SaveMapData(WorldMapFile,K);
     J:=RandByte(25);
     Idx:=RandByte(30);
     if (map[J][Idx]^>#1) and (map[J][Idx]^<#7) then Ok:=true;
    end;
    player.f114:=K;
    player.f115:=J;
    player.f116:=Idx;
    SendCRLF;
    SendLn(AnsiColor(15)+'After an unknown amount of time, you are able to see again, although the');
    SendLn('surrounding environment looks different than before.');
    WriteGameLog('B','$-- Zaxtron Accelerator activated and target locked');
    WriteGameLog('B','$-- Target was transported to ('+IntToStr(player.f115)+','+IntToStr(player.f116)+','+IntToStr(
  player.f114)+')');
   end;
  end;
 WriteGameLog('B','$*************************************************************************');
 if player.f130>100 then player.f130:=100;
 Delay(1000);
end;
{ BaseNameInUse - Base name in use }
function BaseNameInUse(TextStr:Str20):boolean;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 I:=0;
 repeat
  inc(I);
  if bases[I].f0=TextStr then begin
   SendCRLF;
   SendLn(AnsiColor(12)+'That is already the name of another base.');
   Done:=true;
  end;
 until Done or (I=TotalBases);
 BaseNameInUse:=Done;
end;
{ ShowBaseStatus - Show base status }
procedure ShowBaseStatus;
begin
 SendLn(AnsiColor(13)+'Base Status:');
 SendLn(AnsiColor(5)+'~~~~~~~~~~~');
 SendStr(AnsiColor(10)+'Name      :[ '+AnsiColor(15)+bases[CurBaseIdx].f0);
 if bases[CurBaseIdx].f54>0 then SendLn(AnsiColor(14)+' (Claimed for Squadron #'+IntToStr(bases[CurBaseIdx].f54)+')')
 else SendLn(AnsiColor(14)+' (No Squadron Access)');
 SendStr(AnsiColor(10)+'Location  :[ ');
 SendStr(AnsiColor(15)+PadStr(IntToStr(player.f115)+','+IntToStr(player.f116)+','+IntToStr(player.f114),
  false,15));
 SendCRLF;
 SendLn(AnsiColor(10)+'Shields   :[ '+AnsiColor(15)+IntToStr(bases[CurBaseIdx].f24)+'%');
 SendLn(AnsiColor(10)+'Structure :[ '+AnsiColor(15)+IntToStr(bases[CurBaseIdx].f27)+'%');
 if player.f117<>2 then exit;
 SendLn(AnsiColor(10)+'Defense   :[ '+AnsiColor(15)+cannonnames[bases[CurBaseIdx].f26]);
 SendStr(AnsiColor(10)+'Telepod   :[ '+AnsiColor(15));
 if bases[CurBaseIdx].f53 then SendLn('Constructed')
 else SendLn('None');
end;
{ ShowBaseRoster - Show base roster }
procedure ShowBaseRoster(var Flag:boolean; Enabled:boolean);
var I:byte;
begin
 SendCRLF;
 Flag:=false;
 TermLineFlags[5]:=0;
 if Enabled then begin
  if player.f117=2 then SendLn(AnsiColor(10)+'Base Roster')
  else SendLn(AnsiColor(10)+'Silo Roster');
  SendLn(AnsiColor(2)+'~~~~~~~~~~~'+AnsiColor(15));
 end;
 for I:=1 to TotalPlayers do
  if (r26[I].f0<>player.f0) and ((r26[I].f21=player.f115) and ((r26[I].f22=player.f116) and ((r26[I].f23=
  player.f114) and (((r26[I].f24=2) or (r26[I].f24=5)) and (length(r26[I].f0)>0))))) then begin
   Flag:=true;
   if Enabled then SendLnAbort(AnsiColor(1)+'‏ '+AnsiColor(15)+r26[I].f0);
  end;
 if Enabled and not Flag then begin
  SendStr(AnsiColor(12)+'No other recruits presently in this');
  if player.f117=2 then SendLn(' base.')
  else SendLn(' silo.');
 end;
end;
{ VisitBaseSilo - Visit base silo }
procedure VisitBaseSilo;
var Line:Str20;                   { Current line of text }
 Found:boolean;                   { Indicates a matching entry }
 Ch:char;                         { Input character or menu response }
begin
 ShowBaseRoster(Found,true);
 SendCRLF;
 Line:='';
 if Found then begin
  SendStr(AnsiColor(9)+'Exile which recruit?  י ');
  Line:=UpStr(ReadLineCRLF);
 end
 else PausePrompt;
 if length(Line)<=0 then exit;
 if Line=player.f0 then exit;
 if FindPlayerByName(true,Line) then begin
  seek(f_player,OpponentRecNum);
  read(f_player,player2);
  if (player2.f115=player.f115) and ((player2.f116=player.f116) and ((player2.f114=player.f114) and (player2.f117=2))) 
  then begin
   SetGenderPronouns(player2.f66);
   SendCRLF;
   SendStr(AnsiColor(10)+'Are you sure you want to exile this person?  י ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    player2.f117:=1;
    WriteGameLog('N','$Exiled '+player2.f0+' from '+bases[CurBaseIdx].f0);
    SendCRLF;
    SendStr(AnsiColor(15));
    SendLn('You escort '+player2.f0+' from your base and exile '+PronounHim+'!');
    seek(f_player,OpponentRecNum);
    write(f_player,player2);
    r26[OpponentRecNum].f21:=player2.f115;
    r26[OpponentRecNum].f22:=player2.f116;
    r26[OpponentRecNum].f23:=player2.f114;
    r26[OpponentRecNum].f24:=player2.f117;
    PausePrompt;
   end;
  end
  else ShowAlert('That person is not in this base.');
 end
 else ShowAlert('That person is not on the recruiting list.');
end;
{ LogoffFromBase - Logoff from base }
procedure LogoffFromBase;
var Ch:char;                      { Input character or menu response }
begin
 SendCRLF;
 SendStr(AnsiColor(15)+'Ready to logoff?  י ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 SendCRLF;
 if player.f117=2 then begin
  SendLn(AnsiColor(10)+'You drift to sleep in the base with the echoes of creatures scraping at the');
  SendLn('walls from the outside.  Finally, you fall asleep...');
  WriteGameLog('L','$Logged off within '+bases[CurBaseIdx].f0+': '+player.f0);
 end
 else begin
  SendLn(AnsiColor(10)+'Aware that the silo could be invaded by other nomads during the night,');
  SendLn('it is difficult to fall asleep.  Finally, you drift into dreamland...');
 end;
 PausePrompt;
 GameOverFlag:=true;
end;
{ ViewBaseLog - View base log }
procedure ViewBaseLog;
var Ch:char;                      { Input character or menu response }
begin
 if not FileExistsDisp(DataPath+BaseLogFile) then ShowAlert('The base log has recently been wiped.')
 else begin
  ShowFile(1,DataPath+BaseLogFile,0,false,22);
  if TermLineFlags[5]=0 then PausePrompt;
  SendCRLF;
  if player.f0=bases[CurBaseIdx].f32 then begin
   SendStr(AnsiColor(9)+'Do you want to erase and clear the base Log?  י ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    DeleteFileIfExists(DataPath+BaseLogFile);
    SendCRLF;
    SendLn(AnsiColor(14)+'You feed the base log through a shredder.');
    PausePrompt;
   end;
  end;
 end;
end;
{ UseBaseDecon - Use base decontamination }
procedure UseBaseDecon;
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 Ch:char;                         { Input character or menu response }
begin
 ClearScreen;
 SendLn(AnsiColor(15)+'[ Decontamination Chamber ]');
 SendLn(AnsiColor(5)+'  ~~~~~~~~~~~~~~~~~~~~~~~');
 if player.f130=0 then ShowAlert('You are not currently contaminated with any radiation.')
 else begin
  SendLn(AnsiColor(14)+'You are infected with '+IntToStr(player.f130)+'% radiation.');
  Delay(player.f67);
  Found:=false;
  if player.f0=bases[CurBaseIdx].f32 then Found:=true;
  if (bases[CurBaseIdx].f54>0) and CombineSkills(player.f176,bases[CurBaseIdx].f54) then Found:=true;
  if not Found then begin
   SendCRLF;
   I:=player.f130*70;
   SendLn(AnsiColor(3)+'A calculated cost of '+IntToStr(I)+' crystals will reduce your radiation');
   SendLn('factor completely.');
   ShowCrystals;
   if I>player.f77 then ShowAlert('In this case, you don''t have enough for the treatment.')
   else begin
    SendCRLF;
    SendStr(AnsiColor(9)+'Do you want to use the Detox chamber?  י ');
    AskYesNo(Ch,'N');
    if Ch='Y' then begin
     player.f77:=player.f77-I;
     Found:=true;
    end;
   end;
  end;
  if not Found then exit;
  SendCRLF;
  Delay(1000);
  if AnsiTermActive then SendTermCmd('$6');
  SendLn(AnsiColor(6)+'You enter the Detox chamber and the panel locks behind you.  A');
  SendStr('brownish gas seeps from the ceiling and swirls about you');
  for I:=1 to 6 do begin
   SendStr('.');
   Delay(550);
  end;
  SendCRLF;
  player.f130:=0;
  SendCRLF;
  SendLn(AnsiColor(14)+'Finally, the panel opens and you step out feeling clean and refreshed.');
  PausePrompt;
 end;
end;
{ UseBaseTelepod - Use base telepod }
procedure UseBaseTelepod;
var I:byte;
 J:byte;
 Amt:longint;                     { Amount under consideration }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLn(AnsiColor(5)+'The Base Range-Finder is used to determine whether another base telepod is');
   SendLn('within teleportation range of this base''s X-Y coordinates.  The receiving');
   SendLn('Telepod must not be more than one level above or below this current base.');
   SendCRLF;
   SendStr(AnsiColor(7));
   I:=ReadNumber('Receiving Telepod''s X-coordinate.  => '+AnsiColor(15));
   if (I>0) and (I<26) then begin
    SendStr(AnsiColor(7));
    J:=ReadNumber('Receiving Telepod''s Y-coordinate.  => '+AnsiColor(15));
    if (J>0) and (J<31) then begin
     Amt:=CalcDistance(player.f115,player.f116,I,J);
     if AnsiTermActive then SendTermCmd('$M');
     SendCRLF;
     SendStr(AnsiColor(11));
     if Amt<1 then Amt:=32000;
     if Amt>13 then SendLn('The receiving Telepod''s location is NOT within teleporting range.')
     else SendLn('The receiving Telepod''s location is within teleporting range.');
     WriteGameLog('N','$'+player.f0+' used the Base Range-Finder');
     PausePrompt;
    end;
   end;
  end;
 until (I=0) or ((J=0) or (GameOverFlag or not CommCarrier));
end;
{ SelfDestructBase - Self destruct base }
procedure SelfDestructBase;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 if player.f0<>bases[CurBaseIdx].f32 then begin
  WriteGameLog('N','$-- Attempted to self destruct '+bases[CurBaseIdx].f0+'!!');
  ShowAlert('Only the owner of the base may engage the self-destruction.');
 end
 else begin
  SendCRLF;
  SendStr(AnsiColor(12)+'Are you positive you want to self-destruct this base?  י ');
  AskYesNo(Ch,'N');
  if Ch<>'Y' then exit;
  ClearScreen;
  SendStr(AnsiColor(10));
  SendLn('You place your hand against the scanning plate and a green light flashes');
  SendLn('beneath it.'+AnsiColor(14));
  Delay(2000);
  SendCRLF;
  TypeSlow('"OWNER IDENTITY CONFIRMED AS: '+player.f0+'."');
  SendCRLF;
  Delay(2000);
  SendCRLF;
  SendStr(AnsiColor(12));
  TypeSlow('"SELF-DESTRUCT PROCESS HAS BEEN INITIATED!"');
  SendCRLF;
  Delay(1000);
  SendCRLF;
  SendStr(AnsiColor(9)+'Do you wish for personnel evacuation procedures to commence?  י ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   SendCRLF;
   SendStr(AnsiColor(14));
   TypeSlow('"ALL PERSONNEL:  PLEASE VACATE THE PREMISES IMMEDIATELY!"');
   SendCRLF;
   Delay(1000);
   SendCRLF;
   SendStr(AnsiColor(142));
   TypeSlow('"REPEAT.  ALL PERSONNEL VACATE THE PREMISES IMMEDIATELY!"');
   SendCRLF;
   Delay(2000);
  end;
  SendCRLF;
  SendStr(AnsiColor(15));
  TypeSlow('"BASE DETONATION WILL OCCUR IN SIXTY SECONDS..."');
  SendCRLF;
  Delay(1000);
  SendCRLF;
  SendStr(AnsiColor(7));
  TypeSlow('"59...');
  Delay(1000);
  TypeSlow('58...');
  Delay(1000);
  TypeSlow('57..."');
  Delay(1000);
  SendCRLF;
  SendCRLF;
  SendStr(AnsiColor(3));
  SendLn('You rush for the exit of the base, quickly running through the Barracks.');
  Delay(3500);
  SendCRLF;
  SendLn('As you dive out the door into the wastelands, you hear a garbled');
  SendLn('broadcast from the speaker above the base entry way.');
  Delay(5500);
  SendCRLF;
  SendStr(AnsiColor(7));
  TypeSlow('"3...');
  Delay(1000);
  TypeSlow('2...');
  Delay(1000);
  TypeSlow('1..."');
  Delay(1000);
  SendCRLF;
  SendCRLF;
  if AnsiTermActive then SendTermCmd('$2');
  SendStr(AnsiColor(12)+'<'+AnsiColor(4)+'KA');
  for I:=1 to 12 do begin
   SendStr('A');
   Delay(200);
  end;
  SendLn(AnsiColor(4)+'aaaa'+AnsiColor(12)+'BOOOOOOOOOOM!!!!!!>');
  Delay(2000);
  SendCRLF;
  SendLn(AnsiColor(15)+'Within seconds, '+bases[CurBaseIdx].f0+' is nothing but a pile of hot ashes.');
  WriteGameLog('N','Self-destructed Base '+bases[CurBaseIdx].f0+'!!');
  for I:=1 to TotalPlayers do
   if (r26[I].f21=player.f115) and ((r26[I].f22=player.f116) and ((r26[I].f23=player.f114) and (r26[I].f24=2))) 
  then begin
    r26[I].f24:=1;
    seek(f_player,I);
    read(f_player,player2);
    if Ch<>'N' then dec(player2.f122[1],RandInt(10)+10);
    if player2.f122[1]<1 then player2.f122[1]:=1;
    player2.f117:=1;
    seek(f_player,I);
    write(f_player,player2);
    if Ch<>'N' then LogBulletin(#4,bases[CurBaseIdx].f0,player2.f0,'')
    else LogBulletin(#8,bases[CurBaseIdx].f0,player2.f0,'');
   end;
  player.f117:=1;
  r26[CurPlayerRec].f24:=1;
  bases[CurBaseIdx].f0:='';
  bases[CurBaseIdx].f21:=0;
  bases[CurBaseIdx].f22:=0;
  bases[CurBaseIdx].f23:=0;
  bases[CurBaseIdx].f24:=0;
  bases[CurBaseIdx].f27:=0;
  bases[CurBaseIdx].f29:='';
  bases[CurBaseIdx].f32:='';
  bases[CurBaseIdx].f26:=0;
  bases[CurBaseIdx].f53:=false;
  bases[CurBaseIdx].f54:=0;
  DeleteFileIfExists(DataPath+BaseLogFile);
  DeleteFileIfExists(DataPath+BaseBinFile);
  PausePrompt;
 end;
end;
{ BaseSecurityMenu - Base security menu }
procedure BaseSecurityMenu;
var I:byte;
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Ch:char;                         { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 Cost:longint;                    { Cost }
 J:byte;
 Done:boolean;                    { Loop termination flag }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   ShowBaseStatus;
   SendCRLF;
   SendStr(AnsiColor(3));
   if player.f0=bases[CurBaseIdx].f32 then begin
    SendLn('-[1]  Change Base Owner');
    SendLn('-[2]  Change Base Name ');
    SendLn('-[3]  Change Base Code ');
    SendCRLF;
    SendLn('-[4]  Upgrade Shields');
    SendLn('-[5]  Upgrade Defense');
    SendLn('-[6]  Upgrade Structure');
    if not bases[CurBaseIdx].f53 then begin
     SendCRLF;
     SendLn('-[7]  Build Telepod');
    end;
    if (bases[CurBaseIdx].f54=0) and (player.f176>0) then SendLn(chr(LineFeedChar)+'-[8]  Claim Base as a Squadron Base');
    if bases[CurBaseIdx].f54>0 then SendLn(chr(LineFeedChar)+'-[8]  Disclaim Base from a Squadron Base');
   end
   else begin
    SendLn('-[4]  Upgrade Shields');
    SendLn('-[5]  Upgrade Defense');
    SendLn('-[6]  Upgrade Structure');
    if not bases[CurBaseIdx].f53 then begin
     SendCRLF;
     SendLn('-[7]  Build Telepod');
    end;
   end;
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'-<Base Config>  י ');
   if (I>0) and (I<11) then
    case I of
     1: begin
      if player.f0<>bases[CurBaseIdx].f32 then ShowAlert('Only the owner of the base may change the base ownership.')
      else begin
       SendCRLF;
       SendStr(AnsiColor(12)+'Are you POSITIVE you want to switch base owners?  י ');
       AskYesNo(Ch,'N');
       if Ch='Y' then begin
        SelectPlayer(7,Buf);
        if length(Buf)>0 then begin
         if Buf=bases[CurBaseIdx].f32 then ShowAlert('You can''t give the base to yourself!')
         else if FindPlayerByName(true,Buf) then
          if CountOwnedBases(Buf)<=MaxBasesPerUser then begin
           SendCRLF;
           SendLn(AnsiColor(14)+bases[CurBaseIdx].f0+' is now the property of '+Buf+'.');
           WriteGameLog('N','$Granted '+bases[CurBaseIdx].f0+' over to '+Buf);
           bases[CurBaseIdx].f32:=Buf;
           LogBulletin(#11,bases[CurBaseIdx].f0,Buf,player.f0);
           if not CombineSkills(bases[CurBaseIdx].f54,player2.f176) then bases[CurBaseIdx].f54:=0;
           PausePrompt;
          end
          else begin
           SendLn(AnsiColor(12)+ComplexName+' denies the ownership transferral because of '+Buf+'''s');
           SendLn('current total base holdings.');
           PausePrompt;
          end;
        end
        else ShowAlert('That name is not on the recruiting list.');
       end;
      end;
     end;
     2: begin
      if player.f0<>bases[CurBaseIdx].f32 then ShowAlert('Only the owner of the base may change the base name.')
      else begin
       SendCRLF;
       SendStr(AnsiColor(12)+'Do you want to change the name of this base?  י ');
       AskYesNo(Ch,'N');
       if Ch='Y' then begin
        Done:=false;
        repeat
         SendCRLF;
         SendLn(AnsiColor(9)+'                      [..................]');
         SendStr(AnsiColor(11)+'Name of your base?  י ');
         Buf:=UpStr(ReadLineCRLF);
         Buf:=TrimStr(Buf);
         if (length(Buf)>0) and not BaseNameInUse(Buf) then Done:=true;
        until Done or (GameOverFlag or not CommCarrier);
        if Done then begin
         bases[CurBaseIdx].f0:=Buf;
         SendCRLF;
         SendLn(AnsiColor(14)+'The base has now been renamed to '+bases[CurBaseIdx].f0+'.');
         WriteGameLog('N','Changed base name to '+bases[CurBaseIdx].f0);
         WriteGameLog('N','$Changed base name to '+bases[CurBaseIdx].f0);
         PausePrompt;
        end;
       end;
      end;
     end;
     3: begin
      if player.f0<>bases[CurBaseIdx].f32 then ShowAlert('Only the owner of the base may change the Base Access Code.')
      else begin
       SendCRLF;
       SendStr(AnsiColor(12)+'Do you want to change the Base Access Code?  י ');
       AskYesNo(Ch,'N');
       if Ch='Y' then begin
        Line:='';
        repeat
         SendCRLF;
         SendLn(AnsiColor(14)+'Enter a two character security code.  י ');
         ReadPassword(Line,2);
        until (length(Line)>0) or (not CommCarrier or GameOverFlag);
        if length(Line)>0 then begin
         bases[CurBaseIdx].f29:=Line;
         WriteGameLog('N','$Changed Base Access Code');
        end;
       end;
      end;
     end;
     4,6: begin
      if I=4 then Cost:=100-bases[CurBaseIdx].f24
      else Cost:=100-bases[CurBaseIdx].f27;
      if Cost=0 then begin
       SendCRLF;
       SendStr(AnsiColor(12));
       if I=4 then SendLn('The Base Shields are at their full potential.')
       else SendLn('The Base Structure is at its full potential.');
       PausePrompt;
      end
      else begin
       ClearScreen;
       if I=4 then Total:=player.f77 div 500
       else Total:=player.f77 div 750;
       if Total>100 then Total:=100;
       SendCRLF;
       SendStr(AnsiColor(3));
       if I=4 then SendLn('Each percentage increase in Shields costs 500 crystals.')
       else SendLn('Each percentage increase in Structure costs 750 crystals.');
       ShowCrystals;
       SendCRLF;
       if Total>Cost then Total:=Cost;
       SendLn(AnsiColor(11)+'Maximum points to increase :[ '+AnsiColor(15)+IntToStr(Cost));
       SendLn(AnsiColor(11)+'Increase you can afford    :[ '+AnsiColor(15)+IntToStr(Total));
       SendCRLF;
       SendStr(AnsiColor(9));
       if I=4 then Cost:=ReadNumber('How many Shield points to increase?  י ')
       else Cost:=ReadNumber('How many Structure points to increase?  י ');
       if Cost>0 then begin
        if I=4 then Total:=Cost*500
        else Total:=Cost*750;
        if player.f77-Total>=0 then begin
         dec(player.f77,Total);
         if I=4 then inc(bases[CurBaseIdx].f24,word(Cost))
         else inc(bases[CurBaseIdx].f27,word(Cost));
         if bases[CurBaseIdx].f24>100 then begin
          Total:=(bases[CurBaseIdx].f24-100)*500;
          inc(player.f77,Total);
          bases[CurBaseIdx].f24:=100;
         end;
         if bases[CurBaseIdx].f27>100 then begin
          Total:=(bases[CurBaseIdx].f27-100)*700;
          inc(player.f77,Total);
          bases[CurBaseIdx].f27:=100;
         end;
         SendCRLF;
         SendStr(AnsiColor(15));
         if I=4 then begin
          SendLn('Base Shields now raised to '+IntToStr(bases[CurBaseIdx].f24)+'%.');
          SendCRLF;
          if bases[CurBaseIdx].f24>60 then SendLn('Electro-Triterium Field Activated.')
          else SendLn('Triterium Field Activated.');
         end
         else SendLn('Base Structure now raised to '+IntToStr(bases[CurBaseIdx].f27)+'%.');
         PausePrompt;
         if I=4 then WriteGameLog('N','$'+player.f0+' increased shields by '+IntToStr(Cost)+'%')
         else WriteGameLog('N','$'+player.f0+' increased structure by '+IntToStr(Cost)+'%');
        end
        else ShowAlert('You don''t have that many water crystals.');
       end;
      end;
     end;
     5: begin
      ClearScreen;
      SendLn(AnsiColor(11)+'Current Defensive Gun  [: '+cannonnames[bases[CurBaseIdx].f26]);
      SendCRLF;
      SendLn(AnsiColor(9)+'Base Defensive Guns:           Crystals:');
      SendLn(AnsiColor(3)+'~~~~~~~~~~~~~~~~~~~            ~~~~~~~~');
      SendLn(AnsiColor(11)+'-[1]  -  Plasma Cannon           35,000');
      SendLn('-[2]  -  Spore Sprayer           50,000');
      SendLn('-[3]  -  Gamma-Radix Cannon      90,000');
      SendLn('-[4]  -  Zaxtron Accelerator    100,000');
      SendCRLF;
      SendLn(AnsiColor(15)+'You now have '+IntToStr(player.f77)+' crystals on hand.');
      SendCRLF;
      J:=ReadNumber(AnsiColor(9)+'Purchase which Defensive Gun?  י ');
      if (J>0) and (J<5) then begin
       case J of
        1: Amt:=35000;
        2: Amt:=50000;
        3: Amt:=90000;
        4: Amt:=100000;
       end;
       SendCRLF;
       if player.f77-Amt<0 then SendLn(AnsiColor(12)+'You don''t have enough crystals.')
       else begin
        SendStr(AnsiColor(11)+'...');
        Delay(2500);
        SendLn(cannonnames[J]+' now installed.');
        dec(player.f77,Amt);
        bases[CurBaseIdx].f26:=J;
        WriteGameLog('N','$'+player.f0+' installed a '+cannonnames[bases[CurBaseIdx].f26]+' defense');
       end;
       PausePrompt;
      end;
     end;
     7: begin
      if not bases[CurBaseIdx].f53 then begin
       SendCRLF;
       SendStr(AnsiColor(10));
       SendLn('A Telepod allows teleportation between bases.  Each teleportation costs');
       SendLn('1500 crystals to charge the Pod.  The intial construction cost is 25000');
       SendLn('crystals.');
       ShowCrystals;
       if player.f77-25000>=0 then begin
        SendCRLF;
        SendStr(AnsiColor(9)+'Purchase a Telepod system for this base?  י ');
        AskYesNo(Ch,'N');
        if Ch='Y' then begin
         SendCRLF;
         SendStr(AnsiColor(5)+'...');
         Delay(3000);
         SendLn(AnsiColor(13)+'Telepod constructed!');
         WriteGameLog('N','$'+player.f0+' constructed a Telepod for the base');
         dec(player.f77,25000);
         bases[CurBaseIdx].f53:=true;
         PausePrompt;
        end;
       end
       else ShowAlert('In this case, you do not have enough crystals.');
      end
      else ShowAlert('You already have a Telepod for this base.');
     end;
     8: begin
      if player.f0<>bases[CurBaseIdx].f32 then ShowAlert(
  'Only the owner of the base may claim/disclaim for a Squadron Base.')
      else if bases[CurBaseIdx].f54=0 then begin
       if player.f176>0 then begin
        if player.f176>10 then Total:=player.f176-10
        else Total:=player.f176;
        SendCRLF;
        SendStr(AnsiColor(14)+'Allow base access to members of Squadron #'+IntToStr(Total)+'?  י ');
        AskYesNo(Ch,'N');
        if Ch='Y' then begin
         bases[CurBaseIdx].f54:=lo(Total);
         SendCRLF;
         SendLn(AnsiColor(11)+'Base has now been claimed to Squadron #'+IntToStr(Total)+'.');
         WriteGameLog('N',bases[CurBaseIdx].f0+' claimed for Squadron #'+IntToStr(Total));
         WriteGameLog('N','$'+bases[CurBaseIdx].f0+' claimed for Squadron #'+IntToStr(Total));
         for Cost:=1 to TotalPlayers do begin
          seek(f_player,Cost);
          read(f_player,player2);
          if (length(player2.f0)>0) and ((player2.f0<>player.f0) and CombineSkills(player.f176,player2.f176)) then 
  LogBulletin(#6,bases[CurBaseIdx].f0,player2.f0,player.f0);
         end;
         PausePrompt;
        end;
       end;
      end
      else begin
       SendCRLF;
       SendStr(AnsiColor(14)+'Disclaim this base from Squadron #'+IntToStr(bases[CurBaseIdx].f54)+'?  י ');
       AskYesNo(Ch,'N');
       if Ch='Y' then begin
        bases[CurBaseIdx].f54:=0;
        SendCRLF;
        SendLn(AnsiColor(11)+'This Base has now been disclaimed from Squadron access.');
        WriteGameLog('N','$'+bases[CurBaseIdx].f0+'''s Squadron access was removed');
        for Cost:=1 to TotalPlayers do begin
         seek(f_player,Cost);
         read(f_player,player2);
         if (length(player2.f0)>0) and ((player2.f0<>player.f0) and CombineSkills(player.f176,player2.f176)) then 
  LogBulletin(#7,bases[CurBaseIdx].f0,player2.f0,player.f0);
        end;
        PausePrompt;
       end;
      end;
     end;
    end;
  end;
 until (I=0) or ((player.f117<>2) or (not CommCarrier or GameOverFlag));
end;
{ CheckBaseShields - Check base shields }
procedure CheckBaseShields;
begin
 if bases[CurBaseIdx].f24>0 then begin
  SendCRLF;
  SendLn(AnsiColor(14)+'An invisible wall of tremendous force pushes you away from the base.');
  Delay(player.f67);
 end;
end;
{ PromptBaseAccess - Prompt base access }
procedure PromptBaseAccess(var Flag:boolean);
var Line:Str20;                   { Current line of text }
begin
 Flag:=false;
 SendCRLF;
 SendLn(AnsiColor(15)+'A voice emits from a small speaker near the door:');
 Delay(player.f67);
 if CombineSkills(player.f176,bases[CurBaseIdx].f54) and (player.f176<>0) then begin
  SendCRLF;
  SendStr(AnsiColor(11));
  TypeSlow('Squadron #'+IntToStr(bases[CurBaseIdx].f54)+' member recognized and confirmed.');
  SendCRLF;
  PausePrompt;
  Flag:=true;
 end
 else begin
  if bases[CurBaseIdx].f26>=1 then begin
   SendCRLF;
   SendStr(AnsiColor(12));
   TypeSlow('Warning before attempting access:  ');
   Delay(300);
   TypeSlow('This base is protected by an');
   SendCRLF;
   TypeSlow('intruder protection system.');
   SendCRLF;
  end;
  SendCRLF;
  SendStr(AnsiColor(9));
  TypeSlow('Enter the Base Access Code.  י ');
  ReadPassword(Line,2);
  if length(Line)<=0 then exit;
  if Line=bases[CurBaseIdx].f29 then begin
   Delay(500);
   SendCRLF;
   SendStr(AnsiColor(10));
   TypeSlow('Code Accepted.');
   Delay(500);
   SendCRLF;
   Flag:=true;
  end
  else begin
   SendCRLF;
   Delay(600);
   if AnsiTermActive then SendTermCmd('$K');
   SendStr(AnsiColor(12));
   TypeSlow('"INTRUDER ALERT... INTRUDER ALERT!"');
   SendCRLF;
   LogBulletin(#5,bases[CurBaseIdx].f0,bases[CurBaseIdx].f32,'');
   CheckBaseShields;
   TriggerBaseAlarm;
   Flag:=false;
  end;
  PausePrompt;
 end;
end;
{ ShowBaseGreeting - Show base greeting }
procedure ShowBaseGreeting;
var Line:Str20;                   { Current line of text }
 Ch:char;                         { Input character or menu response }
begin
 Ch:='?';
 if bases[CurBaseIdx].f54>0 then begin
  if CombineSkills(player.f176,bases[CurBaseIdx].f54) then Ch:='!';
 end
 else Ch:='!';
 if Ch<>'!' then exit;
 SendCRLF;
 SendLn(AnsiColor(15)+'According to '+ComplexName+' records, the base owner has abandoned');
 SendLn('any rightful ownership of '+bases[CurBaseIdx].f0+'.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Do you wish to claim ownership of this base?  י ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 Line:='';
 repeat
  SendCRLF;
  SendStr(AnsiColor(14)+'Enter a two character security code.  י ');
  ReadPassword(Line,2);
 until (length(Line)>0) or (not CommCarrier or GameOverFlag);
 if length(Line)<=0 then exit;
 bases[CurBaseIdx].f29:=Line;
 bases[CurBaseIdx].f32:=player.f0;
 WriteGameLog('N','Claimed ownership of '+bases[CurBaseIdx].f0);
 WriteGameLog('N','$Claimed ownership of '+bases[CurBaseIdx].f0);
end;
{ CreateBaseBinFile - Create base bin file }
procedure CreateBaseBinFile(TextStr:Str80);
var I:byte;
begin
 assign(f_arm,DataPath+TextStr);
 rewrite(f_arm);
 r_arm.f0:='0';
 r_arm.f1:=0;
 r_arm.f5:=0;
 r_arm.f6:=0;
 r_arm.f7:=0;
 r_arm.f9:=0;
 r_arm.f11:=0;
 r_arm.f8:=2;
 for I:=1 to 100 do begin
  armptr[I+300]^:=r_arm;
  seek(f_arm,I);
  write(f_arm,r_arm);
 end;
 close(f_arm);
end;
{ LoadBaseStorage - Load base storage }
procedure LoadBaseStorage;
var I:integer;
 Line:string[12];                 { Current line of text }
 fill10:array[1..254] of byte;    { Preserve data segment spacing }
 fill10E:byte;                    { Preserve data segment spacing }
begin
 Line:='BASE'+IntToStr(CurBaseIdx)+'.OO';
 if Line=BaseBinFile then exit;
 BaseLogFile:='BASE'+IntToStr(CurBaseIdx)+'LG.OO';
 BaseBinFile:=Line;
 if FileExistsDisp(DataPath+BaseBinFile) then begin
  assign(f_arm,DataPath+BaseBinFile);
  reset(f_arm);
  for I:=1 to 100 do begin
   seek(f_arm,I);
   read(f_arm,armptr[I+300]^);
  end;
  close(f_arm);
  FindEmptyItemSlot;
 end
 else CreateBaseBinFile(BaseBinFile);
end;
{ SaveBaseStorage - Save base storage }
procedure SaveBaseStorage;
var I:integer;
begin
 assign(f_arm,DataPath+BaseBinFile);
 rewrite(f_arm);
 for I:=1 to 100 do begin
  seek(f_arm,I);
  write(f_arm,armptr[I+300]^);
 end;
 close(f_arm);
end;
{ CheckTelepodTarget - Check telepod target }
procedure CheckTelepodTarget(TmpStr:Str20; Num:byte; Idx:byte; Mode:byte; PosX:byte);
var Row:byte;                     { Row }
 I2:byte;
 I3:byte;
 { Count the telepods at the base. }
 procedure CountBaseTelepods(var Col:byte);
 begin
  inc(Col);
  case Col of
   1: SendStr(AnsiColor(Num));
   2: SendStr(AnsiColor(Idx));
   3: SendStr(AnsiColor(Mode));
   4: SendStr(AnsiColor(PosX));
  end;
 end;
begin
 I2:=0;
 for Row:=1 to 2 do begin
  CountBaseTelepods(I2);
  for I3:=1 to length(TmpStr) do begin
   SendStr(TmpStr[I3]);
   Delay(50);
  end;
  SendStr(AnsiLeft(1));
  CountBaseTelepods(I2);
  for I3:=length(TmpStr) downto 1 do begin
   SendStr(TmpStr[I3]);
   Delay(50);
   if I3=1 then SendStr(AnsiLeft(1))
   else SendStr(AnsiLeft(2));
  end;
 end;
end;
{ AnimateTeleport - Animate teleport }
procedure AnimateTeleport;
var I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 Line:Str20;                      { Current line of text }
begin
 Line:='TELEPORTING';
 I:=0;
 for K:=1 to 7 do begin
  repeat
   J:=RandByte(15);
   if K=1 then begin
    J:=12;
    I:=1;
   end;
  until I<>J;
  I:=J;
  SendStr(AnsiColor(J));
  for Idx:=1 to length(Line) do begin
   SendStr(Line[Idx]);
   Delay(15);
  end;
  SendStr(AnsiLeft(1));
  repeat
   J:=RandByte(15);
   if K=7 then begin
    J:=12;
    I:=1;
   end;
  until I<>J;
  I:=J;
  SendStr(AnsiColor(J));
  for Idx:=length(Line) downto 1 do begin
   SendStr(Line[Idx]);
   Delay(20);
   if Idx=1 then SendStr(AnsiLeft(1))
   else SendStr(AnsiLeft(2));
  end;
 end;
 SendStr(AnsiLeft(1));
end;
{ SelectTelepodDest - Select telepod dest }
procedure SelectTelepodDest;
var I:integer;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Num:integer;
 Code:integer;                    { Numeric result or status code }
 Line:Str20;                      { Current line of text }
 Tmp:integer;
 Slot:integer;                    { Slot }
 PosX:integer;                    { Position x }
 Found:boolean;                   { Indicates a matching entry }
begin
 K:=0;
 Found:=false;
 ClearScreen;
 SendLn(AnsiColor(13)+'Available Telepods:');
 SendLn(AnsiColor(5)+'~~~~~~~~~~~~~~~~~~'+AnsiColor(11));
 for I:=1 to TotalBases do begin
  if player.f176>0 then begin
   if player.f176>10 then J:=player.f176-10
   else J:=player.f176;
  end
  else J:=-1;
  if bases[I].f53 and ((bases[I].f0<>bases[CurBaseIdx].f0) and ((bases[I].f32=player.f0) or (bases[I].f54=J))) then 
  begin
   Found:=true;
   SendStr(PadStr('‏ '+bases[I].f0,false,40));
   SendLn('('+IntToStr(bases[I].f21)+','+IntToStr(bases[I].f22)+','+IntToStr(bases[I].f23)+')');
  end;
 end;
 if not Found then begin
  SendStr(AnsiColor(140));
  TypeSlow('No Telepods detected.');
  SendCRLF;
 end;
 Found:=false;
 SendCRLF;
 SendLn(AnsiColor(14)+'Teleportation cost is 1500 crystals.');
 ShowCrystals;
 if player.f77-1500<0 then ShowAlert('In this case, you don''t have enough crystals.')
 else begin
  SendCRLF;
  Idx:=ReadNumber(AnsiColor(5)+'Destination X-Coordinate.  י '+AnsiColor(15));
  if (Idx>0) and (Idx<26) then begin
   Num:=ReadNumber(AnsiColor(5)+'Destination Y-Coordinate.  י '+AnsiColor(15));
   if (Num>0) and (Num<31) then begin
    Code:=ReadNumber(AnsiColor(5)+'Destination Map Level.     י '+AnsiColor(15));
    if (Code>0) and (Code<6) then begin
     dec(player.f77,1500);
     Tmp:=CalcDistance(bases[CurBaseIdx].f21,bases[CurBaseIdx].f22,lo(Idx),lo(Num));
     if (Tmp<1) and (bases[CurBaseIdx].f23=Code) then Tmp:=32000;
     if (Tmp>13) or (abs(bases[CurBaseIdx].f23-Code)>1) then begin
      SendCRLF;
      SendStr(AnsiColor(12));
      TypeSlow('Teleportation to that distance could result in matter inversion or');
      SendCRLF;
      TypeSlow('molecular dispersement.  Teleportation deactivated.');
      SendCRLF;
      inc(player.f77,1500);
      PausePrompt;
     end
     else begin
      if Code=1 then Slot:=CalcDistance(lo(Idx),lo(Num),ComplexX,ComplexY)
      else Slot:=999;
      if Code=3 then PosX:=CalcDistance(lo(Idx),lo(Num),PrisonExitX,PrisonExitY)
      else PosX:=999;
      if (Slot<2) or (PosX<2) then begin
       SendCRLF;
       SendStr(AnsiColor(12));
       TypeSlow('Electrical interference emanating from near that location is');
       SendCRLF;
       TypeSlow('preventing telelock from occuring.  Teleportation deactivated.');
       SendCRLF;
       inc(player.f77,1500);
       PausePrompt;
      end
      else begin
       if AnsiEnabled then begin
        SendCRLF;
        Delay(300);
        SendStr(AnsiColor(5)+'[['+AnsiColor(142)+'ש'+AnsiColor(14));
        SendStr('תשתשתשתשתשתשתשת');
        SendStr(AnsiColor(142)+'ש'+AnsiColor(5)+']]');
        Delay(600);
        SendStr(AnsiLeft(18));
        if AnsiTermActive then SendTermCmd('$G');
        CheckTelepodTarget('DEMATERIALIZING',15,7,8,0);
        SendStr('  ');
        Delay(500);
        AnimateTeleport;
        Delay(500);
        if AnsiTermActive then SendTermCmd('$G');
        CheckTelepodTarget('MATERIALIZING',0,8,7,15);
        Delay(600);
       end
       else begin
        SendCRLF;
        SendStr('Teleporting');
        for I:=1 to 40 do begin
         SendStr('.');
         Delay(200);
        end;
       end;
       SendCRLF;
       I:=0;
       repeat
        inc(I);
        if (bases[I].f21=Idx) and ((bases[I].f22=Num) and (bases[I].f23=Code)) then K:=I;
       until (TotalBases=I) or (K>0);
       if K>0 then begin
        if (bases[K].f24=0) or ((bases[K].f32=player.f0) or ((bases[K].f54>0) and CombineSkills(player.f176,
  bases[K].f54))) then Found:=true
        else begin
         SendCRLF;
         SendStr(AnsiColor(2));
         SendLn('As you travel through the teleportation, a receiving Telepod prompts you');
         SendLn('for an Access Code.');
         SendCRLF;
         SendStr(AnsiColor(9));
         TypeSlow('Enter the Base Access Code.  י ');
         ReadPassword(Line,2);
         if length(Line)=0 then begin
          SendCRLF;
          SendLn(AnsiColor(12)+'Reversal of teleportation activated.');
          Found:=false;
         end
         else if Line=bases[K].f29 then begin
          SendCRLF;
          SendLn(AnsiColor(15)+'Access Code accepted.  Rematerialization activated.');
          Delay(600);
          Found:=true;
         end
         else begin
          J:=CurBaseIdx;
          CurBaseIdx:=lo(K);
          WriteGameLog('N','$Invalid Access Code entered for '+bases[K].f0+' by '+player.f0);
          CurBaseIdx:=lo(J);
          SendCRLF;
          SendLn(AnsiColor(12)+'Access Code invalid.  Reversal of teleportation activated.');
         end;
        end;
       end
       else begin
        SendCRLF;
        SendLn(AnsiColor(15)+'No Telepod frequency found at desired destination.');
        Delay(600);
        if RandByte(100)<=10 then begin
         if AnsiTermActive then SendTermCmd('$L');
         SendCRLF;
         SendStr(AnsiColor(14));
         TypeSlow('REVERSAL SYSTEM REINVOKED!');
         Delay(2000);
         SendCRLF;
         TypeSlow('REVERSAL SYSTEM DAMAGED!');
         Delay(2000);
         SendCRLF;
         SendStr(AnsiColor(142));
         TypeSlow('TELEPOD DESTROYED!!!!');
         Delay(2000);
         SendCRLF;
         bases[CurBaseIdx].f53:=false;
         WriteGameLog('N','$Telepod in '+bases[CurBaseIdx].f0+' damaged beyond repair by '+player.f0);
         SendCRLF;
         SendLn(AnsiColor(15)+'Although the Telepod has been damaged beyond repair during its emergency');
         SendLn('reversal, you are safely teleported back to your previous base location.');
         PausePrompt;
        end
        else begin
         SendCRLF;
         SendLn(AnsiColor(12)+'ABORTING TELEPORTATION AND SHUTTING DOWN REVERSAL SYSTEM.');
         Delay(1000);
         SendCRLF;
         SendStr(AnsiColor(13)+'You instantly materialize at coordinates ('+IntToStr(Idx)+','+IntToStr(Num)+','+
  IntToStr(Code)+'): ...');
         Delay(1500);
         WriteGameLog('N','$'+player.f0+' teleported to '+IntToStr(Idx)+','+IntToStr(Num)+','+IntToStr(Code));
         if player.f114<>Code then SaveMapData(WorldMapFile,lo(Code));
         SaveBaseStorage;
         if not IsPassableTile(lo(Idx),lo(Num)) then begin
          SendLn(AnsiColor(15)+'imbedded in ROCK!!');
          player.f122[1]:=-1;
          WriteGameLog('N','$'+player.f0+' teleported into impassable rock!');
          WriteGameLog('N',player.f0+' teleported into impassable rock!!');
          player.f115:=lo(Idx);
          player.f116:=lo(Num);
          player.f114:=lo(Code);
          player.f117:=1;
          PausePrompt;
         end
         else begin
          SendLn('on safe terrain.');
          player.f115:=lo(Idx);
          player.f116:=lo(Num);
          player.f114:=lo(Code);
          player.f117:=1;
          PausePrompt;
         end;
        end;
       end;
      end;
     end;
    end;
   end;
  end;
  if Found then begin
   SendCRLF;
   SendLn(AnsiColor(11)+'Successful teleportation to '+bases[K].f0+'.');
   WriteGameLog('N','$'+player.f0+' teleported to '+bases[K].f0+'.');
   if player.f114<>Code then SaveMapData(WorldMapFile,lo(Code));
   SaveBaseStorage;
   CurBaseIdx:=lo(K);
   LoadBaseStorage;
   player.f115:=lo(Idx);
   player.f116:=lo(Num);
   player.f114:=lo(Code);
   WriteGameLog('B','$~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~');
   WriteGameLog('L','$Base Entry Via Teleportation :'+player.f0);
   PausePrompt;
  end
  else if K>0 then begin
   SendCRLF;
   SendLn(AnsiColor(14)+'Unsuccessful Teleportation.');
   PausePrompt;
  end;
 end;
end;
{ ConstructNewBase - Construct new base }
procedure ConstructNewBase;
var I:byte;
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Done:boolean;                    { Loop termination flag }
begin
 SendCRLF;
 SendStr(AnsiColor(13)+'Constructing Base '+AnsiColor(5));
 for I:=1 to 15 do begin
  SendStr('.');
  Delay(1000);
 end;
 SendCRLF;
 I:=0;
 while I<=40 do begin
  inc(I);
  if (bases[I].f21=0) and (bases[I].f22=0) then begin
   CurBaseIdx:=I;
   I:=41;
  end;
 end;
 Done:=false;
 repeat
  SendCRLF;
  SendLn(AnsiColor(9)+'                      [...................]');
  SendStr(AnsiColor(11)+'Name of your base?  י ');
  Buf:=UpStr(ReadLineCRLF);
  Buf:=TrimStr(Buf);
  if (length(Buf)>0) and not BaseNameInUse(Buf) then Done:=true;
 until Done or (GameOverFlag or not CommCarrier);
 if Done then begin
  Line:='';
  repeat
   SendCRLF;
   SendStr(AnsiColor(14)+'Enter a two character security code.  י ');
   ReadPassword(Line,2);
  until (length(Line)>0) or (not CommCarrier or GameOverFlag);
  bases[CurBaseIdx].f0:=Buf;
  bases[CurBaseIdx].f29:=Line;
  bases[CurBaseIdx].f21:=player.f115;
  bases[CurBaseIdx].f22:=player.f116;
  bases[CurBaseIdx].f23:=player.f114;
  bases[CurBaseIdx].f24:=0;
  bases[CurBaseIdx].f26:=0;
  bases[CurBaseIdx].f27:=100;
  bases[CurBaseIdx].f32:=player.f0;
  bases[CurBaseIdx].f53:=false;
  bases[CurBaseIdx].f54:=0;
  BaseBinFile:='BASE'+IntToStr(CurBaseIdx)+'.OO';
  CreateBaseBinFile(BaseBinFile);
  BaseLogFile:='BASE'+IntToStr(CurBaseIdx)+'LG.OO';
  WriteGameLog('N','$Initial construction of '+bases[CurBaseIdx].f0+' complete!');
  WriteGameLog('N','Constructed '+bases[CurBaseIdx].f0);
  inc(TotalBases);
 end
 else inc(player.f77,100000);
end;
{ CountTotalBases - Count total bases }
function CountTotalBases:byte;
var I:byte;
 J:byte;
begin
 I:=0;
 for J:=1 to 40 do if length(bases[J].f0)>0 then I:=I+1;
 CountTotalBases:=I;
end;
end.
