{ =========================================================================== }
{  OOMEDIC.PAS                                                                }
{  Hospital services, Complex Supply Room, and Squadrons menu                 }
{ =========================================================================== }
unit OOMEDIC;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
const
 SupplyWpnCost:array[0..14] of longint=(0,700,4250,9500,18000,32500,55750,0,7500,12000,19250,30500,41000,64750,0);
  { Supply weapon cost }
 SupplyWpnSell:array[0..26] of longint=(0,200,2000,4000,8000,14500,25000,40000,3000,6000,8500,13000,19500,27000,45000,
  65000,
  300,350,1000,2500,4000,6000,10000,12500,15000,21000,38000);
 SupplyArmorCost:array[0..4] of longint=(0,4500,14500,29000,42500); { Supply armor cost }
 SupplyAmmoCost:array[0..6] of integer=(0,600,1000,1725,3000,3300,6000); { Supply ammo cost }
 SupplyEquipCost:array[0..12] of longint=(0,50,200,300,500,800,1000,1500,1750,2000,3000,5000,15000); { Supply equip cost }
 SupplyEquipSell:array[0..45] of longint=(0,5,120,175,280,500,450,800,900,1100,1800,3000,8625,29515,5000,5000,5000,
  7250,10,125,
  150,75,50,5000,17500,75,1025,195,4500,22500,8750,1900,36600,150,75,85,250,350,95,825,500,175,2525,70,265,1200);
 SupplySuitSell:array[0..2] of integer=(0,2250,5800); { Supply suit sell }
 SupplySuitCost:array[0..2] of longint=(0,4500,13500); { Supply suit cost }
procedure HospitalMenu;
procedure SupplyRoomMenu;
procedure SquadronsMenu;
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
procedure TreatHospitalSvc(Ch:char); forward;
procedure ShowStockCount(Num:byte; Idx:byte); forward;
procedure InquireSupplyItem; forward;
procedure BuySupplyWeapons; forward;
procedure SellSupplyWeapons; forward;
procedure SupplyWeaponsMenu; forward;
procedure BuySupplyArmor; forward;
procedure SellSupplyArmor; forward;
procedure SupplyArmorMenu; forward;
procedure SupplyAmmoMenu; forward;
procedure BuySupplyEquip; forward;
procedure SellSupplyEquip; forward;
procedure SellSupplySuit; forward;
procedure BuySupplySuits; forward;
procedure SupplySuitsMenu; forward;
procedure SupplyEquipMenu; forward;
function SquadNameInUse(TextStr:Str20):boolean; forward;
function HasSquadMembers:boolean; forward;
procedure ShowSquadMembers; forward;
procedure ListAllSquadrons; forward;
procedure CreateSquadron; forward;
procedure JoinSquadron; forward;
procedure LeaveSquadron; forward;
procedure DisbandSquadron; forward;
procedure ChangeSquadCode; forward;
procedure KickSquadMember; forward;
procedure SquadLeaderMenu; forward;
{ TreatHospitalSvc - Treat hospital service }
procedure TreatHospitalSvc(Ch:char);
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 J:byte;
 Key:char;                        { Key }
 K:integer;
 Found:boolean;                   { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 Idx:integer;                     { Selected entry number }
begin
 case Ch of
  'N': begin
   SendLn('Neutralize');
   if player.f131>0 then begin
    ClearScreen;
    SendStr(AnsiColor(11));
    SendLn('You are currently hosting the disease of '+diseasenames[player.f131]+'.');
    ShowFile(0,TextFilePath+'DISEASES.ASC',player.f131,true,22);
    ShowCrystals;
    K:=player.f131*225;
    SendCRLF;
    SendLn(AnsiColor(15)+'You can cure this disease for '+IntToStr(K)+' crystals.');
    if player.f77-K<0 then ShowAlert('You don''t have enough crystals.')
    else begin
     SendCRLF;
     SendStr(AnsiColor(9)+'Neutralize disease?  é ');
     AskYesNo(Key,'N');
     if Key='Y' then begin
      SendCRLF;
      SendStr(AnsiColor(13));
      SendStr('Treating disease...');
      Delay(2500);
      SendLn('cured!');
      dec(player.f77,K);
      player.f131:=0;
      PausePrompt;
     end;
    end;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(15)+'You are currently disease-free.');
    PausePrompt;
   end;
  end;
  'V': begin
   SendLn('Vaccinate');
   repeat
    ClearScreen;
    Found:=false;
    for I:=1 to 9 do if player.f185[I]>0 then Found:=true;
    if Found then begin
     SendLn(AnsiColor(10)+'Vaccinated:         Game Entries:');
     SendLn(AnsiColor(2)+'~~~~~~~~~~          ~~~~~~~~~~~~');
     SendStr(AnsiColor(14));
     for I:=1 to 9 do
      if player.f185[I]>0 then begin
       SendStr(PadStr(IntToStr(I)+') '+diseasenames[I],false,23));
       SendLn(IntToStr(player.f185[I]));
      end;
     SendCRLF;
    end;
    J:=0;
    for I:=1 to 9 do if player.f185[I]=0 then J:=1;
    if J=1 then begin
     SendLn(AnsiColor(10)+'Unvaccinated:       Crystals:');
     SendLn(AnsiColor(2)+'~~~~~~~~~~~~        ~~~~~~~~'+AnsiColor(14));
     for I:=1 to 9 do
      if player.f185[I]=0 then begin
       SendStr(PadStr(' '+IntToStr(I)+') '+diseasenames[I],false,23));
       SendLn(IntToStr(I*225));
      end;
     Idx:=0;
     for I:=1 to 9 do if player.f185[I]=0 then Idx:=I*225+Idx;
     Ok:=false;
     for I:=1 to 9 do
      if (player.f185[I]=0) and not Ok then begin
       SendStr(PadStr('10) All Diseases',false,23));
       SendLn(IntToStr(Idx));
       Ok:=true;
      end;
     ShowCrystals;
     SendCRLF;
     J:=ReadNumber(AnsiColor(9)+'Receive vaccination for which disease?  é ');
     if (J>0) and (J<11) then
      if J=10 then begin
       if player.f77-Idx>=0 then begin
        if Idx>0 then begin
         if player.f131<>0 then ShowAlert('You must neutralize '+diseasenames[player.f131]+
  ' before vaccination occurs.')
         else begin
          dec(player.f77,Idx);
          for I:=1 to 9 do if player.f185[I]=0 then player.f185[I]:=4;
          SendCRLF;
          SendStr(AnsiColor(13)+'Vaccinating...');
          Delay(3500);
          SendLn('complete.');
          player.f131:=0;
          PausePrompt;
         end;
        end
        else ShowAlert('You have already been vaccinated for everything!');
       end
       else ShowAlert('You don''t have that many crystals.');
      end
      else if player.f185[J]=0 then begin
       if player.f131<>J then begin
        K:=J*225;
        if player.f77-K>=0 then begin
         dec(player.f77,K);
         player.f185[J]:=4;
         SendCRLF;
         SendStr(AnsiColor(13)+'Vaccinating...');
         Delay(3500);
         SendLn('complete.');
         PausePrompt;
        end
        else ShowAlert('You don''t have that many crystals.');
       end
       else ShowAlert('This disease must be neutralized before vaccines can be injected.');
      end
      else ShowAlert('You have already been vaccinated for '+diseasenames[J]+'.');
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(15)+'You are vaccinated of all known diseases.');
     PausePrompt;
    end;
   until (J=0) or (GameOverFlag or not CommCarrier);
  end;
 end;
