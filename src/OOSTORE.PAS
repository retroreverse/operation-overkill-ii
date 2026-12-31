{ =========================================================================== }
{  OOSTORE.PAS                                                                }
{  Weapons Research Room, Bio-Tech Lab, and Genetics Lab                      }
{ =========================================================================== }
unit OOSTORE;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
const
 itemcost:array[0..45] of longint=(0,5,5,175,5,1500,1450,5,2500,800,1400,2000,12500,32500,9000,9000,9000,20250,5,5,5,5,
  5,95000,45500,5,5,150,5,5,12750,7500,8600,155,75,85,250,350,95,825,500,175,2525,70,265,1200);
 handcost:array[0..26] of longint=(0,400,3000,5000,9000,15500,27000,45000,3500,7000,9700,14000,21500,29000,48000,75000,
  300,350,1000,2500,4000,6000,12000,13500,17000,20000,35000);
 armourcost:array[0..12] of longint=(0,4500,14000,29000,42500,84000,4700,16000,25000,34000,44000,63000,97000); { Armourcost }
 suitcost:array[0..3] of longint=(0,4500,13500,48000); { Suitcost }
 WrrSuitSellPrice:array[0..3] of longint=(0,3250,9800,35000); { Wrr suit sell price }
 WrrAmmoCost:array[0..10] of longint=(0,400,850,1525,2800,3100,5800,9000,16500,95000,180000); { Wrr ammo cost }
procedure EnterUndergroundLab;
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
procedure BuyWrrEquipment; forward;
procedure SellWrrEquipment; forward;
procedure WrrEquipmentMenu; forward;
procedure BuyWrrWeapons; forward;
procedure SellWrrWeapons; forward;
procedure WrrWeaponsMenu; forward;
procedure BuyWrrArmor; forward;
procedure SellWrrArmor; forward;
procedure WrrArmorMenu; forward;
procedure BuyWrrSuits; forward;
procedure SellWrrSuits; forward;
procedure WrrSuitsMenu; forward;
procedure WrrAmmoMenu; forward;
procedure WeaponsResearchMenu; forward;
procedure VisitBioTechLab; forward;
procedure VisitGeneticsLab; forward;
{ BuyWrrEquipment - Buy WRR equipment }
procedure BuyWrrEquipment;
var I:byte;
 Amt:longint;                     { Amount under consideration }
 Ch:char;                         { Input character or menu response }
 J:byte;
 fill8:byte;                      { Preserve data segment spacing }
 Done:boolean;                    { Loop termination flag }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(9)+'Equipment               Crystals');
   SendLnAbort(AnsiColor(3)+'~~~~~~~~~               ~~~~~~~~'+AnsiColor(11));
   SendLnAbort('1)  Rations                  550');
   SendLnAbort('2)  Summoner                2500');
   SendLnAbort('3)  Medpack                 5000');
   SendLnAbort('4)  Galacticom              3750');
   SendLnAbort('5)  Gasmask                 1000');
   SendLnAbort('6)  Duroplast               1500');
   SendLnAbort('7)  Aerial Scan             2200');
   SendLnAbort('8)  Vacpack                24000');
   SendLnAbort('9)  Telegrasp              42500');
   SendLnAbort('10) Techkit                25000');
   SendLnAbort('11) Trikorder              65000');
   SendLnAbort('12) Lazer Key              18000');
   SendLnAbort('13) Landmine                9000');
   SendLnAbort('14) Zimmer                 51000');
   SendLnAbort('');
   ShowEquipment(player,1,false);
   ShowCrystals;
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'Buy which equipment?  é ');
   if (I>0) and (I<15) then begin
    case I of
     1: begin
      Amt:=550;
      I:=1;
     end;
     2: begin
      Amt:=2500;
      I:=5;
     end;
     3: begin
      Amt:=5000;
      I:=6;
     end;
     4: begin
      Amt:=3750;
      I:=8;
     end;
     5: begin
      Amt:=1000;
      I:=9;
     end;
     6: begin
      Amt:=1500;
      I:=10;
     end;
     7: begin
      Amt:=2200;
      I:=11;
     end;
     8: begin
      Amt:=24000;
      I:=12;
     end;
     9: begin
      Amt:=42500;
      I:=13;
     end;
     10: begin
      Amt:=25000;
      I:=17;
     end;
     11: begin
      Amt:=65000;
      I:=24;
     end;
     12: begin
      Amt:=18000;
      I:=30;
     end;
     13: begin
      Amt:=9000;
      I:=31;
     end;
     14: begin
      Amt:=51000;
      I:=32;
     end;
    end;
    if player.f77-Amt<0 then ShowAlert('You don''t have that many crystals.')
    else begin
     SendCRLF;
     SendStr(AnsiColor(13)+'Purchase the '+AnsiColor(15)+itemnames[I]+AnsiColor(13)+' for ');
     SendStr(AnsiColor(15)+IntToStr(Amt)+AnsiColor(13)+' crystals?  é ');
     AskYesNo(Ch,'Y');
     if Ch='Y' then begin
      Done:=true;
      J:=1;
      repeat
       if player.f149[J]=0 then begin
        player.f149[J]:=I;
        if I=6 then player.f161[J]:=8;
        Done:=false;
        dec(player.f77,Amt);
        Delay(500);
       end;
       inc(J);
      until not Done or (J=MaxCarrySlots(player.f118[1])+1);
      if Done then ShowAlert('Your pack is full of equipment.');
     end;
    end;
   end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ SellWrrEquipment - Sell WRR equipment }
procedure SellWrrEquipment;
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
 SlotList:Tarray_1_20_of_byte;    { Slot list }
 Line:Str80;                      { Current line of text }
