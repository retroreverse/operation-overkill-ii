{ =========================================================================== }
{  OOBANK.PAS                                                                 }
{  Complex Storage Bank, loans, transfers, and squadron vault                 }
{ =========================================================================== }
unit OOBANK;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
procedure StorageBankMenu;
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
procedure TransferCrystals; forward;
procedure ApplyForLoan; forward;
procedure RepayBankLoan; forward;
procedure DepositCrystals(Num:byte); forward;
procedure WithdrawCrystals(Flag:boolean); forward;
procedure SquadronBankMenu; forward;
{ TransferCrystals - Transfer crystals }
procedure TransferCrystals;
var Amt:longint;                  { Amount under consideration }
 Total:longint;                   { Running total }
 Line:Str20;                      { Current line of text }
begin
 if player.f181>0 then ShowAlert('Your loan prohibits you from transferring crystals to another account.')
 else begin
  SelectPlayer(1,Line);
  if length(Line)<=0 then exit;
  if Line=player.f0 then exit;
  if not FindPlayerByName(true,Line) then SendLn(chr(LineFeedChar)+AnsiColor(12)+
   'That person is not on the recruiting list.')
  else begin
   SendCRLF;
   seek(f_player,OpponentRecNum);
   read(f_player,player2);
   SendLn(AnsiColor(15)+'You have '+IntToStr(player.f177)+' crystals in storage.');
   SendCRLF;
   Total:=ReadNumber(AnsiColor(9)+'How many crystals to transfer to '+player2.f0+'?  é ');
   SendCRLF;
   if Total>player.f177 then SendLn(AnsiColor(12)+'That''s more crystals than you have on hand.')
   else if Total>0 then begin
    player2.f177:=player2.f177+Total;
    if player2.f177>1000000 then begin
     SendLn(AnsiColor(12)+'Maximum limit reached at a deposit of one million crystals.');
     SendCRLF;
     Amt:=player2.f177-1000000;
     player2.f177:=1000000;
     player.f177:=player.f177-Total;
     player.f177:=player.f177+Amt;
    end
    else player.f177:=player.f177-Total;
    LogBulletin('2',IntToStr(Total),player2.f0,player.f0);
    seek(f_player,OpponentRecNum);
    write(f_player,player2);
    SendLn(AnsiColor(14)+'...Crystals transferred!');
   end;
  end;
  PausePrompt;
 end;
end;
{ ApplyForLoan - Apply for loan }
procedure ApplyForLoan;
var Amt:longint;                  { Amount under consideration }
 Ch:char;                         { Input character or menu response }
 I:byte;
 J:byte;
begin
 ClearScreen;
 { (sic) original phrasing }
 SendLn(AnsiColor(11)+'As you step up the loan officer''s window, a dark haired clerk steps up');
 SendLn('to the window and drops a heavy book upon the counter.');
 LoadBankAccount(player.f0,r_inv,I);
 if player.f0<>r_inv.f0 then begin
  SendCRLF;
  SendLn(AnsiColor(10)+'"I can''t seem to find any record of you here.  I think you might have');
  SendLn(' made a mistake?"');
  PausePrompt;
 end
 else begin
  if r_inv.f21=0 then begin
   SendCRLF;
   SendLn(AnsiColor(15)+'"Although I am glad to see your eagerness to pay off your loan, it is');
   SendLn('customary to first make a loan before attempting to pay it off!"');
   PausePrompt;
  end
  else begin
   Ch:='N';
   SendCRLF;
   SendLn(AnsiColor(10)+'"You currently have an outstanding loan of '+IntToStr(r_inv.f21)+' crystals."');
   ShowCrystals;
   SendCRLF;
   if player.f77>r_inv.f21 then begin
    SendStr(AnsiColor(9)+'Would you like to pay off the entire loan?  é ');
    AskYesNo(Ch,'Y');
    if Ch='Y' then begin
     dec(player.f77,player.f181);
     player.f181:=0;
     if r_inv.f21>=10000 then inc(r_inv.f25);
     r_inv.f21:=0;
     r_inv.f27:=0;
     r_inv.f36:=0;
     SendCRLF;
     SendLn(AnsiColor(14)+'"Well, that completely pays off your loan!  I will make the appropriate');
     SendLn(' credit changes.  Good morrow to you!"');
     PausePrompt;
    end
    else SendCRLF;
   end;
   if Ch='N' then begin
    Amt:=ReadNumber(AnsiColor(10)+'How many crystals would you like to payback?  é ');
    if Amt>player.f77 then ShowAlert('You don''t have that many crystals!')
    else begin
     SendCRLF;
     player.f77:=player.f77-Amt;
     J:=lo(r_inv.f21);
     dec(r_inv.f21,Amt);
     if r_inv.f21<0 then r_inv.f21:=0;
     if r_inv.f21=0 then begin
      SendLn(AnsiColor(14)+'"Well, that completely pays off you loan. I will make the appropriate');
      SendLn(' changes to your credit.  Good morrow to you!"');
      if J>=10000 then inc(r_inv.f25);
      r_inv.f27:=0;
      r_inv.f36:=0;
     end
     else SendLn(AnsiColor(14)+'"'+IntToStr(r_inv.f21)+' crystals remain to be paid off."');
     PausePrompt;
     player.f181:=r_inv.f21;
    end;
   end;
  end;
  SaveBankAccount(r_inv,I);
 end;
