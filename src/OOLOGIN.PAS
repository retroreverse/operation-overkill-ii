{ =========================================================================== }
{  OOLOGIN.PAS                                                                }
{  Player login sequence, mail/inform alerts, and intro story                 }
{ =========================================================================== }
unit OOLOGIN;
{$S-,I+,R-,B-,V-,G-,F+,O+}
interface
uses oocrt,dos,OOGLOBAL;
var
 LoginHasAlerts:boolean;          { Login has alerts }
procedure RunPlayerLogin;
implementation
uses OOLIB,OODISP,OOIO,OOCOMM;
procedure CheckInterBbsMsg; forward;
procedure LoadGateGuardInfo; forward;
procedure ShowNewMsgCount; forward;
procedure CheckNewEmail; forward;
procedure CheckBankStorage; forward;
procedure ShowInformReport; forward;
procedure ReadPendingEmail; forward;
procedure ShowWelcomeStory; forward;
procedure ShowPrisonerList; forward;
procedure ResetSessionArrays; forward;
procedure ShowOverkillBanner; forward;
procedure CheckVaccineDecay; forward;
procedure CheckAfbStatus; forward;
procedure ShowComplexIntro; forward;
{ CheckInterBbsMsg - Check inter BBS message }
procedure CheckInterBbsMsg;
var Line:string;                  { Current line of text }
 I:integer;
 BinFile:file;                    { Bin file handle }
 fill182:array[1..2] of byte;     { Preserve data segment spacing }
begin
 if not InterBbsMode then exit;
 assign(BinFile,DataPath+'OW1.DOS');
 {$I-}reset(BinFile,128){$I+};
 if ioresult=0 then exit;
 WriteGameLog('Z','²±° Required interBBS files are not present/valid!!  Files corrupted!!');
 for I:=0 to 14 do begin
  case I of
   0: Line:=DataPath+bankfn;
   1: Line:=DataPath+basesfn;
   2: Line:=DataPath+emailfn;
   3: Line:=DataPath+informfn;
   4: Line:=DataPath+itemsfn;
   5: Line:=DataPath+messagesfn;
   6: Line:=DataPath+nukemfn;
   7: Line:=DataPath+overkillfn;
   8: Line:=DataPath+prisonfn;
   9: Line:=DataPath+squadronfn;
   10: Line:=DataPath+userfn;
   11: Line:=DataPath+controlfn;
   12: Line:=DataPath+monstersfn;
   13: Line:=DataPath+famefn;
   14: Line:=DataPath+supplyfn;
  end;
  assign(BinFile,Line);
  rewrite(BinFile,128);
  close(BinFile);
 end;
 for I:=0 to 100 do begin
  r26[I].f0:='';
  r26[I].f21:=0;
  r26[I].f22:=0;
  r26[I].f23:=0;
  r26[I].f24:=0;
  r26[I].f25:=true;
 end;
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
 for I:=1 to 40 do begin
  bases[I].f0:='';
  bases[I].f21:=0;
  bases[I].f22:=0;
  bases[I].f23:=0;
  bases[I].f24:=0;
  bases[I].f26:=0;
  bases[I].f27:=0;
  bases[I].f29:='  ';
  bases[I].f32:='';
  bases[I].f53:=false;
  bases[I].f54:=0;
 end;
 for I:=0 to 30 do begin
  wpns[I].f0:=0;
  wpns[I].f1:=0;
  wpns[I].f2:=0;
  wpns[I].f3:=0;
  wpns[I].dmg[1]:=0;
  wpns[I].dmg[2]:=0;
  wpns[I].dmg[3]:=0;
 end;
 SendCRLF;
 SendLn(AnsiColor(12)+'À¯ The required interBBS files are not present/valid!!  All game files');
 SendLn('   have been corrupted!!');
 PausePrompt;
 halt;
end;
{ LoadGateGuardInfo - Load gate guard info }
procedure LoadGateGuardInfo;
begin
 seek(f_player,0);
 read(f_player,player2);
 if player2.f122[1]<1 then begin
  UnlimitedSupply:=false;
  assign(f_r54,DataPath+supplyfn);
  reset(f_r54);
  read(f_r54,r_r54);
  close(f_r54);
 end
 else UnlimitedSupply:=true;