end;
{ HospitalMenu - Hospital menu }
procedure HospitalMenu;
var Ch:char;                      { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
 Key:char;                        { Key }
 I:byte;
 Choice:char;                     { Choice }
 fill9:byte;                      { Preserve data segment spacing }
 fillA:byte;                      { Preserve data segment spacing }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('i'+IntToStr(player.f130)+'_'+IntToStr(player.f122[1])+'_'+IntToStr(
    player.f124)+'_'+
  IntToStr(player.f131))
   else begin
    SendLn(AnsiColor(11)+'Medical Center');
    SendLn(AnsiColor(3)+'~~~~~~~~~~~~~~');
    SendStr(AnsiColor(10)+'Radiation   :[ ');
    if player.f130<44 then SendStr(AnsiColor(15))
    else SendStr(AnsiColor(12));
    SendLn(IntToStr(player.f130)+'%');
    SendStr(AnsiColor(10)+'Hit Points  :[ ');
    if player.f122[1]>5 then SendStr(AnsiColor(15))
    else SendStr(AnsiColor(12));
    SendLn(IntToStr(player.f122[1])+' ('+IntToStr(player.f124)+')');
    SendStr(AnsiColor(10)+'Infectious  :[ ');
    SendLn(AnsiColor(15)+diseasenames[player.f131]+AnsiColor(3));
    SendCRLF;
    SendLn('-[M]  Medical Treatment');
    SendLn('-[R]  Radiation Treatment');
    SendCRLF;
    SendLn('-[N]  Neutralize Disease');
    SendLn('-[V]  Vaccinate Diseases');
    SendCRLF;
    SendLn('-[*]  Back to HQ');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Medical Center>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'!','*','?','M'..'N','R','V']) or (GameOverFlag or not CommCarrier);
   if Ch=#13 then begin
    Ch:='*';
    SendCRLF;
   end;
   case Ch of
    'R': begin
     SendLn('Radiation');
     if player.f130=0 then ShowAlert('You are not contaminated with any radiation.')
     else begin
      SendCRLF;
      SendLn(AnsiColor(6)+'You are infected with '+IntToStr(player.f130)+'% radiation.');
      SendCRLF;
      Amt:=player.f130*47;
      SendStr(AnsiColor(2));
      SendLn('A calculated cost of '+IntToStr(Amt)+' crystals will reduce your radiation');
      SendLn('factor completely.');
      ShowCrystals;
      if player.f77<Amt then ShowAlert('In this case, you don''t have enough for the treatment.')
      else begin
       SendCRLF;
       SendStr(AnsiColor(9)+'Do you want to take the treatment?  é ');
       AskYesNo(Key,'N');
       if Key='Y' then begin
        player.f77:=player.f77-Amt;
        SendCRLF;
        Delay(1000);
        if AnsiTermActive then SendTermCmd('$6');
        SendStr(AnsiColor(6));
        SendLn('You enter the Anti-Radiation pod and the panel locks behind you.  A');
        SendStr('brownish gas seeps from the ceiling and swirls about you ');
        for Amt:=1 to 9 do begin
         SendStr('.');
         Delay(400);
        end;
        SendCRLF;
        player.f130:=0;
        PausePrompt;
       end;
      end;
     end;
    end;
    'M': begin
     SendLn('Medical');
     ClearScreen;
     SendLn(AnsiColor(2)+'Each dose of Influx concentrate will heal your hit points by 1 and costs');
     SendLn('75 crystals per dose.');
     SendCRLF;
     SendLn(AnsiColor(14)+'Hit Points :[  '+AnsiColor(10)+IntToStr(player.f122[1])+AnsiColor(14)+' ('+
  AnsiColor(10)+IntToStr(player.f124)+AnsiColor(14)+')');
     ShowCrystals;
     SendCRLF;
     I:=ReadNumber(AnsiColor(9)+'How many doses do you want?  é ');
     if I>0 then begin
      SendCRLF;
      Amt:=I*75;
      SendLn(AnsiColor(13)+'(75 crystals * '+IntToStr(I)+' doses) '+AnsiColor(15)+'= '+AnsiColor(13)+
  IntToStr(Amt)+' crystals');
      SendCRLF;
      if Amt<=player.f77 then begin
       SendStr(AnsiColor(9)+'Continue with medication injection?  é ');
       AskYesNo(Choice,'N');
       if Choice='Y' then begin
        dec(player.f77,Amt);
        inc(player.f122[1],I);
        if player.f122[1]>player.f124 then begin
         SendCRLF;
         SendLn(AnsiColor(12)+'Unwisely, you have overdosed on Influx!  You pass out for a period');
         SendStr('of time.');
         for I:=1 to 58 do begin
          CheckTimeLeft;
          if CommCarrier then begin
           SendStr(AnsiColor(16)+'.');
           Delay(500);
          end;
         end;
         player.f122[1]:=player.f124 div 2;
         SendCRLF;
         PausePrompt;
        end
        else begin
         Delay(1000);
         SendCRLF;
         SendLn(AnsiColor(10)+'Your veins pulsate as the medicine flows toward your wounds and almost');
         SendLn('instantly heals them.');
         PausePrompt;
        end;
       end;
      end
      else ShowAlert('Unfortunately, you can not afford this medical treatment.');
     end;
    end;
    'N','V': TreatHospitalSvc(Ch);
   end;
  end
  else player.f114:=0;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ ShowStockCount - Show stock count }
procedure ShowStockCount(Num:byte; Idx:byte);
begin
 if not UnlimitedSupply then begin
  SendStrAbort(AnsiColor(3)+' ['+AnsiColor(14));
  case Num of
   1: SendStrAbort(IntToStr(r_r54.f0[Idx]));
   2: SendStrAbort(IntToStr(r_r54.f15[Idx]));
   3: SendStrAbort(IntToStr(r_r54.f47[Idx]));
   4: SendStrAbort(IntToStr(r_r54.f49[Idx]));
  end;
  SendLnAbort(AnsiColor(3)+']'+AnsiColor(11));
 end
 else SendLnAbort('');
end;
{ InquireSupplyItem - Inquire supply item }
procedure InquireSupplyItem;
var I:byte;
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   ShowFile(1,TextFilePath+'INVNTORY.ASC',1,false,22);
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'Inquire #?  é ');
   if (I>0) and (I<34) then begin
    inc(I);
    ShowFile(1,TextFilePath+'INVNTORY.ASC',I,false,22);
    PausePrompt;
   end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ BuySupplyWeapons - Buy supply weapons }