end;
{ RepayBankLoan - Repay bank loan }
procedure RepayBankLoan;
var I:byte;
 J:integer;
 Done:boolean;                    { Loop termination flag }
 Found:boolean;                   { Indicates a matching entry }
 Amt:longint;                     { Amount under consideration }
 Total:longint;                   { Running total }
 Ch:char;                         { Input character or menu response }
 K:byte;
 Line:Str80;                      { Current line of text }
 Idx:integer;                     { Selected entry number }
 Num:integer;
 Code:byte;                       { Numeric result or status code }
begin
 ClearScreen;
 SendLn(AnsiColor(3)+'As you step up to the bank loan window, a dark haired clerk drops a heavy');
 SendLn('credit book upon the counter and begins thumbing through it.');
 LoadBankAccount(player.f0,r_inv,Code);
 if r_inv.f0<>player.f0 then begin
  SendCRLF;
  SendLn(AnsiColor(13)+'"Hmmm.  For some reason I can''t seem to find you in my records!  Since');
  SendLn(' the old bank went out of business...(worthless Hydrites)... I''ve had a');
  SendLn(' bit of trouble locating some of the accounts.  I assure you that there');
  SendLn(' will be very few problems, if any.  I can simply open a new account for');
  SendLn(' you, and we will be on our way!"');
  Found:=false;
  Done:=false;
  assign(f_inv,DataPath+bankfn);
  reset(f_inv);
  I:=0;
  repeat
   inc(I);
   seek(f_inv,I);
   read(f_inv,r_inv);
   if r_inv.f0='NOBODY' then Found:=true;
  until Found or (I=100);
  close(f_inv);
  Code:=I;
  r_inv.f0:=player.f0;
  r_inv.f21:=0;
  r_inv.f25:=0;
  r_inv.f26:=0;
  r_inv.f27:=0;
  r_inv.f28:=0;
  r_inv.f32:=0;
  r_inv.f36:=0;
  r_inv.f38:=true;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(13)+'"Ah!  Here''s your records.  Let''s see what it says..."');
 end;
 SendCRLF;
 J:=r_inv.f25-r_inv.f26;
 SendLn(AnsiColor(15)+'Bank Records');
 SendLn(AnsiColor(5)+'~~~~~~~~~~~~');
 SendLn(AnsiColor(11)+'Account''s Name  [: '+AnsiColor(3)+player.f0);
 SendLn(AnsiColor(11)+'Amount on Loan  [: '+AnsiColor(3)+IntToStr(r_inv.f21)+' crystals');
 SendLn(AnsiColor(11)+'Credit Rating   [: '+AnsiColor(3)+IntToStr(J));
 if r_inv.f21=0 then begin
  if J>=0 then begin
   if r_inv.f26=0 then begin
    if r_inv.f25>0 then begin
     SendCRLF;
     SendLn(AnsiColor(14)+'"It appears you have an EXCELLENT credit rating, currently!  I am most"');
     SendLn(' honored to help you with any financial crystalage needs today!"');
    end;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(13)+'"Although it appears that you have had some problems in the PAST, it');
    SendLn(' appears that your credit is currently in good standing."');
   end;
  end
  else if J<1 then
   if r_inv.f25=0 then begin
    if r_inv.f26>=5 then begin
     SendCRLF;
     SendLn(AnsiColor(12)+'"It is individuals like yourself that brought this holocaust upon us all!');
     SendLn(' This Savings and Loans bank refuses to deal with crystal-sucking vermin');
     SendLn(' such as yourself!  Please remove your... filthy, Hydrite-loving carcus');
     SendLn(' from my bank!"');
    end
    else begin
     SendCRLF;
     SendLn(AnsiColor(12)+'"This bank can tolerate this sort of behavior for only a VERY short time.');
     SendLn(' Crystal-hoarding vermin like yourself give this Complex a bad name.  Be');
     SendLn(' warned that you should amend your ways... and SOON!"');
    end;
   end
   else begin
    SendCRLF;
    SendLn(AnsiColor(12)+'"I wish our records were incorrect in this case, because it appears that');
    SendLn(' you have tried to default on your loan in the past?  This sort of action');
    SendLn(' does not reflect highly upon your credit standing.  However, since we must');
    SendLn(' give you the chance to correct yourself..."');
   end;
  PausePrompt;
  if r_inv.f26<=5 then begin
   Line:='None';
   K:=0;
   Idx:=0;
   Amt:=player.f85*2*3+1+J*2;
   Amt:=Amt*1000;
   if Amt<1000 then Amt:=1000;
   repeat
    Done:=true;
    ClearScreen;
    SendLn(AnsiColor(14)+'"With our current discussion, the best I can offer you is the following:"');
    SendCRLF;
    SendLn(AnsiColor(11)+'-Current Level  :[ '+AnsiColor(15)+IntToStr(player.f85));
    SendLn(AnsiColor(11)+'-Maximum Loan   :[ '+AnsiColor(15)+IntToStr(Idx+Amt)+' crystals');
    SendLn(AnsiColor(11)+'-Interest Rate  :[ '+AnsiColor(15)+'21.5% compound');
    if (player.f132[1]>0) or ((player.f138[1]>0) or (player.f144[1]>0)) then SendLn(AnsiColor(11)+
  '-Collateral     :[ '+AnsiColor(15)+Line);
    SendLn(AnsiColor(11)+'-Deadline       :[ '+AnsiColor(12)+'5 Entry Loan');
    if (player.f132[1]>0) or ((player.f138[1]>0) or (player.f144[1]>0)) then begin
     SendCRLF;
     SendStr(AnsiColor(9)+'Do want to raise the maximum loan by offering collateral?  é ');
     AskYesNo(Ch,'N');
     if Ch='Y' then begin
      Done:=false;
      SendCRLF;
      SendLn(AnsiColor(13)+'"It IS possible to increase the value of your loan by using one of your');
      SendLn(' items for collateral.  Please remember that if you default on your loan,');
      SendLn(' the bank will retain possession of the item used as collateral on this');
      SendLn(' loan.  You may, in the meantime, continue to use the item chosen for');
      SendLn(' collateral."');
      SendCRLF;
      if player.f132[1]>0 then SendLn(AnsiColor(11)+'1) '+AnsiColor(14)+handnames[player.f132[1]])
      else SendLn(AnsiColor(11)+'1) '+AnsiColor(3)+'No Weapon #1');
      if player.f138[1]>0 then SendLn(AnsiColor(11)+'2) '+AnsiColor(14)+handnames[player.f138[1]])
      else SendLn(AnsiColor(11)+'2) '+AnsiColor(3)+'No Weapon #2');
      if player.f144[1]>0 then SendLn(AnsiColor(11)+'3) '+AnsiColor(14)+armournames[player.f144[1]])
      else SendLn(AnsiColor(11)+'3) '+AnsiColor(3)+'No Armor');
      SendLn(AnsiColor(11)+'4) '+AnsiColor(3)+'No Collateral');
      SendCRLF;
      Num:=ReadNumber(AnsiColor(9)+'Use which item for collateral?  é ');
      if (Num>0) and (Num<5) then
       case Num of
        1: begin
         if player.f132[1]>0 then begin
          K:=lo(player.f132[1]);
          Line:=handnames[player.f132[1]];
          Idx:=player.f134*100+player.f132[1]*1000;
         end;
        end;
        2: begin
         if player.f138[1]>0 then begin
          K:=lo(player.f138[1]);
          Line:=handnames[player.f138[1]];
          Idx:=player.f140*100+player.f138[1]*1000;
         end;
        end;
        3: begin
         if player.f144[1]>0 then begin
          K:=player.f144[1]+100;
          Line:=armournames[player.f144[1]];
          Idx:=player.f144[1]*2000;
         end;
        end;
        4: begin
         K:=0;
         Line:='None';
         Idx:=0;
        end;
       end;
     end;
    end;
    if Done then begin
     SendCRLF;
     SendStr(AnsiColor(7)+'Do wish to accept these terms?  é ');
     AskYesNo(Ch,'N');
     if Ch='Y' then begin
      SendCRLF;
      Total:=ReadNumber(AnsiColor(9)+'How many crystals do you want to loan?  é ');
      SendCRLF;
      if Total>0 then
       if Idx+Amt<Total then ShowAlert('The loan must be under '+IntToStr(Idx+Amt)+' crystals.')
       else begin
        player.f181:=Total;
        inc(player.f77,Total);
        r_inv.f21:=Total;
        WriteGameLog('N','Loaned '+IntToStr(Total)+' crystals from the bank');
        Total:=Total div 5;
        inc(player.f181,Total);
        r_inv.f21:=player.f181;
        r_inv.f36:=5;
        r_inv.f27:=K;
        ClearScreen;
        SendStr(AnsiColor(12));
        SendLn('"If the loan payment is not paid within FIVE game plays, you will be fined');
        SendLn(' a 75% value of your loan.  Each day the loan is late, another fine penalty');
        SendLn(' will be added to the amount that is due."');
        SendCRLF;
        SendLn(AnsiColor(7)+'The loan officer quickly puts a small tool against your neck that triggers');
        SendLn('a quick pain!  You step back and rub your neck, wondering what poison he has');
        SendLn('injected into your body.');
        SendCRLF;
        SendLn(AnsiColor(12)+'"Be warned that this Complex will not tolerate illegal activity with');
        SendLn(' regard to loans.  My little ''insurance'' policy that I just implanted in');
        SendLn(' your system will surely guarantee the loan payment," the officer grins.');
        SendCRLF;
        SendLn(AnsiColor(15)+'Interest has just been added to your loan as a processing fee, and');
        SendLn('your current loan total is now '+IntToStr(player.f181)+' crystals.');
        PausePrompt;
       end;
     end;
    end;
   until Done;
  end;
 end
 else begin
  SendCRLF;
  SendLn(AnsiColor(14)+'"When you have paid off your current loan, we will then be able to conduct');
  SendLn(' business as usual."');
  SendCRLF;
  SendLn(AnsiColor(3)+'And with that, he grins and purposely slams his credit book shut.');
  PausePrompt;
 end;
 SaveBankAccount(r_inv,Code);
