{ =========================================================================== }
{  OOFAME.PAS                                                                 }
{  Hall of Fame, player rankings, and Top 10 bulletin export                  }
{ =========================================================================== }
unit OOFAME;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure ExportTopTenFiles;
procedure HallOfFameMenu;
procedure GetTopPlayerName(var TextStr:Str20);
implementation
uses OOLIB,OODISP,OODATE,OOIO,OOCOMM;
procedure ShowAllTimeFame; forward;
procedure BuildRankList(Num:byte; var SlotList:Tarray_1_100_of_TRank); forward;
procedure SortRankList(var SlotList:Tarray_1_100_of_TRank); forward;
procedure OutRankLn(Num:byte; TextStr:Str150); forward;
procedure OutRankStr(Num:byte; TextStr:Str150); forward;
procedure PrintRankHeader(Num:byte); forward;
procedure OutputRankTable(SlotList:Tarray_1_100_of_TRank; Num:byte; Idx:byte); forward;
procedure OutputTopWinners(SlotList:Tarray_1_10_of_TBest; Num:byte); forward;
procedure UpdateFameRecords(SlotList:Tarray_1_100_of_TRank; Num:byte); forward;
procedure ShowCategoryRanks(var SlotList:Tarray_1_100_of_TRank; Num:byte; Idx:byte); forward;
procedure CheckPowerWealthRec(Flag:boolean; SlotList:Tarray_1_100_of_TRank); forward;
{ ShowAllTimeFame - Show all time Hall of Fame }
procedure ShowAllTimeFame;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 assign(f_r1022,DataPath+famefn);
 reset(f_r1022);
 read(f_r1022,r_r1022);
 ClearScreen;
 SendLn(AnsiColor(11)+'-[:  All-Time Hall Of Fame  :]-');
 SendLn(AnsiColor(4)+'     ~~~~~~~~~~~~~~~~~~~~~');
 SendLn(AnsiColor(10)+'Most Powerful:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f166+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f162));
 SendLn(AnsiColor(10)+'Wealthiest:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f191+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f187));
 SendLn(AnsiColor(10)+'Experience Points:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f4+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f0));
 SendLn(AnsiColor(10)+'Level:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f51+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f50));
 SendLn(AnsiColor(10)+'Water Crystals:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f29+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f25));
 SendLn(AnsiColor(10)+'Total Kills:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f74+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f72));
 SendLn(AnsiColor(10)+'Hit Points:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f141+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f139));
 SendLn(AnsiColor(10)+'Strength:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f96+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f95));
 SendLn(AnsiColor(10)+'Dexterity:');
 SendStr(AnsiColor(15)+PadStr('  '+r_r1022.f118+' .........................',false,30));
 SendLn(' '+IntToStr(r_r1022.f117));
 SendCRLF;
 PausePrompt;
 ClearScreen;
 Found:=false;
 SendLn(AnsiColor(10)+'Victors: '+AnsiColor(15));
 SendCRLF;
 for I:=1 to 10 do
  if length(r_r1022.f212[I])>0 then begin
   SendLn(r_r1022.f212[I]+'  ');
   Found:=true;
  end;
 if not Found then SendLn(AnsiColor(12)+'  [[ Overkill is still the supreme being of the wastelands! ]]');
 close(f_r1022);
 PausePrompt;
end;
{ BuildRankList - Build rank list }
procedure BuildRankList(Num:byte; var SlotList:Tarray_1_100_of_TRank);
var fill0:byte;                   { Preserve data segment spacing }
 I:byte;
 J:byte;
 K:byte;
 Factor:real;                     { Factor }
 Rate:real;                       { Rate }
 Amt:longint;                     { Amount under consideration }
begin
 for J:=1 to TotalPlayers do begin
  seek(f_player,J);
  read(f_player,player2);
  SlotList[J].name:='';
  SlotList[J].score:=0;
  SlotList[J].rank:=0;
  if J=CurPlayerRec then player2:=player;
  if length(player2.f0)>0 then begin
   SlotList[J].name:=player2.f0;
   SlotList[J].rank:=player2.f176;
   case Num of
    1: begin
     Factor:=0.0;
     if player2.f128>0 then Factor:=player2.f126[1]/player2.f128
     else Factor:=0.0;
     Amt:=player2.f91;
     Factor:=Amt*15*Factor;
     if player2.f89>0 then begin
      Rate:=player2.f87[1]/player2.f89;
      Factor:=Factor*Rate;
     end
     else Rate:=0.0;
     SlotList[J].score:=player2.f144[1]*30+(player2.f138[1]*20+((player2.f85+1)*300+(player2.f119+player2.f121+
  player2.f124)*65+player2.f132[1]*20))+round(Factor);
     if (player2.f114<=5) and (player2.f114>0) then inc(SlotList[J].score,(player2.f114-1)*10);
     if (player2.f122[1]<1) and (SlotList[J].score>0) then SlotList[J].score:=SlotList[J].score div 2;
     if (player2.f91<=1) or (player2.f81<=1500) then SlotList[J].score:=1;
    end;
    2: begin
     SlotList[J].score:=player2.f77+player2.f177-player2.f181;
     for K:=1 to MaxCarrySlots(player2.f118[1]) do
      case player2.f149[K] of
       0,1: Factor:=0.0;
       2: inc(SlotList[J].score,100);
       3: inc(SlotList[J].score,150);
       4: inc(SlotList[J].score,250);
       5: inc(SlotList[J].score,400);
       6: inc(SlotList[J].score,500);
       7: inc(SlotList[J].score,700);
       8: inc(SlotList[J].score,825);
       9: inc(SlotList[J].score,1000);
       10: inc(SlotList[J].score,1500);
       11: inc(SlotList[J].score,2500);
       12: inc(SlotList[J].score,7000);
       13: inc(SlotList[J].score,1000);
       14..16: inc(SlotList[J].score,1000);
       17..24: inc(SlotList[J].score,3000);
       25..100: Factor:=0.0;
      end;
     for I:=1 to 40 do
      if SlotList[J].name=bases[I].f32 then begin
       inc(SlotList[J].score,25000);
       if bases[J].f53 then inc(SlotList[J].score,2500);
       Amt:=bases[J].f26;
       inc(SlotList[J].score,Amt*1000);
       Amt:=bases[J].f23;
       inc(SlotList[J].score,Amt*10);
      end;
    end;
    3: SlotList[J].score:=player2.f81;
    4: SlotList[J].score:=player2.f77+player2.f177-player2.f181;
    5: SlotList[J].score:=player2.f91;
    6: SlotList[J].score:=player2.f121+player2.f119+player2.f124;
    7: begin
     Factor:=0.0;
     if player2.f128>0 then Factor:=player2.f126[1]/player2.f128
     else Factor:=0.0;
     SlotList[J].score:=round(Factor*100.0);
    end;
    8: begin
     if player2.f89>0 then Rate:=player2.f87[1]/player2.f89
     else Rate:=0.0;
     SlotList[J].score:=round(Rate*100.0);
    end;
   end;
  end;
 end;
end;
{ SortRankList - Sort rank list }
procedure SortRankList(var SlotList:Tarray_1_100_of_TRank);
var I:integer;
 J:integer;
 Rec:TRank;                       { Record }
begin
 for I:=2 to TotalPlayers do begin
  Rec:=SlotList[I];
  J:=I-1;
  while (SlotList[J].score<Rec.score) and (J>0) do begin
   SlotList[J+1]:=SlotList[J];
   dec(J);
  end;
  SlotList[J+1]:=Rec;
 end;
end;
{ OutRankLn - Out rank line }
procedure OutRankLn(Num:byte; TextStr:Str150);
begin
 if Num=2 then SendLn(TextStr)
 else if Num=1 then writeln(WorkTextFile,TextStr)
 else writeln(AnsiOutFile,TextStr);
end;
{ OutRankStr - Out rank string }
procedure OutRankStr(Num:byte; TextStr:Str150);
begin
 if Num=2 then SendStr(TextStr)
 else if Num=1 then write(WorkTextFile,TextStr)
 else write(AnsiOutFile,TextStr);
end;
{ PrintRankHeader - Print rank header }
procedure PrintRankHeader(Num:byte);
var Found:boolean;                { Indicates a matching entry }
begin
 Found:=AnsiEnabled;
 if Num=1 then AnsiEnabled:=false
 else AnsiEnabled:=true;
 OutRankLn(Num,' ');
 if AnsiEnabled then begin
  OutRankLn(Num,#27'[39m'#27'[0;1mÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ'#27'[0mÄ¿');
  OutRankLn(Num,#27'[1m³'#27'[55C'#27'[30m³');
  OutRankLn(Num,
  #27'[37m³'#27'[8C'#27'[31mÕ¸'#27'[0;31mPERATION   '#27'[1;37mTOP 10 RECRUIT RANKINGS'#27'[11C'#27'[30m³');
  OutRankLn(Num,#27'[37m³'#27'[8C'#27'[31mÔ¾'#27'[0;31mVERKILL2      '#27'[32m'+PadStr(today.time+' / '+today.date,
  false,31)+#27'[1;30m³');
  OutRankLn(Num,#27'[37m³'#27'[55C'#27'[30m³');
  OutRankLn(Num,#27'[0mÀÄ'#27'[1;30mÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ'#27'[0m');
 end
 else begin
  OutRankLn(Num,'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
  OutRankLn(Num,'³                                                       ³');
  OutRankLn(Num,'³        Õ¸PERATION   TOP 10 RECRUIT RANKINGS           ³');
  OutRankLn(Num,'³        Ô¾VERKILL2      '+PadStr(today.time+' / '+today.date,false,31)+'³');
  OutRankLn(Num,'³                                                       ³');
  OutRankLn(Num,'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
 end;
 OutRankLn(Num,' ');
 AnsiEnabled:=Found;
end;
{ OutputRankTable - Output rank table }
procedure OutputRankTable(SlotList:Tarray_1_100_of_TRank; Num:byte; Idx:byte);
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 J:integer;
begin
 if Idx<>2 then begin
  Found:=AnsiEnabled;
  if Idx=1 then AnsiEnabled:=false
  else AnsiEnabled:=true;
 end;
 OutRankLn(Idx,AnsiColor(4)+' ');
 case Num of
  1: begin
   OutRankLn(Idx,'             '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Most Powerful Recruits '+
  AnsiColor(4)+'  Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³            '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ             '+AnsiColor(
  8)+'³');
  end;
  2: begin
   OutRankLn(Idx,'               '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Wealthiest Recruits'+AnsiColor(
  4)+'   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³              '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ              '+AnsiColor(
  8)+'³');
  end;
  3: begin
   OutRankLn(Idx,'           '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Most Experienced Recruits'+
  AnsiColor(4)+'   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³          '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ            '+AnsiColor(
  8)+'³');
  end;
  4: begin
   OutRankLn(Idx,'         '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Recruits with the Most Crystals'+
  AnsiColor(4)+'   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³        '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ        '+AnsiColor(
  8)+'³');
  end;
  5: begin
   OutRankLn(Idx,'          '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Recruits with the Most Kills'+
  AnsiColor(4)+'   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³         '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ          '+AnsiColor(
  8)+'³');
  end;
  6: begin
   OutRankLn(Idx,'         '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Recruits with the Highest Stats'+
  AnsiColor(4)+'   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³        '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ        '+AnsiColor(
  8)+'³');
  end;
  7: begin
   OutRankLn(Idx,'             '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Most Accurate Recruits'+AnsiColor(
  4)+'   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³            '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ             '+AnsiColor(
  8)+'³');
  end;
  8: begin
   OutRankLn(Idx,'                '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   OutRankLn(Idx,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ  '+AnsiColor(12)+' Bravest Recruits'+AnsiColor(4)+
  '   Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
   OutRankLn(Idx,AnsiColor(15)+'³               '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ                '+AnsiColor(
  8)+'³');
  end;
 end;
 OutRankLn(Idx,AnsiColor(15)+'³                                                       '+AnsiColor(8)+'³');
 OutRankLn(Idx,AnsiColor(15)+'³ '+AnsiColor(5)+' ©  Recruits  ª                          ©  Score  ª  '+AnsiColor(8)+
  '³');
 OutRankLn(Idx,AnsiColor(15)+'³                                                       '+AnsiColor(8)+'³');
 J:=1;
 while (J<10) and (TotalPlayers>=J) do begin
  if length(SlotList[J].name)>0 then
   if SlotList[J].rank=0 then begin
    OutRankStr(Idx,AnsiColor(15)+'³'+AnsiColor(10)+PadStr('  '+IntToStr(J)+') '+SlotList[J].name+
  ' ..................................',false,38));
    OutRankLn(Idx,AnsiColor(15)+PadStr(IntToStr(SlotList[J].score)+'  ',true,17)+AnsiColor(8)+'³');
   end
   else begin
    if SlotList[J].rank>10 then I:=SlotList[J].rank-10
    else I:=SlotList[J].rank;
    OutRankStr(Idx,AnsiColor(15)+'³'+AnsiColor(10)+PadStr('  '+IntToStr(J)+') '+SlotList[J].name+' ('+IntToStr(
  I)+') ..................................',false,38));
    OutRankLn(Idx,AnsiColor(15)+PadStr(IntToStr(SlotList[J].score)+'  ',true,17)+AnsiColor(8)+'³');
   end;
  inc(J);
 end;
 if (TotalPlayers>=10) and (length(SlotList[J].name)>0) then
  if SlotList[J].rank=0 then begin
   OutRankStr(Idx,AnsiColor(15)+'³'+AnsiColor(10)+PadStr(' '+IntToStr(J)+') '+SlotList[J].name+
  ' ..................................',false,38));
   OutRankLn(Idx,AnsiColor(15)+PadStr(IntToStr(SlotList[J].score)+'  ',true,17)+AnsiColor(8)+'³');
  end
  else begin
   if SlotList[J].rank>10 then I:=SlotList[J].rank-10
   else I:=SlotList[J].rank;
   OutRankStr(Idx,AnsiColor(15)+'³'+AnsiColor(10)+PadStr(' '+IntToStr(J)+') '+SlotList[J].name+' ('+IntToStr(
  I)+') ..................................',false,38));
   OutRankLn(Idx,AnsiColor(15)+PadStr(IntToStr(SlotList[J].score)+'  ',true,17)+AnsiColor(8)+'³');
  end;
 OutRankLn(Idx,AnsiColor(15)+'³                                                       '+AnsiColor(8)+'³');
 OutRankLn(Idx,AnsiColor(7)+'ÀÄ'+AnsiColor(8)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
 if Idx<>2 then begin
  AnsiEnabled:=Found;
  if BulletinHeader<>'NONE' then OutRankLn(Idx,BulletinHeader);
 end;
end;
{ OutputTopWinners - Output top winners }
procedure OutputTopWinners(SlotList:Tarray_1_10_of_TBest; Num:byte);
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 Ok:boolean;                      { Result of the current operation }
 J:byte;
begin
 if Num<>2 then begin
  Found:=AnsiEnabled;
  if Num=1 then AnsiEnabled:=false
  else AnsiEnabled:=true;
 end;
 OutRankLn(Num,AnsiColor(4)+' ');
 OutRankLn(Num,'                '+AnsiColor(4)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
 OutRankLn(Num,AnsiColor(15)+'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(4)+'µ   '+AnsiColor(12)+'Squadrons Formed   '+AnsiColor(
  4)+'Æ'+AnsiColor(15)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ'+AnsiColor(7)+'Ä¿');
 OutRankLn(Num,AnsiColor(15)+'³               '+AnsiColor(4)+'ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ                '+AnsiColor(8)+
  '³');
 OutRankLn(Num,AnsiColor(15)+'³                                                       '+AnsiColor(8)+'³');
 OutRankLn(Num,AnsiColor(15)+'³ '+AnsiColor(5)+' ©  Team Name/Members  ª                 ©  Score  ª  '+AnsiColor(8)+
  '³');
 OutRankLn(Num,AnsiColor(15)+'³                                                       '+AnsiColor(8)+'³');
 J:=1;
 Ok:=false;
 for I:=1 to 10 do
  if SlotList[I].name<>'DONE›' then begin
   Ok:=true;
   OutRankStr(Num,AnsiColor(15)+'³'+AnsiColor(10)+PadStr('  '+IntToStr(J)+') '+SlotList[I].name+' ('+IntToStr(
  SlotList[I].days)+') ..................................',false,38));
   OutRankLn(Num,AnsiColor(15)+PadStr(IntToStr(SlotList[I].score)+'  ',true,17)+AnsiColor(8)+'³');
   inc(J);
  end;
 if not Ok then OutRankLn(Num,AnsiColor(15)+'³         '+AnsiColor(12)+'[  No Squadrons have been formed! ]'+
  AnsiColor(8)+'           ³');
 OutRankLn(Num,AnsiColor(15)+'³                                                       '+AnsiColor(8)+'³');
 OutRankLn(Num,AnsiColor(7)+'ÀÄ'+AnsiColor(8)+'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
 OutRankLn(Num,' ');
 if Num<>2 then AnsiEnabled:=Found;
end;
{ UpdateFameRecords - Update Hall of Fame records }
procedure UpdateFameRecords(SlotList:Tarray_1_100_of_TRank; Num:byte);
var Rec:TBest;                    { Record }
 I:byte;
 Amt:longint;                     { Amount under consideration }
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Slot:integer;                    { Slot }
 ItemList:Tarray_1_10_of_TBest;   { Item list }
begin
 I:=0;
 for Slot:=1 to 10 do begin
  ItemList[Slot].name:='DONE›';
  ItemList[Slot].days:=0;
  ItemList[Slot].score:=0;
 end;
 assign(f_r57,DataPath+squadronfn);
 reset(f_r57);
 for Slot:=1 to 10 do begin
  seek(f_r57,Slot);
  read(f_r57,r_r57);
  if length(r_r57.f0)>0 then ItemList[Slot].name:=r_r57.f0;
 end;
 close(f_r57);
 for Slot:=1 to 10 do
  for J:=1 to 40 do begin
   Amt:=0;
   if bases[J].f54=Slot then begin
    inc(ItemList[Slot].score,25000);
    if bases[J].f53 then inc(ItemList[Slot].score,2500);
    Amt:=bases[J].f26;
    inc(ItemList[Slot].score,Amt*1000);
    Amt:=bases[J].f23;
    inc(ItemList[Slot].score,Amt*500);
   end;
  end;
 BuildRankList(1,SlotList);
 for Slot:=1 to 10 do
  for J:=1 to TotalPlayers do
   if (SlotList[J].rank>0) and CombineSkills(SlotList[J].rank,lo(Slot)) then begin
    SlotList[J].score:=SlotList[J].score*3;
    inc(ItemList[Slot].score,SlotList[J].score);
    inc(ItemList[Slot].days);
   end;
 BuildRankList(3,SlotList);
 for Slot:=1 to 10 do for J:=1 to TotalPlayers do if (SlotList[J].rank>0) and CombineSkills(SlotList[J].rank,lo(Slot))
  then inc(
  ItemList[Slot].score,SlotList[J].score);
 for K:=2 to 10 do begin
  Rec:=ItemList[K];
  Idx:=K-1;
  while (ItemList[Idx].score<Rec.score) and (Idx>0) do begin
   ItemList[Idx+1]:=ItemList[Idx];
   dec(Idx);
  end;
  ItemList[Idx+1]:=Rec;
 end;
 if Num=1 then begin
  ClearScreen;
  OutputTopWinners(ItemList,2);
  PausePrompt;
 end
 else begin
  if AsciiScorePath<>'NONE' then OutputTopWinners(ItemList,1);
  if AnsiScorePath<>'NONE' then OutputTopWinners(ItemList,0);
 end;
end;
{ ShowCategoryRanks - Show category ranks }
procedure ShowCategoryRanks(var SlotList:Tarray_1_100_of_TRank; Num:byte; Idx:byte);
begin
 BuildRankList(Num,SlotList);
 SortRankList(SlotList);
 if Idx=1 then begin
  ClearScreen;
  OutputRankTable(SlotList,Num,2);
  PausePrompt;
 end
 else begin
  if AsciiScorePath<>'NONE' then OutputRankTable(SlotList,Num,1);
  if AnsiScorePath<>'NONE' then OutputRankTable(SlotList,Num,0);
 end;
end;
{ CheckPowerWealthRec - Check power wealth record }
procedure CheckPowerWealthRec(Flag:boolean; SlotList:Tarray_1_100_of_TRank);
begin
 assign(f_r1022,DataPath+famefn);
 reset(f_r1022);
 read(f_r1022,r_r1022);
 if not Flag then begin
  if SlotList[1].score>r_r1022.f162 then begin
   if player.f0=SlotList[1].name then SendLn(AnsiColor(12)+'All Time Record for Most Powerful Player!');
   r_r1022.f162:=SlotList[1].score;
   r_r1022.f166:=SlotList[1].name;
  end;
 end
 else if SlotList[1].score>r_r1022.f187 then begin
  if player.f0=SlotList[1].name then SendLn(AnsiColor(12)+'All Time Record for Wealthiest Player!');
  r_r1022.f187:=SlotList[1].score;
  r_r1022.f191:=SlotList[1].name;
 end;
 seek(f_r1022,0);
 write(f_r1022,r_r1022);
 close(f_r1022);
end;
{ ExportTopTenFiles - Export top 10 files }
procedure ExportTopTenFiles;
var SlotList:Tarray_1_100_of_TRank; { Slot list }
 fillA28:byte;                    { Preserve data segment spacing }
begin
 if (AsciiScorePath='NONE') and (AnsiScorePath='NONE') then exit;
 GetDateTimeStr;
 if AsciiScorePath<>'NONE' then begin
  assign(WorkTextFile,AsciiScorePath+'TOP10.ASC');
  rewrite(WorkTextFile);
  PrintRankHeader(1);
 end;
 if AnsiScorePath<>'NONE' then begin
  assign(AnsiOutFile,AnsiScorePath+'TOP10.ANS');
  rewrite(AnsiOutFile);
  PrintRankHeader(0);
 end;
 SendCRLF;
 ShowCategoryRanks(SlotList,1,0);
 CheckPowerWealthRec(false,SlotList);
 ShowCategoryRanks(SlotList,2,0);
 CheckPowerWealthRec(true,SlotList);
 ShowCategoryRanks(SlotList,3,0);
 ShowCategoryRanks(SlotList,4,0);
 ShowCategoryRanks(SlotList,5,0);
 ShowCategoryRanks(SlotList,6,0);
 ShowCategoryRanks(SlotList,7,0);
 ShowCategoryRanks(SlotList,8,0);
 UpdateFameRecords(SlotList,0);
 if AsciiScorePath<>'NONE' then close(WorkTextFile);
 if AnsiScorePath<>'NONE' then close(AnsiOutFile);
end;
{ GetTopPlayerName - Get top player name }
procedure GetTopPlayerName(var TextStr:Str20);
var I:byte;
 Amt:longint;                     { Amount under consideration }
 Factor:real;                     { Factor }
 Rate:real;                       { Rate }
 SlotList:Tarray_1_100_of_TRank;  { Slot list }
begin
 for I:=1 to TotalPlayers do begin
  SlotList[I].name:='';
  SlotList[I].score:=0;
  SlotList[I].rank:=0;
  seek(f_player,I);
  read(f_player,player2);
  if (player2.f0<>player.f0) and ((player2.f115=player.f115) and ((player2.f116=player.f116) and ((player2.f114=
  player.f114) and ((player2.f117=2) and ((length(player2.f0)>0) and (CombineSkills(player2.f176,
   bases[CurBaseIdx].f54) or (
  player2.f0=bases[CurBaseIdx].f32))))))) then begin
   SlotList[I].name:=player2.f0;
   SlotList[I].rank:=player2.f176;
   Rate:=0.0;
   if player2.f128>0 then Rate:=player2.f126[1]/player2.f128
   else Rate:=0.0;
   Amt:=player2.f91;
   Rate:=Amt*15*Rate;
   if player2.f89>0 then begin
    Factor:=player2.f87[1]/player2.f89;
    Rate:=Rate*Factor;
   end
   else Factor:=0.0;
   SlotList[I].score:=player2.f144[1]*30+(player2.f138[1]*20+((player2.f85+1)*300+(player2.f119+player2.f121+
  player2.f124)*65+player2.f132[1]*20))+round(Rate);
   if (player2.f114<=5) and (player2.f114>0) then inc(SlotList[I].score,(player2.f114-1)*10);
   if (player2.f122[1]<1) and (SlotList[I].score>0) then SlotList[I].score:=SlotList[I].score div 2;
   if (player2.f91<=1) or (player2.f81<=500) then SlotList[I].score:=1;
  end;
 end;
 SortRankList(SlotList);
 TextStr:=SlotList[1].name;
end;
{ HallOfFameMenu - Hall of Hall of Fame menu }
procedure HallOfFameMenu;
var SlotList:Tarray_1_100_of_TRank; { Slot list }
 fillA28:array[1..2] of byte;     { Preserve data segment spacing }
 Ch:char;                         { Input character or menu response }
begin
 repeat
  ClearScreen;
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   if AnsiTermActive then SendTermCmd('j')
   else begin
    SendLn(AnsiColor(13)+'Records Room');
    SendLn(AnsiColor(5)+'~~~~~~~~~~~~'+AnsiColor(10));
    SendLn('-[A]  Total Ability');
    SendLn('-[B]  Bravery');
    SendLn('-[C]  Combat Accuracy');
    SendLn('-[E]  Experience');
    SendLn('-[K]  Total Kills');
    SendLn('-[O]  Owned Crystals');
    SendLn('-[P]  Power');
    SendLn('-[S]  Squadrons');
    SendLn('-[W]  Wealth');
    SendCRLF;
    SendLn('-[H]  Hall Of Fame');
    SendCRLF;
    SendLn('-[*]  Back to HQ');
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Records>  é ');
   end;
   if TermLineFlags[5]<>0 then Ch:=upcase(AbortKeyChar)
   else
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'*','A'..'C','E','H','K','O','P','S','W']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   if Ch='H' then ShowAllTimeFame
   else begin
    GetDateTimeStr;
    case Ch of
     'S': UpdateFameRecords(SlotList,1);
     'P': ShowCategoryRanks(SlotList,1,1);
     'W': ShowCategoryRanks(SlotList,2,1);
     'E': ShowCategoryRanks(SlotList,3,1);
     'O': ShowCategoryRanks(SlotList,4,1);
     'K': ShowCategoryRanks(SlotList,5,1);
     'A': ShowCategoryRanks(SlotList,6,1);
     'C': ShowCategoryRanks(SlotList,7,1);
     'B': ShowCategoryRanks(SlotList,8,1);
    end;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
end.