procedure BuySupplyWeapons;
var I:byte;
 J:byte;
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then begin
    if UnlimitedSupply then SendTermCmd('r0')
    else SendTermCmd('r1');
    if not UnlimitedSupply then begin
     for I:=1 to 6 do begin
      SendStr(AnsiGotoXY(40,I+3));
      ShowStockCount(1,I);
     end;
     for I:=14 to 19 do begin
      SendStr(AnsiGotoXY(40,I-1));
      ShowStockCount(1,I-7);
     end;
    end;
   end
   else begin
    SendLnAbort(AnsiColor(9)+'Hand-to-Hand Weapons        Crystals');
    SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~~~~~~~~        ~~~~~~~~'+AnsiColor(11));
    for I:=1 to 6 do begin
     SendStrAbort(PadStr('-['+IntToStr(I)+']  - '+handnames[I],false,30));
     if UnlimitedSupply then SendStrAbort(PadStr(IntToStr(SupplyWpnCost[I]),true,6))
     else SendStrAbort(PadStr(IntToStr(SupplyWpnCost[I]*2),true,6));
     ShowStockCount(1,I);
    end;
    SendLnAbort('');
    SendLnAbort(AnsiColor(9)+'Long-Range Weapons          Crystals');
    SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~~~~~~          ~~~~~~~~'+AnsiColor(11));
    for I:=7 to 12 do begin
     if I<10 then SendStrAbort(PadStr('-['+IntToStr(I)+']  - '+handnames[I+1],false,30))
     else SendStrAbort(PadStr('-['+IntToStr(I)+'] - '+handnames[I+1],false,30));
     if UnlimitedSupply then SendStrAbort(PadStr(IntToStr(SupplyWpnCost[I+1]),true,6))
     else SendStrAbort(PadStr(IntToStr(SupplyWpnCost[I+1]*2),true,6));
     ShowStockCount(1,I+1);
    end;
   end;
   ShowCrystals;
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Buy which weapon?  é ');
   if (J>0) and (J<13) then begin
    if J>6 then inc(J);
    if (player.f77-SupplyWpnCost[J]<0) or (not UnlimitedSupply and (player.f77-SupplyWpnCost[J]*2<0)) then
     ShowAlert(
  'You don''t have that many crystals.')
    else begin
     if UnlimitedSupply then Found:=true
     else if r_r54.f0[J]>0 then Found:=true
     else begin
      Found:=false;
      ShowAlert('The Supply Room is currently out of stock for that weapon.');
     end;
     if Found then begin
      SendCRLF;
      SendStr(AnsiColor(13)+'Buy the '+AnsiColor(15)+handnames[J]+AnsiColor(13)+' for ');
      if UnlimitedSupply then SendStr(AnsiColor(15)+IntToStr(SupplyWpnCost[J])+AnsiColor(13)+' crystals?  é ')
      else SendStr(AnsiColor(15)+IntToStr(SupplyWpnCost[J]*2)+AnsiColor(13)+' crystals?  é ');
      AskYesNo(Ch,'Y');
      if Ch='Y' then begin
       Found:=false;
       if player.f132[1]=0 then begin
        player.f132[1]:=J;
        player.f134:=0;
        player.f136:=0;
        Found:=true;
       end
       else if player.f138[1]=0 then begin
        player.f138[1]:=J;
        player.f140:=0;
        player.f142:=0;
        Found:=true;
       end
       else ShowAlert('Your pack is full with two weapons.');
       if Found then begin
        if UnlimitedSupply then dec(player.f77,SupplyWpnCost[J])
        else begin
         dec(player.f77,SupplyWpnCost[J]*2);
         dec(r_r54.f0[J]);
        end;
        Delay(500);
       end;
      end;
     end;
    end;
   end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
{ SellSupplyWeapons - Sell supply weapons }
procedure SellSupplyWeapons;
var Done:boolean;                 { Loop termination flag }
 I:byte;
 Amt:longint;                     { Amount under consideration }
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
    SendStr(PadStr('1) '+handnames[player.f132[1]]+' / '+ammonames[player.f134]+' / '+IntToStr(player.f136)+
  ' Rds',false,40));
    Amt:=player.f136;
    case player.f134 of
     0: Amt:=0;
     1: Amt:=Amt*6;
     2: Amt:=Amt*17;
     3: Amt:=Amt*33;
     4: Amt:=Amt*90;
     5: Amt:=Amt*100;
    end;
    SendStr(AnsiColor(15)+IntToStr(SupplyWpnSell[player.f132[1]]+Amt));
    SendLn(' crystals');
    if player.f138[1]>0 then SendStr(AnsiColor(11))
    else SendStr(AnsiColor(3));
    SendStr(PadStr('2) '+handnames[player.f138[1]]+' / '+ammonames[player.f140]+' / '+IntToStr(player.f142)+
  ' Rds',false,40));
    Amt:=player.f142;
    case player.f140 of
     0: Amt:=0;
     1: Amt:=Amt*6;
     2: Amt:=Amt*17;
     3: Amt:=Amt*33;
     4: Amt:=Amt*90;
     5: Amt:=Amt*100;
    end;
    SendStr(AnsiColor(15)+IntToStr(SupplyWpnSell[player.f138[1]]+Amt));
    SendLn(' crystals');
    SendCRLF;
    I:=ReadNumber(AnsiColor(9)+'Sell which weapon?  é ');
    if (I>0) and (I<3) then
     case I of
      1: begin
       if player.f132[1]>0 then begin
        case player.f134 of
         0: inc(player.f77,SupplyWpnSell[player.f132[1]]);
         1: inc(player.f77,player.f136*2*3+SupplyWpnSell[player.f132[1]]);
         2: inc(player.f77,player.f136*17+SupplyWpnSell[player.f132[1]]);
         3: inc(player.f77,player.f136*33+SupplyWpnSell[player.f132[1]]);
         4: inc(player.f77,player.f136*90+SupplyWpnSell[player.f132[1]]);
         5: inc(player.f77,player.f136*110+SupplyWpnSell[player.f132[1]]);
        end;
        if not UnlimitedSupply and ((player.f132[1]<>7) and (player.f132[1]<14)) then inc(r_r54.f0[player.f132[1]]);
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
         0: inc(player.f77,SupplyWpnSell[player.f138[1]]);
         1: inc(player.f77,player.f142*2*3+SupplyWpnSell[player.f138[1]]);
         2: inc(player.f77,player.f142*17+SupplyWpnSell[player.f138[1]]);
         3: inc(player.f77,player.f142*33+SupplyWpnSell[player.f138[1]]);
         4: inc(player.f77,player.f142*90+SupplyWpnSell[player.f138[1]]);
         5: inc(player.f77,player.f142*110+SupplyWpnSell[player.f138[1]]);
        end;
        if not UnlimitedSupply and ((player.f138[1]<>7) and (player.f138[1]<14)) then inc(r_r54.f0[player.f138[1]]);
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
{ SupplyWeaponsMenu - Supply weapons menu }
procedure SupplyWeaponsMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('q'+IntToStr(player.f132[1])+'_'+IntToStr(player.f134)+'_'+IntToStr(
    player.f136)+'_'+
  IntToStr(player.f138[1])+'_'+IntToStr(player.f140)+'_'+IntToStr(player.f142))
   else begin
    SendLnAbort(AnsiColor(10)+'Supply Weapons');
    SendLnAbort(AnsiColor(2)+'~~~~~~~~~~~~~~');
    SendLnAbort(AnsiColor(15)+handnames[player.f132[1]]+' / '+ammonames[player.f134]+' / '+(IntToStr(player.f136)+
  ' Rds'));
    SendLnAbort(handnames[player.f138[1]]+' / '+ammonames[player.f140]+' / '+(IntToStr(player.f142)+' Rds'));
    SendLnAbort('');
    SendLnAbort(AnsiColor(11)+'-[B]  Buy Weapon');
    SendLnAbort('-[S]  Sell Weapon');
    SendLnAbort('');
    SendLnAbort('-[*]  Back to Supply Room');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Supply Weapons>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuySupplyWeapons;
    'S': SellSupplyWeapons;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ BuySupplyArmor - Buy supply armor }