begin
 I:=0;
 for J:=1 to 20 do SlotList[J]:=0;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   TermLineFlags[5]:=0;
   CheckTimeLeft;
   if not GameOverFlag then begin
    if SlotList[1]=0 then begin
     Found:=false;
     ClearScreen;
     SendLn(AnsiColor(9)+'Equipment           Crystals');
     SendLn(AnsiColor(3)+'~~~~~~~~~           ~~~~~~~~');
     for J:=1 to MaxCarrySlots(player.f118[1]) do begin
      if player.f149[J]>0 then SendStr(AnsiColor(11))
      else SendStr(AnsiColor(3));
      if player.f149[J]=6 then begin
       SendStr(PadStr(IntToStr(J)+') '+itemnames[player.f149[J]]+' ('+IntToStr(player.f161[J])+')',false,
  22));
       SendLn(IntToStr(player.f161[J]*150));
      end
      else begin
       SendStr(PadStr(IntToStr(J)+') '+itemnames[player.f149[J]],false,22));
       SendLn(IntToStr(itemcost[player.f149[J]]));
      end;
     end;
     SendCRLF;
     SendStr(AnsiColor(9)+'Sell which equipment?  é ');
     Line:=ReadLineCRLF;
     if length(Line)>0 then ParseNumList(Line,SlotList);
    end;
    I:=SlotList[1];
    if (I>0) and (MaxCarrySlots(player.f118[1])>=I) then begin
     if player.f149[I]>0 then begin
      Found:=true;
      if player.f149[I]=6 then begin
       inc(player.f77,player.f161[I]*500);
       player.f161[I]:=0;
      end
      else inc(player.f77,itemcost[player.f149[I]]);
      player.f149[I]:=0;
     end;
     if Found and (SlotList[2]=0) then begin
      SendCRLF;
      SendLn(AnsiColor(15)+'Sold!  '+AnsiColor(10)+'You now have '+AnsiColor(15)+IntToStr(player.f77)+
  AnsiColor(10)+' water crystals.');
      PausePrompt;
     end;
    end
    else Found:=true;
    for J:=1 to 19 do SlotList[J]:=SlotList[J+1];
    SlotList[20]:=0;
   end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ WrrEquipmentMenu - WRR equipment menu }
procedure WrrEquipmentMenu;
var Ch:char;                      { Input character or menu response }
 I:byte;
 J:byte;
begin
 I:=MaxCarrySlots(player.f118[1]);
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(2)+'ÖÄ'+AnsiColor(10)+'WRR Equipment'+AnsiColor(2)+'Ä·');
   SendLnAbort('ÓÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½');
   SendStrAbort(' ÃÄ');
   if I<12 then begin
    for J:=1 to I shr 1 do
     if player.f149[J]=6 then SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+' ('+IntToStr(player.f161[J])+
  ')'+AnsiColor(7)+'/')
     else SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+AnsiColor(7)+'/');
    SendCRLF;
    SendStrAbort(AnsiColor(2)+' ÃÄ');
    for J:=I shr 1+1 to I do
     if player.f149[J]=6 then SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+' ('+IntToStr(player.f161[J])+
  ')'+AnsiColor(7)+'/')
     else SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+AnsiColor(7)+'/');
    SendCRLF;
   end
   else begin
    for J:=1 to I div 3 do
     if player.f149[J]=6 then SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+' ('+IntToStr(player.f161[J])+
  ')'+AnsiColor(7)+'/')
     else SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+AnsiColor(7)+'/');
    SendCRLF;
    SendStrAbort(AnsiColor(2)+' ÃÄ');
    for J:=I div 3+1 to I-I div 3 do
     if player.f149[J]=6 then SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+' ('+IntToStr(player.f161[J])+
  ')'+AnsiColor(7)+'/')
     else SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+AnsiColor(7)+'/');
    SendCRLF;
    SendStrAbort(AnsiColor(2)+' ÃÄ');
    for J:=I-I div 3+1 to I do
     if player.f149[J]=6 then SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+' ('+IntToStr(player.f161[J])+
  ')'+AnsiColor(7)+'/')
     else SendStrAbort(AnsiColor(14)+itemnames[player.f149[J]]+AnsiColor(7)+'/');
    SendCRLF;
   end;
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÃÄ'+AnsiColor(15)+'[B]  Buy Equipment');
   SendLnAbort(AnsiColor(2)+' ÃÄ'+AnsiColor(15)+'[S]  Sell Equipment');
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÀÄ'+AnsiColor(15)+'[*]  Back to Main WWR');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<Supply Equip>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuyWrrEquipment;
    'S': SellWrrEquipment;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ BuyWrrWeapons - Buy WRR weapons }
