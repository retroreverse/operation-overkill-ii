{ =========================================================================== }
{  OOINVEN.PAS                                                                }
{  Inventory pickup/drop, field map rendering, and status HUD                 }
{ =========================================================================== }
unit OOINVEN;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
function CountGroundItems(Num:byte; Idx:byte; Mode:byte):boolean;
function IsItemAtPlayer(Num:integer):boolean;
procedure PickupNearbyItem(Num:byte);
procedure DropItemMenu;
procedure ApplyDiseaseTick(Num:byte);
procedure ShowDeathBanner;
procedure ShowAssistHelp;
procedure CheckLowHealthWarn(Num:byte; Flag:boolean);
function IsLowLevelRecruit:boolean;
procedure CheckRadiationTick;
procedure ClearScanGrid;
procedure UpdateTermHP;
function FormatMapCoord(Num:byte; Amt:longint):Str15;
function IsInStormArea(Num:byte; Idx:byte; Mode:byte):boolean;
procedure DrawLocalMap;
procedure DrawStatusHud;
procedure ScanLocalArea(Ch:char; Num:byte; Idx:byte; Flag:boolean; Mode:byte);
implementation
uses OOLIB,OODISP,OODATE,OOIO,OOCOMM;
procedure ShowInvenError(TextStr:Str80; var Num:byte); forward;
procedure ClearGroundItem(Num:integer); forward;
function FindBaseAtPos(var Num:byte; Idx:byte; Mode:byte; PosX:byte):boolean; forward;
function IsShipAtPos(Num:byte; Idx:byte; Mode:byte):boolean; forward;
function FindPlayerAtPos(Num:byte; Idx:byte; Mode:byte):boolean; forward;
function IsMonster1AtPos(Num:byte; Idx:byte; Mode:byte):boolean; forward;
function IsMonster2AtPos(Num:byte; Idx:byte; Mode:byte):boolean; forward;
function GetSpecialTileGlyph(Num:byte; Idx:byte; TextStr:Str2; Mode:byte):Str2; forward;
procedure SetDailyAnsiColor; forward;
procedure SendMapTileColor(Ch:char); forward;
function IsOutOfBounds(Num:byte; Idx:byte):boolean; forward;
function GetTerrainLegend(Num:byte; Flag:boolean; Enabled:boolean):Str80; forward;
procedure RenderMapCell(var Num:byte; Idx:byte; Mode:byte; Ch:char; PosX:byte); forward;
{ CollectLegendFlags - Collect legend flags }
procedure CollectLegendFlags(var SlotList:Tarray_1_40_of_boolean; Num:byte; Idx:byte; Flag:boolean; Ch:char;
 Mode:byte); forward;
procedure NextLegendLine(var SlotList:Tarray_1_40_of_boolean; Flag:boolean); forward;
function HasLegendFlags(SlotList:Tarray_1_40_of_boolean):boolean; forward;
procedure DrawMapCell(Num:byte; Idx:byte; Ch:char; Mode:byte); forward;
{ ShowInvenError - Show inventory error }
procedure ShowInvenError(TextStr:Str80; var Num:byte);
begin
 SendCRLF;
 SendLn(AnsiColor(12)+TextStr);
 Delay(1000);
 inc(Num,2);
 MarkTermLines(9,Num);
 ClearTermLines;
end;
{ CountGroundItems - Count ground items }
function CountGroundItems(Num:byte; Idx:byte; Mode:byte):boolean;
var I:integer;
 J:integer;
 Done:boolean;                    { Loop termination flag }
begin
 if Mode=2 then begin
  J:=300;
  I:=BaseItemCount+300+1;
 end
 else begin
  J:=0;
  I:=TotalItems+1;
 end;
 Done:=false;
 repeat
  inc(J);
  if (armptr[J]^.f7=player.f114) and ((armptr[J]^.f5=Num) and ((armptr[J]^.f6=Idx) and (armptr[J]^.f8=Mode))) then
   Done:=
  true;
 until Done or (J=I);
 if (Num=player.f115) and (Idx=player.f116) then scan.f21[2]:=ord(Done);
 CountGroundItems:=Done;
end;
{ ClearGroundItem - Clear ground item }
procedure ClearGroundItem(Num:integer);
begin
 armptr[Num]^.f0:='0';
 armptr[Num]^.f1:=0;
 armptr[Num]^.f5:=0;
 armptr[Num]^.f6:=0;
 armptr[Num]^.f7:=0;
 armptr[Num]^.f8:=1;
 armptr[Num]^.f9:=0;
 armptr[Num]^.f11:=0;
end;
{ IsItemAtPlayer - Is item at player }
function IsItemAtPlayer(Num:integer):boolean;
begin
 if (armptr[Num]^.f5=player.f115) and ((armptr[Num]^.f6=player.f116) and ((armptr[Num]^.f7=player.f114) and (
  armptr[Num]^.f8=player.f117))) then IsItemAtPlayer:=true
 else IsItemAtPlayer:=false;
end;
{ PickupNearbyItem - Pickup nearby item }
procedure PickupNearbyItem(Num:byte);
var TmpStr:string[60];
 Col:integer;                     { Col }
 Row:integer;                     { Row }
 I2:integer;
 I3:integer;
 I4:integer;
 I5:integer;
 SlotList:array[1..27] of TPair;  { Slot list }
 ItemList:array[27..38] of TPair; { Item list }
 RankList:array[39..41] of integer; { Rank list }
 WorkArr:array[42..86] of TPair;  { Work arr }
 Total:longint;                   { Running total }
 Cost:longint;                    { Cost }
 Done2:boolean;                   { Done2 }
 NameStr:Str80;                   { Name text }
 Flags:Tarray_1_20_of_byte;       { Flags }
 I6:byte;
 { Test for an item within reach of the player. }
 function HasNearbyItem:boolean;
 var Tmp:word;
  Valid:boolean;                  { Valid }
 begin
  Valid:=true;
  Tmp:=I4-1;
  repeat
   inc(Tmp);
   if IsItemAtPlayer(Tmp) and ((armptr[Tmp]^.f0='E') and ((I2-41=armptr[Tmp]^.f1) and (armptr[Tmp]^.f9<8))) then
    Valid:=false;
  until not Valid or (Tmp=I3);
  HasNearbyItem:=Valid;
 end;
 { List the items within reach of the player. }
 procedure ShowNearbyItems;
 var Tmp:integer;
 begin
  for Tmp:=1 to 26 do SlotList[Tmp].a:=0;
  for Tmp:=27 to 38 do ItemList[Tmp].a:=0;
  for Tmp:=39 to 41 do RankList[Tmp]:=0;
  for Tmp:=42 to 86 do WorkArr[Tmp].a:=0;
  Cost:=0;
  if player.f117=2 then begin
   I3:=BaseItemCount;
   I4:=300;
  end
  else begin
   I3:=TotalItems;
   I4:=0;
  end;
  for Tmp:=I4+1 to I3 do
   if IsItemAtPlayer(Tmp) then
    case armptr[Tmp]^.f0 of
     'W': begin
      inc(SlotList[word(armptr[Tmp]^.f1)].a);
      SlotList[word(armptr[Tmp]^.f1)].b:=Tmp;
     end;
     'A': begin
      inc(ItemList[armptr[Tmp]^.f1+26].a);
      ItemList[armptr[Tmp]^.f1+26].b:=Tmp;
     end;
     'S': inc(RankList[armptr[Tmp]^.f1+38]);
     'E': begin
      inc(WorkArr[armptr[Tmp]^.f1+41].a);
      WorkArr[armptr[Tmp]^.f1+41].b:=Tmp;
     end;
     'C': Cost:=armptr[Tmp]^.f1;
    end;
 end;