procedure BuySupplyArmor;
var I:byte;
 J:byte;
 Ch:char;                         { Input character or menu response }
 Found:boolean;                   { Indicates a matching entry }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then begin
    if UnlimitedSupply then SendTermCmd('l0')
    else SendTermCmd('l1');
    if not UnlimitedSupply then
     for I:=1 to 4 do begin
      SendStr(AnsiGotoXY(40,I+3));
      ShowStockCount(4,I);
     end;
   end
   else begin
    SendLnAbort(AnsiColor(9)+'Armor Types           Hits     Crystals');
    SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~           ~~~~     ~~~~~~~~'+AnsiColor(11));
    for I:=1 to 4 do begin
     SendStrAbort(PadStr('-['+IntToStr(I)+']  - '+armournames[I],false,23));
     case I of
      1: SendStrAbort(PadStr('50',true,3));
      2: SendStrAbort(PadStr('80',true,3));
      3: SendStrAbort(PadStr('110',true,3));
      4: SendStrAbort(PadStr('150',true,3));
     end;
     SendStrAbort(PadStr(' ',false,7));
     if UnlimitedSupply then SendStrAbort(PadStr(IntToStr(SupplyArmorCost[I]),true,6))
     else SendStrAbort(PadStr(IntToStr(SupplyArmorCost[I]*2),true,6));
     ShowStockCount(4,I);
    end;
   end;
   ShowCrystals;
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Buy which armor?  é ');
   if (J>0) and (J<5) then
    if (player.f77-SupplyArmorCost[J]<0) or (not UnlimitedSupply and (player.f77-SupplyArmorCost[J]*2<0)) then
     ShowAlert(
  'You don''t have that many crystals.')
    else begin
     if UnlimitedSupply then Found:=true
     else if r_r54.f49[J]>0 then Found:=true
     else begin
      Found:=false;
      ShowAlert('The Supply Room is currently out of stock for that armor type.');
     end;
     if Found then begin
      SendCRLF;
      SendStr(AnsiColor(13));
      SendStr(AnsiColor(13)+'Buy the '+AnsiColor(15)+armournames[J]+AnsiColor(13)+' armor for ');
      if UnlimitedSupply then SendStr(AnsiColor(15)+IntToStr(SupplyArmorCost[J])+AnsiColor(13)+' crystals?  é ')
      else SendStr(AnsiColor(15)+IntToStr(SupplyArmorCost[J]*2)+AnsiColor(13)+' crystals?  é ');
      AskYesNo(Ch,'Y');
      if Ch='Y' then
       if player.f144[1]=0 then begin
        player.f144[1]:=J;
        case J of
         1: player.f146:=50;
         2: player.f146:=85;
         3: player.f146:=110;
         4: player.f146:=150;
        end;
        if UnlimitedSupply then dec(player.f77,SupplyArmorCost[J])
        else begin
         dec(player.f77,SupplyArmorCost[J]*2);
         dec(r_r54.f49[J]);
        end;
        Delay(500);
        J:=0;
       end
       else ShowAlert('You already have protective armor on.');
     end;
    end;
  end;
 until (J=0) or (GameOverFlag or not CommCarrier);
end;
{ SellSupplyArmor - Sell supply armor }
procedure SellSupplyArmor;
var Ch:char;                      { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
begin
 Amt:=0;
 TermLineFlags[5]:=0;
 CheckTimeLeft;
 if GameOverFlag then exit;
 if player.f144[1]>0 then begin
  SendCRLF;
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
  SendStr(AnsiColor(5));
  SendStr('Sell your armor for '+AnsiColor(15)+IntToStr(Amt)+AnsiColor(5)+' crystals?  é ');
  AskYesNo(Ch,'Y');
  if Ch='Y' then begin
   inc(player.f77,Amt);
   if not UnlimitedSupply and (player.f144[1]<5) then inc(r_r54.f49[player.f144[1]]);
   player.f144[1]:=0;
   player.f146:=0;
   SendCRLF;
   SendLn(AnsiColor(10)+'Sold!  You now have '+IntToStr(player.f77)+' water crystals.');
   PausePrompt;
  end;
 end
 else ShowAlert('You don''t have any armor to sell.');
end;
{ SupplyArmorMenu - Supply armor menu }
procedure SupplyArmorMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('k'+IntToStr(player.f144[1])+'_'+IntToStr(player.f146))
   else begin
    SendLnAbort(AnsiColor(10)+'Supply Armor');
    SendLnAbort(AnsiColor(2)+'~~~~~~~~~~~~');
    SendLnAbort(AnsiColor(15)+armournames[player.f144[1]]+' / '+IntToStr(player.f146)+' Hits');
    SendLnAbort('');
    SendLnAbort(AnsiColor(11)+'-[B]  Buy Armor');
    SendLnAbort('-[S]  Sell Armor');
    SendLnAbort('');
    SendLnAbort('-[*]  Back to Supply Room');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Supply Armor>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuySupplyArmor;
    'S': SellSupplyArmor;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ SupplyAmmoMenu - Supply ammo menu }