end;
{ ShowNewMsgCount - Show new message count }
procedure ShowNewMsgCount;
var I:integer;
begin
 I:=TotalCommMsgs-player.f69;
 SendCRLF;
 SendStr(AnsiColor(15));
 if I>0 then begin
  if I=1 then SendLn('1 new message in the Communications Post!')
  else SendLn(IntToStr(I)+' new messages in the Communications Post!');
 end
 else SendLn('No new messages in the Communications Post.');
end;
{ CheckNewEmail - Check new email }
procedure CheckNewEmail;
var I:byte;
 J:integer;
begin
 assign(f_mail,DataPath+emailfn);
 reset(f_mail);
 I:=0;
 SendCRLF;
 SendStr(AnsiColor(15)+'Checking for E-Mail...');
 for J:=1 to TotalEmails-1 do begin
  seek(f_mail,J);
  read(f_mail,r_mail);
  if ((r_mail.f0=player.f0) or (r_mail.f0='ALL')) and ((r_mail.f104=1) or (r_mail.f104=50)) then inc(I);
 end;
 if I>0 then begin
  if AnsiTermActive then SendTermCmd('$M');
  if I>1 then SendLn(AnsiColor(140)+IntToStr(I)+' messages!')
  else SendLn(AnsiColor(140)+IntToStr(I)+' message!');
 end
 else SendLn('None.');
 close(f_mail);
end;
{ CheckBankStorage - Check bank storage }
procedure CheckBankStorage;
var I:byte;
begin
 LoadBankAccount(player.f0,r_inv,I);
 if r_inv.f0=player.f0 then begin
  if r_inv.f21>0 then begin
   r_inv.f36:=r_inv.f36-1;
   SaveBankAccount(r_inv,I);
   if r_inv.f36<=0 then r_inv.f38:=false;
  end;
  if not r_inv.f38 then begin
   if (r_inv.f28>0) or ((r_inv.f32>0) or (r_inv.f36<=0)) then begin
    SendCRLF;
    SendLn(AnsiColor(1)+'Ú');
    SendLn(AnsiColor(1)+'³ '+AnsiColor(13)+'Bank Report:');
    SendLn(AnsiColor(1)+'³ '+AnsiColor(5)+'~~~~~~~~~~~');
    SendLn(AnsiColor(1)+'³ '+AnsiColor(10)+'Date : '+today.longdate);
    SendLn(AnsiColor(1)+'³');
   end;
   if r_inv.f28>0 then begin
    SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Savings Interest :[ '+AnsiColor(15)+IntToStr(r_inv.f28));
    SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Crystals in Bank :[ '+AnsiColor(15)+IntToStr(player.f177));
   end;
   if player.f181>0 then begin
    case r_inv.f36 of
     -99..-5: SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Time Violation   :[ '+AnsiColor(140)+IntToStr(r_inv.f36*(
  -1))+' Game Entries!');
     -4..-2: SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Time Past Due    :[ '+AnsiColor(140)+IntToStr(r_inv.f36*(
  -1))+' Game Entries!');
     -1: SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Time Past Due    :[ '+AnsiColor(140)+IntToStr(r_inv.f36*(-1))+
  ' Game Entry!');
     0: SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Time to Pay Loan :[ '+AnsiColor(12)+'Loan is due!');
     1: SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Time to Pay Loan :[ '+AnsiColor(12)+IntToStr(r_inv.f36)+
  ' Game Entry.');
     2..6: SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Time to Pay Loan :[ '+AnsiColor(12)+IntToStr(r_inv.f36)+
  ' Game Entries.');
    end;
    if (r_inv.f36<=-5) and (r_inv.f32>0) then begin
     SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Loan Fine        :[ '+AnsiColor(14)+IntToStr(r_inv.f32 div 2)+
  ' experience points!');
     player.f81:=player.f81-r_inv.f32 div 2;
     WriteGameLog('N','Drained '+IntToStr(r_inv.f32 div 2)+' experience points from a loan implanter!');
     if player.f81<=1 then player.f81:=1;
     UpdatePlayerLevel(false);
    end
    else if (r_inv.f36>=-4) and ((r_inv.f36<0) and (r_inv.f32>0)) then SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+
  'Loan Fine        :[ '+AnsiColor(12)+IntToStr(r_inv.f32)+' crystals & collateral')
    else if r_inv.f32>0 then SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Loan Interest    :[ '+AnsiColor(15)+
  IntToStr(r_inv.f32));
    SendLn(AnsiColor(1)+'³ '+AnsiColor(11)+'Total Loan       :[ '+AnsiColor(15)+IntToStr(r_inv.f21));
   end;
   SendLn(AnsiColor(1)+'À');
   if (r_inv.f36<=-5) and (r_inv.f32>0) then UpdatePlayerLevel(false);
   r_inv.f38:=true;
   r_inv.f28:=0;
   r_inv.f32:=0;
   SaveBankAccount(r_inv,I);
   PausePrompt;
   LoginHasAlerts:=true;
  end;
 end
 else LoginHasAlerts:=false;