begin
 for I5:=1 to 20 do Flags[I5]:=0;
 I6:=TermCursorRow;
 repeat
  if NeedRedrawMap and (player.f64 and (player.f117=1)) then DrawLocalMap;
  if player.f117=2 then begin
   I3:=BaseItemCount;
   I4:=300;
  end
  else begin
   I3:=TotalItems;
   I4:=0;
  end;
  CheckTimeLeft;
  if not GameOverFlag then begin
   TermLineFlags[5]:=0;
   I5:=0;
   if Num=2 then
    if CountGroundItems(player.f115,player.f116,player.f117) then I5:=0
    else I5:=1;
   if player.f64 and ((Num=1) and ((player.f117<>3) and (player.f117<>2))) then begin
    MarkTermLines(9,I6);
    ClearTermLines;
    SendStr(AnsiGotoXY(1,9));
   end;
   if (Flags[1]=0) and (I5=0) then begin
    SendCRLF;
    if player.f117<>2 then begin
     SendLn(AnsiColor(15)+'Nearby Items:');
     SendLn(AnsiColor(4)+'~~~~~~~~~~~~'+AnsiColor(3));
    end
    else begin
     SendLn(AnsiColor(15)+'Storage Items:');
     SendLn(AnsiColor(4)+'~~~~~~~~~~~~~'+AnsiColor(3));
    end;
   end;
   I6:=12;
   SlotList[27].a:=0;
   ShowNearbyItems;
   for I5:=1 to 26 do
    if SlotList[I5].a>0 then begin
     inc(SlotList[27].a);
     if Flags[1]=0 then begin
      if I5<10 then TmpStr:=' '
      else TmpStr:='';
      if SlotList[I5].a=1 then begin
       if (armptr[SlotList[I5].b]^.f1<=3) or (armptr[SlotList[I5].b]^.f1>=16) then TmpStr:=IntToStr(I5)+') '+TmpStr+
        handnames[word(
  armptr[SlotList[I5].b]^.f1)]
       else TmpStr:=IntToStr(I5)+') '+TmpStr+handnames[word(armptr[SlotList[I5].b]^.f1)]+'/'+
  ammonames[armptr[SlotList[I5].b]^.f11]+'/'+IntToStr(armptr[SlotList[I5].b]^.f9)+' Rds';
       if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr(TmpStr,false,40))
       else begin
        inc(I6);
        SendLnAbort(TmpStr);
       end;
      end
      else begin
       TmpStr:=IntToStr(I5)+') '+TmpStr+handnames[I5]+' ('+AnsiColor(11)+IntToStr(SlotList[I5].a)+AnsiColor(3)+')';
       if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr(TmpStr,false,40))
       else begin
        inc(I6);
        SendLnAbort(TmpStr);
       end;
      end;
     end;
    end;
   for I5:=27 to 38 do
    if ItemList[I5].a>0 then begin
     inc(SlotList[27].a);
     if Flags[1]=0 then
      if ItemList[I5].a=1 then begin
       TmpStr:=IntToStr(I5)+') '+armournames[word(armptr[ItemList[I5].b]^.f1)]+'/'+IntToStr(
        armptr[ItemList[I5].b]^.f9)+
  ' Hits';
       if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr(TmpStr,false,40))
       else begin
        inc(I6);
        SendLnAbort(TmpStr);
       end;
      end
      else begin
       TmpStr:=IntToStr(I5)+') '+armournames[I5-26]+' ('+AnsiColor(11)+IntToStr(ItemList[I5].a)+AnsiColor(3)+')';
       if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr(TmpStr,false,40))
       else begin
        inc(I6);
        SendLnAbort(TmpStr);
       end;
      end;
    end;
   for I5:=39 to 41 do
    if RankList[I5]>0 then begin
     inc(SlotList[27].a);
     if Flags[1]=0 then begin
      TmpStr:=IntToStr(I5)+') '+suitnames[I5-38]+' ('+AnsiColor(11)+IntToStr(RankList[I5])+AnsiColor(3)+')';
      if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr(TmpStr,false,40))
      else begin
       inc(I6);
       SendLnAbort(TmpStr);
      end;
     end;
    end;
   for I5:=42 to 86 do
    if WorkArr[I5].a>0 then begin
     inc(SlotList[27].a);
     if Flags[1]=0 then begin
      TmpStr:=IntToStr(I5)+') '+itemnames[I5-41];
      if (I5=47) and (WorkArr[I5].a=1) then TmpStr:=TmpStr+'  <'+AnsiColor(7)+IntToStr(armptr[WorkArr[I5].b]^.f9)+
       AnsiColor(
  3)+'>'
      else if WorkArr[I5].a>1 then TmpStr:=TmpStr+' ('+AnsiColor(11)+IntToStr(WorkArr[I5].a)+AnsiColor(3)+')';
      if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr(TmpStr,false,40))
      else begin
       inc(I6);
       SendLnAbort(TmpStr);
      end;
     end;
    end;
   if Cost>0 then begin
    inc(SlotList[27].a);
    if Flags[1]=0 then
     if odd(lo(SlotList[27].a)) then SendStrAbort(PadStr('87) '+IntToStr(Cost)+' crystals',false,40))
     else begin
      inc(I6);
      SendLnAbort('87) '+IntToStr(Cost)+' crystals');
     end;
   end;
   if Flags[1]=0 then begin
    if odd(lo(SlotList[27].a)) then begin
     inc(I6);
     SendCRLF;
    end;
    if SlotList[27].a=0 then begin
     if Num<>2 then SendLn('No items here.');
     if Num=1 then PausePrompt;
    end;
   end;
   if (Num=1) and (SlotList[27].a>0) then begin
    if Flags[1]=0 then begin
     inc(I6,2);
     SendCRLF;
     SendStr(AnsiColor(9)+'View/Pick up which item?  È ');
     NameStr:=ReadLine;
     if (I6<=24) and player.f64 then SendCRLF
     else if not player.f64 then SendCRLF;
     if length(NameStr)>0 then ParseNumList(NameStr,Flags);
    end;
    I2:=Flags[1];
    if (I2>0) and (I2<=88) then
     case I2 of
      1..26: begin
       if SlotList[I2].a>0 then begin
        SlotList[27].b:=0;
        Col:=0;
        if (SlotList[I2].a=1) or ((I2<=3) or (I2>=16)) then begin
         Col:=SlotList[I2].b;
         if player.f132[1]=0 then SlotList[27].b:=1
         else if player.f138[1]=0 then SlotList[27].b:=2;
        end
        else begin
         if player.f64 and ((Num=1) and ((player.f117<>3) and (player.f117<>2))) then begin
          MarkTermLines(10,I6);
          ClearTermLines;
          SendStr(AnsiGotoXY(1,10));
         end
         else SendCRLF;
         inc(I6,4);
         SendLn(AnsiColor(15)+'Weapons in Detail:');
         SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~~~~');
         for I5:=I4 to I3 do
          if IsItemAtPlayer(I5) and ((armptr[I5]^.f0='W') and (I2=armptr[I5]^.f1)) then begin
           inc(I6);
           SendLn(AnsiColor(3)+IntToStr(I5)+') '+handnames[word(armptr[I5]^.f1)]+' / '+
  ammonames[armptr[I5]^.f11]+' / '+IntToStr(armptr[I5]^.f9)+' Rounds');
          end;
         SendCRLF;
         Row:=ReadNumber(AnsiColor(9)+'Pick up which weapon?  È ');
         if (Row>I4) and ((Row<=I3) and ((Row>0) and (IsItemAtPlayer(Row) and ((I2=armptr[Row]^.f1) and (
          armptr[Row]^.f0=
  'W'))))) then begin
          Col:=Row;
          if player.f132[1]=0 then SlotList[27].b:=1
          else if player.f138[1]=0 then SlotList[27].b:=2;
         end;
        end;
        if Col>0 then begin
         if SlotList[27].b>0 then begin
          if SlotList[27].b=1 then begin
           player.f132[1]:=word(armptr[Col]^.f1);
           player.f134:=armptr[Col]^.f11;
           player.f136:=armptr[Col]^.f9;
           if not player.f64 then begin
            SendCRLF;
            SendLn(AnsiColor(15)+'You now have the '+handnames[player.f132[1]]+' in your possession.');
           end;
           if player.f117=2 then WriteGameLog('N','$'+player.f0+' took '+handnames[player.f132[1]]+' from storage.');
          end
          else begin
           player.f138[1]:=word(armptr[Col]^.f1);
           player.f140:=armptr[Col]^.f11;
           player.f142:=armptr[Col]^.f9;
           if not player.f64 then begin
            SendCRLF;
            SendLn(AnsiColor(15)+'You now have the '+handnames[player.f138[1]]+' in your possession.');
           end;
           if player.f117=2 then WriteGameLog('N','$'+player.f0+' took '+handnames[player.f138[1]]+' from storage.');
          end;
          ClearGroundItem(Col);
          dec(SlotList[I2].a);
          dec(SlotList[27].a);
          FindEmptyItemSlot;
          if SlotList[I2].a=1 then ShowNearbyItems;
          if not CountGroundItems(player.f115,player.f116,player.f117) and not player.f64 then PausePrompt;
         end
         else ShowInvenError('You don''t have room for another weapon.',I6);
        end
        else ShowInvenError('That weapon is not located here.',I6);
       end
       else ShowInvenError('That weapon is not located here.',I6);
      end;
      27..38: begin
       if ItemList[I2].a>0 then begin
        Col:=0;
        if ItemList[I2].a=1 then Col:=ItemList[I2].b
        else begin
         if player.f64 and ((Num=1) and ((player.f117<>3) and (player.f117<>2))) then begin
          MarkTermLines(10,I6);
          ClearTermLines;
          SendStr(AnsiGotoXY(1,10));
         end
         else SendCRLF;
         inc(I6,4);
         SendLn(AnsiColor(15)+'Armor in Detail:');
         SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~~');
         for I5:=I4 to I3 do
          if IsItemAtPlayer(I5) and ((armptr[I5]^.f0='A') and (I2-26=armptr[I5]^.f1)) then begin
           inc(I6);
           SendLn(AnsiColor(3)+IntToStr(I5)+') '+armournames[word(armptr[I5]^.f1)]+'/'+IntToStr(
  armptr[I5]^.f9)+' Hits');
          end;
         SendCRLF;
         Row:=ReadNumber(AnsiColor(9)+'Pick up which armor?  È ');
         if (Row>I4) and ((Row<=I3) and ((Row>0) and (IsItemAtPlayer(Row) and ((I2-26=armptr[Row]^.f1) and (
  armptr[Row]^.f0='A'))))) then Col:=Row;
        end;
        if Col>0 then
         if player.f144[1]=0 then begin
          player.f144[1]:=word(armptr[Col]^.f1);
          player.f146:=armptr[Col]^.f9;
          ClearGroundItem(Col);
          dec(ItemList[I2].a);
          dec(SlotList[27].a);
          if not player.f64 then begin
           SendCRLF;
           SendLn(AnsiColor(15)+'You slip into your newly acquired '+armournames[player.f144[1]]+' armor.');
          end;
          if player.f117=2 then WriteGameLog('N','$'+player.f0+' took '+armournames[player.f144[1]]+' from storage.');
          FindEmptyItemSlot;
          if ItemList[I2].a=1 then ShowNearbyItems;
          if not CountGroundItems(player.f115,player.f116,player.f117) and not player.f64 then PausePrompt;
         end
         else ShowInvenError('You are already wearing armor.',I6);
       end
       else ShowInvenError('That armor is not located here.',I6);
      end;
      39..41: begin
       if RankList[I2]>0 then begin
        if player.f148=0 then begin
         I5:=I4;
         repeat
          inc(I5);
          if IsItemAtPlayer(I5) and ((armptr[I5]^.f0='S') and (I2-38=armptr[I5]^.f1)) then begin
           player.f148:=lo(armptr[I5]^.f1);
           ClearGroundItem(I5);
           dec(RankList[I2]);
           dec(SlotList[27].a);
           if not player.f64 then begin
            SendCRLF;
            SendLn(AnsiColor(15)+'You fit tightly into the '+suitnames[player.f148]+'.');
           end;
           if player.f117=2 then WriteGameLog('N','$'+player.f0+' took '+suitnames[player.f148]+' from storage.');
           I5:=I3;
           FindEmptyItemSlot;
           if not CountGroundItems(player.f115,player.f116,player.f117) and not player.f64 then PausePrompt;
          end;
         until I5=I3;
        end
        else ShowInvenError('You are already wearing a suit.',I6);
       end
       else ShowInvenError('There are no suits of that type here.',I6);
      end;
      42..86: begin
       if WorkArr[I2].a>0 then begin
        Done2:=false;
        Col:=0;
        if (WorkArr[I2].a>1) and ((I2=47) and not HasNearbyItem) then begin
         if player.f64 and ((Num=1) and ((player.f117<>3) and (player.f117<>2))) then begin
          MarkTermLines(10,I6);
          ClearTermLines;
          SendStr(AnsiGotoXY(1,10));
         end
         else SendCRLF;
         inc(I6,4);
         SendLn(AnsiColor(15)+'Medpacks in Detail:');
         SendLn(AnsiColor(7)+'~~~~~~~~~~~~~~~~~~');
         for I5:=I4 to I3 do
          if IsItemAtPlayer(I5) and ((armptr[I5]^.f0='E') and (I2-41=armptr[I5]^.f1)) then begin
           inc(I6);
           SendLn(AnsiColor(3)+IntToStr(I5)+') '+itemnames[word(armptr[I5]^.f1)]+'  <'+AnsiColor(7)+
  IntToStr(armptr[I5]^.f9)+AnsiColor(3)+'>');
          end;
         SendCRLF;
         Row:=ReadNumber(AnsiColor(9)+'Pick up which MedPack?  È ');
         if (Row>I4) and ((Row<=I3) and ((Row>0) and (IsItemAtPlayer(Row) and ((I2-41=armptr[Row]^.f1) and (
  armptr[Row]^.f0='E'))))) then begin
          I5:=0;
          repeat
           inc(I5);
           if player.f149[I5]=0 then begin
            player.f149[I5]:=lo(armptr[Row]^.f1);
            if player.f149[I5]=6 then player.f161[I5]:=lo(armptr[Row]^.f9);
            I5:=MaxCarrySlots(player.f118[1]);
            Done2:=true;
           end;
          until MaxCarrySlots(player.f118[1])=I5;
          if Done2 then begin
           ClearGroundItem(Row);
           dec(WorkArr[I2].a);
           dec(SlotList[27].a);
           I5:=I3;
           if not player.f64 then begin
            SendCRLF;
            SendLn(AnsiColor(15)+'You place the MedPack in your pack.');
           end;
           if player.f117=2 then WriteGameLog('N','$'+player.f0+' took MedPack from storage.');
           FindEmptyItemSlot;
           if not CountGroundItems(player.f115,player.f116,player.f117) and not player.f64 then PausePrompt;
          end
          else ShowInvenError('You don''t have any more room in your pack.',I6);
         end;
        end
        else begin
         Col:=WorkArr[I2].b;
         Row:=0;
         repeat
          inc(Row);
          if player.f149[Row]=0 then begin
           I5:=I4;
           repeat
            inc(I5);
            if IsItemAtPlayer(I5) and ((armptr[I5]^.f0='E') and (I2-41=armptr[I5]^.f1)) then begin
             Done2:=true;
             player.f149[Row]:=lo(armptr[I5]^.f1);
             if armptr[I5]^.f1=6 then player.f161[Row]:=lo(armptr[I5]^.f9);
             ClearGroundItem(I5);
             dec(WorkArr[I2].a);
             dec(SlotList[27].a);
             I5:=I3;
             if not player.f64 then begin
              SendCRLF;
              SendLn(AnsiColor(15)+'You place the '+itemnames[player.f149[Row]]+' in your pack.');
             end;
             if player.f117=2 then WriteGameLog('N','$'+player.f0+' took '+itemnames[player.f149[Row]]+
              ' from storage.');
             FindEmptyItemSlot;
             if not CountGroundItems(player.f115,player.f116,player.f117) and not player.f64 then PausePrompt;
            end;
           until I5=I3;
           Row:=MaxCarrySlots(player.f118[1]);
          end;
         until MaxCarrySlots(player.f118[1])=Row;
         if not Done2 then ShowInvenError('You don''t have any more room in your pack.',I6);
        end;
       end
       else ShowInvenError('That equipment is not located here.',I6);
      end;
      87: begin
       if Cost>0 then begin
        I5:=I4;
        repeat
         inc(I5);
         if (armptr[I5]^.f5=player.f115) and ((armptr[I5]^.f6=player.f116) and ((armptr[I5]^.f7=player.f114) and ((
  armptr[I5]^.f8=player.f117) and (armptr[I5]^.f0='C')))) then begin
          if player.f64 and ((Num=1) and ((player.f117<>3) and (player.f117<>2))) then begin
           MarkTermLines(10,I6);
           ClearTermLines;
           SendStr(AnsiGotoXY(1,10));
          end
          else SendCRLF;
          if Cost=1 then SendLn(AnsiColor(15)+'There is 1 water crystal here.')
          else SendLn(AnsiColor(15)+'There are '+IntToStr(Cost)+' water crystals here.');
          SendCRLF;
          Total:=ReadNumber(AnsiColor(10)+'Pick up how many water crystals?  È ');
          if Total<=Cost then begin
           inc(player.f77,Total);
           Cost:=Cost-Total;
           if Cost=0 then begin
            dec(SlotList[27].a);
            ClearGroundItem(I5);
           end
           else armptr[I5]^.f1:=armptr[I5]^.f1-Total;
           if (Total>0) and not player.f64 then begin
            SendCRLF;
            SendLn(AnsiColor(15)+'Quickly, you snatch up the water crystals into your pack.');
           end;
           if player.f117=2 then WriteGameLog('N','$'+player.f0+' took '+IntToStr(Total)+
  ' water crystals from storage.');
          end
          else ShowInvenError('You can''t take more crystals than are here!',I6);
          FindEmptyItemSlot;
          if not CountGroundItems(player.f115,player.f116,player.f117) and not player.f64 then PausePrompt;
          I5:=I3;
         end;
        until I5=I3;
       end
       else ShowInvenError('No water crystals can be found here.',I6);
      end;
     end;
    for I5:=1 to 19 do Flags[I5]:=Flags[I5+1];
    Flags[20]:=0;
   end
   else I2:=0;
   if (Flags[1]=0) and (Num<>0) then begin
    MarkTermLines(9,I6);
    ClearTermLines;
   end;
  end;
  if I6>25 then NeedRedrawMap:=true
  else NeedRedrawMap:=false;
 until (I2=0) or (not CountGroundItems(player.f115,player.f116,player.f117) or (GameOverFlag or not CommCarrier));