procedure BuyWrrWeapons;
var fill0:byte;                   { Preserve data segment spacing }
 I:byte;
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
 Amt:longint;                     { Amount under consideration }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(9)+'Hand-To-Hand Weapons     Crystals');
   SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~~~~~~~~     ~~~~~~~~');
   SendLnAbort(AnsiColor(11)+'1)  Trans-Axe               18000');
   SendLnAbort('2)  Electric Sword          32500');
   SendLnAbort('3)  Tevix-Bahn              55750');
   SendLnAbort('4)  Xendrix                 85000');
   SendLnAbort('5)  Propeller               27250');
   SendLnAbort('6)  PickAxe                 35000');
   SendLnAbort('7)  Sledge Hammer           48500');
   SendLnAbort('8)  Hydra-Jack              65000');
   SendLnAbort('');
   SendLnAbort(AnsiColor(9)+'Long-Range Weapons       Crystals');
   SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~~~~~~       ~~~~~~~~'+AnsiColor(11));
   SendLnAbort('9)  SanPlizer               30500');
   SendLnAbort('10) Devestator              41000');
   SendLnAbort('11) Z-Tempest               64750');
   SendLnAbort('12) Herculean               96000');
   SendLnAbort('13) Trignet                130000');
   ShowCrystals;
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'Buy which weapon?  é ');
   if (I>0) and (I<14) then begin
    case I of
     1: begin
      Amt:=18000;
      I:=4;
     end;
     2: begin
      Amt:=32500;
      I:=5;
     end;
     3: begin
      Amt:=55750;
      I:=6;
     end;
     4: begin
      Amt:=85000;
      I:=7;
     end;
     5: begin
      Amt:=27250;
      I:=23;
     end;
     6: begin
      Amt:=35000;
      I:=24;
     end;
     7: begin
      Amt:=48500;
      I:=25;
     end;
     8: begin
      Amt:=65000;
      I:=26;
     end;
     9: begin
      Amt:=30500;
      I:=11;
     end;
     10: begin
      Amt:=41000;
      I:=12;
     end;
     11: begin
      Amt:=64750;
      I:=13;
     end;
     12: begin
      Amt:=96000;
      I:=14;
     end;
     13: begin
      Amt:=130000;
      I:=15;
     end;
    end;
    if player.f77-Amt<0 then ShowAlert('You don''t have that many crystals.')
    else begin
     SendCRLF;
     SendStr(AnsiColor(13)+'Buy the '+AnsiColor(15)+handnames[I]+AnsiColor(13)+' for ');
     SendStr(AnsiColor(15)+IntToStr(Amt)+AnsiColor(13)+' crystals?  é ');
     AskYesNo(Ch,'Y');
     if Ch='Y' then begin
      Found:=false;
      if player.f132[1]=0 then begin
       player.f132[1]:=I;
       player.f134:=0;
       player.f136:=0;
       Found:=true;
      end
      else if player.f138[1]=0 then begin
       player.f138[1]:=I;
       player.f140:=0;
       player.f142:=0;
       Found:=true;
      end
      else ShowAlert('Your pack is full with two weapons.');
      if Found then begin
       dec(player.f77,Amt);
       Delay(500);
      end;
     end;
    end;
   end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ SellWrrWeapons - Sell WRR weapons }
procedure SellWrrWeapons;
var Done:boolean;                 { Loop termination flag }
 I:byte;
begin
 I:=0;
 repeat
  ClearScreen;
  Done:=false;
  CheckTimeLeft;
  if not GameOverFlag then
   if (player.f132[1]>0) or (player.f138[1]>0) then begin
    SendLn(AnsiColor(9)+'Weapons:');
    SendLn(AnsiColor(3)+'~~~~~~~');
    if player.f132[1]>0 then SendStr(AnsiColor(11))
    else SendStr(AnsiColor(3));
    SendStr(PadStr('1) '+handnames[player.f132[1]],false,40));
    case player.f134 of
     0: SendStr(AnsiColor(15)+IntToStr(handcost[player.f132[1]]));
     1: SendStr(AnsiColor(15)+IntToStr(player.f136*2*3+handcost[player.f132[1]]));
     2: SendStr(AnsiColor(15)+IntToStr(player.f136*17+handcost[player.f132[1]]));
     3: SendStr(AnsiColor(15)+IntToStr(player.f136*33+handcost[player.f132[1]]));
     4: SendStr(AnsiColor(15)+IntToStr(player.f136*90+handcost[player.f132[1]]));
     5: SendStr(AnsiColor(15)+IntToStr(player.f136*110+handcost[player.f132[1]]));
    end;
    SendLn(' crystals');
    if player.f138[1]>0 then SendStr(AnsiColor(11))
    else SendStr(AnsiColor(3));
    SendStr(PadStr('2) '+handnames[player.f138[1]],false,40));
    case player.f140 of
     0: SendStr(AnsiColor(15)+IntToStr(handcost[player.f138[1]]));
     1: SendStr(AnsiColor(15)+IntToStr(player.f142*2*3+handcost[player.f138[1]]));
     2: SendStr(AnsiColor(15)+IntToStr(player.f142*17+handcost[player.f138[1]]));
     3: SendStr(AnsiColor(15)+IntToStr(player.f142*33+handcost[player.f138[1]]));
     4: SendStr(AnsiColor(15)+IntToStr(player.f142*90+handcost[player.f138[1]]));
     5: SendStr(AnsiColor(15)+IntToStr(player.f142*110+handcost[player.f138[1]]));
    end;
    SendLn(' crystals');
    SendCRLF;
    I:=ReadNumber(AnsiColor(9)+'Sell which weapon?  é ');
    if (I>0) and (I<3) then
     case I of
      1: begin
       if player.f132[1]>0 then begin
        case player.f134 of
         0: inc(player.f77,handcost[player.f132[1]]);
         1: inc(player.f77,player.f136*2*3+handcost[player.f132[1]]);
         2: inc(player.f77,player.f136*17+handcost[player.f132[1]]);
         3: inc(player.f77,player.f136*33+handcost[player.f132[1]]);
         4: inc(player.f77,player.f136*90+handcost[player.f132[1]]);
         5: inc(player.f77,player.f136*110+handcost[player.f132[1]]);
        end;
        player.f132[1]:=0;
        player.f134:=0;
        player.f136:=0;
        SendCRLF;
        SendLn(AnsiColor(10)+'Sold!  You now have '+IntToStr(player.f77)+' crystals.');
        PausePrompt;
       end;
      end;
      2: begin
       if player.f138[1]>0 then begin
        case player.f140 of
         0: inc(player.f77,handcost[player.f138[1]]);
         1: inc(player.f77,player.f142*2*3+handcost[player.f138[1]]);
         2: inc(player.f77,player.f142*17+handcost[player.f138[1]]);
         3: inc(player.f77,player.f142*33+handcost[player.f138[1]]);
         4: inc(player.f77,player.f142*90+handcost[player.f138[1]]);
         5: inc(player.f77,player.f142*110+handcost[player.f138[1]]);
        end;
        player.f138[1]:=0;
        player.f140:=0;
        player.f142:=0;
        SendCRLF;
        SendLn(AnsiColor(10)+'Sold!  You now have '+IntToStr(player.f77)+' crystals.');
        PausePrompt;
       end;
      end;
     end
    else Done:=true;
   end
   else Done:=true;
 until Done or (GameOverFlag or not CommCarrier);