procedure SupplyAmmoMenu;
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
   SendLnAbort(AnsiColor(10)+'Supply Ammo/Power');
   SendLnAbort(AnsiColor(2)+'~~~~~~~~~~~~~~~~~');
   SendLnAbort(AnsiColor(15)+'1) '+handnames[player.f132[1]]+' / '+ammonames[player.f134]+' / '+(IntToStr(
  player.f136)+' Rds'));
   SendLnAbort('2) '+handnames[player.f138[1]]+' / '+ammonames[player.f140]+' / '+(IntToStr(player.f142)+' Rds'));
   SendCRLF;
   K:=ReadNumber(AnsiColor(9)+'Buy ammo/power for which weapon?  é ');
   SendCRLF;
   if (K>0) and (K<3) then begin
    if K=1 then Idx:=lo(player.f132[1])
    else Idx:=lo(player.f138[1]);
    I:=0;
    case Idx of
     1..3: ShowAlert('Ammo is not required for this weapon.');
     8,9: I:=1;
     4,5,10,11: I:=3;
     6,12,13: I:=5;
    end;
    if I>0 then begin
     SendCRLF;
     SendLn(AnsiColor(9)+'Ammo/Power        Rds    Crystals');
     SendLn(AnsiColor(1)+'~~~~~~~~~~        ~~~    ~~~~~~~~');
     case I of
      1: begin
       SendLn(AnsiColor(11)+'1)  ZZETS          50         600');
       SendLn('2)  ZZETS         100        1000');
      end;
      3: begin
       SendLn(AnsiColor(11)+'1)  Power Pack     50        1725');
       SendLn('2)  Power Pack    100        3000');
      end;
      5: begin
       SendLn(AnsiColor(11)+'1)  Cirze Supply   50        3300');
       SendLn('2)  Cirze Supply  100        6000');
      end;
     end;
     ShowCrystals;
     SendCRLF;
     J:=ReadNumber(AnsiColor(9)+'Buy which ammo/power supply?  é ');
     if (J>0) and (J<3) then begin
      if J=2 then inc(I);
      if player.f77-SupplyAmmoCost[I]>=0 then begin
       case K of
        1: begin
         if odd(I) then inc(player.f136,50)
         else inc(player.f136,100);
         case I of
          1,2: player.f134:=1;
          3,4: player.f134:=2;
          5,6: player.f134:=3;
         end;
        end;
        2: begin
         if odd(I) then inc(player.f142,50)
         else inc(player.f142,100);
         case I of
          1,2: player.f140:=1;
          3,4: player.f140:=2;
          5,6: player.f140:=3;
         end;
        end;
       end;
       dec(player.f77,SupplyAmmoCost[I]);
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
{ BuySupplyEquip - Buy supply equipment }
procedure BuySupplyEquip;
var I:byte;
 Ch:char;                         { Input character or menu response }
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
 Done:boolean;                    { Loop termination flag }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then begin
    if UnlimitedSupply then SendTermCmd('n0')
    else SendTermCmd('n1');
    if not UnlimitedSupply then begin
     for J:=1 to 12 do begin
      SendStr(AnsiGotoXY(40,J+3));
      ShowStockCount(2,J);
     end;
     SendCRLF;
    end;
    ShowEquipment(player,1,false);
    ShowCrystals;
    SendCRLF;
   end
   else begin
    SendLnAbort(AnsiColor(9)+'Equipment                 Crystals');
    SendLnAbort(AnsiColor(3)+'~~~~~~~~~                 ~~~~~~~~'+AnsiColor(11));
    for J:=1 to 12 do begin
     if J<=9 then SendStrAbort(PadStr('-['+IntToStr(J)+']  - '+itemnames[J],false,28))
     else SendStrAbort(PadStr('-['+IntToStr(J)+'] - '+itemnames[J],false,28));
     if UnlimitedSupply then SendStrAbort(PadStr(IntToStr(SupplyEquipCost[J]),true,6))
     else SendStrAbort(PadStr(IntToStr(SupplyEquipCost[J]*3),true,6));
     ShowStockCount(2,J);
    end;
    SendLnAbort('');
    ShowEquipment(player,1,false);
    ShowCrystals;
    SendCRLF;
   end;
   I:=ReadNumber(AnsiColor(9)+'Buy which equipment?  é ');
   if (I>0) and (I<13) then
    if (player.f77-SupplyEquipCost[I]<0) or (not UnlimitedSupply and (player.f77-SupplyEquipCost[I]*3<0)) then
     ShowAlert(
  'You don''t have that many crystals.')
    else begin
     if UnlimitedSupply then Found:=true
     else if r_r54.f15[I]>0 then Found:=true
     else begin
      Found:=false;
      ShowAlert('The Supply Room is currently out of stock for that equipment.');
     end;
     if Found then begin
      SendCRLF;
      SendStr(AnsiColor(13));
      SendStr('Purchase the '+AnsiColor(15)+itemnames[I]+AnsiColor(13)+' for ');
      if UnlimitedSupply then SendStr(AnsiColor(15)+IntToStr(SupplyEquipCost[I])+AnsiColor(13)+' crystals?  é ')
      else SendStr(AnsiColor(15)+IntToStr(SupplyEquipCost[I]*3)+AnsiColor(13)+' crystals?  é ');
      AskYesNo(Ch,'Y');
      if Ch='Y' then begin
       Done:=true;
       J:=1;
       repeat
        if player.f149[J]=0 then begin
         player.f149[J]:=I;
         if I=6 then player.f161[J]:=8;
         Done:=false;
         if UnlimitedSupply then dec(player.f77,SupplyEquipCost[I])
         else begin
          dec(player.f77,SupplyEquipCost[I]*3);
          dec(r_r54.f15[I]);
         end;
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
{ SellSupplyEquip - Sell supply equipment }
procedure SellSupplyEquip;
var I:byte;
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
 SlotList:Tarray_1_20_of_byte;    { Slot list }
 Line:Str80;                      { Current line of text }
begin
 I:=0;
 for J:=1 to 20 do SlotList[1]:=0;
 repeat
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
      SendLn(IntToStr(player.f161[J]*100));
     end
     else begin
      SendStr(PadStr(IntToStr(J)+') '+itemnames[player.f149[J]],false,22));
      SendLn(IntToStr(SupplyEquipSell[player.f149[J]]));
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
      inc(player.f77,player.f161[I]*100);
      player.f161[I]:=0;
     end
     else inc(player.f77,SupplyEquipSell[player.f149[I]]);
     if not UnlimitedSupply and (player.f149[I]<=12) then inc(r_r54.f15[player.f149[I]]);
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
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ SellSupplySuit - Sell supply suit }
procedure SellSupplySuit;
var Ch:char;                      { Input character or menu response }
begin
 TermLineFlags[5]:=0;
 CheckTimeLeft;
 if GameOverFlag then exit;
 if player.f148>0 then begin
  SendCRLF;
  SendStr(AnsiColor(5));
  SendStr('Sell your suit for '+AnsiColor(15)+IntToStr(SupplySuitSell[player.f148])+AnsiColor(5)+' crystals?  é ');
  AskYesNo(Ch,'Y');
  if Ch='Y' then begin
   inc(player.f77,SupplySuitSell[player.f148]);
   if not UnlimitedSupply then inc(r_r54.f47[player.f148]);
   player.f148:=0;
   SendCRLF;
   SendLn(AnsiColor(10)+'Sold!  You now have '+IntToStr(player.f77)+' water crystals.');
   PausePrompt;
  end;
 end
 else ShowAlert('You don''t have an outfit to sell.');