end;
{ DepositCrystals - Deposit crystals }
procedure DepositCrystals(Num:byte);
var Amt:longint;                  { Amount under consideration }
 Total:longint;                   { Running total }
begin
 SendCRLF;
 if player.f77>0 then begin
  Amt:=ReadNumber(AnsiColor(10)+'How many crystals to deposit?  é ');
  if Amt>0 then
   if Amt>player.f77 then ShowAlert('You only have '+IntToStr(player.f77)+' on hand.')
   else begin
    if Num=0 then player.f177:=player.f177+Amt
    else r_r57.f53:=r_r57.f53+Amt;
    if (player.f177>1000000) or ((r_r57.f53>1000000) and (Num=1)) then begin
     SendCRLF;
     SendLn(AnsiColor(12)+'Maximum limit reached at a deposit of one million crystals.');
     PausePrompt;
     if Num=0 then begin
      Total:=player.f177-1000000;
      player.f177:=1000000;
     end
     else begin
      Total:=r_r57.f53-1000000;
      r_r57.f53:=1000000;
     end;
     player.f77:=player.f77-Amt;
     player.f77:=player.f77+Total;
     Num:=99;
    end
    else player.f77:=player.f77-Amt;
    if Num<>99 then begin
     SendCRLF;
     SendLn(AnsiColor(15)+'...Deposit secured!');
     PausePrompt;
    end;
   end;
 end
 else begin
  SendLn(AnsiColor(12)+'You don''t have any water crystals to deposit.');
  PausePrompt;
 end;