end;
{ WrrWeaponsMenu - WRR weapons menu }
procedure WrrWeaponsMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(2)+'ÖÄ'+AnsiColor(10)+'WRR Weapons'+AnsiColor(2)+'Ä·');
   SendLnAbort('ÓÂÄÄÄÄÄÄÄÄÄÄÄÄ½');
   SendLnAbort(' ÃÄ'+AnsiColor(14)+handnames[player.f132[1]]+' / '+ammonames[player.f134]+' / '+(IntToStr(
  player.f136)+' Rds'));
   SendLnAbort(AnsiColor(2)+' ÃÄ'+AnsiColor(14)+handnames[player.f138[1]]+' / '+ammonames[player.f140]+' / '+(
  IntToStr(player.f142)+' Rds'));
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÃÄ'+AnsiColor(15)+'[B]  Buy Weapon');
   SendLnAbort(AnsiColor(2)+' ÃÄ'+AnsiColor(15)+'[S]  Sell Weapon');
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÀÄ'+AnsiColor(15)+'[*]  Back to Main WWR');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<WWR Weapons>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuyWrrWeapons;
    'S': SellWrrWeapons;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ BuyWrrArmor - Buy WRR armor }
procedure BuyWrrArmor;
var I:byte;
 J:byte;
 Ch:char;                         { Input character or menu response }
 fill3:byte;                      { Preserve data segment spacing }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(9)+'Armor Types                  Hits         Crystals');
   SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~                  ~~~~         ~~~~~~~~'+AnsiColor(11));
   for I:=1 to 12 do begin
    if I<10 then SendStrAbort(PadStr(IntToStr(I)+')  - '+armournames[I],false,30))
    else SendStrAbort(PadStr(IntToStr(I)+') - '+armournames[I],false,30));
    case I of
     1,6: J:=50;
     2,7: J:=80;
     3,8: J:=110;
     4,9: J:=150;
     5: J:=200;
     10..12: J:=175;
    end;
    SendStrAbort(PadStr(IntToStr(J),true,3));
    SendStrAbort(PadStr(' ',false,7));
    SendLnAbort(PadStr(IntToStr(armourcost[I]),true,10));
   end;
   ShowCrystals;
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Buy which armor?  é ');
   if (J>0) and (J<13) then
    if player.f77-armourcost[J]<0 then ShowAlert('You don''t have that many crystals.')
    else begin
     SendCRLF;
     SendStr(AnsiColor(13));
     SendStr(AnsiColor(13)+'Buy the '+AnsiColor(15)+armournames[J]+AnsiColor(13)+' armor for ');
     SendStr(AnsiColor(15)+IntToStr(armourcost[J])+AnsiColor(13)+' crystals?  é ');
     AskYesNo(Ch,'Y');
     if Ch='Y' then
      if player.f144[1]=0 then begin
       player.f144[1]:=J;
       case J of
        1,6: player.f146:=50;
        2,7: player.f146:=85;
        3,8: player.f146:=110;
        4,9: player.f146:=150;
        5: player.f146:=200;
        10..12: player.f146:=175;
       end;
       dec(player.f77,armourcost[J]);
       Delay(500);
       J:=0;
      end
      else ShowAlert('You already have protective armor on.');
    end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
{ SellWrrArmor - Sell WRR armor }
procedure SellWrrArmor;
var Ch:char;                      { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
begin
 Amt:=0;
 TermLineFlags[5]:=0;
 CheckTimeLeft;
 if GameOverFlag then exit;
 if player.f144[1]>0 then begin
  Amt:=player.f146;
  case player.f144[1] of
   1: Amt:=Amt*90;
   2: Amt:=Amt*135;
   3: Amt:=Amt*150;
   4: Amt:=Amt*180;
   5: Amt:=Amt*200;
   6: Amt:=Amt*90;
   7: Amt:=Amt*135;
   8: Amt:=Amt*150;
   9: Amt:=Amt*170;
   10: Amt:=Amt*180;
   11: Amt:=Amt*190;
   12: Amt:=Amt*240;
  end;
  SendCRLF;
  SendStr(AnsiColor(13)+'Sell your '+AnsiColor(15)+armournames[player.f144[1]]+AnsiColor(13)+' for ');
  SendStr(AnsiColor(15)+IntToStr(Amt)+AnsiColor(13)+' crystals?  é ');
  AskYesNo(Ch,'Y');
  if Ch='Y' then begin
   inc(player.f77,Amt);
   player.f144[1]:=0;
   player.f146:=0;
   SendCRLF;
   SendLn(AnsiColor(10)+'Sold!  You now have '+IntToStr(player.f77)+' water crystals.');
   PausePrompt;
  end;
 end
 else ShowAlert('You don''t have any armor to sell.');
end;
{ WrrArmorMenu - WRR armor menu }
procedure WrrArmorMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(2)+'ÖÄ'+AnsiColor(10)+'WRR Armor'+AnsiColor(2)+'Ä·');
   SendLnAbort('ÓÂÄÄÄÄÄÄÄÄÄÄ½');
   SendLnAbort(AnsiColor(2)+' ÃÄ'+AnsiColor(14)+armournames[player.f144[1]]+' / '+IntToStr(player.f146)+' Hits');
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÃÄ'+AnsiColor(15)+'[B]  Buy Armor');
   SendLnAbort(AnsiColor(2)+' ÃÄ'+AnsiColor(15)+'[S]  Sell Armor');
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÀÄ'+AnsiColor(15)+'[*]  Back to Main WRR');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<WRR Armor>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuyWrrArmor;
    'S': SellWrrArmor;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ BuyWrrSuits - Buy WRR suits }