end;
{ BuySupplySuits - Buy supply suits }
procedure BuySupplySuits;
var I:byte;
 Ch:char;                         { Input character or menu response }
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then begin
    if UnlimitedSupply then SendTermCmd('p0')
    else SendTermCmd('p1');
    if not UnlimitedSupply then
     for J:=1 to 2 do begin
      SendStr(AnsiGotoXY(40,J+3));
      ShowStockCount(3,J);
     end;
   end
   else begin
    SendLnAbort(AnsiColor(9)+'Suits/Outfits             Crystals');
    SendLnAbort(AnsiColor(3)+'~~~~~~~~~~~~~             ~~~~~~~~'+AnsiColor(11));
    for J:=1 to 2 do begin
     SendStrAbort(PadStr('-['+IntToStr(J)+']  - '+suitnames[J],false,28));
     if UnlimitedSupply then SendStrAbort(PadStr(IntToStr(SupplySuitCost[J]),true,6))
     else SendStrAbort(PadStr(IntToStr(SupplySuitCost[J]*3),true,6));
     ShowStockCount(3,J);
    end;
   end;
   ShowCrystals;
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'Buy which Suit?  é ');
   if (I>0) and (I<3) then
    if (player.f77-SupplySuitCost[I]<0) or (not UnlimitedSupply and (player.f77-SupplySuitCost[I]*3<0)) then
     ShowAlert(
  'You don''t have that many crystals.')
    else begin
     if UnlimitedSupply then Found:=true
     else if r_r54.f47[I]>0 then Found:=true
     else begin
      Found:=false;
      ShowAlert('The Supply Room is currently out of stock for that outfit.');
     end;
     if Found then begin
      SendCRLF;
      SendStr(AnsiColor(13));
      SendStr('Purchase the '+AnsiColor(15)+suitnames[I]+AnsiColor(13)+' for ');
      if UnlimitedSupply then SendStr(AnsiColor(15)+IntToStr(SupplySuitCost[I])+AnsiColor(13)+' crystals?  é ')
      else SendStr(AnsiColor(15)+IntToStr(SupplySuitCost[I]*3)+AnsiColor(13)+' crystals?  é ');
      AskYesNo(Ch,'Y');
      if Ch='Y' then
       if player.f148=0 then begin
        player.f148:=I;
        if UnlimitedSupply then dec(player.f77,SupplySuitCost[I])
        else begin
         dec(player.f77,SupplySuitCost[I]*3);
         dec(r_r54.f47[I]);
        end;
        Delay(500);
        I:=0;
       end
       else ShowAlert('You are already wearing a suit.');
     end;
    end;
  end;
 until (I=0) or (GameOverFlag or not CommCarrier);
end;
{ SupplySuitsMenu - Supply suits menu }
procedure SupplySuitsMenu;
var Ch:char;                      { Input character or menu response }
 fill1:byte;                      { Preserve data segment spacing }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then SendTermCmd('o'+IntToStr(player.f148))
   else begin
    SendLnAbort(AnsiColor(10)+'Supply Suits');
    SendLnAbort(AnsiColor(2)+'~~~~~~~~~~~~');
    SendLnAbort(AnsiColor(15)+'Suit : '+suitnames[player.f148]);
    SendLnAbort('');
    SendLnAbort(AnsiColor(11)+'-[B]  Buy a Suit');
    SendLnAbort('-[S]  Sell a Suit');
    SendLnAbort('');
    SendLnAbort('-[*]  Back to Supply Room');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Supply Suits>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuySupplySuits;
    'S': SellSupplySuit;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ SupplyEquipMenu - Supply equipment menu }
procedure SupplyEquipMenu;
var Ch:char;                      { Input character or menu response }
 fill1:byte;                      { Preserve data segment spacing }
begin
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   if AnsiTermActive then begin
    SendTermCmd('m1');
    ShowEquipment(player,1,false);
    SendTermCmd('m2');
   end
   else begin
    SendLnAbort(AnsiColor(10)+'Supply Equipment');
    SendLnAbort(AnsiColor(2)+'~~~~~~~~~~~~~~~~');
    ShowEquipment(player,1,false);
    SendLnAbort(AnsiColor(11)+'');
    SendLnAbort('-[B]  Buy Equipment');
    SendLnAbort('-[S]  Sell Equipment');
    SendLnAbort('');
    SendLnAbort('-[*]  Back to Supply Room');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Supply Equip>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','B','S']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'B': BuySupplyEquip;
    'S': SellSupplyEquip;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ SupplyRoomMenu - Supply room menu }
procedure SupplyRoomMenu;
var Ch:char;                      { Input character or menu response }
begin
 if not UnlimitedSupply then begin
  ClearScreen;
  SendLn(AnsiColor(11)+'Due to a recent Hydrite raid on the Complex, the Supply Room is currently');
  SendLn('not active in all departments.  The damage caused by the infiltration is');
  SendLn('being assessed and will be repaired after a new Sentry Gate Guard has been');
  SendLn('purchased.');
 end;
 repeat
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   if UnlimitedSupply then ClearScreen
   else SendLnAbort('');
   if AnsiTermActive then SendTermCmd('a')
   else begin
    SendLnAbort(AnsiColor(10)+'Supply Room');
    SendLnAbort(AnsiColor(2)+'~~~~~~~~~~~'+AnsiColor(11));
    SendLnAbort('-[A]  Armor');
    SendLnAbort('-[E]  Equipment');
    SendLnAbort('-[P]  Power Supplies/Ammo');
    SendLnAbort('-[S]  Suits/Outfits');
    SendLnAbort('-[W]  Weapons');
    SendLnAbort('');
    SendLnAbort('-[I]  Supply Inventory');
    SendLnAbort('-[C]  Check');
    SendLnAbort('');
    SendLnAbort('-[*]  Back to HQ');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Supply Room>  é ');
   end;
   if TermLineFlags[5]<>0 then Ch:=upcase(AbortKeyChar)
   else
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'*','?','A','C','E','I','P','S','W']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'W': SupplyWeaponsMenu;
    'E': SupplyEquipMenu;
    'A': SupplyArmorMenu;
    'S': SupplySuitsMenu;
    'P': SupplyAmmoMenu;
    'I': InquireSupplyItem;
    'C': ShowPlayerStats(player,1,true);
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
{ SquadNameInUse - Squadron name in use }
function SquadNameInUse(TextStr:Str20):boolean;
var I:byte;
 Done:boolean;                    { Loop termination flag }
begin
 Done:=false;
 I:=0;
 repeat
  I:=I+1;
  seek(f_r57,I);
  read(f_r57,r_r57);
  if r_r57.f0=TextStr then begin
   SendCRLF;
   SendLn(AnsiColor(12)+'That is already the name of an existing Squadron.');
   Done:=true;
  end;
 until Done or (I=10);
 SquadNameInUse:=Done;
end;
{ HasSquadMembers - Has squadron members }
function HasSquadMembers:boolean;
var Done:boolean;                 { Loop termination flag }
 I:byte;
begin
 Done:=false;
 I:=0;
 repeat
  inc(I);
  seek(f_player,I);
  read(f_player,player2);
  if (length(player2.f0)>0) and ((player2.f176>0) and ((player2.f0<>player.f0) and CombineSkills(player.f176,
  player2.f176))) then Done:=true;
 until (I=TotalPlayers) or Done;
 HasSquadMembers:=Done;
end;
{ ShowSquadMembers - Show squadron members }
procedure ShowSquadMembers;
var I:byte;
 J:byte;