end;
{ DropItemMenu - Drop item menu }
procedure DropItemMenu;
var Line:Str80;                   { Current line of text }
 SlotList:Tarray_1_20_of_byte;    { Slot list }
 I:integer;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Num:integer;
 Amt:longint;                     { Amount under consideration }
 Code:byte;                       { Numeric result or status code }
 Buf:Str20;
begin
 for K:=1 to 20 do SlotList[K]:=0;
 repeat
  if player.f117=2 then begin
   I:=BaseItemCount;
   J:=300;
  end
  else begin
   I:=TotalItems;
   J:=0;
  end;
  TermLineFlags[5]:=0;
  if SlotList[1]=0 then begin
   ClearScreen;
   ShowPlayerWeapons(player);
   SendCRLF;
   SendStr(AnsiColor(9)+'Drop which item?  È ');
   Line:=ReadLineCRLF;
   if length(Line)>0 then ParseNumList(Line,SlotList);
  end;
  Num:=SlotList[1];
  if (Num>0) and (Num<18) then begin
   K:=J;
   Code:=0;
   repeat
    inc(K);
    if (player.f117=2) and (K=401) then begin
     SendCRLF;
     SendLn(AnsiColor(12)+'The Storage Room is completely filled with '+IntToStr(100)+' items.');
     Code:=2;
     Num:=0;
     PausePrompt;
    end
    else begin
     if armptr[K]^.f0='0' then begin
      case Num of
       1: begin
        if player.f132[1]>0 then begin
         armptr[K]^.f0:='W';
         armptr[K]^.f1:=player.f132[1];
         armptr[K]^.f11:=player.f134;
         armptr[K]^.f9:=player.f136;
         Buf:=handnames[player.f132[1]];
         player.f132[1]:=0;
         player.f134:=0;
         player.f136:=0;
         Code:=1;
        end
        else Code:=2;
       end;
       2: begin
        if player.f138[1]>0 then begin
         armptr[K]^.f0:='W';
         armptr[K]^.f1:=player.f138[1];
         armptr[K]^.f11:=player.f140;
         armptr[K]^.f9:=player.f142;
         Buf:=handnames[player.f138[1]];
         player.f138[1]:=0;
         player.f140:=0;
         player.f142:=0;
         Code:=1;
        end
        else Code:=2;
       end;
       3: begin
        if player.f144[1]>0 then begin
         Buf:=armournames[player.f144[1]];
         armptr[K]^.f0:='A';
         armptr[K]^.f1:=player.f144[1];
         armptr[K]^.f11:=0;
         armptr[K]^.f9:=player.f146;
         Code:=1;
         player.f144[1]:=0;
         player.f146:=0;
        end
        else Code:=2;
       end;
       4: begin
        if player.f148>0 then begin
         Buf:=suitnames[player.f148];
         armptr[K]^.f0:='S';
         armptr[K]^.f1:=player.f148;
         armptr[K]^.f11:=0;
         armptr[K]^.f9:=0;
         Code:=1;
         player.f148:=0;
        end
        else Code:=2;
       end;
       5..16: begin
        if player.f149[Num-4]>0 then begin
         armptr[K]^.f0:='E';
         armptr[K]^.f1:=player.f149[Num-4];
         armptr[K]^.f11:=0;
         Buf:=itemnames[player.f149[Num-4]];
         if player.f149[Num-4]=6 then begin
          armptr[K]^.f9:=player.f161[Num-4];
          player.f161[Num-4]:=0;
         end
         else armptr[K]^.f9:=0;
         player.f149[Num-4]:=0;
         Code:=1;
        end
        else Code:=2;
       end;
       17: begin
        if player.f77>0 then begin
         ShowCrystals;
         SendCRLF;
         Amt:=ReadNumber(AnsiColor(10)+'Drop how many water crystals?  È ');
         if Amt>player.f77 then begin
          SendCRLF;
          SendLn(AnsiColor(12)+'You don''t have that many crystals.');
          Code:=2;
         end
         else if Amt>0 then begin
          Idx:=J;
          repeat
           if IsItemAtPlayer(Idx) and (armptr[Idx]^.f0='C') then begin
            inc(armptr[Idx]^.f1,Amt);
            armptr[Idx]^.f9:=0;
            armptr[Idx]^.f11:=0;
            if Amt=1 then Buf:=IntToStr(Amt)+' crystal'
            else Buf:=IntToStr(Amt)+' crystals';
            dec(player.f77,Amt);
            Code:=1;
            K:=Idx;
           end;
           inc(Idx);
          until (I+1=Idx) or (Code=1);
          if Code=0 then begin
           armptr[K]^.f0:='C';
           armptr[K]^.f1:=Amt;
           armptr[K]^.f9:=0;
           armptr[K]^.f11:=0;
           if Amt=1 then Buf:=IntToStr(Amt)+' crystal'
           else Buf:=IntToStr(Amt)+' crystals';
           dec(player.f77,Amt);
           Code:=1;
          end;
         end
         else Code:=2;
        end
        else Code:=2;
       end;
      end;
      if Code=1 then begin
       armptr[K]^.f5:=player.f115;
       armptr[K]^.f6:=player.f116;
       armptr[K]^.f7:=player.f114;
       armptr[K]^.f8:=player.f117;
       SendCRLF;
       SendLn(AnsiColor(11)+'You have dropped the '+Buf+'.');
       if player.f117=2 then WriteGameLog('N','$'+player.f0+' dropped '+Buf+' into storage');
      end;
      for Idx:=1 to 19 do SlotList[Idx]:=SlotList[Idx+1];
      SlotList[20]:=0;
      if not HasAnySlot(SlotList) and (Code=1) then PausePrompt;
     end;
     if (K=301) and ((Code=0) and (player.f117<>2)) then begin
      K:=J;
      ShowDeathBanner;
     end;
    end;
   until (Code=1) or (Code=2);
  end
  else Num:=0;
  FindEmptyItemSlot;
 until (Num=0) or (not CommCarrier or GameOverFlag);