procedure BuyWrrSuits;
var I:byte;
 Ch:char;                         { Input character or menu response }
 J:byte;
 fill3:byte;                      { Preserve data segment spacing }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(9)+'Suits/Outfits             Crystals');
   SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~             ~~~~~~~~'+AnsiColor(11));
   for J:=1 to 3 do begin
    SendStrAbort(PadStr(IntToStr(J)+')  - '+suitnames[J],false,28));
    SendLnAbort(PadStr(IntToStr(suitcost[J]),true,6));
   end;
   ShowCrystals;
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'Buy which suit?  é ');
   if (I>0) and (I<4) then
    if player.f77-suitcost[I]<0 then ShowAlert('You don''t have that many crystals.')
    else begin
     SendCRLF;
     SendStr(AnsiColor(13));
     SendStr('Purchase the '+AnsiColor(15)+suitnames[I]+AnsiColor(13)+' for ');
     SendStr(AnsiColor(15)+IntToStr(suitcost[I])+AnsiColor(13)+' crystals?  é ');
     AskYesNo(Ch,'Y');
     if Ch='Y' then
      if player.f148=0 then begin
       player.f148:=I;
       dec(player.f77,suitcost[I]);
       Delay(500);
       I:=0;
      end
      else ShowAlert('You are already wearing a suit.');
    end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ SellWrrSuits - Sell WRR suits }
procedure SellWrrSuits;
var Ch:char;                      { Input character or menu response }
begin
 TermLineFlags[5]:=0;
 CheckTimeLeft;
 if GameOverFlag then exit;
 if player.f148>0 then begin
  SendCRLF;
  SendStr(AnsiColor(13)+'Sell your '+AnsiColor(15)+suitnames[player.f148]+AnsiColor(13)+' for ');
  SendStr(AnsiColor(15)+IntToStr(WrrSuitSellPrice[player.f148])+AnsiColor(13)+' crystals?  é ');
  AskYesNo(Ch,'Y');
  if Ch='Y' then begin
   inc(player.f77,WrrSuitSellPrice[player.f148]);
   player.f148:=0;
   SendCRLF;
   SendLn(AnsiColor(10)+'Sold!  You now have '+IntToStr(player.f77)+' water crystals.');
   PausePrompt;
  end;
 end
 else ShowAlert('You don''t have an outfit to sell.');
end;
{ WrrSuitsMenu - WRR suits menu }
procedure WrrSuitsMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(2)+'ÖÄ'+AnsiColor(10)+'WRR Suits'+AnsiColor(2)+'Ä·');
   SendLnAbort('ÓÂÄÄÄÄÄÄÄÄÄÄ½');
   SendLnAbort(' ÃÄ'+AnsiColor(14)+suitnames[player.f148]);
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÃÄ'+AnsiColor(15)+'[B]  Buy a Suit');
   SendLnAbort(AnsiColor(2)+' ÃÄ'+AnsiColor(15)+'[S]  Sell a Suit');
   SendLnAbort(AnsiColor(2)+' ³');
   SendLnAbort(' ÀÄ'+AnsiColor(15)+'[*]  Back to Main WRR');
   SendCRLF;
   SendStr(AnsiColor(9)+'-<WRR Suits>  é ');
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuyWrrSuits;
    'S': SellWrrSuits;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ WrrAmmoMenu - WRR ammo menu }