begin
 if player.f176<=0 then exit;
 ClearScreen;
 if player.f176>10 then I:=player.f176-10
 else I:=player.f176;
 SendLn(AnsiColor(9)+'Squadron #'+IntToStr(I)+' Members:');
 SendLn(AnsiColor(3)+'~~~~~~~~~~~~~~~~~~~');
 if player.f176>10 then SendLn(AnsiColor(1)+'þ '+AnsiColor(11)+player.f0+AnsiColor(7)+' (Leader)')
 else SendLn(AnsiColor(1)+'þ '+AnsiColor(11)+player.f0);
 for J:=1 to TotalPlayers do begin
  seek(f_player,J);
  read(f_player,player2);
  if (length(player2.f0)>0) and ((player2.f176>0) and ((player2.f0<>player.f0) and CombineSkills(player.f176,
  player2.f176))) then begin
   SendStr(AnsiColor(1)+'þ '+AnsiColor(11)+player2.f0);
   if player2.f176=I+10 then SendLn(AnsiColor(7)+'   (Leader)')
   else SendCRLF;
  end;
 end;
end;
{ ListAllSquadrons - List all squadrons }
procedure ListAllSquadrons;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 ClearScreen;
 SendLn(AnsiColor(9)+'Squadrons:                    Leaders:');
 SendLn(AnsiColor(3)+'~~~~~~~~~                     ~~~~~~~'+AnsiColor(15));
 for I:=1 to 10 do begin
  seek(f_r57,I);
  read(f_r57,r_r57);
  if length(r_r57.f0)>0 then begin
   Found:=true;
   SendStr(PadStr(IntToStr(I)+') '+r_r57.f0,false,30));
   SendLn(r_r57.f21);
  end;
 end;
 if not Found then begin
  SendCRLF;
  SendLn(AnsiColor(12)+'There are no Squadrons currently formed.');
 end;
end;
{ CreateSquadron - Create squadron }
procedure CreateSquadron;
var Ch:char;                      { Input character or menu response }
 Line:Str20;                      { Current line of text }
 Buf:Str20;
 Done:boolean;                    { Loop termination flag }
 I:byte;
 J:byte;