end;
{ ApplyDiseaseTick - Apply disease tick }
procedure ApplyDiseaseTick(Num:byte);
var I:byte;
begin
 if player.f131<=0 then exit;
 if RandByte(100)>10 then exit;
 if RandByte(145)<player.f118[1] then exit;
 if player.f64 and (Num=1) then begin
  SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,2);
 end;
 if Num<>3 then begin
  SendCRLF;
  if AnsiTermActive then SendTermCmd('$A');
  if player.f131=10 then SendLn(AnsiColor(12)+'Poison streaks through your veins!')
  else SendLn(AnsiColor(6)+'The disease of '+diseasenames[player.f131]+' becomes inflamed and aggravates you.');
 end;
 case player.f131 of
  1,10: dec(player.f122[1]);
  2: dec(player.f122[1],RandInt(2));
  3,4: dec(player.f122[1],RandInt(3));
  5: dec(player.f122[1],RandInt(4));
  6,9: begin
   if (player.f131=6) and (player.f118[1]>3) then begin
    I:=random(2);
    dec(player.f119,I);
    dec(player.f118[1],I);
    UpdatePlayerLevel(false);
   end;
   dec(player.f122[1],RandInt(5));
  end;
  7: begin
   I:=random(2);
   dec(player.f124,I);
   dec(player.f122[1],I);
  end;
  8: begin
   if (player.f124>3) and (player.f120[1]>3) then begin
    dec(player.f124,random(3));
    I:=random(3);
    dec(player.f121,I);
    dec(player.f120[1],I);
   end;
   dec(player.f122[1],RandInt(6));
   if player.f122[1]>player.f124 then player.f122[1]:=player.f124;
  end;
 end;
 if (Num<>0) and (Num<>3) then UpdateTermHP;
 if player.f122[1]>=1 then exit;
 if player.f216<>0 then exit;
 if Num=3 then exit;
 Delay(2000);
 if player.f131=10 then begin
  SendCRLF;
  SendLn('The poison reaches your heart and burns a wide hole in your chest.  Blood');
  SendLn('bubbles around your heart as it ceases to pump.  Your eyes melt back into');
  SendLn('your brain as the wastelands turn black.');
  WriteGameLog('N','DIED from poison!');
  SyncSystemClock;
  player.f216:=CurJulianDay;
  PausePrompt;
 end
 else begin
  SendCRLF;
  SendCRLF;
  SendLn(AnsiColor(12)+'Unfortunately, your body is not able to fight off the infection!');
  WriteGameLog('N','DIED from '+diseasenames[player.f131]+' disease!');
  SyncSystemClock;
  player.f216:=CurJulianDay;
  PausePrompt;
 end;
end;
{ ShowDeathBanner - Show death banner }
procedure ShowDeathBanner;
var I:integer;
begin
 PausePrompt;
 ClearScreen;
 if AnsiTermActive then SendTermCmd('$P');
 WriteGameLog('N','Hydrite Sweep -- cleared all wasteland items!');
 SendLn(AnsiColor(15)+'A massive shadow of a huge spaceship flies over your head.  The engines');
 SendLn('rattle and sound like raging thunder.  From the pit of the spaceship, you');
 SendLn('see Hydrites within.  It lowers to the ground and sweeps up all the items');
 SendLn('that exist in the wastelands.');
 NeedRedrawMap:=true;
 for I:=1 to 300 do begin
  armptr[I]^.f0:='0';
  armptr[I]^.f1:=0;
  armptr[I]^.f5:=0;
  armptr[I]^.f6:=0;
  armptr[I]^.f7:=0;
  armptr[I]^.f8:=1;
  armptr[I]^.f9:=0;
  armptr[I]^.f11:=0;
 end;
end;
{ ShowAssistHelp - Show assist help }
procedure ShowAssistHelp;
var Found:boolean;                { Indicates a matching entry }
 I:byte;
begin
 I:=2;
 Found:=true;
 repeat
  inc(I);
  if I=7 then inc(I);
  if ActiveEvents[I]=1 then begin
   if Found then begin
    ClearScreen;
    Found:=false;
   end;
   SendLn(AnsiColor(12));
   TypeSlow('Your watch transmits a scratchy voice:');
   SendCRLF;
   ShowFile(0,TextFilePath+'ASSIST.ASC',I,true,22);
   SendCRLF;
   SendStr(AnsiColor(12));
   TypeSlow('The voice fades out of transmission.');
   SendCRLF;
   ActiveEvents[I]:=0;
   NeedRedrawMap:=true;
   PausePrompt;
  end;
 until I=10;