procedure WrrAmmoMenu;
var I:byte;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(2)+'ÖÄ'+AnsiColor(10)+'WRR Ammo/Power'+AnsiColor(2)+'Ä·');
   SendLnAbort('ÓÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½');
   SendLnAbort(' ÃÄ'+AnsiColor(15)+'1)  '+handnames[player.f132[1]]+' / '+ammonames[player.f134]+' / '+(IntToStr(
  player.f136)+' Rds'));
   SendLnAbort(AnsiColor(2)+' ÀÄ'+AnsiColor(15)+'2)  '+handnames[player.f138[1]]+' / '+ammonames[player.f140]+' / '+(
  IntToStr(player.f142)+' Rds'));
   SendCRLF;
   K:=ReadNumber(AnsiColor(9)+'Buy ammo/power for which weapon?  é ');
   if (K>0) and (K<3) then begin
    if K=1 then Idx:=lo(player.f132[1])
    else Idx:=lo(player.f138[1]);
    J:=0;
    case Idx of
     1..3: ShowAlert('Ammo is not required for this weapon.');
     8,9: J:=1;
     4,5,10,11: J:=3;
     6,12,13: J:=5;
     7,14: J:=7;
     15: J:=9;
    end;
    if J>0 then begin
     SendCRLF;
     SendLn(AnsiColor(9)+'Ammo/Power        Rds    Crystals');
     SendLn(AnsiColor(1)+'~~~~~~~~~~        ~~~    ~~~~~~~~');
     case J of
      1: begin
       SendLn(AnsiColor(11)+'1)  ZZETS          50         400');
       SendLn('2)  ZZETS         100         850');
      end;
      3: begin
       SendLn(AnsiColor(11)+'1)  Power Pack     50        1525');
       SendLn('2)  Power Pack    100        2800');
      end;
      5: begin
       SendLn(AnsiColor(11)+'1)  Cirze Supply   50        3100');
       SendLn('2)  Cirze Supply  100        5800');
      end;
      7: begin
       SendLn(AnsiColor(11)+'1)  Infinex        50        9000');
       SendLn('2)  Infinex       100       16500');
      end;
      9: begin
       SendLn(AnsiColor(11)+'1)  Firenet        50       95000');
       SendLn('2)  Firenet       100      180000');
      end;
     end;
     ShowCrystals;
     SendCRLF;
     I:=ReadNumber(AnsiColor(9)+'Buy which ammo/power supply?  é ');
     if (I>0) and (I<3) then begin
      if I=2 then inc(J);
      if player.f77-WrrAmmoCost[J]>=0 then begin
       case K of
        1: begin
         if odd(J) then inc(player.f136,50)
         else inc(player.f136,100);
         case J of
          1,2: player.f134:=1;
          3,4: player.f134:=2;
          5,6: player.f134:=3;
          7,8: player.f134:=4;
          9,10: player.f134:=5;
         end;
        end;
        2: begin
         if odd(J) then inc(player.f142,50)
         else inc(player.f142,100);
         case J of
          1,2: player.f140:=1;
          3,4: player.f140:=2;
          5,6: player.f140:=3;
          7,8: player.f140:=4;
          9,10: player.f140:=5;
         end;
        end;
       end;
       dec(player.f77,WrrAmmoCost[J]);
       SendCRLF;
       SendLn(AnsiColor(11)+'Ammo/power purchased!');
       PausePrompt;
      end
      else ShowAlert('You don''t have enough crystals.');
     end;
    end;
   end;
  end;
 until (K=0) or (GameOverFlag or not CommCarrier);
end;
{ WeaponsResearchMenu - Weapons research menu }
procedure WeaponsResearchMenu;
var Ch:char;                      { Input character or menu response }
 fill1:byte;                      { Preserve data segment spacing }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLnAbort(AnsiColor(2)+'ÖÄ'+AnsiColor(10)+'Weapons Research Room'+AnsiColor(2)+'Ä·');
   SendLnAbort('ÓÂÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ½');
   SendLnAbort(' Ã-'+AnsiColor(15)+'[A]  Armor'+AnsiColor(2));
   SendLnAbort(' Ã-'+AnsiColor(15)+'[E]  Equipment'+AnsiColor(2));
   SendLnAbort(' Ã-'+AnsiColor(15)+'[P]  Power Supplies/Ammo'+AnsiColor(2));
   SendLnAbort(' Ã-'+AnsiColor(15)+'[S]  Suits/Outfits'+AnsiColor(2));
   SendLnAbort(' Ã-'+AnsiColor(15)+'[W]  Weapons'+AnsiColor(2));
   SendLnAbort(' ³');
   SendLnAbort(' Ã-'+AnsiColor(15)+'[C]  Check Status'+AnsiColor(2));
   SendLnAbort(' ³');
   SendLnAbort(' À-'+AnsiColor(15)+'[*]  Return to the hallway'+AnsiColor(2));
   SendCRLF;
   SendStr(AnsiColor(9)+'-<WRR>  é ');
   if TermLineFlags[5]<>0 then Ch:=upcase(AbortKeyChar)
   else
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'*','?','A','C','E','P','S','W']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'W': WrrWeaponsMenu;
    'E': WrrEquipmentMenu;
    'A': WrrArmorMenu;
    'S': WrrSuitsMenu;
    'P': WrrAmmoMenu;
    'C': ShowPlayerStats(player,1,true);
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ VisitBioTechLab - Visit bio tech lab }
procedure VisitBioTechLab;
var Amt:longint;                  { Amount under consideration }
 I:byte;
 J:byte;
begin
 J:=0;
 ClearScreen;
 SendLn(AnsiColor(12)+'Your eyes notice the streams of red splashes against the walls as you step');
 SendLn('through the door into the Cybernetics Laboratory.  Startled by your entrance,');
 SendLn('a quirky man nervously welcomes you to the lab:');
 SendCRLF;
 SendLn(AnsiColor(14)+'"H-h-hello, alieee...Human!  How might I cut...er...help you?  My, my...');
 SendLn(' It''s been quite some time since I''ve seen your type around here.  Please');
 SendLn(' excuse my giddiness, hehehe!"');
 SendCRLF;
 SendLn(AnsiColor(12)+'Your eyebrows narrow as you question his sanity, and you begin to wonder');
 SendLn('how many years he''s been locked up in this lab.');
 SendCRLF;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   if J<>0 then ClearScreen;
   SendLn(AnsiColor(15)+'Cyber Implants             Crystals');
   SendLn(AnsiColor(1)+'~~~~~~~~~~~~~~             ~~~~~~~~');
   SendLn(AnsiColor(11)+'1) Strength   (+3)          150,000');
   SendLn('2) Dexterity  (+3)          150,000');
   SendLn('3) Hit Points (+3)          150,000');
   SendLn('4) Mini-Galacticom Implant  300,000');
   SendLn('5) Mini-Trikorder Implant   400,000');
   SendCRLF;
   SendLn(AnsiColor(3)+'You have '+IntToStr(player.f77)+' crystals on hand.');
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Which operation do you want performed?  é ');
   if (J>0) and (J<6) then begin
    case J of
     1..3: Amt:=150000;
     4: Amt:=300000;
     5: Amt:=400000;
    end;
    if player.f77-Amt<0 then ShowAlert('You don''t have that many crystals.')
    else begin
     dec(player.f77,Amt);
     SendCRLF;
     SendLn(AnsiColor(2)+'The rather large man in a faded white doctor''s coat quickly injects a');
     SendLn('hypodermic into a vein in your neck.  He leads you over to a small, padded');
     SendLn('cot on which you pass out...');
     SendCRLF;
     SendStr(AnsiColor(12)+'Operating'+AnsiColor(4));
     for I:=1 to 50 do begin
      SendStr(AnsiColor(16)+'.');
      Delay(420);
     end;
     SendCRLF;
     SendCRLF;
     SendLn(AnsiColor(2)+'After awakening, you gaze at the stitches in your arms, legs, and chests.');
     SendLn('Numb from head to toe, you slowly attempt to stand up.  "You''ll be okay');
     SendLn('in a few hours," the doctor slyly grins while wiping a red ooze onto his');
     SendLn('overcoat.');
     case J of
      1: begin
       if (player.f118[1]<250) and (player.f119<250) then begin
        inc(player.f118[1],3);
        inc(player.f119,3);
       end;
      end;
      2: begin
       if (player.f120[1]<250) and (player.f121<250) then begin
        inc(player.f120[1],3);
        inc(player.f121,3);
       end;
      end;
      3: if player.f124<250 then inc(player.f124,3);
      4: player.f300:=true;
      5: player.f299:=true;
     end;
     player.f122[1]:=player.f122[1] div 2;
     if player.f122[1]<1 then player.f122[1]:=1;
     PausePrompt;
    end;
   end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
{ VisitGeneticsLab - Visit genetics lab }
procedure VisitGeneticsLab;
var I:byte;
 J:byte;