end;
{ WithdrawCrystals - Withdraw crystals }
procedure WithdrawCrystals(Flag:boolean);
var Amt:longint;                  { Amount under consideration }
 Ch:char;                         { Input character or menu response }
begin
 SendCRLF;
 if ((player.f177>0) and not Flag) or ((r_r57.f53>0) and (Flag=true)) then begin
  SendStr(AnsiColor(10)+'Withdraw ALL crystals from storage?  é ');
  AskYesNo(Ch,'N');
  if Ch='Y' then begin
   if not Flag then Amt:=player.f177
   else Amt:=r_r57.f53;
  end
  else begin
   SendCRLF;
   Amt:=ReadNumber(AnsiColor(10)+'How many crystals to withdraw?  é ');
  end;
  if ((Amt>player.f177) and not Flag) or ((Amt>r_r57.f53) and (Flag=true)) then begin
   SendCRLF;
   SendStr(AnsiColor(12)+'You only have ');
   if not Flag then SendStr(IntToStr(player.f177))
   else SendStr(IntToStr(r_r57.f53));
   SendLn(' crystals in storage.');
   PausePrompt;
  end
  else if Amt>0 then begin
   player.f77:=player.f77+Amt;
   if not Flag then player.f177:=player.f177-Amt
   else r_r57.f53:=r_r57.f53-Amt;
   SendCRLF;
   SendLn(AnsiColor(15)+'...Withdrawal secured!');
   PausePrompt;
  end;
 end
 else ShowAlert('You don''t have any water crystals in storage.');