end;
{ CheckLowHealthWarn - Check low health warn }
procedure CheckLowHealthWarn(Num:byte; Flag:boolean);
var fill0:array[1..2] of byte;    { Preserve data segment spacing }
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 if player.f122[1]<=0 then exit;
 if player.f63 then exit;
 if player.f85>3 then exit;
 if ActiveEvents[Num]<=1 then exit;
 case Num of
  1: if player.f77=0 then Found:=true;
  2: if (player.f132[1]=0) and (player.f138[1]=0) then Found:=true;
  3: if player.f122[1]<player.f124 then Found:=true;
  4: if player.f173>=160 then Found:=true;
  5: if player.f130>=40 then Found:=true;
  6: if player.f131>0 then Found:=true;
  7: if player.f124 div 4>=player.f122[1] then Found:=true;
  8: if player.f85<>player.f86 then Found:=true;
  9: if map[player.f115][player.f116]^=#8 then Found:=true;
  10: begin
   if player.f114=r_r33.p1.z then begin
    if IsAdjacent(r_r33.p1.x,r_r33.p1.y) and (player.f117=1) then Found:=true;
   end
   else if (player.f114=r_r33.p2.z) and (IsAdjacent(r_r33.p2.x,r_r33.p2.y) and (player.f117=1)) then Found:=true;
  end;
 end;
 if ((Num<=3) or ((Num=7) or (Num=9))) and Found then begin
  if Flag and player.f64 then SendStr(AnsiGotoXY(1,TermCursorRow));
  SendLn(AnsiColor(12));
  TypeSlow('Your watch transmits a scratchy voice:');
  SendCRLF;
  ShowFile(0,TextFilePath+'ASSIST.ASC',Num,true,22);
  SendCRLF;
  SendStr(AnsiColor(12));
  TypeSlow('The voice fades out of transmission.');
  SendCRLF;
  ActiveEvents[Num]:=0;
  NeedRedrawMap:=true;
  PausePrompt;
 end
 else begin
  if not Found then exit;
  if player.f64 and Flag then SendStr(AnsiGotoXY(1,TermCursorRow));
  inc(TermCursorRow,2);
  if AnsiTermActive then SendTermCmd('$8');
  SendCRLF;
  SendStr(AnsiColor(15));
  SendLn('Incoming HQ transmission.  Press '''+AnsiColor(140)+'%'+AnsiColor(15)+''' to activate.');
  ActiveEvents[Num]:=1;
 end;
end;
{ IsLowLevelRecruit - Is low level recruit }
function IsLowLevelRecruit:boolean;
var Found:boolean;                { Indicates a matching entry }
begin
 case player.f85 of
  0..4: Found:=true;
  5..6: Found:=player.f114>1;
  7..8: Found:=player.f114>2;
  9: Found:=player.f114>3;
  10..14: Found:=player.f114>4;
 end;
 if IsMonsterFight=true then Found:=true;
 IsLowLevelRecruit:=Found;
end;
{ CheckRadiationTick - Check radiation tick }
procedure CheckRadiationTick;
var I:byte;
 J:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 I:=0;
 for J:=1 to 13 do begin
  case player.f85 of
   0: if player.f81>=ExpLevel1 then Found:=true;
   1: if player.f81>=ExpLevel2 then Found:=true;
   2: if player.f81>=ExpLevel3 then Found:=true;
   3: if player.f81>=ExpLevel4 then Found:=true;
   4: if player.f81>=ExpLevel5 then Found:=true;
   5: if player.f81>=ExpLevel6 then Found:=true;
   6: if player.f81>=ExpLevel7 then Found:=true;
   7: if player.f81>=ExpLevel8 then Found:=true;
   8: if player.f81>=ExpLevel9 then Found:=true;
   9: if player.f81>=ExpLevel10 then Found:=true;
   10: if player.f81>=ExpLevel11 then Found:=true;
   11: if player.f81>=ExpLevel12 then Found:=true;
   12: if player.f81>=ExpLevel13 then Found:=true;
   13: begin
   end;
  end;
  if Found then begin
   if player.f64 and ((player.f117=1) or (player.f117=4)) then SendStr(AnsiGotoXY(1,TermCursorRow));
   if I=0 then SendCRLF;
   if AnsiTermActive then SendTermCmd('$9');
   SendLn(AnsiColor(7)+'('+AnsiColor(143)+'You have increased a level!'+AnsiColor(7)+')');
   inc(TermCursorRow,2);
   WriteGameLog('N','Increased a level!');
   inc(player.f85);
   Found:=false;
   inc(I);
   CheckLowHealthWarn(8,true);
  end;
 end;
 TermLineFlags[8]:=0;
end;
{ ClearScanGrid - Clear scan grid }
procedure ClearScanGrid;
var I:integer;
 J:integer;
begin
 for J:=-1 to 1 do for I:=-1 to 1 do scan.grid[I][J]:=255;
 scan.f10:=0;
 for I:=1 to 3 do scan.f12[I]:=0;
 scan.f19:=255;
 scan.f20:=255;
 for I:=1 to 2 do begin
  scan.f15[I]:=0;
  scan.f21[I]:=0;
  scan.f23[I]:=0;
  scan.f25:=0;
 end;
end;
{ UpdateTermHP - Update ANSIterm hp }
procedure UpdateTermHP;
var I:byte;
 Ch:char;                         { Input character or menu response }
 J:byte;
begin
 if not player.f64 then exit;
 I:=WhereX;
 J:=WhereY;
 SendStr(AnsiGotoXY(66,5)+AnsiColor(14)+IntToStr(player.f122[1])+' ');
 Ch:=chr(WhereX);
 if Ch<>'E' then SendStr(AnsiGotoXY(69,5));
 SendStr('('+IntToStr(player.f124)+') ');
 SendStr(AnsiGotoXY(I,J));
end;
{ FindBaseAtPos - Find base at position }
function FindBaseAtPos(var Num:byte; Idx:byte; Mode:byte; PosX:byte):boolean;
var Found:boolean;                { Indicates a matching entry }
begin
 Num:=0;
 Found:=false;
 while not Found and (Num<TotalBases) do begin
  Num:=Num+1;
  if (bases[Num].f21=Idx) and ((bases[Num].f22=Mode) and ((bases[Num].f23=player.f114) and (PosX=1))) then
   Found:=true;
 end;
 if (Idx=player.f115) and (Mode=player.f116) then scan.f25:=ord(Found);
 FindBaseAtPos:=Found;
end;
{ IsShipAtPos - Is ship at position }
function IsShipAtPos(Num:byte; Idx:byte; Mode:byte):boolean;
var Found:boolean;                { Indicates a matching entry }
begin
 Found:=false;
 if (Num=r_r33.p1.x) and ((Idx=r_r33.p1.y) and ((player.f114=r_r33.p1.z) and (Mode=1))) then Found:=true
 else if (Num=r_r33.p2.x) and ((Idx=r_r33.p2.y) and ((player.f114=r_r33.p2.z) and (Mode=1))) then Found:=true;
 IsShipAtPos:=Found;
end;
{ FindPlayerAtPos - Find player at position }
function FindPlayerAtPos(Num:byte; Idx:byte; Mode:byte):boolean;
var I:integer;
 Found:boolean;                   { Indicates a matching entry }
begin
 I:=0;
 Found:=false;
 while not Found and (TotalPlayers>I) do begin
  I:=I+1;
  if (r26[I].f23=player.f114) and ((r26[I].f22=Idx) and ((r26[I].f21=Num) and ((r26[I].f24<>2) and ((
   r26[I].f24<>3) 
  and ((r26[I].f24=Mode) and (r26[I].f0<>player.f0)))))) then Found:=true;
 end;
 if (Num=player.f115) and (Idx=player.f116) then scan.f23[2]:=ord(Found);
 FindPlayerAtPos:=Found;
end;
{ IsMonster1AtPos - Is monster 1 at position }
function IsMonster1AtPos(Num:byte; Idx:byte; Mode:byte):boolean;
begin
 if (r_r33.p3.x=Num) and ((r_r33.p3.y=Idx) and ((r_r33.p3.z=player.f114) and (Mode=1))) then IsMonster1AtPos:=true
 else IsMonster1AtPos:=false;
end;
{ IsMonster2AtPos - Is monster 2 at position }
function IsMonster2AtPos(Num:byte; Idx:byte; Mode:byte):boolean;
begin
 if (r_r33.p4.x=Num) and ((r_r33.p4.y=Idx) and ((r_r33.p4.z=player.f114) and (Mode=1))) then IsMonster2AtPos:=true
 else IsMonster2AtPos:=false;
end;
{ GetSpecialTileGlyph - Get special tile glyph }
function GetSpecialTileGlyph(Num:byte; Idx:byte; TextStr:Str2; Mode:byte):Str2;
var Found:boolean;                { Indicates a matching entry }
 I:byte;
begin
 I:=0;
 Found:=false;
 GetSpecialTileGlyph:=TextStr;
 while (I<=TotalWeapons) and not Found do
  if (wpns[I].f3=player.f114) and ((wpns[I].f1=Num) and ((wpns[I].f2=Idx) and (Mode=1))) then begin
   case wpns[I].f0 of
    1: GetSpecialTileGlyph:='YY';
    2: GetSpecialTileGlyph:='ÎÎ';
    3: GetSpecialTileGlyph:='  ';
    4: GetSpecialTileGlyph:='ùù';
   end;
   Found:=true;
  end
  else inc(I);
end;
{ FormatMapCoord - Format map coord }
function FormatMapCoord(Num:byte; Amt:longint):Str15;
var Line:Str15;                   { Current line of text }
begin
 str(Amt,Line);
 case Num of
  1: if length(Line)=1 then Line:=' '+Line;
  2: begin
   case length(Line) of
    1: Line:='  '+Line+'   ';
    2: Line:='  '+Line+'  ';
    3: Line:=' '+Line+'  ';
    4: Line:=' '+Line+' ';
    5: Line:=Line+' ';
    6: Line:=Line;
   end;
  end;
  6: begin
   if player.f117=4 then Line:='AFB'
   else if length(Line)=1 then Line:=' '+Line;
  end;
 end;
 FormatMapCoord:=Line;
end;
{ SetDailyAnsiColor - Set daily ANSI color }
procedure SetDailyAnsiColor;
var I:byte;
begin
 GetDayIndex(I);
 case I of
  1: SendStr(AnsiColor(12));
  2: SendStr(AnsiColor(8));
  3: SendStr(AnsiColor(15));
  4: SendStr(AnsiColor(14));
  5: SendStr(AnsiColor(13));
  6: SendStr(AnsiColor(1));
 end;
end;
{ SendMapTileColor - Send map tile color }
procedure SendMapTileColor(Ch:char);
begin
 case Ch of
  '*': if CurAnsiColor<>132 then SendStr(AnsiColor(132));
  'G': if CurAnsiColor<>1 then SendStr(AnsiColor(1));
  'w': if CurAnsiColor<>2 then SendStr(AnsiColor(2));
  '"','∞': if CurAnsiColor<>3 then SendStr(AnsiColor(3));
  'U','%': if CurAnsiColor<>4 then SendStr(AnsiColor(4));
  '^','i','·','Û': if CurAnsiColor<>6 then SendStr(AnsiColor(6));
  'O','≤','Q': if CurAnsiColor<>7 then SendStr(AnsiColor(7));
  '‰',' ': if CurAnsiColor<>8 then SendStr(AnsiColor(8));
  '˜': if CurAnsiColor<>9 then SendStr(AnsiColor(9));
  '-',#21: if CurAnsiColor<>10 then SendStr(AnsiColor(10));
  '?','@','/','ù','Y','Î': if CurAnsiColor<>12 then SendStr(AnsiColor(12));
  '#','c','': if CurAnsiColor<>13 then SendStr(AnsiColor(13));
  '.','[','Æ',' ','!','…','ÿ': if CurAnsiColor<>14 then SendStr(AnsiColor(14));
  'I','Ë','è': if CurAnsiColor<>15 then SendStr(AnsiColor(15));
 end;
end;
{ IsOutOfBounds - Is out of bounds }
function IsOutOfBounds(Num:byte; Idx:byte):boolean;
begin
 if (Num<1) or ((Num>25) or ((Idx<1) or (Idx>30))) then IsOutOfBounds:=true
 else IsOutOfBounds:=false;
end;
{ IsInStormArea - Is in storm area }
function IsInStormArea(Num:byte; Idx:byte; Mode:byte):boolean;
begin
 if (Num>=StormMinX) and ((Num<=StormMinX+4) and ((Idx>=StormMinY) and ((Idx<=StormMinY+4) and ((player.f114>1) and (
  Mode=1))))) then 
  IsInStormArea:=true
 else IsInStormArea:=false;
end;
{ GetTerrainLegend - Get terrain legend }
function GetTerrainLegend(Num:byte; Flag:boolean; Enabled:boolean):Str80;
var Line:Str80;                   { Current line of text }
 I:byte;
begin
 Line:='?? = Unknown              ';
 case Num of
  1: begin
   if player.f117=4 then Line:='≤≤≤= Solid Wall           '
   else Line:='OO = Impassable Rock      ';
  end;
  2: Line:='ww = Barren Wastelands    ';
  3: Line:='.. = Desert               ';
  4: Line:='"" = Swamp                ';
  5: Line:='^^ = Mountain             ';
  6: Line:='-- = Flat Terrain         ';
  7: Line:='UU = 20 Foot Pit          ';
  8: Line:='@v = Hole Down            ';
  9: Line:='ÆØ = Airforce Base        ';
  10: Line:='   = Missile Silo         ';
  11: Line:='%% = Radiation Mound      ';
  12: Line:='II = Unmarked Road        ';
  13: Line:='## = Hydrite Prison       ';
  14: Line:='@^ = Hole Up              ';
  15: Line:='˜˜ = Stream               ';
  16: Line:='∞ƒ∞= Closed Door          ';
  17: Line:='≤±≤= Hidden Door          ';
  19: Line:='GG = Guard Location       ';
  20: Line:='#_ = Prison Cell Door     ';
  21: Line:=#21#21' = Gas Filled Area      ';
  22: Line:='·· = Rubble               ';
  23: Line:='ÿÿ = Fence                ';
  24: Line:=' ˘ = Empty Area           ';
  25: begin
   if player.f117=4 then Line:='ÛÚ = Entrance/Exit        '
   else Line:='…ª = Base                 ';
  end;
  26: Line:='ii = Items                ';
  27: Line:='ËË = Oracle               ';
  28: Line:='cc = Camper               ';
  29: Line:='@@ = Cyclone              ';
  30: begin
   GetDayIndex(I);
   case I of
    1: Line:=')) = High Winds           ';
    2: Line:='## = Dust Storm           ';
    3: Line:='’æ = Radiation Storm      ';
    4: Line:='// = Acid Rain            ';
    5: Line:='/\ = Electrical Storm     ';
    6: Line:='00 = Hail Storm           ';
   end;
  end;
  31: Line:='YY = Thumper              ';
  32: Line:='ùù = Nukem                ';
  33: Line:='ÎÎ = Landmine             ';
  34: Line:='‰Ø = Transport Ship       ';
  35: Line:='[] = Main Complex         ';
  37: Line:='** = Unknown Thing/Person ';
  38: Line:='èè = Aurora               ';
  39: Line:=' = Weapons Research Room';
  99: Line:='[] = Main Complex         ';
  else
   Line:='?? = Unknown              ';
 end;
 if Enabled then
  if ((Num=1) and (player.f117=4)) or (((Num=16) and (player.f117=4)) or ((Num=17) and (player.f117=4))) then delete(
   Line,
   4,
  23)
  else delete(Line,3,24);
 if Flag and ((Num=7) or ((Num=9) or ((Num=10) or (Num=11)))) then Line:='??';
 GetTerrainLegend:=Line;
end;
{ RenderMapCell - Render map cell }
procedure RenderMapCell(var Num:byte; Idx:byte; Mode:byte; Ch:char; PosX:byte);
var Amt:longint;                  { Amount under consideration }
 I:byte;
 Line:Str20;                      { Current line of text }
begin
 Num:=ord(map[Idx][Mode]^);
 if IsOutOfBounds(Idx,Mode) then Num:=1;
 if (Ch in ['A','I']) and FindPlayerAtPos(Idx,Mode,PosX) then Num:=37;
 if (Ch in ['A','I']) and CountGroundItems(Idx,Mode,PosX) then Num:=37;
 if (Ch in ['S'..'T']) or (player.f299 and (Ch<>'A')) then begin
  if FindPlayerAtPos(Idx,Mode,PosX) then Num:=28;
  if CountGroundItems(Idx,Mode,PosX) then Num:=26;
  if IsMonster1AtPos(Idx,Mode,PosX) then Num:=27;
  if IsMonster2AtPos(Idx,Mode,PosX) then Num:=38;
  Line:='  ';
  Line:=GetSpecialTileGlyph(Idx,Mode,Line,PosX);
  if Line[1]='Y' then Num:=31;
  if Line[1]='ù' then Num:=32;
  if Line[1]='Î' then Num:=33;
  if Line[1]='‰' then Num:=34;
  if Line[1]='è' then Num:=38;
 end;
 if (TotalBases>0) and FindBaseAtPos(I,Idx,Mode,PosX) then Num:=25;
 if (r_r33.f15>0) and (r_r65.f0 and (player.f114=5)) then begin
  SyncSystemClock;
  Amt:=MinutesElapsed(CurJulianDay,today.hour,today.min,r_r33.f15,r_r33.f17,r_r33.f19);
  if (Amt>=11) and ((Amt<=14) and ((r_r33.f13=Idx) and (r_r33.f14=Mode))) then Num:=34;
  if Amt>14 then begin
   r_r33.f15:=0;
   r_r33.f17:=0;
   r_r33.f19:=0;
  end;
 end;
 GetDayIndex(I);
 if IsInStormArea(Idx,Mode,PosX) and (I>0) then Num:=30
 else if ((player.f114=r_r33.p1.z) or (player.f114=r_r33.p2.z)) and IsShipAtPos(Idx,Mode,PosX) then Num:=29;
end;
{ CollectLegendFlags - Collect legend flags }
procedure CollectLegendFlags(var SlotList:Tarray_1_40_of_boolean; Num:byte; Idx:byte; Flag:boolean; Ch:char;
 Mode:byte);
var I:byte;
 J:integer;
 K:integer;
begin
 for J:=1 to 40 do SlotList[J]:=false;
 for K:=Idx-3 to Idx+3 do
  for J:=Num-1-1 to Num+1+1 do begin
   RenderMapCell(I,lo(J),lo(K),Ch,Mode);
   case I of
    1..6,8,12,14..26,29,30,36,37: SlotList[I]:=true;
    7,9,10,11,13,27,28,31..34,38: begin
     if Flag then SlotList[40]:=true
     else SlotList[I]:=true;
    end;
    99: SlotList[35]:=true;
   end;
  end;
end;
{ NextLegendLine - Next legend line }
procedure NextLegendLine(var SlotList:Tarray_1_40_of_boolean; Flag:boolean);
var Found:boolean;                { Indicates a matching entry }
 Ok:boolean;                      { Result of the current operation }
 I:byte;
 fill3:byte;                      { Preserve data segment spacing }
 fill4:byte;                      { Preserve data segment spacing }
 Line:Str80;                      { Current line of text }
begin
 I:=1;
 Found:=false;
 Ok:=false;
 while not Found and not Ok do begin
  if SlotList[I]=true then begin
   Line:=GetTerrainLegend(I,false,true);
   if I=30 then SetDailyAnsiColor
   else SendMapTileColor(Line[1]);
   SendStr(Line+' ');
   Line:=GetTerrainLegend(I,false,false);
   delete(Line,1,3);
   if Flag then SendLnAbort(AnsiColor(13)+Line)
   else SendStrAbort(AnsiColor(13)+Line);
   SlotList[I]:=false;
   Found:=true;
  end
  else I:=I+1;
  if I=41 then Ok:=true;
 end;
 if Ok and not Flag then SendStrAbort('                        ')
 else if Ok and Flag then SendLnAbort('                        ');
end;
{ HasLegendFlags - Has legend flags }
function HasLegendFlags(SlotList:Tarray_1_40_of_boolean):boolean;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=false;
 for I:=1 to 40 do if SlotList[I]=true then Found:=true;
 HasLegendFlags:=Found;
end;
{ DrawMapCell - Draw map cell }
procedure DrawMapCell(Num:byte; Idx:byte; Ch:char; Mode:byte);
var Line:Str20;                   { Current line of text }
 I:byte;
begin
 if (TermLineFlags[5]<>0) and (AbortKeyChar=' ') then exit;
 RenderMapCell(I,Num,Idx,Ch,Mode);
 if player.f299 and (Ch<>'A') then Line:=GetTerrainLegend(I,false,true)
 else if Ch in ['S'..'T'] then Line:=GetTerrainLegend(I,false,true)
 else Line:=GetTerrainLegend(I,true,true);
 if AnsiEnabled then
  if I=30 then SetDailyAnsiColor
  else SendMapTileColor(Line[1]);
 if length(Line)=2 then SendStrAbort(Line+' ')
 else SendStrAbort(Line);
end;
{ DrawLocalMap - Draw local map }
procedure DrawLocalMap;
var Line:Str80;                   { Current line of text }
 Buf:Str20;
 I:byte;
 J:byte;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Slot:integer;                    { Slot }
begin
 if NeedRedrawMap then begin
  if not AnsiTermActive then begin
   ClearScreen;
   SendLn(AnsiColor(1)+'⁄ƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒø');
   SendLn(AnsiColor(1)+'≥ '+AnsiColor(5)+'÷ƒ'+AnsiColor(13)+'Infrared'+AnsiColor(5)+'ƒ∑     '+AnsiColor(13)+
  'Compass      '+AnsiColor(13)+'Sector Monitor     '+AnsiColor(13)+'System Monitor           '+AnsiColor(1)+'≥');
   SendLn(AnsiColor(1)+'≥ '+AnsiColor(5)+
  '«          ∂     ~~~~~~~      ~~~~~~~~~~~~~~     ~~~~~~~~~~~~~~           '+AnsiColor(1)+'≥');
   SendLn(AnsiColor(1)+'≥ '+AnsiColor(5)+'«          ∂   [         ]    '+AnsiColor(5)+'[ ]  '+AnsiColor(13)+
  'Items         Hit Points '+AnsiColor(5)+'[:            '+AnsiColor(1)+'≥');
   SendLn(AnsiColor(1)+'≥ '+AnsiColor(5)+'«          ∂                  '+AnsiColor(5)+'[ ]  '+AnsiColor(13)+
  'Campers       Radiation  '+AnsiColor(5)+'[:            '+AnsiColor(1)+'≥');
   SendStr(AnsiColor(1)+'≥ '+AnsiColor(5)+'”ƒƒƒ'+AnsiColor(13)+'scan'+AnsiColor(5)+'ƒƒƒΩ    '+AnsiColor(13)+
  'Time :        '+AnsiColor(5)+'[ ]  '+AnsiColor(13)+'Bases');
   SendLn('         Condition  '+AnsiColor(5)+'[:            '+AnsiColor(1)+'≥');
   SendLn(AnsiColor(1)+'¿ƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒƒŸ');
  end
  else SendTermCmd('#F');
  ClearScanGrid;
 end;
 K:=TimeAllowedMin-MinutesElapsed(CurJulianDay,today.hour,today.min,LoginJulianDay,LoginHour,LoginMinute);
 Line:='';
 if AnsiTermActive then begin
  Line:='#M';
  if player.f117=4 then Line:=Line+'A'
  else Line:=Line+'W';
  if player.f299 then Line:=Line+'T'
  else Line:=Line+'I';
 end;
 for Slot:=-1 to 1 do
  for Idx:=-1 to 1 do begin
   if player.f299 then RenderMapCell(J,player.f115+Idx,player.f116+Slot,'T',player.f117)
   else RenderMapCell(J,player.f115+Idx,player.f116+Slot,'I',player.f117);
   if AnsiTermActive then Line:=Line+IntToStr(J)+'_'
   else if scan.grid[Idx][Slot]<>J then begin
    case Idx of
     -1: SendStr(AnsiGotoXY(5,Slot+5));
     0: SendStr(AnsiGotoXY(8,Slot+5));
     1: SendStr(AnsiGotoXY(11,Slot+5));
    end;
    if player.f299 then Buf:=GetTerrainLegend(J,false,true)
    else Buf:=GetTerrainLegend(J,true,true);
    if J=30 then SetDailyAnsiColor
    else SendMapTileColor(Buf[1]);
    if length(Buf)=2 then SendStr(Buf+' ')
    else SendStr(Buf);
    scan.grid[Idx][Slot]:=J;
   end;
  end;
 if AnsiTermActive then begin
  SendTermCmd(Line);
  Line:='#O'+IntToStr(player.f115)+'_'+IntToStr(player.f116)+'_'+IntToStr(player.f114)+'_'+IntToStr(K)+'_'+
  IntToStr(player.f122[1])+'_'+IntToStr(player.f124)+'_'+IntToStr(player.f130)+'_'+IntToStr(GetRadiationStage);
  if scan.f21[1]<>scan.f21[2] then begin
   if (scan.f21[1]<>0) and (scan.f21[2]=0) then Line:=Line+'_I0'
   else Line:=Line+'_I1';
   scan.f21[1]:=scan.f21[2];
  end;
  if scan.f23[1]<>scan.f23[2] then begin
   if (scan.f23[1]<>0) and (scan.f23[2]=0) then Line:=Line+'_C0'
   else Line:=Line+'_C1';
   scan.f23[1]:=scan.f23[2];
  end;
  if scan.f25<>0 then begin
   if FindBaseAtPos(I,player.f115,player.f116,player.f117) then begin
    Line:=Line+'_B1_'+IntToStr(TermCursorRow)+'_'+bases[I].f0;
    inc(TermCursorRow,2);
   end;
  end
  else Line:=Line+'_B0';
  SendTermCmd(Line);
 end
 else begin
  if (scan.f12[1]<>player.f115) or ((scan.f12[2]<>player.f116) or (scan.f12[3]<>player.f114)) then begin
   SendStr(AnsiGotoXY(20,5)+AnsiColor(14)+IntToStr(player.f115)+','+IntToStr(player.f116)+','+IntToStr(
  player.f114)+' ');
   scan.f12[1]:=player.f115;
   scan.f12[2]:=player.f116;
   scan.f12[3]:=player.f114;
  end;
  if scan.f10<>K then begin
   SendStr(AnsiGotoXY(26,7)+AnsiColor(15)+IntToStr(K)+' ');
   scan.f10:=K;
  end;
  if scan.f21[1]<>scan.f21[2] then begin
   if (scan.f21[1]<>0) and (scan.f21[2]=0) then SendStr(AnsiGotoXY(34,5)+' ')
   else SendStr(AnsiGotoXY(34,5)+AnsiColor(12)+'˚');
   scan.f21[1]:=scan.f21[2];
  end;
  if scan.f23[1]<>scan.f23[2] then begin
   if (scan.f23[1]<>0) and (scan.f23[2]=0) then SendStr(AnsiGotoXY(34,6)+' ')
   else SendStr(AnsiGotoXY(34,6)+AnsiColor(12)+'˚');
   scan.f23[1]:=scan.f23[2];
  end;
  if scan.f25<>0 then begin
   if FindBaseAtPos(I,player.f115,player.f116,player.f117) then begin
    SendStr(AnsiGotoXY(34,7)+AnsiColor(12)+'˚');
    SendLn(AnsiGotoXY(1,TermCursorRow));
    SendLn(AnsiColor(14)+bases[I].f0+' is stationed nearby.');
    inc(TermCursorRow,2);
   end;
  end
  else SendStr(AnsiGotoXY(34,7)+' ');
  if (scan.f15[1]<>player.f122[1]) or (scan.f15[2]<>player.f124) then begin
   SendStr(AnsiGotoXY(66,5)+AnsiColor(14)+IntToStr(player.f122[1])+' ');
   Idx:=WhereX;
   if Idx<>69 then SendStr(AnsiGotoXY(69,5));
   SendStr('('+IntToStr(player.f124)+') ');
   scan.f15[1]:=player.f122[1];
   scan.f15[2]:=player.f124;
  end;
  if scan.f19<>player.f130 then begin
   SendStr(AnsiGotoXY(66,6));
   if player.f130>=40 then SendStr(AnsiColor(12))
   else SendStr(AnsiColor(14));
   SendStr(IntToStr(player.f130)+'% ');
   scan.f19:=player.f130;
  end;
  if GetRadiationStage=scan.f20 then exit;
  SendStr(AnsiGotoXY(66,7)+AnsiColor(14));
  case GetRadiationStage of
   0: SendLn('Not Hungry');
   1: SendLn('Bit Hungry');
   2: SendLn('Hungry    ');
   3: SendLn(AnsiColor(12)+'HUNGRY!   ');
   4: SendLn(AnsiColor(140)+'STARVING!!');
  end;
  scan.f20:=GetRadiationStage;
 end;
end;
{ DrawStatusHud - Draw status HUD }
procedure DrawStatusHud;
var I:integer;
 J:byte;
begin
 I:=TimeAllowedMin-MinutesElapsed(CurJulianDay,today.hour,today.min,LoginJulianDay,LoginHour,LoginMinute);
 TermLineFlags[5]:=0;
 SendCRLF;
 SendLnAbort(AnsiColor(13)+'÷ƒInfraredƒ∑   Compass   Mon. System');
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(player.f115-1,player.f116-1,'I',player.f117);
 DrawMapCell(player.f115,player.f116-1,'I',player.f117);
 DrawMapCell(player.f115+1,player.f116-1,'I',player.f117);
 SendLnAbort(AnsiColor(5)+'∂   ~~~~~~~   ~~~~~~~~~~~');
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(player.f115-1,player.f116,'I',player.f117);
 DrawMapCell(player.f115,player.f116,'I',player.f117);
 DrawMapCell(player.f115+1,player.f116,'I',player.f117);
 SendStrAbort(AnsiColor(5)+'∂  [ ');
 SendStrAbort(AnsiColor(14)+FormatMapCoord(1,player.f115)+','+FormatMapCoord(1,player.f116));
 SendStrAbort(AnsiColor(5)+' ]  Map -[: ');
 SendLnAbort(AnsiColor(14)+FormatMapCoord(6,player.f114));
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(player.f115-1,player.f116+1,'I',player.f117);
 DrawMapCell(player.f115,player.f116+1,'I',player.f117);
 DrawMapCell(player.f115+1,player.f116+1,'I',player.f117);
 SendStrAbort(AnsiColor(5)+'∂             HPs -[: ');
 if player.f122[1]>5 then SendStrAbort(AnsiColor(14))
 else SendStrAbort(AnsiColor(12));
 SendLnAbort(FormatMapCoord(1,player.f122[1]));
 SendStrAbort(AnsiColor(5)+'”ƒƒƒscanƒƒƒΩ  Time : ');
 if I>5 then SendStrAbort(AnsiColor(14))
 else SendStrAbort(AnsiColor(12));
 SendStrAbort(IntToStr(I));
 if length(IntToStr(I))=1 then SendStrAbort(' ');
 SendStrAbort(AnsiColor(5)+'  Rad -[: ');
 if player.f130<44 then SendStrAbort(AnsiColor(14))
 else SendStrAbort(AnsiColor(12));
 SendLnAbort(FormatMapCoord(1,player.f130)+'%');
 if FindBaseAtPos(J,player.f115,player.f116,player.f117) then begin
  SendCRLF;
  SendLnAbort(AnsiColor(14)+bases[J].f0+' is stationed nearby.');
 end;
 if (TermLineFlags[5]<>0) and (AbortKeyChar=' ') then SendCRLF;
 TermLineFlags[5]:=0;
end;
{ ScanLocalArea - Scan local area }
procedure ScanLocalArea(Ch:char; Num:byte; Idx:byte; Flag:boolean; Mode:byte);
var SlotList:Tarray_1_40_of_boolean; { Slot list }
 Found:boolean;                   { Indicates a matching entry }
 I:byte;
begin
 Found:=true;
 if (Ch in ['A','T']) and (Mode<>1) then begin
  Found:=false;
  ShowAlert('You may not use a flare scanner (Aerial/Trikorder) from inside a structure.');
 end
 else begin
  GetDayIndex(I);
  if IsInStormArea(Num,Idx,Mode) and ((I>0) and (Ch<>'S')) then begin
   SendCRLF;
   SendLn(AnsiColor(14)+'You rotate the dials on the scanner, but it can''t penetrate through');
   SendLn('through the storm''s electric particles.');
   Found:=false;
   PausePrompt;
  end;
 end;
 if not Found then exit;
 if Ch<>'S' then ClearScreen;
 case Ch of
  'A': CollectLegendFlags(SlotList,Num,Idx,true,'A',Mode);
  'T': CollectLegendFlags(SlotList,Num,Idx,false,'T',Mode);
  'S': CollectLegendFlags(SlotList,Num,Idx,false,'S',Mode);
 end;
 if AnsiTermActive then SendTermCmd('$M');
 if Ch<>'S' then SendLn(AnsiColor(11)+'You shoot an aerial flare up into the air and the scan gathers the data.');
 SendCRLF;
 SendCRLF;
 TermLineFlags[5]:=0;
 SendLnAbort(AnsiColor(9)+'                       Scanner Key');
 SendLnAbort(AnsiColor(1)+'                       ~~~~~~~~~~~');
 if Ch<>'S' then begin
  SendStrAbort(AnsiColor(5)+'÷ƒƒ'+AnsiColor(13)+'Aerial Flare');
  SendStrAbort(AnsiColor(5)+'ƒƒ∑     ');
 end
 else begin
  SendStrAbort(AnsiColor(5)+'÷ƒƒƒƒ'+AnsiColor(13)+'S/UPLink');
  SendStrAbort(AnsiColor(5)+'ƒƒƒƒ∑     ');
 end;
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx-3,Ch,Mode);
 DrawMapCell(Num-1,Idx-3,Ch,Mode);
 DrawMapCell(Num,Idx-3,Ch,Mode);
 DrawMapCell(Num+1,Idx-3,Ch,Mode);
 DrawMapCell(Num+1+1,Idx-3,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx-1-1,Ch,Mode);
 DrawMapCell(Num-1,Idx-1-1,Ch,Mode);
 DrawMapCell(Num,Idx-1-1,Ch,Mode);
 DrawMapCell(Num+1,Idx-1-1,Ch,Mode);
 DrawMapCell(Num+1+1,Idx-1-1,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx-1,Ch,Mode);
 DrawMapCell(Num-1,Idx-1,Ch,Mode);
 DrawMapCell(Num,Idx-1,Ch,Mode);
 DrawMapCell(Num+1,Idx-1,Ch,Mode);
 DrawMapCell(Num+1+1,Idx-1,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx,Ch,Mode);
 DrawMapCell(Num-1,Idx,Ch,Mode);
 DrawMapCell(Num,Idx,Ch,Mode);
 DrawMapCell(Num+1,Idx,Ch,Mode);
 DrawMapCell(Num+1+1,Idx,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx+1,Ch,Mode);
 DrawMapCell(Num-1,Idx+1,Ch,Mode);
 DrawMapCell(Num,Idx+1,Ch,Mode);
 DrawMapCell(Num+1,Idx+1,Ch,Mode);
 DrawMapCell(Num+1+1,Idx+1,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx+1+1,Ch,Mode);
 DrawMapCell(Num-1,Idx+1+1,Ch,Mode);
 DrawMapCell(Num,Idx+1+1,Ch,Mode);
 DrawMapCell(Num+1,Idx+1+1,Ch,Mode);
 DrawMapCell(Num+1+1,Idx+1+1,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'« ');
 DrawMapCell(Num-1-1,Idx+3,Ch,Mode);
 DrawMapCell(Num-1,Idx+3,Ch,Mode);
 DrawMapCell(Num,Idx+3,Ch,Mode);
 DrawMapCell(Num+1,Idx+3,Ch,Mode);
 DrawMapCell(Num+1+1,Idx+3,Ch,Mode);
 SendStrAbort(AnsiColor(5)+'∂     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 SendStrAbort(AnsiColor(5)+'”ƒƒƒƒƒƒ'+AnsiColor(13)+'Scan');
 SendStrAbort(AnsiColor(5)+'ƒƒƒƒƒƒΩ     ');
 NextLegendLine(SlotList,false);
 NextLegendLine(SlotList,true);
 while HasLegendFlags(SlotList) do begin
  SendStrAbort('                      ');
  NextLegendLine(SlotList,false);
  if HasLegendFlags(SlotList) then NextLegendLine(SlotList,true)
  else SendCRLF;
 end;
 if Flag then PausePrompt;
end;
end.
