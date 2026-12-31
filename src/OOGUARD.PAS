{ =========================================================================== }
{  OOGUARD.PAS                                                                }
{  Complex Gate Guard upgrades and model purchasing                           }
{ =========================================================================== }
unit OOGUARD;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
const
 cybernames:array[1..7] of Str20=('CyberVex I','CyberVex II','CyberVex III','CyberVex IV','CyberVex V','CyberVex VI',
  'CyberVex VII');
procedure UpgradeGateGuard(var PlrRec:TPlayer);
procedure BuyNewGateGuard(var PlrRec:TPlayer);
implementation
uses OOLIB,OOIO;
{ UpgradeGateGuard - Upgrade gate guard }
procedure UpgradeGateGuard(var PlrRec:TPlayer);
var I:byte;
 J:byte;
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 Ch:char;                         { Input character or menu response }
begin
 ClearScreen;
 SendLn(AnsiColor(11)+'The Gate Guard is currently a '+PlrRec.f21+' model.');
 SendCRLF;
 SendLn(AnsiColor(9)+'     Guard Model             Crystals');
 SendLn(AnsiColor(3)+'     ~~~~~~~~~~~             ~~~~~~~~'+AnsiColor(11));
 for I:=1 to 7 do begin
  if I<=PlrRec.f85 then SendStr(AnsiColor(8))
  else SendStr(AnsiColor(11));
  SendStr(PadStr('-['+IntToStr(I)+'] '+cybernames[I],false,30));
  Total:=(I-PlrRec.f85)*105000;
  if I<=PlrRec.f85 then SendLn('úúúúúú')
  else SendLn(IntToStr(Total));
 end;
 if PlrRec.f85=7 then ShowAlert('This top-of-the-line model can not be upgraded.')
 else begin
  ShowCrystals;
  SendCRLF;
  J:=ReadNumber(AnsiColor(9)+'Upgrade to which model?  é ');
  if (J>=PlrRec.f85+1) and (J<=7) then begin
   Amt:=(J-PlrRec.f85)*105000;
   if player.f77<Amt then ShowAlert('You don''t have that many crystals!')
   else begin
    SendCRLF;
    SendStr(AnsiColor(13));
    SendStr('Upgrade to a model '+AnsiColor(15)+cybernames[J]+AnsiColor(13)+' guard for ');
    SendStr(AnsiColor(15)+IntToStr(Amt)+AnsiColor(13)+' crystals?  é ');
    AskYesNo(Ch,'N');
    if Ch<>'Y' then exit;
    SendCRLF;
    player.f77:=player.f77-Amt;
    SendStr(AnsiColor(10)+'Upgrading Gate Guard...');
    Delay(3000);
    SendLn(' Modifications complete!');
    PausePrompt;
    PlrRec.f85:=J;
    case J of
     2: PlrRec.f21:='CYBERVEX II';
     3: PlrRec.f21:='CYBERVEX III';
     4: PlrRec.f21:='CYBERVEX IV';
     5: PlrRec.f21:='CYBERVEX V';
     6: PlrRec.f21:='CYBERVEX VI';
     7: PlrRec.f21:='CYBERVEX VII';
    end;
    PlrRec.f93:=PlrRec.f21;
    PlrRec.f131:=0;
    PlrRec.f87[1]:=10;
    PlrRec.f89:=10;
    PlrRec.f91:=0;
    with PlrRec do begin
     case J of
      1: f119:=25;
      2: f119:=30;
      3: f119:=35;
      4: f119:=40;
      5: f119:=45;
      6: f119:=55;
      7: f119:=65;
     end;
    end;
    PlrRec.f118[1]:=PlrRec.f119;
    PlrRec.f120[1]:=PlrRec.f118[1];
    PlrRec.f121:=PlrRec.f120[1];
    PlrRec.f124:=PlrRec.f119;
    PlrRec.f122[1]:=PlrRec.f124;
    WriteGameLog('N','Upgraded Gate Guard to model '+PlrRec.f21);
    seek(f_player,0);
    write(f_player,PlrRec);
   end;
  end;
 end;
end;
{ BuyNewGateGuard - Buy new gate guard }
procedure BuyNewGateGuard(var PlrRec:TPlayer);
var I:byte;
 Ch:char;                         { Input character or menu response }
 Amt:longint;                     { Amount under consideration }
 J:byte;