begin
 if player.f176<>0 then exit;
 J:=0;
 I:=0;
 Done:=false;
 repeat
  inc(J);
  seek(f_r57,J);
  read(f_r57,r_r57);
  if length(r_r57.f0)=0 then begin
   I:=J;
   J:=10;
  end;
 until (I>0) or (J=10);
 if I>0 then begin
  SendCRLF;
  SendStr(AnsiColor(15)+'Do you wish to create your own Squadron?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   repeat
    SendCRLF;
    SendLn(AnsiColor(7)+'                                          [..................]');
    SendStr(AnsiColor(10)+'Enter a unique name for your Squadron.  é ');
    Buf:=UpStr(ReadLineCRLF);
    Buf:=TrimStr(Buf);
    if (length(Buf)>0) and not SquadNameInUse(Buf) then Done:=true;
   until Done or (GameOverFlag or not CommCarrier);
   if Done then begin
    Line:='';
    Done:=false;
    repeat
     SendCRLF;
     SendLn(AnsiColor(7)+'                                      [........]');
     SendStr(AnsiColor(10)+'Enter your Squadron''s Access Code.  é ');
     ReadPassword(Line,10);
    until (length(Line)>0) or (not CommCarrier or GameOverFlag);
    if length(Line)>0 then begin
     SendCRLF;
     SendLn(AnsiColor(15)+Buf+' declared as Squadron #'+IntToStr(I)+'.');
     SendCRLF;
     SendStr(AnsiColor(7));
     SendLn('Other recruits may freely join your Squadron if they have knowledge of');
     SendLn('the Squadron Access Code.');
     r_r57.f0:=Buf;
     r_r57.f21:=player.f0;
     r_r57.f42:=Line;
     r_r57.f53:=0;
     player.f176:=I+10;
     seek(f_r57,I);
     write(f_r57,r_r57);
     WriteGameLog('N','Formed '+Buf+' (Squadron #'+IntToStr(I)+')');
     PausePrompt;
    end;
   end;
  end;
 end
 else ShowAlert('A maximum of 10 Squadrons has been formed.');
end;
{ JoinSquadron - Join squadron }
procedure JoinSquadron;
var I:byte;
 J:byte;
 Line:Str20;                      { Current line of text }
 Found:boolean;                   { Indicates a matching entry }
begin
 if player.f176=0 then begin
  ListAllSquadrons;
  Found:=false;
  for I:=1 to 10 do begin
   seek(f_r57,I);
   read(f_r57,r_r57);
   if length(r_r57.f0)>0 then Found:=true;
  end;
  if Found then begin
   SendCRLF;
   J:=ReadNumber(AnsiColor(9)+'Recruit to which Squadron?  é ');
   if (J>0) and (J<10) then begin
    seek(f_r57,J);
    read(f_r57,r_r57);
    if length(r_r57.f0)>0 then begin
     SendCRLF;
     SendStr(AnsiColor(11)+'Enter their Squadron Access Code.  é ');
     ReadPassword(Line,10);
     if length(Line)>0 then
      if Line<>r_r57.f42 then begin
       SendCRLF;
       SendStr(AnsiColor(12));
       SendLn('Invalid Access Code for Squadron #'+IntToStr(J)+'.');
       WriteGameLog('N','Invalid Access Code for Squadron #'+IntToStr(J));
       PausePrompt;
      end
      else begin
       SendCRLF;
       SendLn(AnsiColor(15)+'Valid Access Code.  You are now a member of Squadron #'+IntToStr(J)+'!');
       player.f176:=J;
       seek(f_r57,J);
       read(f_r57,r_r57);
       LogBulletin(#16,'',r_r57.f21,player.f0);
       PausePrompt;
      end;
    end
    else ShowAlert('That Squadron does not exist.');
   end;
  end
  else PausePrompt;
 end
 else ShowAlert('You already belong to a Squadron.');
end;
{ LeaveSquadron - Leave squadron }
procedure LeaveSquadron;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 if player.f176<=0 then exit;
 if player.f176<10 then begin
  SendCRLF;
  SendStr(AnsiColor(12)+'Are you sure you want to disband from this Squadron?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   SendCRLF;
   SendStr(AnsiColor(15));
   SendLn('You are no longer a soldier in Squadron #'+IntToStr(player.f176)+'.');
   WriteGameLog('N','Disbanded from Squadron #'+IntToStr(player.f176));
   seek(f_r57,player.f176);
   read(f_r57,r_r57);
   LogBulletin(#17,'',r_r57.f21,player.f0);
   for I:=1 to 40 do
    if (bases[I].f32=player.f0) and (bases[I].f54=player.f176) then begin
     SendCRLF;
     SendStr(AnsiColor(12));
     SendLn('The Base of "'+bases[I].f0+'" has been disclaimed from Squadron #'+IntToStr(player.f176)+
  ' access.');
     WriteGameLog('N',bases[I].f0+' disclaimed from Squadron #'+IntToStr(player.f176));
     bases[I].f54:=0;
    end;
   player.f176:=0;
   PausePrompt;
  end;
 end
 else begin
  SendCRLF;
  SendStr(AnsiColor(14));
  SendLn('If you wish to disband your Squadron, you must do so through the Leader');
  SendLn('Menu.');
  PausePrompt;
 end;
end;
{ DisbandSquadron - Disband squadron }
procedure DisbandSquadron;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 SendCRLF;
 SendStr(AnsiColor(12)+'Do you want to disband the entire Squadron?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 SendCRLF;
 SendLn(AnsiColor(15)+'Squadron #'+IntToStr(player.f176-10)+' has been disbanded.');
 SendCRLF;
 WriteGameLog('N','Disbanded Squadron #'+IntToStr(player.f176-10)+' entirely');
 for I:=1 to TotalPlayers do begin
  seek(f_player,I);
  read(f_player,player2);
  if player2.f176=player.f176-10 then begin
   SendLn(AnsiColor(5)+'Removing/Informing -- '+AnsiColor(12)+player2.f0);
   player2.f176:=0;
   LogBulletin(#18,'',player2.f0,player.f0);
   seek(f_player,I);
   write(f_player,player2);
  end;
 end;
 PausePrompt;
 player.f176:=0;
 for I:=1 to 10 do begin
  seek(f_r57,I);
  read(f_r57,r_r57);
  if r_r57.f21=player.f0 then begin
   r_r57.f0:='';
   r_r57.f21:='';
   r_r57.f42:='';
   player.f77:=player.f77+r_r57.f53;
   r_r57.f53:=0;
   seek(f_r57,I);
   write(f_r57,r_r57);
  end;
 end;
end;
{ ChangeSquadCode - Change squadron code }
procedure ChangeSquadCode;
var Ch:char;                      { Input character or menu response }
 Line:Str20;                      { Current line of text }
begin
 SendCRLF;
 SendStr(AnsiColor(12)+'Do you want to change the Squadron Access Code?  é ');
 AskYesNo(Ch,'N');
 if Ch<>'Y' then exit;
 repeat
  SendCRLF;
  SendLn(AnsiColor(7)+'                                       [........]');
  SendStr(AnsiColor(10)+'Enter the new Squadron Access Code.  é ');
  ReadPassword(Line,10);
 until (length(Line)>0) or (not CommCarrier or GameOverFlag);
 if length(Line)<=0 then exit;
 SendCRLF;
 SendCRLF;
 SendStr(AnsiColor(15));
 SendLn('Access Code has now been changed.  It is optional to inform other Squadron');
 SendLn('members of this change.');
 seek(f_r57,player.f176-10);
 read(f_r57,r_r57);
 r_r57.f42:=Line;
 seek(f_r57,player.f176-10);
 write(f_r57,r_r57);
 PausePrompt;
end;
{ KickSquadMember - Kick squadron member }
procedure KickSquadMember;
var Line:Str20;                   { Current line of text }
begin
 if HasSquadMembers then begin
  ShowSquadMembers;
  SendCRLF;
  SendCRLF;
  SendStr(AnsiColor(15)+'Remove which recruit from the Squadron?  é ');
  Line:=UpStr(ReadLineCRLF);
  Line:=TrimStr(Line);
  if (length(Line)>0) and (Line<>player.f0) then
   if not FindPlayerByName(true,Line) then ShowAlert('That recruit is not on the roster.')
   else begin
    seek(f_player,OpponentRecNum);
    read(f_player,player2);
    if player2.f176=player.f176-10 then begin
     player2.f176:=0;
     WriteGameLog('N','Removed '+player2.f0+' from Squadron #'+IntToStr(player.f176-10));
     SendCRLF;
     SendLn(AnsiColor(15)+player2.f0+' has been removed from the Squadron.');
     LogBulletin(#19,'',player2.f0,player.f0);
     seek(f_player,OpponentRecNum);
     write(f_player,player2);
     PausePrompt;
    end
    else ShowAlert('That recruit is not a member of your Squadron.');
   end;
 end
 else ShowAlert('There are no current members.');
end;
{ SquadLeaderMenu - Squadron leader menu }
procedure SquadLeaderMenu;
var I:byte;
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   SendLn(AnsiColor(10)+'Squadron #'+IntToStr(player.f176-10)+' Leader Menu');
   SendLn(AnsiColor(2)+'~~~~~~~~~~~~~~~~~~~~~~~'+AnsiColor(11));
   SendLnAbort('-[1]  Show all Squadron names/leaders');
   SendLnAbort('-[2]  Show Squadron #'+IntToStr(player.f176-10)+' Members');
   SendCRLF;
   SendLnAbort('-[3]  Disband Squadron');
   SendLnAbort('-[4]  Disband Squadron Member');
   SendLnAbort('-[5]  Change Squadron Access Code');
   SendCRLF;
   I:=ReadNumber(AnsiColor(9)+'-<Leader>  é ');
   if I>0 then
    case I of
     1: begin
      ListAllSquadrons;
      PausePrompt;
     end;
     2: begin
      if HasSquadMembers then ShowSquadMembers
      else begin
       SendCRLF;
       SendLn(AnsiColor(12)+'No current members in your Squadron.');
      end;
      PausePrompt;
     end;
     3: DisbandSquadron;
     4: KickSquadMember;
     5: ChangeSquadCode;
    end;
  end;
 until (I=0) or ((player.f176=0) or (GameOverFlag or not CommCarrier));
end;
{ SquadronsMenu - Squadrons menu }
procedure SquadronsMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  CheckTimeLeft;
  if not GameOverFlag then begin
   ClearScreen;
   TermLineFlags[5]:=0;
   if AnsiTermActive then SendTermCmd('s'+IntToStr(player.f176))
   else begin
    SendLn(AnsiColor(10)+'Squadrons Menu');
    SendLn(AnsiColor(2)+'~~~~~~~~~~~~~~'+AnsiColor(11));
    SendLn('-[S]  Show Squadrons/Leaders');
    if player.f176>0 then SendLn('-[M]  Show Squadron Members');
    SendCRLF;
    if player.f176=0 then SendLn('-[D]  Declare a Squadron')
    else if player.f176<10 then SendLn('-[Q]  Quit your Squadron')
    else SendLn('-[L]  Leader Options');
    if player.f176=0 then SendLn('-[R]  Recruit to a Squadron');
    SendCRLF;
    SendLn('-[*]  Return to HQ');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Squadrons>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','?','D','L'..'M','Q'..'S']) or (GameOverFlag or not CommCarrier);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'S': begin
     ListAllSquadrons;
     PausePrompt;
    end;
    'M': begin
     if player.f176>0 then begin
      if HasSquadMembers then ShowSquadMembers
      else begin
       SendCRLF;
       SendLn(AnsiColor(12)+'No current members in your Squadron.');
      end;
      PausePrompt;
     end;
    end;
    'L': if player.f176>10 then SquadLeaderMenu;
    'D': CreateSquadron;
    'R': JoinSquadron;
    'Q': if player.f176>0 then LeaveSquadron;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
end.