end;
{ ShowInformReport - Show inform report }
procedure ShowInformReport;
var Num:byte;
 Code:byte;                       { Numeric result or status code }
 Tmp:integer;
 Slot:integer;                    { Slot }
 Flag:boolean;                    { indicator }
 Valid:boolean;                   { Valid }
 BinFile:file of TInfo;           { Bin file handle }
 fill88:array[1..124] of byte;    { Preserve data segment spacing }
 fill104:byte;                    { Preserve data segment spacing }
 { Pause between pages of information. }
 procedure PromptInformMore(var Done:boolean);
 var Key:char;                    { Result from upcase }
  Idx:byte;                       { Selected entry number }
 begin
  SendStr(AnsiColor(5)+'(Continue? Y/N)  é ');
  repeat
   Key:=upcase(GetKey);
  until (Key in [#13,'C','N','Y']) or (GameOverFlag or not CommCarrier);
  if Key=#13 then Key:='Y';
  SendStr(Key);
  for Idx:=1 to 20 do begin
   PutChar(#8);
   PutChar(' ');
   PutChar(#8);
  end;
  case Key of
   'Y': TermLineFlags[5]:=0;
   'N': Done:=true;
  end;
 end;
begin
 assign(f_info,DataPath+informfn);
 reset(f_info);
 Num:=0;
 Valid:=true;
 Flag:=false;
 Slot:=-1;
 repeat
  inc(Slot);
  seek(f_info,Slot);
  read(f_info,r_info);
  if r_info.f41=player.f0 then begin
   if Valid then begin
    if not LoginHasAlerts then PausePrompt;
    ClearScreen;
    SendLn(AnsiColor(15)+'Inform Report:');
    SendLn(AnsiColor(4)+'~~~~~~~~~~~~~');
    Valid:=false;
   end;
   inc(Num);
   if not Flag then begin
    SendLn(AnsiColor(1)+'Ú');
    SendLn(AnsiColor(1)+'³ '+AnsiColor(14)+'Date/Time :[ '+AnsiColor(13)+r_info.f84);
    SendLn(AnsiColor(1)+'³ ');
    SendStr(AnsiColor(1)+'³ '+AnsiColor(11));
    case r_info.f83 of
     #1: SendLn(r_info.f0+' has been breeched by an unknown intruder!');
     #2: SendLn('An attacker completely destroyed '+r_info.f0+'!!');
     #3: SendLn('An attacker used duroplast against '+r_info.f0+'.');
     #4: SendLn(r_info.f0+' was self-destructed while you were in it!!');
     #5: SendLn('An invalid Access Code was attempted for '+r_info.f0+'.');
     #6: SendLn(r_info.f0+' was claimed for your Squadron.');
     #7: SendLn(r_info.f0+' was disclaimed from your Squadron.');
     #8: SendLn(r_info.f0+' was destroyed after you were safely evacuated.');
     #9: SendLn(r_info.f0+' is now the property of '+r_info.f62+'!');
     #10: SendLn(r_info.f0+' was destroyed while you were in it!');
     #11: SendLn(r_info.f0+' ownership was granted to you by '+r_info.f62+'!');
     #12: SendLn(r_info.f0+' was attacked by a regime of Hydrites!');
     #13: SendLn(r_info.f0+' was breeched by a band of Hydrites!!');
     #16: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' joined your squadron.');
     #17: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' disbanded from your squadron.');
     #18: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' disbanded the entire squadron!');
     #19: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' disbanded you from the squadron.');
     #20: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+', the leader of your squadron, disbanded!');
     #21: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' has been assigned the new squadron leader.');
     #26: SendLn('The Hydrites captured you from the Complex and put you in prison!');
     #27: SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' heroically released you from the Hydrite Prison!');
     #28: SendLn('The Hydrites took you to their prison, but you managed to escape!');
     '$': SendLn('A thief successfully stole your '+r_info.f0+'!');
     '%': SendLn('You caught '+AnsiColor(12)+r_info.f62+AnsiColor(11)+' trying to steal your equipment!');
     '&': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' engaged in combat!  Unfortunately, you were defeated!');
     '''': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' engaged in combat but was forced to flee!');
     '(': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' engaged in combat but was forced to surrender!');
     ')': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' engaged in combat and was killed at your feet!');
     '*': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+
  ' engaged in combat, surrendered, and you gave no mercy!');
     '+': SendLn(AnsiColor(11)+'You used a total of '+r_info.f0+' application(s) to heal up to '+r_info.f62+
  ' hit points.');
     ',': SendLn('Like a dog, you ran from combat but got shot in the back by '+r_info.f62+'!');
     '-': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' engaged in combat but you managed to escape!');
     '.': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+', a squadron member, borrowed your '+r_info.f0+'.');
     '2': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' transferred '+r_info.f0+' crystals to your account!');
     '3': SendLn(AnsiColor(12)+r_info.f62+AnsiColor(11)+' generously gave you '+r_info.f0+'.');
     '<': SendLn(AnsiColor(12)+'The Hydrites broke into the bank and stole '+r_info.f0+' from your account!');
     'F': SendLn(AnsiColor(12)+'You were caught in a fatal explosion by a missile launched from a silo!!');
     'G': SendLn(AnsiColor(12)+'Base '+r_info.f0+' was destroyed by a missile launched from a silo!!');
     'H': SendLn(AnsiColor(12)+'Base '+r_info.f0+' was damaged by a missile launched from a silo!');
    end;
    SendLn(AnsiColor(1)+'À');
   end;
   assign(BinFile,DataPath+'TEMPINFO.OO');
   rewrite(BinFile);
   Code:=0;
   Tmp:=-1;
   repeat
    inc(Tmp);
    if Tmp<>Slot then begin
     seek(f_info,Tmp);
     read(f_info,r_info);
     seek(BinFile,Tmp-Code);
     write(BinFile,r_info);
    end
    else inc(Code);
   until TotalInformRecs-1=Tmp;
   close(BinFile);
   close(f_info);
   erase(f_info);
   rename(BinFile,DataPath+informfn);
   assign(f_info,DataPath+informfn);
   reset(f_info);
   dec(Slot);
   dec(TotalInformRecs);
   if not Flag then
    if Num=4 then begin
     PromptInformMore(Flag);
     Num:=0;
     LoginHasAlerts:=true;
    end
    else LoginHasAlerts:=false;
  end;
 until (TotalInformRecs-1=Slot) or Flag;
 if (Num=0) and Valid then LoginHasAlerts:=false
 else if (Num=0) and not Valid then LoginHasAlerts:=true;
 close(f_info);
 if not Valid and (not LoginHasAlerts and not Flag) then begin
  PausePrompt;
  LoginHasAlerts:=true;
 end;
end;
{ ReadPendingEmail - Read pending email }
procedure ReadPendingEmail;
var Found:boolean;                { Indicates a matching entry }
 I:byte;
 J:integer;
 K:integer;
 Ok:boolean;                      { Result of the current operation }
 BinFile:file of TMail;           { Bin file handle }
 fill88:array[1..1728] of byte;   { Preserve data segment spacing }
begin
 assign(f_mail,DataPath+emailfn);
 reset(f_mail);
 Found:=true;
 K:=-1;
 repeat
  inc(K);
  Ok:=false;
  seek(f_mail,K);
  read(f_mail,r_mail);
  if (r_mail.f0=player.f0) and (r_mail.f104=2) then Ok:=true;
  if ((r_mail.f0='ALL') or (r_mail.f0=player.f0)) and ((r_mail.f104>=3) and ((player.f117=2) and ((
  bases[r_mail.f104-1-1].f21=player.f115) and ((bases[r_mail.f104-1-1].f22=player.f116) and (bases[r_mail.f104-1-1].f23=
  player.f114))))) then Ok:=true;
  if Ok then begin
   if Found then begin
    SendCRLF;
    SendStr(AnsiColor(2));
    if player.f122[1]>0 then begin
     SendLn('As you wipe the radiation dust from your faded suit, you notice a message');
     SendLn('engraved into the ground near the smoldering fire.');
    end
    else SendLn('Attached to your big toe is a toe-tag with an inscription on it.');
    PausePrompt;
    Found:=false;
    LoginHasAlerts:=true;
   end;
   ClearScreen;
   TermLineFlags[5]:=0;
   SendStr(AnsiColor(10)+'To    -[: '+AnsiColor(15)+r_mail.f0);
   if r_mail.f104>2 then SendLn(' / '+bases[r_mail.f104-1-1].f0)
   else SendCRLF;
   SendLn(AnsiColor(10)+'From  -[: '+AnsiColor(15)+r_mail.f21);
   SendLn(AnsiColor(10)+'Subj  -[: '+AnsiColor(15)+r_mail.f42);
   SendLn(AnsiColor(10)+'Date  -[: '+AnsiColor(15)+r_mail.f63);
   SendCRLF;
   SendStr(AnsiColor(11));
   for I:=1 to r_mail.f105 do SendLn(r_mail.f108[I]);
   PausePrompt;
   if (r_mail.f0='ALL') and (CurJulianDay-r_mail.f106<=7) then Ok:=false
   else Ok:=true;
   if Ok then begin
    assign(BinFile,DataPath+'TEMPMAIL.OO');
    rewrite(BinFile);
    I:=0;
    J:=-1;
    repeat
     inc(J);
     if J<>K then begin
      seek(f_mail,J);
      read(f_mail,r_mail);
      seek(BinFile,J-I);
      write(BinFile,r_mail);
     end
     else inc(I);
    until TotalEmails-1=J;
    close(BinFile);
    close(f_mail);
    erase(f_mail);
    rename(BinFile,DataPath+emailfn);
    assign(f_mail,DataPath+emailfn);
    reset(f_mail);
    dec(K);
    dec(TotalEmails);
   end;
  end;
 until TotalEmails-1=K;
 if Found then LoginHasAlerts:=false;
 close(f_mail);
end;
{ ShowWelcomeStory - Show welcome story }
procedure ShowWelcomeStory;
var Ch:char;                      { Input character or menu response }
 I:byte;
 fill2:array[1..14] of byte;      { Preserve data segment spacing }
 J:integer;
 fill12:array[1..2] of byte;      { Preserve data segment spacing }
begin
 SendCRLF;
 Delay(1000);
 SendLn(AnsiColor(6)+'Your soul feels as though it is rising beyond your physical body.  Below,');
 if (player.f122[1]>-9) and not SysopOverride then begin
  SendLn('you can see your deceased body lying still without movement.  Blood still');
  SendLn('oozes forth from your recently silenced body.');
  SendCRLF;
  SendLn('It is said that a few fortunate souls have returned after midnight of their');
  SendLn('demise.  You will have to wait out this time to find if this myth is true.');
  PausePrompt;
  GameOverFlag:=true;
 end
 else begin
  SendLn('you can see your deceased body lying still with the vacancy of scarfing');
  SendLn('vultures plucking at your yellowish skin.  You have been bloodied to a pulp.');
  player2.f0:='';
  ShowInformReport;
  ReadPendingEmail;
  if player.f117=4 then begin
   assign(f_afbp,DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO');
   {$I-}reset(f_afbp){$I+};
   if ioresult=0 then begin
    close(f_afbp);
    erase(f_afbp);
   end;
  end;
  if not LoginHasAlerts then PausePrompt;
  ShowPlayerStats(player,1,true);
  SendStr(AnsiColor(15)+'Do you wish to resurrect this character?  é ');
  AskYesNo(Ch,'Y');
  if Ch='N' then begin
   WriteGameLog('N','Did not resurrect!');
   if player.f176>0 then begin
    if player.f176>10 then begin
     I:=0;
     for J:=1 to 100 do begin
      seek(f_player,J);
      read(f_player,player2);
      if player2.f176=player.f176-10 then begin
       LogBulletin(#20,'',player2.f0,player.f0);
       if I=0 then begin
        player2.f176:=player.f176;
        I:=lo(J);
        LogBulletin(#21,'',player2.f0,r26[I].f0);
        seek(f_player,J);
        write(f_player,player2);
       end
       else LogBulletin(#21,'',player2.f0,r26[I].f0);
      end;
     end;
     assign(f_r57,DataPath+squadronfn);
     reset(f_r57);
     for J:=1 to 10 do begin
      seek(f_r57,J);
      read(f_r57,r_r57);
      if r_r57.f21=player.f0 then
       if I=0 then begin
        r_r57.f0:='';
        r_r57.f21:='';
        r_r57.f42:='';
        r_r57.f53:=0;
        seek(f_r57,J);
        write(f_r57,r_r57);
       end
       else begin
        r_r57.f21:=r26[I].f0;
        seek(f_r57,J);
        write(f_r57,r_r57);
       end;
     end;
     close(f_r57);
    end
    else
     for J:=1 to TotalPlayers do begin
      seek(f_player,J);
      read(f_player,player2);
      if CombineSkills(player2.f176,player.f176) then LogBulletin(#17,'',player2.f0,player.f0);
      player.f176:=0;
     end;
    for J:=1 to 40 do begin
     if (player.f176>10) and ((I=0) and CombineSkills(bases[J].f54,player.f176)) then bases[J].f54:=0;
     if bases[J].f32=player.f0 then bases[J].f32:='UNKNOWN';
    end;
   end;
   LoadBankAccount(player.f0,r_inv,I);
   if r_inv.f0=player.f0 then begin
    r_inv.f0:='';
    r_inv.f21:=0;
    r_inv.f25:=0;
    r_inv.f26:=0;
    r_inv.f27:=0;
    r_inv.f28:=0;
    r_inv.f32:=0;
    r_inv.f36:=0;
    r_inv.f38:=true;
   end;
   assign(f_inv,DataPath+bankfn);
   reset(f_inv);
   seek(f_inv,I);
   write(f_inv,r_inv);
   close(f_inv);
   ClearPlayerSlot;
   SendCRLF;
   SendLn(AnsiColor(12)+'Your soul rots in burning flames of hell...');
   SendCRLF;
   GameOverFlag:=true;
  end
  else begin
   SendCRLF;
   SendLn(AnsiColor(14)+'Your body has been taken away by '+ComplexName+' scrapers and revived');
   SendLn('back to life.');
   I:=0;
   J:=0;
   player.f216:=0;
   player.f114:=0;
   player.f173:=0;
   player.f117:=0;
   player.f130:=0;
   player.f131:=0;
   if player.f81>1 then player.f81:=player.f81 div 2;
   for I:=1 to 100 do
    if r26[I].f0=player.f0 then begin
     r26[I].f21:=0;
     r26[I].f22:=0;
     r26[I].f23:=0;
     r26[I].f24:=0;
     r26[I].f25:=false;
    end;
   UpdatePlayerLevel(true);
  end;
 end;
end;
{ ShowPrisonerList - Show prisoner list }
procedure ShowPrisonerList;
var I:byte;
 Found:boolean;                   { Indicates a matching entry }
begin
 assign(f_r24,DataPath+prisonfn);
 reset(f_r24);
 Found:=false;
 for I:=1 to 9 do begin
  seek(f_r24,I);
  read(f_r24,r_r24);
  if length(r_r24.f0)>0 then begin
   if not Found then begin
    SendCRLF;
    SendLn(AnsiColor(12)+'Hydrite Prisoners:');
    SendLn(AnsiColor(4)+'~~~~~~~~~~~~~~~~~');
   end;
   SendStr(AnsiColor(11)+PadStr(r_r24.f0+' ..........................',false,29));
   if CurJulianDay>=r_r24.f22 then SendLn(' Will be released')
   else SendLn(' '+IntToStr(r_r24.f22-CurJulianDay)+' days left');
   Found:=true;
  end;
 end;
 close(f_r24);
 if Found then begin
  PausePrompt;
  LoginHasAlerts:=true;
 end;
end;
{ ResetSessionArrays - Reset session arrays }
procedure ResetSessionArrays;
var I:byte;
begin
 for I:=1 to 5 do VisitedPlayers[I]:='';
 for I:=1 to 10 do AidedPlayers[I]:=0;
 if player.f175<>MaxBarTurns then player.f175:=MaxBarTurns;
end;
{ ShowOverkillBanner - Show Overkill banner }
procedure ShowOverkillBanner;
var I:byte;
begin
 assign(f_r65,DataPath+overkillfn);
 reset(f_r65);
 read(f_r65,r_r65);
 if not r_r65.f0 then begin
  SendCRLF;
  for I:=1 to 70 do SendStr(AnsiColor(16)+'*');
  SendCRLF;
  SendCRLF;
  SendStr(AnsiColor(12));
  TypeSlow('('+r_r65.f24+')');
  SendLn(AnsiColor(15)+'   þ   Overkill has been defeated by '+AnsiColor(138)+r_r65.f3+'!');
  SendCRLF;
  for I:=1 to 70 do SendStr(AnsiColor(16)+'*');
  SendCRLF;
  PausePrompt;
  LoginHasAlerts:=true;
 end;
 close(f_r65);
end;
{ CheckVaccineDecay - Check vaccine decay }
procedure CheckVaccineDecay;
var I:byte;
 fill1:byte;                      { Preserve data segment spacing }
 fill2:array[1..2] of byte;       { Preserve data segment spacing }
 Found:boolean;                   { Indicates a matching entry }
begin
 Found:=true;
 for I:=1 to 9 do
  if player.f185[I]>0 then begin
   dec(player.f185[I]);
   if player.f185[I]=0 then begin
    if Found then begin
     SendCRLF;
     SendLn(AnsiColor(10)+'Vaccine Dissolvement:'); { (sic) original wording }
     SendLn(AnsiColor(2)+'~~~~~~~~~~~~~~~~~~~~');
     Found:=false;
    end;
    SendLn(AnsiColor(15)+diseasenames[I]);
   end;
  end;
 if not Found then begin
  PausePrompt;
  LoginHasAlerts:=true;
 end;
end;
{ CheckAfbStatus - Check AFB status }
procedure CheckAfbStatus;
var I:byte;
begin
 Delay(500);
 SendCRLF;
 case player.f117 of
  4: begin
   SendLn(AnsiColor(5)+'You awake in your make-shift camp inside the huge airforce base.  Your');
   SendLn('infrared scanner hums after disconnecting from its recharger, and you');
   SendLn('scan the surrounding room.');
   assign(f_afbp,DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO');
   {$I-}reset(f_afbp){$I+};
   if ioresult<>0 then begin
    player.f114:=0;
    player.f117:=0;
    player.f115:=ComplexX;
    player.f116:=ComplexY;
    SaveMapData(WorldMapFile,1);
    SendCRLF;
    SendLn('Error in '+DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO.  Inform Sysop!');
    WriteGameLog('Z','Error in '+DataPath+'AFBP'+IntToStr(CurPlayerRec)+'.OO.  Inform Sysop!');
    Delay(3000);
   end
   else begin
    read(f_afbp,r_afbp);
    SaveMapData(AfbMapFile,player.f114);
    close(f_afbp);
   end;
  end;
  1: begin
   SendLn(AnsiColor(2)+'You wake up next to the smoldering fire and smell the stench of rotting');
   SendLn('flesh somewhere nearby.  You gaze about the camp and take inventory of');
   SendLn('your equipment.');
   SaveMapData(WorldMapFile,player.f114);
  end;
  2: begin
   SendLn(AnsiColor(14)+'You wake up inside the Base, safe and sound.  However, you still hear the');
   SendLn('unknown creatures lurking outside.');
   SaveMapData(WorldMapFile,player.f114);
   NeedRedrawMap:=true;
  end;
  3: begin
   if player.f114=8 then begin
    SendLn(AnsiColor(3)+'Alerted by the loud hissing of nearby Hydrites, you jump to your feet and');
    SendLn('grab your pack.  Fear runs through you as the darkness of the Hydrite Prison');
    SendLn('offers no light to your dismal situation.');
    PausePrompt;
    ReadPendingEmail;
   end;
   SaveMapData('PRISONS.MAP',r_r43.f1);
  end;
  5: begin
   SendLn(AnsiColor(4)+'Startled by a noise near the silo door, you jump to your feet and scan the');
   SendLn('room.  Foottracks lead from the doorway into the silo, but the darkness');
   SendLn('cleverly conceals where they have disappeared to.');
   SaveMapData(WorldMapFile,player.f114);
  end;
  6: begin
   assign(f_r24,DataPath+prisonfn);
   reset(f_r24);
   I:=0;
   repeat
    inc(I);
    seek(f_r24,I);
    read(f_r24,r_r24);
    if length(r_r24.f0)=0 then begin
     r_r24.f0:=player.f0;
     r_r24.f22:=player.f85 shr 1+CurJulianDay;
     seek(f_r24,I);
     write(f_r24,r_r24);
     player.f114:=7;
     player.f117:=3;
     SaveMapData('PRISONS.MAP',r_r43.f1);
     CalcHitChance(I+1+1,player.f115,player.f116);
     I:=9;
    end;
   until I=9;
   close(f_r24);
   if player.f117=6 then begin
    player.f117:=1;
    SaveMapData(WorldMapFile,5);
   end;
  end;
 end;
 if player.f117<>3 then begin
  PausePrompt;
  ReadPendingEmail;
 end;
 ClearScreen;
end;
{ ShowComplexIntro - Show complex intro }
procedure ShowComplexIntro;
var I:byte;
 J:byte;
 Line:Str20;                      { Current line of text }
begin
 Line:=WorldMapFile;
 I:=0;
 repeat
  inc(I);
  if Line[I]='.' then delete(Line,I,4);
 until I>=length(Line);
 ClearScreen;
 if AnsiTermActive then SendTermCmd('$1');
 SendStr(AnsiColor(4));
 J:=39-(length(ComplexName)+36+length(Line)) shr 1;
 for I:=1 to J do SendStr('ú');
 SendStr(AnsiColor(15));
 TypeSlow(' Welcome to '+ComplexName+', stationed on '+Line+' terrain. ');
 SendStr(AnsiColor(4));
 for I:=1 to J do SendStr('ú');
 SendCRLF;
 SendCRLF;
 SendStr(AnsiColor(1));
 for J:=1 to 39 do SendStr('ìú');
 SendLn('ì'+AnsiColor(3));
 if FileExistsDisp(NewsPath+'NEWS.ASC') then ShowFile(0,NewsPath+'NEWS.ASC',0,false,22)
 else begin
  SendCRLF;
  CenterLn('No news from HX-Force Headquarters.');
 end;
 SendCRLF;
 SendStr(AnsiColor(1));
 for J:=1 to 39 do SendStr('ìú');
 SendLn('ì'+AnsiColor(7));
 PausePrompt;
end;
{ RunPlayerLogin - Run player login }
procedure RunPlayerLogin;
begin
 CheckInterBbsMsg;
 LoginHasAlerts:=false;
 WriteGameLog('S','÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷÷');
 if IsNewPlayer then WriteGameLog('L','New Recruit: '+player.f0)
 else WriteGameLog('L','Login: '+player.f0);
 WriteGameLog('S',' ');
 ShowComplexIntro;
 if not player.f63 then begin
  SendCRLF;
  SendLn(AnsiColor(2)+'For those that are unfamiliar with the game, please visit the Head Quarters');
  SendLn('and access the Information Cabinets.  If you need help on commands, press "?"');
  SendLn('from any menu.');
 end;
 if player.f122[1]<1 then ShowWelcomeStory;
 if (length(player.f0)>0) and not GameOverFlag then begin
  LoadGateGuardInfo;
  ResetSessionArrays;
  CheckNewEmail;
  ShowNewMsgCount;
  CheckBankStorage;
  ShowInformReport;
  ShowPrisonerList;
  CheckVaccineDecay;
  ShowOverkillBanner;
  if player.f117=0 then begin
   SaveMapData(WorldMapFile,1);
   if not LoginHasAlerts then PausePrompt;
  end
  else CheckAfbStatus;
 end;
end;
end.