begin
 ClearScreen;
 SendCRLF;
 SendLn(AnsiColor(9)+'     Guard Model            Crystals');
 SendLn(AnsiColor(3)+'     ~~~~~~~~~~~            ~~~~~~~~');
 SendLn(AnsiColor(11)+'-[1] CyberVex I              105,000');
 SendLn(AnsiColor(11)+'-[2] CyberVex II             210,000');
 SendLn(AnsiColor(11)+'-[3] CyberVex III            315,000');
 SendLn(AnsiColor(11)+'-[4] CyberVex IV             420,000');
 SendLn(AnsiColor(11)+'-[5] CyberVex V              525,000');
 SendLn(AnsiColor(11)+'-[6] CyberVex VI             630,000');
 SendLn(AnsiColor(11)+'-[7] CyberVex VII            735,000');
 ShowCrystals;
 SendCRLF;
 I:=ReadNumber(AnsiColor(9)+'Buy which model?  é ');
 if I<=0 then exit;
 if I>=8 then exit;
 Amt:=I*105000;
 if player.f77<Amt then ShowAlert('You don''t have that many crystals!')
 else begin
  SendCRLF;
  SendStr(AnsiColor(13)+'Purchase new Gate Guard for ');
  SendStr(AnsiColor(15)+IntToStr(Amt)+AnsiColor(13)+' crystals?  é ');
  AskYesNo(Ch,'N');
  if Ch<>'Y' then exit;
  SendCRLF;
  player.f77:=player.f77-Amt;
  SendStr(AnsiColor(11)+'Constructing Gate Guard...');
  Delay(3000);
  SendLn(AnsiColor(14)+' Completed, and ready for Complex defense!');
  Delay(2000);
  SendCRLF;
  SendLn(AnsiColor(15)+'As the new robot is installed, waivers are cleared to restock the');
  SendLn('Supply Room in Head Quarters.');
  assign(f_r54,DataPath+supplyfn);
  rewrite(f_r54);
  for J:=1 to 15 do r_r54.f0[J]:=0;
  for J:=1 to 32 do r_r54.f15[J]:=0;
  for J:=1 to 2 do r_r54.f47[J]:=0;
  for J:=1 to 5 do r_r54.f49[J]:=0;
  write(f_r54,r_r54);
  close(f_r54);
  PausePrompt;
  with PlrRec do begin
   f0:='GATE GUARD';
   f85:=I;
   case I of
    1: f21:='CYBERVEX I';
    2: f21:='CYBERVEX II';
    3: f21:='CYBERVEX III';
    4: f21:='CYBERVEX IV';
    5: f21:='CYBERVEX V';
    6: f21:='CYBERVEX VI';
    7: f21:='CYBERVEX VII';
   end;
   f52:='UNKNOWN›ž';
   f63:=false;
   f64:=true;
   f65:=true;
   f66:=false;
   f67:=900;
   f69:=1;
   f70:=0;
   for J:=1 to 3 do f71[J]:=0;
   f77:=0;
   f81:=0;
   f86:=f85;
   f93:=f21;
   f114:=0;
   f115:=0;
   f116:=0;
   case I of
    1: f119:=25;
    2: f119:=30;
    3: f119:=35;
    4: f119:=40;
    5: f119:=45;
    6: f119:=55;
    7: f119:=65;
   end;
   f118[1]:=f119;
   f121:=f118[1];
   f120[1]:=f121;
   for J:=1 to 2 do f122[J]:=f118[J];
   for J:=1 to 2 do f126[J]:=100;
   f130:=0;
   f87[1]:=10;
   f89:=10;
   f91:=0;
   f131:=0;
   for J:=1 to 3 do f132[J]:=0;
   for J:=1 to 3 do f138[J]:=0;
   f132[1]:=GuardStartWpn1;
   case GuardStartWpn1 of
    4,5: f134:=2;
    6: f134:=3;
   end;
   if f132[1]>3 then f136:=100;
   if f132[1]<4 then begin
    f132[1]:=4;
    f134:=2;
    f136:=100;
   end;
   f138[1]:=GuardStartWpn2;
   case GuardStartWpn2 of
    8,9: f140:=1;
    10,11: f140:=2;
    12,13: f140:=3;
   end;
   if f138[1]>3 then f142:=100;
   if f138[1]<10 then begin
    f138[1]:=10;
    f140:=2;
    f142:=100;
   end;
   for J:=1 to 2 do f144[J]:=0;
   f144[1]:=GuardStartArmor;
   if f144[1]<2 then f144[1]:=2;
   case f144[1] of
    1: f146:=50;
    2: f146:=85;
    3: f146:=110;
    4: f146:=150;
   end;
   for J:=1 to 12 do f149[J]:=0;
   f149[1]:=24;
   f148:=0;
   for J:=1 to 12 do f161[J]:=0;
   f173:=0;
   f175:=10;
   f176:=0;
   f177:=0;
   f181:=0;
   f117:=0;
   for J:=1 to 9 do f185[J]:=0;
   f216:=0;
  end;
  WriteGameLog('N','Purchased a new Gate Guard, model '+PlrRec.f21);
  UnlimitedSupply:=true;
  seek(f_player,0);
  write(f_player,PlrRec);
 end;
end;
end.
