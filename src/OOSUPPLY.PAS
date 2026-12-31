{ =========================================================================== }
{  OOSUPPLY.PAS                                                               }
{  Field equipment usage: medpacks, duroplast, scanner, mines                 }
{ =========================================================================== }
unit OOSUPPLY;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure UseGeigerCounter;
procedure HealFromMedPack;
function UseDuroplast:boolean;
procedure BlowUpGroundItems;
function BlastPrisonWall:boolean;
function BlastBaseWall:boolean;
function NearLockedDoor:boolean;
procedure BlastAfbDoor;
procedure DeployThumper(var Num:byte);
function DescendSinkhole:boolean;
procedure UseTransmitter;
procedure UseRopeClimb;
function UseKeyCard:boolean;
procedure DetonateDuroplast(var Num:byte);
function UseShipAccess:boolean;
procedure PlantLandmine;
function UseScannerField:boolean;
procedure UseAntiRadPill;
procedure PlantAlienDevice;
function UseSpecialTool:boolean;
implementation
uses OOBASE,OONEWS,OOMOVE,OOLIB,OODISP,OODATE,OOIO,OOCOMM;
{ UseGeigerCounter - Use geiger counter }
procedure UseGeigerCounter;
var Ch:char;                      { Input character or menu response }
begin
 SendCRLF;
 SendStr(AnsiColor(14));
 SendLn('In your pack of rations, you have a small flask which contains a mixture');
 SendLn('of water and organic vitamins.');
 SendCRLF;
 SendStr(AnsiColor(15)+'You are ');
 case GetRadiationStage of
  0: SendLn('not very hungry.');
  1: SendLn('a little hungry.');
  2: SendLn('hungry.');
  3: SendLn('extremely hungry!');
  4: SendLn('DYING of hunger!!');
 end;
 SendCRLF;
 SendStr(AnsiColor(9)+'Use your rations?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 if HungerThreshold*2<=player.f173 then dec(player.f173,HungerThreshold*2)
 else player.f173:=0;
 SendCRLF;
 SendLn(AnsiColor(6)+'You chug down the disgusting liquid-substance.');
 RemoveItemSlot(1);
 SendCRLF;
 SendStr(AnsiColor(15)+'Now, you are ');
 if (player.f173>=0) and (player.f173<HungerThreshold) then SendLn('not very hungry.')
 else if (player.f173>=HungerThreshold) and (HungerThreshold+45>player.f173) then SendLn('a little hungry.')
 else SendLn('hungry.');
 PausePrompt;
end;
{ HealFromMedPack - Heal from med pack }
procedure HealFromMedPack;
var Buf:string;
 Key:char;                        { Key }
 I:byte;
 Col:byte;                        { Col }
 Row:byte;                        { Row }
 I2:byte;
 { Apply a medical pack to the wounded player. }
 procedure UseMedPack(var Code:byte);
 var Tmp:byte;
 begin
  Code:=0;
  Tmp:=0;
  repeat
   inc(Tmp);
   if player.f161[Tmp]>0 then Code:=Tmp;
  until (MaxCarrySlots(player.f118[1])=Tmp) or (Code>0);
 end;
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   Col:=0;
   for Row:=1 to MaxCarrySlots(player.f118[1]) do inc(Col,player.f161[Row]);
   UseMedPack(I);
   if I>0 then begin
    ClearScreen;
    if AnsiTermActive then begin
     Buf:='v'+IntToStr(player.f122[1])+'_'+IntToStr(player.f124)+'_'+IntToStr(player.f161[I])+'_'+IntToStr(
  Col)+'_'+IntToStr(player.f130)+'_'+IntToStr(GetRadiationStage)+'_';
     if HasItemType(1) then Buf:=Buf+'1'
     else Buf:=Buf+'0';
     SendTermCmd(Buf);
    end
    else begin
     SendStr(AnsiColor(10)+'Hit Points   :[ ');
     SendLn(AnsiColor(15)+IntToStr(player.f122[1])+' ('+IntToStr(player.f124)+')');
     SendStr(AnsiColor(10)+'Applications :[ ');
     SendLn(AnsiColor(15)+IntToStr(player.f161[I])+' current, '+IntToStr(Col)+' total');
     SendStr(AnsiColor(10)+'Radiation    :[ ');
     SendLn(AnsiColor(15)+IntToStr(player.f130)+'%');
     SendCRLF;
     SendStr(AnsiColor(15)+'Also, you are ');
     case GetRadiationStage of
      0: SendLn('not very hungry.');
      1: SendLn('a little hungry.');
      2: SendLn('hungry.');
      3: SendLn('extremely hungry!');
      4: SendLn(AnsiColor(12)+'DYING '+AnsiColor(15)+'of hunger!!');
     end;
     SendCRLF;
     SendLn(AnsiColor(14)+'-[Q]  Quick Heal');
     SendLn('-[U]  Use an Application');
     if HasItemType(1) then SendLn('-[R]  Use Rations');
     SendLn('-[*]  Exit');
     SendCRLF;
     SendStr(AnsiColor(9)+'-<Medpacks>  é ');
    end;
    repeat
     Key:=upcase(GetKey);
    until (Key in [#13,'*','Q'..'R','U','Y']) or (GameOverFlag or not CommCarrier);
    if Key=#13 then Key:='*';
    if Key='Y' then Key:='U';
    case Key of
     'U': begin
      SendLn('Use Medpack');
      SendCRLF;
      SendLn(AnsiColor(13)+'You gulp down a few pills and some of the pain fades away.');
      dec(player.f161[I]);
      if player.f161[I]=0 then begin
       SendCRLF;
       SendLn(AnsiColor(12)+'You toss the empty medical kit over your shoulder.');
       player.f149[I]:=0;
      end;
      inc(player.f122[1],RandInt(14));
      if player.f122[1]>player.f124 then player.f122[1]:=player.f124;
      if player.f130>=3 then dec(player.f130,RandByte(3));
      PausePrompt;
     end;
     'Q': begin
      SendLn('Quick Heal');
      I2:=0;
      if player.f122[1]<player.f124 then begin
       repeat
        Col:=0;
        for Row:=1 to MaxCarrySlots(player.f118[1]) do inc(Col,player.f161[Row]);
        UseMedPack(I);
        if I>0 then begin
         dec(player.f161[I]);
         if player.f161[I]=0 then player.f149[I]:=0;
         inc(player.f122[1],RandInt(14));
         if player.f122[1]>player.f124 then player.f122[1]:=player.f124;
         if player.f130>=3 then dec(player.f130,RandByte(3));
         inc(I2);
        end;
       until (player.f122[1]=player.f124) or (Col=0);
       SendCRLF;
       if AnsiTermActive then SendTermCmd('$D');
       SendStr(AnsiColor(10)+'You quickly swallow '+AnsiColor(12)+IntToStr(I2)+AnsiColor(10)+' application');
       if I2>1 then SendStr('s');
       SendLn(', healing up to '+IntToStr(player.f122[1])+' hit points.');
       PausePrompt;
      end
      else ShowAlert('You are already fully healed.');
     end;
     'R': begin
      if HasItemType(1) then begin
       SendLn('Rations');
       SendCRLF;
       SendLn(AnsiColor(10)+'In your pack of rations, you have a small flask which contains a mixture');
       SendLn('of water and organic vitamins.  You shake up the contents and chug down');
       SendLn('the disgusting liquid-substance.');
       if HungerThreshold*2<=player.f173 then dec(player.f173,HungerThreshold*2)
       else player.f173:=0;
       RemoveItemSlot(1);
       PausePrompt;
      end;
     end;
    end;
   end;
  end;
 until (Col=0) or ((Key='*') or (GameOverFlag or not CommCarrier));
end;
{ DetonateDuroplast - Detonate duroplast }
procedure DetonateDuroplast(var Num:byte);
var I:byte;
 Line:Str80;                      { Current line of text }
 J:integer;
 K:integer;
begin
 SendCRLF;
 SendStr(AnsiColor(6)+'You spark up some matches and ignite the duroplast.  ');
 case Num of
  1: begin
   SendLn('You toss it in the middle');
   SendLn('of all the items and run like hell!');
  end;
  2: begin
   SendLn('You plant it against');
   SendLn('the Base door and run!');
  end;
  3: begin
   SendLn('You plant it against');
   SendLn('the Prison door and run!');
  end;
  4: begin
   SendLn('You quickly lodge it');
   SendLn('into the cell lock and dive into a corner of the cell.');
  end;
  5: begin
   SendLn('You set it up against');
   SendLn('the steel door and dodge around the corner of the hallway.');
  end;
 end;
 Delay(2000);
 SendCRLF;
 I:=RandByte(100);
 if I<10 then I:=10
 else I:=20;
 for K:=1 to I do begin
  SendStr('.');
  Delay(150);
 end;
 if RandWord(1000)<=50 then begin
  SendLn(AnsiColor(12)+'<SSSSSSssssssst>  Nothing!');
  Delay(1000);
  SendCRLF;
  SendLn(AnsiColor(15)+'"Huh, must have been a dud!"');
  Num:=11;
  PausePrompt;
 end
 else begin
  if AnsiTermActive then SendTermCmd('$2');
  SendStr(AnsiColor(12)+'<BOOOOOOM!>');
  Delay(1000);
  SendCRLF;
  if (I=10) and (Num<>4) then begin
   SendCRLF;
   SendLn(AnsiColor(2)+'The duroplast ignites before you have time to get out of reach of the');
   SendLn('explosion.  The force picks you up and throws you twenty feet through');
   SendLn('the air!');
   dec(player.f122[1],RandInt(10)+10);
   if player.f122[1]<1 then player.f122[1]:=1;
   PausePrompt;
  end;
  case Num of
   1: begin
    SendCRLF;
    SendLn(AnsiColor(2)+'The duroplast blows up the items, disintegrating them into a yellow dust.');
    for K:=1 to TotalItems do
     if (armptr[K]^.f5=player.f115) and ((armptr[K]^.f6=player.f116) and ((armptr[K]^.f7=player.f114) and (
  armptr[K]^.f8=player.f117))) then begin
      armptr[K]^.f0:='0';
      armptr[K]^.f1:=0;
      armptr[K]^.f5:=0;
      armptr[K]^.f6:=0;
      armptr[K]^.f7:=0;
      armptr[K]^.f8:=1;
      armptr[K]^.f9:=0;
      armptr[K]^.f11:=0;
     end;
    if player.f117=4 then begin
     SendCRLF;
     SendLn(AnsiColor(12)+'However, the explosion not only disposed of the items that were on the');
     SendLn('floor, a huge explosion hole now exists in the middle of the hallway!');
     map[player.f115][player.f116]^:=#7;
     LoadMapData(AfbMapFile,player.f114);
    end;
    PausePrompt;
   end;
   2: begin
    if bases[CurBaseIdx].f24>0 then begin
     J:=RandInt(12)+7;
     if bases[CurBaseIdx].f24<J then J:=bases[CurBaseIdx].f24;
     dec(bases[CurBaseIdx].f24,J);
     SendCRLF;
     SendLn(AnsiColor(12)+'Sparks fly everywhere as the duroplast explodes against the shields.');
     Delay(1000);
     SendCRLF;
     SendLn(AnsiColor(15)+'The duroplast does a total of '+IntToStr(J)+
  '% damage against the security system.');
     if bases[CurBaseIdx].f24=0 then begin
      SendCRLF;
      SendLn(AnsiColor(14)+'Security field has been breeched!  Structure now vulnerable.');
      LogBulletin(#1,bases[CurBaseIdx].f0,bases[CurBaseIdx].f32,player.f0);
      WriteGameLog('N','Breeched shields/security to '+bases[CurBaseIdx].f0+'!');
      WriteGameLog('B','$-- Breeched shields/security to the base!');
      bases[CurBaseIdx].f26:=0;
      Num:=99;
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(11)+'Base security now holds at '+IntToStr(bases[CurBaseIdx].f24)+'% intact.');
      LogBulletin(#3,bases[CurBaseIdx].f0,bases[CurBaseIdx].f32,player.f0);
     end;
     if bases[CurBaseIdx].f24>0 then TriggerBaseAlarm;
     PausePrompt;
    end
    else begin
     J:=RandInt(10)+7;
     dec(bases[CurBaseIdx].f27,J);
     if bases[CurBaseIdx].f27<0 then bases[CurBaseIdx].f27:=0;
     SendCRLF;
     SendStr(AnsiColor(15));
     SendLn('The duroplast explodes against the Base and does a total of '+IntToStr(J)+'% damage against');
     SendLn('its structure.');
     if bases[CurBaseIdx].f27=0 then begin
      SendCRLF;
      SendLn(AnsiColor(12)+'You have DESTROYED the entire base!  All storage items disintegrate!');
      WriteGameLog('N','Destroyed '+bases[CurBaseIdx].f0+'!!');
      LogBulletin(#2,bases[CurBaseIdx].f0,bases[CurBaseIdx].f32,player.f0);
      for K:=1 to 100 do begin
       seek(f_player,K);
       read(f_player,player2);
       if (player2.f115=player.f115) and ((player2.f116=player.f116) and ((player2.f114=player.f114) and (player2.f117=
  2))) then begin
        r26[K].f24:=1;
        dec(player2.f122[1],RandInt(15)+15);
        if player2.f122[1]<1 then player2.f122[1]:=1;
        player2.f117:=1;
        seek(f_player,K);
        write(f_player,player2);
        if player2.f0<>bases[CurBaseIdx].f32 then LogBulletin(#8,bases[CurBaseIdx].f0,player2.f0,player.f0);
       end;
      end;
      bases[CurBaseIdx].f0:='';
      bases[CurBaseIdx].f21:=0;
      bases[CurBaseIdx].f22:=0;
      bases[CurBaseIdx].f23:=0;
      bases[CurBaseIdx].f24:=0;
      bases[CurBaseIdx].f29:='';
      bases[CurBaseIdx].f32:='';
      bases[CurBaseIdx].f26:=0;
      bases[CurBaseIdx].f53:=false;
      bases[CurBaseIdx].f54:=0;
      Line:='BASE'+IntToStr(CurBaseIdx)+'.OO';
      if FileExistsDisp(DataPath+Line) then DeleteFileIfExists(DataPath+Line);
      Line:='BASE'+IntToStr(CurBaseIdx)+'LG.OO';
      if FileExistsDisp(DataPath+Line) then DeleteFileIfExists(DataPath+Line);
     end
     else begin
      SendCRLF;
      SendLn(AnsiColor(11)+'Base structure now holds at '+IntToStr(bases[CurBaseIdx].f27)+'% intact.');
      Num:=99;
     end;
     PausePrompt;
    end;
   end;
   3: begin
    SendCRLF;
    SendLn(AnsiColor(11)+'As you stand back up and brush yourself off, you gaze happily at the Prison');
    SendLn('door that dangles from a sizzling screw.  However, you imagine that the');
    SendLn('Prison won''t stay accessible for too long, as the Hydrites will surely');
    SendLn('regenerate their Rad-Hounds and replace the disintegrated door by night-');
    SendLn('fall.');
    r_r33.f24:=1;
    PausePrompt;
   end;
   4: begin
    SendCRLF;
    SendLn(AnsiColor(2)+'The duroplast explosion is more powerful than you expected.  Its force picks');
    SendLn('you up and throws you against hard ceiling, crashing you down onto your back!');
    dec(player.f122[1],RandInt(20)+5);
    if player.f122[1]<1 then player.f122[1]:=1;
    Delay(2000);
    SendCRLF;
    SendLn(AnsiColor(3)+'As you slowly stand up and brush yourself off, you gaze happily at the cell''s');
    SendLn('dangling gate.  An annoying alarm rings throughout the hallways of the Prison,');
    SendLn('warning the Hydrites of a possible escape.');
    SendCRLF;
    SendLn(AnsiColor(12)+'The infrared scanner will be inactive because of the narrow hallways.');
    LoadPrisoners;
    WriteGameLog('N','Used duroplast in Hydrite Prison to escape cell!');
    PausePrompt;
   end;
   5: begin
    SendCRLF;
    SendLn(AnsiColor(3)+'As you peer around the corner at the doorway, you notice the steel door');
    SendLn('still standing without a scratch.');
    PausePrompt;
   end;
  end;
  if Num<>99 then Num:=10;
 end;
 RemoveItemSlot(10);
 FindEmptyItemSlot;
 Delay(1000);
end;
{ BlowUpGroundItems - Blow up ground items }
procedure BlowUpGroundItems;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 I:=1;
 SendCRLF;
 SendStr(AnsiColor(9)+'Blow up these items?  é ');
 AskYesNo(Ch,'N');
 if Ch='Y' then DetonateDuroplast(I);
end;
{ BlastPrisonWall - Blast prison wall }
function BlastPrisonWall:boolean;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 I:=3;
 SendCRLF;
 SendLn(AnsiColor(10)+'Before you stands the gigantic Hydrite Prison.  Its size makes you stand');
 SendLn('in awe.  You can hear the snickering of the awaiting Hydrites from within.');
 SendCRLF;
 if r_r33.f24=0 then begin
  SendStr(AnsiColor(9)+'Use duroplast against the Prison?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then DetonateDuroplast(I);
  if I=10 then BlastPrisonWall:=true
  else BlastPrisonWall:=false;
 end
 else begin
  SendLn(AnsiColor(14)+'It appears that the Prison''s door has already been removed, from a');
  SendLn('violent explosion, yet the dark hole does not offer a warm welcoming.');
  PausePrompt;
  BlastPrisonWall:=false;
 end;
end;
{ BlastBaseWall - Blast base wall }
function BlastBaseWall:boolean;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 I:=4;
 SendCRLF;
 SendLn(AnsiColor(6)+'Overlooked by the Hydrites as a worthless item, you slip out the duroplast');
 SendLn('from your pack.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Use duroplast against the cell gate?  é ');
 AskYesNo(Ch,'N');
 if Ch='Y' then DetonateDuroplast(I);
 if I=10 then BlastBaseWall:=true
 else BlastBaseWall:=false;
end;
{ NearLockedDoor - Near locked door }
function NearLockedDoor:boolean;
begin
 if ((map[player.f115-1][player.f116-1]^=#16) or ((map[player.f115][player.f116-1]^=#16) or ((map[player.f115+
  1][player.f116-1]^=#16) or ((map[player.f115-1][player.f116]^=#16) or ((map[player.f115][player.f116]^=#16) or ((
  map[player.f115+1][player.f116]^=#16) or ((map[player.f115-1][player.f116+1]^=#16) or ((map[player.f115][player.f116+
  1]^=#16) or (map[player.f115+1][player.f116+1]^=#16))))))))) and (player.f117=4) then NearLockedDoor:=true
 else NearLockedDoor:=false;
end;
{ BlastAfbDoor - Blast AFB door }
procedure BlastAfbDoor;
var I:byte;
begin
 SendCRLF;
 SendLn(AnsiColor(13)+'Although the locked doors in the airforce base hallways are made of steel');
 SendLn('4 feet-thick, you are determined to get beyond this nearby door.');
 Delay(player.f67);
 I:=5;
 DetonateDuroplast(I);
end;
{ UseDuroplast - Use duroplast }
function UseDuroplast:boolean;
var I:byte;
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 SendCRLF;
 SendLn(AnsiColor(15)+'On the side of the small, black, hand-held device, a orange sticker reads:');
 SendCRLF;
 SendLn(AnsiColor(12)+'"Use only in case of emergency!"');
 SendCRLF;
 SendLn(AnsiColor(15)+'Of course, untranslatable scribbles of Hydrite language reap the beauty');
 SendLn('of the bright sticker.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Activate the Telegrasp?  é ');
 AskYesNo(Ch,'N');
 if Ch='Y' then begin
  if AnsiTermActive then SendTermCmd('$G');
  SendCRLF;
  SendLn(AnsiColor(10)+'You press the two side buttons of the machine and a small disc emits from');
  SendLn('the bottom.  It whips up and begins to circle around your head.  Your');
  SendLn('vision becomes clouded and blurry.');
  Delay(3000);
  SendCRLF;
  if player.f114=0 then SendLn(AnsiColor(2)+'The discs cease to spin about you and dematerialize into the air.')
  else begin
   SendLn(AnsiColor(2)+'The next thing you know, the Complex gate stares you right in the face.');
   if (player.f114=7) and (player.f117=3) then begin
    WriteGameLog('N','Telegrasped from the Hydrite Prison!');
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
   end
   else if player.f117=4 then begin
    assign(f_afbp,DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO');
    rewrite(f_afbp);
    close(f_afbp);
    erase(f_afbp);
   end;
   player.f115:=ComplexX;
   player.f116:=ComplexY-1;
   player.f114:=1;
   player.f117:=1;
   SaveMapData(WorldMapFile,1);
  end;
  RemoveItemSlot(13);
  Found:=true;
  PausePrompt;
 end;
 UseDuroplast:=Found;
end;
{ DeployThumper - Deploy Thumper }
procedure DeployThumper(var Num:byte);
var Done:boolean;                 { Loop termination flag }
 Ch:char;                         { Input character or menu response }
 I:byte;
begin
 if player.f117=1 then begin
  if IsAdjacent(ComplexX,ComplexY) and (player.f114=1) then begin
   SendCRLF;
   SendLn(AnsiColor(10)+'The service guard yells at you from the Barracks gate:');
   SendCRLF;
   Delay(1000);
   SendLn(AnsiColor(15)+'"Not so close to the Complex, buddy!  I could start some nasty rumors');
   SendLn(' of TREASON if you''re not careful where you put those Thumpers!"');
   PausePrompt;
  end
  else if not IsSafeTerrain(player.f115,player.f116) and ((map[player.f115][player.f116]^<>#8) and (
  map[player.f115][player.f116]^<>#14)) then begin
   SendCRLF;
   SendLn(AnsiColor(10)+'After surveying the area, you decide that this location is not suitable');
   SendLn('for planting a Thumper due to the unstable terrain.');
   PausePrompt;
  end
  else begin
   SendCRLF;
   SendStr(AnsiColor(9)+'Install a Thumper in this sector?  é ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    Done:=false;
    I:=0;
    repeat
     inc(I);
     if (wpns[I].f1=0) and ((wpns[I].f2=0) and (wpns[I].f3=0)) then begin
      wpns[I].f0:=1;
      wpns[I].f1:=player.f115;
      wpns[I].f2:=player.f116;
      wpns[I].f3:=player.f114;
      wpns[I].dmg[1]:=0;
      wpns[I].dmg[2]:=0;
      wpns[I].dmg[3]:=0;
      Done:=true;
     end;
    until Done or (I=30);
    if Done then begin
     SendCRLF;
     SendLn(AnsiColor(5)+'You take out the set of Thumpers and stake them into the ground about');
     SendLn('5 feet apart from each other.  You click on the red switches and the');
     SendLn('thumping begins.');
     if IsAdjacent(ThumperTargetX,ThumperTargetY) then begin
      SendCRLF;
      SendLn(AnsiColor(12)+'Within seconds, you see a huge tidal wave of bubbling slime flowing in your');
      SendLn('direction!  However, you don''t have time to move as Nukem slithers around');
      SendLn('your feet.');
      ThumperTargetX:=player.f115;
      ThumperTargetY:=player.f116;
      ThumperTargetZ:=player.f114;
      ReservedWord1:=0;
      ReservedWord2:=0;
      ReservedWord3:=0;
      PausePrompt;
      Num:=0;
     end
     else begin
      inc(TotalWeapons);
      PausePrompt;
     end;
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(5)+'You take out the set of Thumpers and stake them into the ground about');
     SendLn('5 feet apart from each other.  You click on the red switches and nothing');
     SendLn('happens.');
     PausePrompt;
    end;
    RemoveItemSlot(7);
   end;
  end;
 end
 else ShowAlert('You can not use Thumpers from inside a structure.');
end;
{ DescendSinkhole - Descend sinkhole }
function DescendSinkhole:boolean;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 DescendSinkhole:=false;
 if (map[player.f115][player.f116]^=#8) and ((player.f114<5) and (player.f117=1)) then begin
  SendCRLF;
  SendLn(AnsiColor(2)+'Black as death, a seemingly bottomless hole urges your curiosity.  A dark');
  SendLn('red mist flows down into its wide mouth, filling the gorge''s hunger.');
  SendCRLF;
  SendStr(AnsiColor(9)+'Do you wish to descend down the hole?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   SendCRLF;
   SendLn(AnsiColor(2)+'You secure the hemp rope around a pile of rubble and slip the other end');
   SendLn('down into the dark hole.');
   SendCRLF;
   SendStr(AnsiColor(6)+'Descending ');
   for I:=1 to 30 do begin
    SendStr('.');
    Delay(120);
   end;
   inc(player.f114);
   SaveMapData(WorldMapFile,player.f114);
   DescendSinkhole:=true;
  end;
 end
 else if (map[player.f115][player.f116]^=#14) and (player.f114>1) then begin
  SendCRLF;
  SendStr(AnsiColor(9)+'Do you wish to ascend up through the hole?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   SendCRLF;
   SendLn(AnsiColor(2)+'You whip your rope through the hole and it luckily catches onto something');
   SendLn('above.  You grasp the rope tightly and begin the long ascent.');
   SendCRLF;
   SendStr(AnsiColor(10)+'Ascending ');
   for I:=1 to 30 do begin
    SendStr('.');
    Delay(100);
   end;
   dec(player.f114);
   SaveMapData(WorldMapFile,player.f114);
   DescendSinkhole:=true;
  end;
 end
 else ShowAlert('There is no use for the Hemp Rope here.');
end;
{ UseTransmitter - Use transmitter }
procedure UseTransmitter;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   TermLineFlags[5]:=0;
   SendStr(AnsiColor(5));
   SendLn('As you once learned from the Hex-Talisman, communication is one of the');
   SendLn('basics of survival.  You pull out the heavy transmitter and switch it on.');
   SendCRLF;
   SendLnAbort(AnsiColor(14)+'-[F]  View Complex Log');
   SendLnAbort('-[P]  Post Complex Message');
   SendLnAbort('-[R]  Receive Complex Messages');
   SendLnAbort('');
   SendLnAbort('-[*]  Transmitter Off');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<Transmitter>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','F','P','R']) or (GameOverFlag or not CommCarrier);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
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
     PostNewMessage(player.f114,'P');
     close(f_msgf);
    end;
    'F': ShowFrontierNews;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ UseRopeClimb - Use rope climb }
procedure UseRopeClimb;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 SendCRLF;
 SendStr(AnsiColor(14));
 SendLn('You open up a small attache-case which reveals eight small hypodermic');
 SendLn('needles, enough to vaccinate you from all the diseases in the wastelands.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Use the VacPack?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 SendCRLF;
 SendStr(AnsiColor(10));
 SendLn('You carefully tap the top of each syringe, making sure no air bubbles');
 SendLn('remain.  Then one by one, you slowly inject the boiling liquids into');
 SendLn('your pulsating vein.');
 Delay(player.f67);
 SendCRLF;
 SendLn(AnsiColor(15)+'You are now fully vaccinated.');
 for I:=1 to 9 do player.f185[I]:=4;
 player.f131:=0;
 RemoveItemSlot(12);
 PausePrompt;
end;
{ UseKeyCard - Use key card }
function UseKeyCard:boolean;
var Found:boolean;                { Indicates a matching entry }
 I:byte;
 J:byte;
begin
 Found:=false;
 if (map[player.f115][player.f116]^=#9) and (player.f117<>3) then begin
  SaveMapData(AfbMapFile,player.f114);
  CalcHitChance(25,J,I);
  if J<>100 then begin
   SendCRLF;
   SendLn(AnsiColor(2)+'You carefully insert the code-key into a small slot on the right side');
   SendStr('of the tall door.  A green digital display of '+AnsiColor(138)+'"AFB"'+AnsiColor(2));
   SendLn(' flashes above the');
   SendLn('slot as the doorway slides open.  The doorway closes instantly as you');
   SendLn('step inside the airforce base.');
   assign(f_afbp,DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO');
   rewrite(f_afbp);
   r_afbp.f0:=player.f115;
   r_afbp.f1:=player.f116;
   r_afbp.f2:=player.f114;
   write(f_afbp,r_afbp);
   close(f_afbp);
   player.f115:=J;
   player.f116:=I;
   player.f117:=4;
   Found:=true;
   PausePrompt;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(12)+'After searching the parameter of the building, you are unable to find');
   SendLn('an entrance.');
   WriteGameLog('N','No entrance found to the AFB on map '+IntToStr(player.f114));
   SaveMapData(WorldMapFile,player.f114);
   PausePrompt;
  end;
 end
 else if map[player.f115][player.f116]^=#25 then begin
  SendCRLF;
  SendLn(AnsiColor(2)+'Similar to entering the airforce base, you slide the code key into the');
  SendLn('digital display slot.  The doorway quickly raises up, and you briskly');
  SendLn('step through the doorway into the wastelands.');
  assign(f_afbp,DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO');
  {$I-}reset(f_afbp){$I+};
  if ioresult<>0 then begin
   SendCRLF;
   SendLn('ERROR!: AFBP'+IntToStr(CurPlayerRec)+'.OO not found!  Resetting to Complex!');
   WriteGameLog('A','Error!  AFBP'+IntToStr(CurPlayerRec)+'.OO file not found!');
   player.f115:=ComplexX;
   player.f116:=ComplexY;
   player.f114:=1;
   PausePrompt;
  end
  else begin
   read(f_afbp,r_afbp);
   player.f115:=r_afbp.f0;
   player.f116:=r_afbp.f1;
   player.f114:=r_afbp.f2;
   close(f_afbp);
   erase(f_afbp);
  end;
  Found:=true;
  player.f117:=1;
  SaveMapData(WorldMapFile,player.f114);
  PausePrompt;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(3)+'The code key is a thin, plastic card with various punch holes located');
  SendLn('on one end.  On the opposite end, the card is covered with a rubber coating');
  SendLn('for an easy grip when inserting into a key slot.');
  PausePrompt;
 end;
 UseKeyCard:=Found;
end;
{ UseShipAccess - Use ship access }
function UseShipAccess:boolean;
var Found:boolean;                { Indicates a matching entry }
 Ch:char;                         { Input character or menu response }
 I:byte;
begin
 Found:=false;
 if (map[player.f115][player.f116]^='''') and (player.f117=4) then begin
  if AnsiTermActive then SendTermCmd('$I');
  SendCRLF;
  SendLn(AnsiColor(3)+'You fiddle with a sequence of numbers that are sketched on the back of the');
  SendLn('wave-controller.  A high pitch emits from the trapdoor sensor on the floor and');
  SendLn('the door folds underneath itself, revealing a stairwell that leads down.');
  SendCRLF;
  SendStr(AnsiColor(9)+'Do you wish to descend down the stairs?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   SendCRLF;
   SendStr(AnsiColor(3)+'You carefully make your way down the narrow stairwell');
   for I:=1 to 20 do begin
    SendStr('.');
    Delay(220);
   end;
   SendCRLF;
   Found:=true;
  end;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(3)+'You fiddle with a sequence of numbers that are sketched on the back of the');
  SendLn('wave-controller, but nothing seems to happen.');
  PausePrompt;
 end;
 UseShipAccess:=Found;
end;
{ PlantLandmine - Plant landmine }
procedure PlantLandmine;
var Done:boolean;                 { Loop termination flag }
 Ch:char;                         { Input character or menu response }
 I:byte;
begin
 if player.f117=1 then begin
  if IsAdjacent(ComplexX,ComplexY) and (player.f114=1) then begin
   SendCRLF;
   SendLn(AnsiColor(10)+'The service guard yells at you from the Barracks gate:');
   SendCRLF;
   Delay(1000);
   SendStr(AnsiColor(15));
   SendLn('"Not so close to the Complex, buddy!  I could start some nasty rumors');
   SendLn(' of TREASON if you''re not careful where you put those Landmines!"');
   PausePrompt;
  end
  else begin
   SendCRLF;
   SendStr(AnsiColor(9)+'Install a landmine in this sector?  é ');
   AskYesNo(Ch,'N');
   if Ch='Y' then begin
    Done:=false;
    I:=0;
    repeat
     inc(I);
     if (wpns[I].f1=0) and ((wpns[I].f2=0) and (wpns[I].f3=0)) then begin
      wpns[I].f0:=2;
      wpns[I].f1:=player.f115;
      wpns[I].f2:=player.f116;
      wpns[I].f3:=player.f114;
      SyncSystemClock;
      wpns[I].dmg[1]:=CurJulianDay;
      wpns[I].dmg[2]:=today.hour;
      wpns[I].dmg[3]:=today.min;
      Done:=true;
     end;
    until Done or (I=30);
    if Done then begin
     SendCRLF;
     SendLn(AnsiColor(6)+'Weighing more than 50 pounds, you set the time-activated landmine into a');
     SendLn('a small hole in the ground.  You press the two side buttons of the mine');
     SendLn('and wipe the dust from the digital timer display.'+AnsiColor(14));
     Delay(2000);
     SendCRLF;
     TypeSlow('"59...58...57..."');
     Delay(2000);
     SendCRLF;
     SendCRLF;
     SendLn(AnsiColor(6)+'The landmine will activate itself and become dangerously armed in one');
     SendLn('minute.  You nervously sling your pack over your shoulder, hoping to clear');
     SendLn('the area before the mine becomes active.');
     inc(TotalWeapons);
     PausePrompt;
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(6)+'Weighing more than 50 pounds, you set the time-activated landmine into a');
     SendLn('a small hole in the ground.  You press the two side buttons of the mine and');
     SendLn('wipe the dust from the digital timer display.'+AnsiColor(14));
     Delay(1000);
     SendCRLF;
     TypeSlow('"59...58...1...0"');
     Delay(1000);
     SendCRLF;
     SendCRLF;
     SendLn(AnsiColor(6)+'Apparently coroded from radiation, the landmine''s counter malfunctions and');
     SendLn('activates its internal explosives!!  The metal from the mine''s cover shield');
     SendLn('speed into you like ZZETS, causing extreme pain as you fly backwards through');
     SendLn('the air!!');
     dec(player.f122[1],RandInt(40)+30);
     if player.f122[1]<1 then begin
      SyncSystemClock;
      player.f216:=CurJulianDay;
      player.f122[1]:=-1;
      WriteGameLog('N','DIED from installing a landmine!');
     end;
     PausePrompt;
    end;
    RemoveItemSlot(31);
   end;
  end;
 end
 else ShowAlert('You can not use landmines from inside a structure.');
end;
{ UseScannerField - Use scanner field }
function UseScannerField:boolean;
var I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 Num:byte;
 Slot:byte;                       { Slot }
 Line:Str20;                      { Current line of text }
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 SendCRLF;
 SendLn(AnsiColor(10)+'Engraved into the side of the small hand-held device is "QueTZax", a');
 SendLn('Hydrite word for "Zimmer."  This coordinate telegrasp explains how the');
 SendLn('Hydrites are able to transport over the wastelands rapidly and efficiently');
 SendLn('when sweeping for items and searching for HX Bases.');
 SendCRLF;
 SendStr(AnsiColor(9)+'Activate the Zimmer?  é ');
 AskYesNo(Ch,'N');
 if Ch='Y' then
  if player.f117=0 then begin
   SendCRLF;
   SendLn(AnsiColor(10)+'You press the two side buttons of the apparatus and a small disc emits from');
   SendLn('the bottom.  However, nothing seems to happen as the hum from from the');
   SendLn('Zimmer shuts off.');
   PausePrompt;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(10)+'You press the two side buttons of the apparatus and a small disc emits from');
   SendLn('the bottom.  It whips up and begins to circle around your head.'+AnsiColor(13));
   SendCRLF;
   TypeSlow('QueTZax X-Coordinate.  é ');
   K:=ReadNumber(AnsiColor(15));
   if (K>0) and (K<26) then begin
    SendStr(AnsiColor(13));
    TypeSlow('QueTZax Y-Coordinate.  é ');
    Idx:=ReadNumber(AnsiColor(15));
    if (Idx>0) and (Idx<31) then begin
     SendStr(AnsiColor(13));
     TypeSlow('QueTZax Map Level.     é ');
     Num:=ReadNumber(AnsiColor(15));
     if (Num>0) and (Num<6) then begin
      Delay(1000);
      if Num=1 then I:=CalcDistance(K,Idx,ComplexX,ComplexY)
      else I:=255;
      if Num=3 then J:=CalcDistance(K,Idx,PrisonExitX,PrisonExitY)
      else J:=255;
      if (I<2) or (J<2) then begin
       SendCRLF;
       SendStr(AnsiColor(12));
       TypeSlow('Electrical interference emanating from near that location is');
       SendCRLF;
       TypeSlow('preventing telelock from occuring.  Teleportation deactivated.');
       SendCRLF;
       PausePrompt;
      end
      else begin
       SendCRLF;
       if player.f117=3 then begin
        if player.f114=7 then WriteGameLog('N','Zimmered from the Hydrite Prison!');
        assign(f_r24,DataPath+prisonfn);
        reset(f_r24);
        Slot:=0;
        repeat
         inc(Slot);
         seek(f_r24,Slot);
         read(f_r24,r_r24);
         if r_r24.f0=player.f0 then begin
          r_r24.f0:='';
          r_r24.f22:=0;
          seek(f_r24,Slot);
          write(f_r24,r_r24);
          Slot:=9;
         end;
        until Slot=9;
        close(f_r24);
       end
       else if player.f117=4 then begin
        assign(f_afbp,DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO');
        rewrite(f_afbp);
        close(f_afbp);
        erase(f_afbp);
       end;
       Line:='TELEPORTING';
       Delay(500);
       if AnsiTermActive then SendTermCmd('$G');
       for Slot:=1 to 11 do begin
        TypeSlow(Line[Slot]);
        Delay(10);
       end;
       Delay(150);
       for Slot:=1 to 60 do begin
        SendStr(AnsiColor(16)+'.');
        Delay(100);
       end;
       SendCRLF;
       SendCRLF;
       SendStr(AnsiColor(2)+'You instantly materialize at coordinates ('+IntToStr(K)+','+IntToStr(Idx)+','+
  IntToStr(Num)+'): ...');
       player.f115:=K;
       player.f116:=Idx;
       player.f114:=Num;
       player.f117:=1;
       SaveMapData(WorldMapFile,player.f114);
       Delay(1500);
       if not IsPassableTile(player.f115,player.f116) then begin
        SendLn(AnsiColor(15)+'imbedded in ROCK!!');
        player.f122[1]:=-1;
        WriteGameLog('N',player.f0+' teleported into impassable rock!!');
       end
       else SendLn(AnsiColor(10)+'on safe terrain.'+AnsiColor(2));
       RemoveItemSlot(32);
       Found:=true;
       PausePrompt;
      end;
     end;
    end;
   end;
  end;
 UseScannerField:=Found;
end;
{ UseAntiRadPill - Use anti radiation pill }
procedure UseAntiRadPill;
var Ch:char;                      { Input character or menu response }
 I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 SendCRLF;
 SendLn(AnsiColor(14)+'Various devices of futuristic tools are found in the metal techkit case.');
 SendLn('Attentively, you spot a torn yellow piece of paper at the bottom of the');
 SendLn('case.  After removing all of the tools, you pick up the paper and read it:');
 SendCRLF;
 if HasItemType(8) then SendLn(AnsiColor(15)+'"Homing/Transmitter Device assembly, after Zimmer collection."')
 else SendLn(AnsiColor(7)+'"Hixlon/Oflsfeefer Dezine ockla, zin QueTZax illshloo."');
 PausePrompt;
 ClearScreen;
 SendLn(AnsiColor(11)+'You plumage through your backpack, searching for any items that may be');
 SendLn('useful with the techkit: ');
 SendCRLF;
 for I:=1 to MaxCarrySlots(player.f118[1]) do begin
  SendStr(AnsiColor(13)+IntToStr(I)+') '+AnsiColor(5)+itemnames[player.f149[I]]);
  if (player.f149[I]>=18) and (player.f149[I]<=21) then begin
   Found:=true;
   SendLn(AnsiColor(140)+'*');
  end
  else SendCRLF;
 end;
 if Found then begin
  SendCRLF;
  SendStr(AnsiColor(9)+'Use the techkit to assemble the above items?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   Delay(3000);
   if HasItemType(18) and (HasItemType(19) and (HasItemType(20) and HasItemType(21))) then begin
    SendCRLF;
    SendLn(AnsiColor(15)+'After soldering the rusted wire at its connection vertices, you press the');
    SendLn('activation button.  Quickly, the alien device begins to vibrate in small');
    SendLn('frequencies.  You deactivate the homing device and place it into your pack.');
    RemoveItemSlot(18);
    RemoveItemSlot(19);
    RemoveItemSlot(20);
    RemoveItemSlot(21);
    I:=0;
    repeat
     inc(I);
     if player.f149[I]=0 then begin
      player.f149[I]:=23;
      I:=MaxCarrySlots(player.f118[1]);
     end;
    until MaxCarrySlots(player.f118[1])=I;
    PausePrompt;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(7)+'Apparently, a piece of equipment is missing in order to build a new device.');
    PausePrompt;
   end;
  end;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(7)+'Unfortunately, nothing in your pack seems workable.');
  PausePrompt;
 end;
end;
{ PlantAlienDevice - Plant alien device }
procedure PlantAlienDevice;
var I:byte;
 J:byte;
begin
 ClearScreen;
 SendLn(AnsiColor(14)+'You securely lodge the alien device against the ground and activate its');
 SendLn('homing transmitter.  The timer screen begins to blink a bright yellow every');
 SendStr('second, ');
 if HasItemType(8) then begin
  SendLn('and then prompts you for a destination coordinate of the transport');
  SendLn('spacecraft:'+AnsiColor(6));
 end
 else SendLn('and then prints out a line of undesirable Hydrite language.'+AnsiColor(6));
 SendCRLF;
 if HasItemType(8) then TypeSlow('Target X-Coordinate.  é ')
 else TypeSlow('Pollsf N-Quezakis.  é ');
 I:=ReadNumber(AnsiColor(15));
 if I<=1 then exit;
 if I>=25 then exit;
 SendStr(AnsiColor(6));
 if HasItemType(8) then TypeSlow('Target Y-Coordinate.  é ')
 else TypeSlow('Pollsf M-Quezakis.  é ');
 J:=ReadNumber(AnsiColor(15));
 if J<=1 then exit;
 if J>=30 then exit;
 if AnsiTermActive then SendTermCmd('$Q');
 if HasItemType(8) then begin
  SendCRLF;
  SendLn(AnsiColor(14)+'A high piercing pitch emits from the alien device as the transmitter timer');
  SendLn('begins its estimation of arrival for the Hydrite transport ship.'+AnsiColor(6));
  Delay(3000);
  SendCRLF;
  TypeSlow('"T minus 11 minutes..."');
  SendCRLF;
  PausePrompt;
 end
 else begin
  SendCRLF;
  SendStr(AnsiColor(6));
  TypeSlow('"á minsf 11 minkilsf..."');
  SendCRLF;
  PausePrompt;
 end;
 r_r33.f13:=I;
 r_r33.f14:=J;
 SyncSystemClock;
 r_r33.f15:=CurJulianDay;
 r_r33.f17:=today.hour;
 r_r33.f19:=today.min;
end;
{ UseSpecialTool - Use special tool }
function UseSpecialTool:boolean;
var Found:boolean;                { Indicates a matching entry }
 Ch:char;                         { Input character or menu response }
 I:byte;
begin
 Found:=false;
 if (player.f132[1]=17) or (player.f138[1]=17) then
  if player.f117=1 then begin
   ClearScreen;
   SendLn(AnsiColor(14)+'Although a bit corroded, your shovel could be put to limited use by');
   SendLn('attempting to dig through the ground.  With the lack of holes down on');
   SendLn('this map level, it''s possible to dig a temporary shaft leading down');
   SendLn('to the next level.');
   if not IsSafeTerrain(player.f115,player.f116) then ShowAlert(
  'However, the lack of solidity on this terrain would certainly be hazardous.')
   else if player.f114=5 then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'Unless you are molten-resistant, there would be no point in digging');
    SendLn('beneath map level 5.');
    PausePrompt;
   end
   else begin
    SendCRLF;
    SendStr(AnsiColor(15)+'Attempt to dig a passage downward to the next level?  é ');
    AskYesNo(Ch,'N');
    if Ch='Y' then begin
     SendCRLF;
     SendLn(AnsiColor(14)+'As you spot the tail of a Tunnel Worm quickly burrowing by, you realize');
     SendLn('that this won''t be an easy task.  You tighten the straps on your pack');
     SendLn('and wedge the rickety shovel into the coarse ground.'+AnsiColor(2));
     SendCRLF;
     Delay(2000);
     Ch:='*';
     I:=0;
     repeat
      inc(I);
      SendStr('.');
      Delay(300);
      if RandByte(30)>=player.f118[1] then Ch:='!';
      if I=60 then begin
       SaveMapData(WorldMapFile,player.f114+1);
       if map[player.f115][player.f116]^=#1 then begin
        SaveMapData(WorldMapFile,player.f114);
        Ch:='!';
       end;
      end;
      if Ch='!' then begin
       SendLn(AnsiColor(4)+'<CRACK!>');
       Delay(1000);
       I:=60;
       ShowAlert(AnsiColor(12)+'The shovel splinters in your hands and breaks from striking a hard rock!');
      end;
     until (I=60) or (not CommCarrier or GameOverFlag);
     if Ch='*' then begin
      Found:=true;
      SendLn(AnsiColor(15)+'<WHEW!>');
      Delay(1000);
      inc(player.f114);
      SendCRLF;
      SendLn(AnsiColor(10)+'The shovel splinters in your hands and breaks from striking a hard rock.');
      SendLn('From the last dig, a crack of light seeps through a tiny split in the');
      SendLn('bottom of the dark hole.  With a swift kick, you plunge through the crack');
      SendLn('and drop abruptly down to the next level.');
      PausePrompt;
     end;
     if player.f132[1]=17 then player.f132[1]:=0
     else player.f138[1]:=0;
    end;
   end;
  end
  else ShowAlert('The shovel may only be used on the wastelands and not in buildings.');
 UseSpecialTool:=Found;
end;
end.