begin
 ClearScreen;
 SendLn(AnsiColor(2)+'As you enter the Genetics Lab, the heavy door knocks against a moldy plastic');
 SendLn('container and rolls across the floor.  Carefully, you pick up the container');
 SendLn('and read a faded label on its side: "Project: Nukem -- Handle with extreme');
 SendLn('care!"  With a chuckle, you toss the container into a corner of the room.');
 SendLn('Against the far wall, a spherical pod, possibly a teleporter, glows with a');
 SendLn('strange phospherous light.  Next to the pod chamber, you notice a rack of');
 SendLn('transparent cards with various colored liquids incased.  Approaching the');
 SendLn('pod, you spot a slot that reads, "Warning: Insert Fluxcard slowly!"  After');
 SendLn('examining the chamber more closely, it appears that the HX scientists would');
 SendLn('place creatures, possibly Humans, inside the pod, slide in a card of influx,');
 SendLn('and then activate the genetics process.  Your curiousity takes you...');
 PausePrompt;
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLn(AnsiColor(7)+'Influx Pod Chamber');
   SendLn(AnsiColor(8)+'~~~~~~~~~~~~~~~~~~'+AnsiColor(4));
   for I:=1 to 11 do begin
    SendStr(AnsiColor(4));
    if I<10 then SendStr(PadStr(IntToStr(I)+')  - '+colornames[r_r43.f21[I][2]]+' Influx',false,30))
    else SendStr(PadStr(IntToStr(I)+') - '+colornames[r_r43.f21[I][2]]+' Influx',false,30));
    if player.projs[I].on then begin
     SendStr(PadStr(AnsiColor(11)+'"'+AnsiColor(3)+projnames[r_r43.f21[I][1]]+AnsiColor(11)+'"',false,20));
     SendLn(AnsiColor(10)+'Intake: '+AnsiColor(2)+IntToStr(player.projs[I].n));
    end
    else SendCRLF;
   end;
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Insert which fluxcard into the pod chamber slot?  é ');
   if (J>0) and (J<12) then begin
    ClearScreen;
    if AnsiTermActive then SendTermCmd('$H');
    SendLn(AnsiColor(10)+'Carefully, you slide the liquid-filled card into the influx slot near the');
    SendLn('front of the chamber.  A digital display counter on the pod chamber door');
    SendLn('begins to countdown from five.  Swiftly, you slide past the closing door and');
    SendLn('jump into the pod chamber.  The light from the genetics room quick fades as');
    SendLn('the door shuts and bolts itself closed.  Then, two green laser lights begin');
    SendLn('to circle around you, similar to a DNA chain.  The blood rushes to your head');
    SendLn('and you feel extremely dizzy.  Blackness creeps up your eyes as you try to');
    SendLn('maintaince consciousness.  The laser lights spin about you in a hyponotizing');
    SendLn('fashion for approximately twenty seconds before they stop.  You grasp onto');
    SendLn('the chamber pod door for balance, and dazily step out as the lock unbolts.');
    SendCRLF;
    SendStr(AnsiColor(14));
    case r_r43.f21[J][1] of
     1: begin
      SendLn(AnsiColor(2)+'Seconds later, your eyelids feel heavy and you pass out...');
      PausePrompt;
      GameOverFlag:=true;
     end;
     2: begin
      SendLn(AnsiColor(2)+'A chill shoots up your spine, spreading out to your limbs.  Your arms');
      SendLn('feel numb like a thousand needles pricking into them.  With this numbness,');
      SendLn('you feel weaker and less dextrous.');
      if player.f118[1]>5 then dec(player.f118[1],5);
      UpdatePlayerLevel(false);
      if player.f120[1]>5 then dec(player.f120[1],5);
      PausePrompt;
     end;
     3: begin
      SendLn(AnsiColor(2)+'A chill shoots up your spine, spreading out to your limbs.  Your arms');
      SendLn('feel energized, and your veins being to pulsate rapidly.  As you curl your');
      SendLn('arms, you feel stronger and more flexible!');
      if player.f118[1]<250 then inc(player.f118[1],2);
      if player.f118[1]<250 then inc(player.f120[1],2);
      PausePrompt;
     end;
     4: begin
      SendLn(AnsiColor(2)+'Nervously, you wipe your face clean as your mouth begins to foam with');
      SendLn('saliva!  Your blood rushes to your fists, causing you to fiercly clinch.');
      SendLn('You feel as if you could defeat anything, even with your bare hands.  Your');
      SendLn('eyes evilishly flutter as you look over the remaining rack of fluxcards.');
      if player.projs[J].n<4 then player.f122[1]:=player.f122[1]+round(player.f124*0.1)
      else begin
       player.f122[1]:=-1;
       SendCRLF;
       Delay(500);
       SendLn('The cards become blurry and your legs collapse from underneath you.');
       SendLn('You have overdosed on this influx...');
      end;
      PausePrompt;
     end;
     5: begin
      SendLn(AnsiColor(2)+'"Wooaaaahhh..." you slur as the the lights in the room begin to sway.  The');
      SendLn('genetics pod seems to come alive, and turns into a large, snapping jaw with');
      SendLn('humongous teeth!  You try to step back away from the door, but you trip over');
      SendLn('your own feet and nearly crash to the floor.');
      PausePrompt;
     end;
     6: begin
      SendLn(AnsiColor(2)+'The veins in your arms throb, and your chest feels like it is expanding.');
      SendLn('You have trouble reaching for your pack, but you feel stronger than ever.');
      if player.f118[1]<250 then inc(player.f118[1],5);
      if player.f120[1]>5 then dec(player.f120[1],5);
      PausePrompt;
     end;
     7: begin
      SendLn(AnsiColor(2)+'"Impressive!" you say aloud as you check yourself in a piece of broken');
      SendLn('glass near the influx rack.  "I feel like a million crystals!"');
      PausePrompt;
     end;
     8: begin
      SendLn(AnsiColor(2)+'You slump over against the wall, in extreme pain.  Lifeless, your arms');
      SendLn('barely move when you try to stand back up.  A sharp thought comes to your');
      SendLn('head which causes you to think, "What map level am I on again?"');
      if player.f118[1]>5 then dec(player.f118[1],5);
      if player.f120[1]>5 then dec(player.f120[1],5);
      PausePrompt;
     end;
     9: begin
      SendLn(AnsiColor(2)+'After a brief moment of influx reaction in your stomach, you feel refreshed');
      SendLn('and ready to claim the wastelands as yours.');
      if not IsPlayerOnline('Project #4') then begin
       player.f122[1]:=player.f124;
       player.f118[1]:=player.f119;
       player.f120[1]:=player.f121;
       player.f131:=0;
       player.f130:=0;
      end
      else begin
       player.f122[1]:=-1;
       SendCRLF;
       Delay(500);
       SendLn('The room becomes blurry and your legs collapse from underneath you.  One');
       SendLn('thing that the genetics lab has proven is that it''s not wise to mix influxes');
       SendLn('together, especially with this one.');
       WriteGameLog('N','DIED from an influx treatment!');
      end;
      PausePrompt;
     end;
     10: begin
      SendLn(AnsiColor(2)+'As you look around the room, everything looks as though it is moving');
      SendLn('in slow motion.  If this is true, hitting your opponent during combat');
      SendLn('could be incredibly easy!');
      if player.f118[1]>5 then dec(player.f118[1],5);
      PausePrompt;
     end;
     11: begin
      SendLn(AnsiColor(2)+'Adrenaline shoots through your veins all over your body.  The blood');
      SendLn('in your system pumps faster now, and you feel cleansed of any poisons!');
      player.f131:=0;
      player.f118[1]:=player.f119;
      player.f120[1]:=player.f121;
      player.f122[1]:=player.f124;
      for I:=1 to 11 do player.projs[I].n:=0;
      PausePrompt;
     end;
    end;
    player.projs[J].on:=true;
    inc(player.projs[J].n);
    if (player.projs[J].n>3) and (player.f122[1]>0) then begin
     player.f122[1]:=-1;
     SendCRLF;
     Delay(500);
     SendLn('The room becomes blurry and your legs collapse from underneath you.  One');
     SendLn('thing that the genetics lab has proven is that it''s not wise to receive');
     SendLn('an excess of influx...');
     WriteGameLog('N','DIED from an influx treatment!');
     PausePrompt;
    end;
   end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
{ EnterUndergroundLab - Enter underground lab }
procedure EnterUndergroundLab;
var I:byte;
 J:byte;
 fill2:array[1..44] of byte;      { Preserve data segment spacing }
begin
 SendCRLF;
 SendLn(AnsiColor(9)+'As you reach the bottom of the stairs, a blue fluorescent begins to glow');
 SendLn('from the ceiling to light up this underground hallway.');
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   SendCRLF;
   SendLn(AnsiColor(13)+'To your right, a sign over an exquisite door reads '+AnsiColor(15)+'Research Room (1)'+
  AnsiColor(13)+',');
   SendLn(AnsiColor(13)+'while a door to your left reads '+AnsiColor(15)+'Cybernetics Lab (2)'+AnsiColor(13)+
  '.  Directly in front');
   SendLn('of you is a door labeled '+AnsiColor(15)+'Genetics Lab (3)'+AnsiColor(13)+'.');
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Which door # do you wish to open?  é ');
  end;
  case J of
   1: WeaponsResearchMenu;
   2: VisitBioTechLab;
   3: VisitGeneticsLab;
   0: begin
    SendCRLF;
    SendStr(AnsiColor(3)+'You return up the stairwell');
    for I:=1 to 20 do begin
     SendStr('.');
     Delay(220);
    end;
    Delay(800);
    SendCRLF;
   end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
end.