end;
{ SquadronBankMenu - Squadron bank menu }
procedure SquadronBankMenu;
var Ch:char;                      { Input character or menu response }
 I:byte;
begin
 if player.f176>0 then begin
  if player.f176>10 then I:=player.f176-10
  else I:=player.f176;
  assign(f_r57,DataPath+squadronfn);
  reset(f_r57);
  seek(f_r57,I);
  read(f_r57,r_r57);
  repeat
   ClearScreen;
   TermLineFlags[5]:=0;
   CheckTimeLeft;
   if not GameOverFlag then begin
    SendLnAbort(AnsiColor(15)+'Squadron #'+IntToStr(I)+' Storage');
    SendLnAbort(AnsiColor(7)+'~~~~~~~~~~~~~~~~~~~');
    SendLnAbort(AnsiColor(14)+'Stored crystals : '+IntToStr(r_r57.f53));
    SendLnAbort(''+AnsiColor(11));
    SendLnAbort('-[D]  Deposit');
    SendLnAbort('-[W]  Withdraw');
    SendLnAbort('');
    SendLnAbort('-[*] Exit');
    ShowCrystals;
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Squadron Bank>  é ');
    repeat
     Ch:=upcase(GetKey);
    until (Ch in [#13,'*','D','W']) or (not CommCarrier or GameOverFlag);
    if Ch=#13 then Ch:='*';
    SendLn(Ch);
    case Ch of
     'D': DepositCrystals(1);
     'W': WithdrawCrystals(true);
    end;
   end;
  until (Ch='*') or (GameOverFlag or not CommCarrier);
  seek(f_r57,I);
  write(f_r57,r_r57);
  close(f_r57);
 end
 else ShowAlert('You are not a member of a Squadron.');
end;
{ StorageBankMenu - Storage bank menu }
procedure StorageBankMenu;
var Ch:char;                      { Input character or menu response }
begin
 repeat
  ClearScreen;
  TermLineFlags[5]:=0;
  CheckTimeLeft;
  if not GameOverFlag then begin
   if AnsiTermActive then SendTermCmd('d'+IntToStr(player.f177)+'_'+IntToStr(player.f181)+'_'+IntToStr(player.f176)+
    '_'+
  IntToStr(player.f77))
   else begin
    SendLnAbort(AnsiColor(13)+'Storage Bank:');
    SendLnAbort(AnsiColor(5)+'~~~~~~~~~~~~');
    SendLnAbort(AnsiColor(15)+'Crystals in Savings : '+IntToStr(player.f177));
    SendLnAbort('Crystals on Loan    : '+IntToStr(player.f181));
    SendLnAbort(''+AnsiColor(11));
    SendLnAbort('-[D]  Deposit');
    SendLnAbort('-[W]  Withdraw');
    SendLnAbort('-[L]  Make a loan');
    SendLnAbort('-[P]  Pay off loan');
    if player.f176>0 then SendLnAbort('-[S]  Squadron Account');
    SendLnAbort('-[T]  Transfer crystals');
    SendLnAbort('');
    SendLnAbort('-[*]  Exit to Chambers');
    ShowCrystals;
    SendCRLF;
    SendStr(AnsiColor(9)+'-<Bank>  é ');
   end;
   repeat
    Ch:=upcase(GetKey);
   until (Ch in [#13,'*','D','L','P','S'..'T','W']) or (not CommCarrier or GameOverFlag);
   if Ch=#13 then Ch:='*';
   SendLn(Ch);
   case Ch of
    'D': DepositCrystals(0);
    'W': WithdrawCrystals(false);
    'L': RepayBankLoan;
    'P': ApplyForLoan;
    'T': TransferCrystals;
    'S': SquadronBankMenu;
   end;
  end;
 until (Ch='*') or (GameOverFlag or not CommCarrier);
end;
end.
