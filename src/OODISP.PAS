{ =========================================================================== }
{  OODISP.PAS                                                                 }
{  Overkill ANSIterm rendering, screen art, and Sound FX driver               }
{ =========================================================================== }
unit OODISP;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
const
 TermArmorCost:array[0..4] of longint=(0,4500,14500,29000,42500); { Term armor cost }
 TermEquipCost:array[0..12] of longint=(0,50,200,300,500,800,1000,1500,1750,2000,3000,5000,15000); { Term equip cost }
 TermSuitCost:array[0..2] of longint=(0,4500,13500); { Term suit cost }
 TermWpnCost:array[0..14] of longint=(0,700,4250,9500,18000,32500,55750,0,7500,12000,19250,30500,41000,64750,0);
  { Term weapon cost }
var
 sfx:array[1..50] of TSfx;        { Sfx }
 VocStatusWord:word;              { VOC status word }
 VoxResult:word;                  { Vox result }
 VoxDriver:pointer;               { Vox driver }
 VocDataPtr:^TVocHdr;             { Pointer to the VOC data record }
 SoundFxFile:file;                { Sound effects file handle }
 fill16E4:Tarray_1_4_of_byte;     { Preserve data segment spacing }
function FileExistsDisp(TextStr:Str80):boolean;
procedure TermShowArt(Ch:char);
procedure InitSoundFx;
procedure VocPlay(TextStr:string);
procedure SendTermCmd(TextStr:string);
procedure ShutdownSoundFx;
procedure CallVoice(rax,rbx,rcx,rdx,rdi,res:word);
implementation
uses OOCOMM;
function PadStrDisp(TextStr:string; Flag:boolean; Num:integer):string; forward;
function IntToStrDisp(Amt:longint):Str10; forward;
function StrToIntDisp(TextStr:string):integer; forward;
procedure DrawStatusBarDisp; forward;
procedure NextTermToken(var TextStr:string; var NameStr:string); forward;
procedure TermDrawScreen(TextStr:string); forward;
procedure TermDrawHeader(S3:string); forward;
procedure GetDayIndexDisp(var Num:byte); forward;
procedure SetDailyColor; forward;
procedure SetCursorVisible(Flag:boolean); forward;
procedure SetMapColor(Ch:char); forward;
function TerrainLegend(Num:byte):Str30; forward;
procedure TermDrawMap(TextStr:string); forward;
procedure TermDrawAnim(TextStr:string); forward;
procedure VocInit; forward;
procedure VocPlayBuf(Num:integer; Idx:integer); forward;
procedure VocStop; forward;
procedure VocSetSpeaker(Num:integer); forward;
procedure SetSoundPort(Num:integer); forward;
procedure IncomingSoundVoc(TextStr:string); forward;
{$L VOX.OBJ}
var screenmem:array[1..4000] of byte absolute $B800:0;
{ FileExistsDisp - File exists display }
function FileExistsDisp(TextStr:Str80):boolean;
var TxtFile:text;                 { Text file handle }
begin
 assign(TxtFile,TextStr);
 {$I-}reset(TxtFile){$I+};
 if ioresult=0 then begin
  close(TxtFile);
  FileExistsDisp:=true;
 end
 else FileExistsDisp:=false;
end;
{ PadStrDisp - Pad string display }
function PadStrDisp(TextStr:string; Flag:boolean; Num:integer):string;
var Line:string;                  { Current line of text }
 Buf:string;
 I:byte;
 fill301:byte;                    { Preserve data segment spacing }
 J:byte;
 Done:boolean;                    { Loop termination flag }
begin
 I:=length(TextStr);
 Buf:=TextStr;
 repeat
  J:=pos(#27,Buf);
  Done:=J<>0;
  if Done then begin
   dec(I,9);
   Buf:=copy(Buf,J+1,length(Buf)-J-1);
  end;
 until not Done;
 if I>Num then TextStr:=copy(TextStr,1,Num);
 Line:=copy(blanks,1,Num-I);
 if not Flag then PadStrDisp:=TextStr+Line
 else PadStrDisp:=Line+TextStr;
end;
{ IntToStrDisp - Integer to string display }
function IntToStrDisp(Amt:longint):Str10;
var Line:Str10;                   { Current line of text }
begin
 str(Amt,Line);
 IntToStrDisp:=Line;
end;
{ StrToIntDisp - String to integer display }
function StrToIntDisp(TextStr:string):integer;
var I:integer;
 J:integer;
begin
 val(TextStr,J,I);
 if I<>0 then StrToIntDisp:=-1
 else StrToIntDisp:=J;
end;
{ DrawStatusBarDisp - Draw status bar display }
procedure DrawStatusBarDisp;
var I:byte;
 J:byte;
 K:integer;
 Line:Str20;                      { Current line of text }
begin
 I:=WhereX;
 J:=WhereY;
 if ShowStatusBar then begin
  Window(1,25,80,25);
  TextColor(12);
  TextBackground(1);
  ClrEol;
  K:=TimeAllowedMin-((CurJulianDay-LoginJulianDay)*1440+(today.hour-LoginHour)*60+(today.min-LoginMinute));
  str(K,Line);
  write('Time '+Line);
  TextColor(10);
  if SysopOverride then write('  OVERRIDE');
  if TermLineFlags[6]<>0 then begin
   TextColor(132);
   write('  CHAT?');
   TextColor(11);
  end;
  write('  On : '+player.f0+' ('+player.f21+')');
  if AnsiTermActive then begin
   TextColor(15);
   GotoXY(70,1);
   write('(Ansiterm)');
  end;
  Window(1,1,80,24);
 end
 else begin
  Window(1,24,80,25);
  TextColor(14);
  TextBackground(1);
  ClrScr;
  writeln('  F1: Status ³   F3: Time-1 ³   F4: Time+1  ³    F5: Chat     ³ F7: Shell');
  write('A-F1: Sound  ³ A-F6: Eject  ³ A-F8: Lockout ³ A-F10: Override ³');
  Window(1,1,80,23);
 end;
 GotoXY(I,J);
 TextColor(CurAnsiColor);
 TextBackground(0);
end;
{ TermShowArt - ANSIterm show art }
procedure TermShowArt(Ch:char);
var BinFile:file;                 { Bin file handle }
 TmpFile:file;
 I:byte;
 fill101:byte;                    { Preserve data segment spacing }
 fill102:array[1..258] of byte;   { Preserve data segment spacing }
 J:byte;
 DatFile:file;                    { DAT file handle }
 fill286:array[1..256] of byte;   { Preserve data segment spacing }
begin
 case Ch of
  'A': begin
   J:=1;
   I:=20;
  end;
  'B': begin
   J:=2;
   I:=23;
  end;
  'C': begin
   J:=3;
   I:=21;
  end;
  'D': begin
   J:=4;
   I:=20;
  end;
  'E': begin
   J:=5;
   I:=20;
  end;
  'F': begin
   J:=1;
   I:=22;
  end;
  'G': begin
   J:=2;
   I:=22;
  end;
  'H': begin
   J:=3;
   I:=19;
  end;
  'I': begin
   J:=4;
   I:=22;
  end;
  'J': begin
   J:=5;
   I:=19;
  end;
  'K': begin
   J:=6;
   I:=21;
  end;
 end;
 case Ch of
  'A'..'E': begin
   assign(BinFile,'CMENUS.PIX');
   {$I-}reset(BinFile,4000){$I+};
   if ioresult=0 then begin
    seek(BinFile,J-1);
    blockread(BinFile,screenmem,1);
    close(BinFile);
   end;
  end;
  'F'..'K': begin
   assign(TmpFile,'BMENUS.PIX');
   {$I-}reset(TmpFile,4000){$I+};
   if ioresult=0 then begin
    seek(TmpFile,J-1);
    blockread(TmpFile,screenmem,1);
    close(TmpFile);
   end;
  end;
  '0': begin
   randomize;
   assign(DatFile,'LOGONS.PIX');
   {$I-}reset(DatFile,4000){$I+};
   if ioresult=0 then begin
    seek(DatFile,random(10));
    blockread(DatFile,screenmem,1);
    close(DatFile);
   end;
   I:=23;
  end;
 end;
 DrawStatusBarDisp;
 GotoXY(1,I);
end;
{ NextTermToken - Next ANSIterm token }
procedure NextTermToken(var TextStr:string; var NameStr:string);
var I:byte;
begin
 I:=0;
 NameStr:='';
 repeat
  inc(I);
  if (TextStr[I]<>'_') and (TextStr[I]<>'|') then NameStr:=NameStr+TextStr[I];
 until (TextStr[I]='_') or (TextStr[I]='|');
 delete(TextStr,1,I);
end;
{ TermDrawScreen - ANSIterm draw screen }
procedure TermDrawScreen(TextStr:string);
var Line:string;                  { Current line of text }
 Buf:string;
 I:integer;
 J:integer;
 K:byte;
begin
 case TextStr[1] of
  'a': begin
   TextColor(10);
   writeln('Supply Room');
   TextColor(2);
   writeln('~~~~~~~~~~~');
   TextColor(11);
   writeln('-[A]  Armor');
   writeln('-[E]  Equipment');
   writeln('-[P]  Power Supplies/Ammo');
   writeln('-[S]  Suits/Outfits');
   writeln('-[W]  Weapons');
   writeln;
   writeln('-[I]  Supply Inventory');
   writeln('-[C]  Check');
   writeln;
   writeln('-[*]  Back to HQ');
   writeln;
   TextColor(9);
   write('-<Supply Room>  é ');
  end;
  'b': begin
   TextColor(15);
   writeln('Recruit Chambers');
   TextColor(4);
   writeln('~~~~~~~~~~~~~~~~');
   TextColor(11);
   writeln('-[A]  Adjust Specs');
   writeln('-[C]  Check Status');
   writeln('-[M]  Morgue Listing');
   writeln('-[R]  Roster Status');
   writeln('-[T]  Training Room');
   writeln('-[U]  Use Equipment');
   writeln('-[V]  View Recruit');
   writeln;
   writeln('-[*]  Exit to Barracks');
   writeln;
   TextColor(9);
   write('-<Chambers>  é ');
  end;
  'c': begin
   TextColor(13);
   writeln('Adjust Specifications:');
   TextColor(5);
   writeln('~~~~~~~~~~~~~~~~~~~~~');
   TextColor(10);
   writeln('-[A]  Ansi Color On/Off');
   writeln('-[C]  Combat Action/Stat-Random');
   writeln('-[D]  Disable/Enable Ansiterm');
   writeln('-[E]  Expert Menus On/Off');
   writeln('-[F]  Fight-Text Delay Change');
   writeln('-[P]  Password Change');
   writeln('-[Q]  Quote for Combat');
   writeln('-[S]  Scanner Scroll/Stationary');
   writeln('-[T]  Terminate Yourself');
   writeln;
   writeln('-[*]  Exit');
   writeln;
   TextColor(9);
   write('-<Specs>  é ');
  end;
  'd': begin
   delete(TextStr,1,1);
   TextColor(13);
   writeln('Storage Bank:');
   TextColor(5);
   writeln('~~~~~~~~~~~~');
   TextColor(15);
   write('Crystals in Savings : ');
   NextTermToken(TextStr,Buf);
   writeln(Buf);
   write('Crystals on Loan    : ');
   NextTermToken(TextStr,Buf);
   writeln(Buf);
   writeln;
   TextColor(11);
   writeln('-[D]  Deposit');
   writeln('-[W]  Withdraw');
   writeln('-[L]  Make a loan');
   writeln('-[P]  Pay off loan');
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   if K>0 then writeln('-[S]  Squadron Account');
   writeln('-[T]  Transfer crystals');
   writeln;
   writeln('-[*]  Exit to Chambers');
   writeln;
   NextTermToken(TextStr,Buf);
   TextColor(15);
   writeln('You have '+Buf+' crystals onhand.');
   writeln;
   TextColor(9);
   write('-<Bank>  é ');
  end;
  'e': begin
   delete(TextStr,1,1);
   TextColor(14);
   writeln('You are now in the Games Room, a delightful place to leisurely relax from');
   writeln('the everyday hack n'' slash.   A small bar is located on the south wall.');
   writeln;
   TextColor(9);
   NextTermToken(TextStr,Buf);
   write('Games left :[ ');
   TextColor(11);
   writeln(Buf);
   writeln;
   TextColor(10);
   writeln('-[A]  Arm Wrestling');
   writeln('-[B]  Barl''s Bar');
   writeln('-[L]  Loot Crystals');
   writeln('-[M]  Meat Darts');
   writeln('-[R]  Roach Races');
   writeln('-[S]  SharpShooter');
   writeln;
   writeln('-[*]  Exit to Barracks');
   writeln;
   TextColor(9);
   write('-<Games Room>  é ');
  end;
  'f': begin
   delete(TextStr,1,1);
   TextColor(15);
   writeln('Sentry Post');
   TextColor(4);
   writeln('~~~~~~~~~~~');
   TextColor(11);
   NextTermToken(TextStr,Buf);
   val(Buf,I,J);
   if I>0 then begin
    writeln('-[O]  Offer Guard Items');
    writeln;
    writeln('-[V]  View Gate Guard');
    writeln('-[U]  Upgrade Gate Guard');
   end
   else writeln('-[R]  Requisition New Guard');
   writeln('-[C]  Check Your Status');
   writeln;
   writeln('-[*]  Return to Barracks');
   writeln;
   TextColor(9);
   write('-<Sentry Post>  é ');
  end;
  'g': begin
   delete(TextStr,1,1);
   TextColor(15);
   writeln('Electronic-Mail');
   TextColor(7);
   writeln('~~~~~~~~~~~~~~~');
   TextColor(11);
   NextTermToken(TextStr,Buf);
   if Buf[1]>'0' then begin
    TextColor(14);
    writeln('-[M]  Mass Mail to Squadron');
    writeln;
    TextColor(11);
   end;
   writeln('-[R]  Read E-Mail');
   writeln('-[S]  Send E-Mail');
   writeln;
   writeln('-[*]  Back to Comm. Post');
   writeln;
   TextColor(9);
   write('-<E-Mail>  é ');
  end;
  'h': begin
   writeln;
   TextColor(11);
   writeln('Help Information:');
   TextColor(3);
   writeln('~~~~~~~~~~~~~~~~');
   TextColor(15);
   writeln('-[1]  Scenario');
   writeln('-[2]  Character');
   writeln('-[3]  Complex');
   writeln('-[4]  Wastelands');
   writeln('-[5]  Bases');
   writeln('-[6]  Action Combat');
   writeln;
   writeln('-[7]  Bulletin Info');
   writeln('-[8]  Logon News Info');
   writeln;
   writeln('-[0]  Exit');
   writeln;
  end;
  'i': begin
   delete(TextStr,1,1);
   TextColor(11);
   writeln('Medical Center');
   TextColor(3);
   writeln('~~~~~~~~~~~~~~');
   TextColor(10);
   write('Radiation   :[ ');
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   if K<44 then TextColor(15)
   else TextColor(12);
   writeln(Buf+'%');
   TextColor(10);
   write('Hit Points  :[ ');
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   if K>5 then TextColor(15)
   else TextColor(12);
   write(Buf);
   NextTermToken(TextStr,Buf);
   writeln(' ('+Buf+')');
   TextColor(10);
   write('Infectious  :[ ');
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   TextColor(15);
   writeln(diseasenames[K]);
   TextColor(3);
   writeln;
   writeln('-[M]  Medical Treatment');
   writeln('-[R]  Radiation Treatment');
   writeln;
   writeln('-[N]  Neutralize Disease');
   writeln('-[V]  Vaccinate Diseases');
   writeln;
   writeln('-[*]  Back to HQ');
   writeln;
   TextColor(9);
   write('-<Medical Center>  é ');
  end;
  'j': begin
   TextColor(13);
   writeln('Records Room');
   TextColor(5);
   writeln('~~~~~~~~~~~~');
   TextColor(10);
   writeln('-[A]  Total Ability');
   writeln('-[B]  Bravery');
   writeln('-[C]  Combat Accuracy');
   writeln('-[E]  Experience');
   writeln('-[K]  Total Kills');
   writeln('-[O]  Owned Crystals');
   writeln('-[P]  Power');
   writeln('-[S]  Squadrons');
   writeln('-[W]  Wealth');
   writeln;
   writeln('-[H]  Hall Of Fame');
   writeln;
   writeln('-[*]  Back to HQ');
   writeln;
   TextColor(9);
   write('-<Records>  é ');
  end;
  'k': begin
   delete(TextStr,1,1);
   TextColor(10);
   writeln('Supply Armor');
   TextColor(2);
   writeln('~~~~~~~~~~~~');
   TextColor(15);
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   write(armournames[K]+' / ');
   NextTermToken(TextStr,Buf);
   writeln(Buf+' Hits');
   writeln;
   TextColor(11);
   writeln('-[B]  Buy Armor');
   writeln('-[S]  Sell Armor');
   writeln;
   writeln('-[*]  Back to Supply Room');
   writeln;
   TextColor(9);
   write('-<Supply Armor>  é ');
  end;
  'l': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   TextColor(9);
   writeln('Armor Types           Hits     Crystals');
   TextColor(3);
   writeln('~~~~~~~~~~~           ~~~~     ~~~~~~~~');
   TextColor(11);
   for K:=1 to 4 do begin
    write(PadStrDisp('-['+IntToStrDisp(K)+']  - '+armournames[K],false,23));
    case K of
     1: write(PadStrDisp('50',true,3));
     2: write(PadStrDisp('80',true,3));
     3: write(PadStrDisp('110',true,3));
     4: write(PadStrDisp('150',true,3));
    end;
    write(PadStrDisp(' ',false,7));
    if Buf[1]='0' then writeln(PadStrDisp(IntToStrDisp(TermArmorCost[K]),true,6))
    else writeln(PadStrDisp(IntToStrDisp(TermArmorCost[K]*2),true,6));
   end;
  end;
  'm': begin
   delete(TextStr,1,1);
   if TextStr[1]='1' then begin
    TextColor(10);
    writeln('Supply Equipment');
    TextColor(2);
    writeln('~~~~~~~~~~~~~~~~');
   end
   else begin
    TextColor(11);
    writeln;
    writeln('-[B]  Buy Equipment');
    writeln('-[S]  Sell Equipment');
    writeln;
    writeln('-[*]  Back to Supply Room');
    writeln;
    TextColor(9);
    write('-<Supply Equip>  é ');
   end;
  end;
  'n': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   TextColor(9);
   writeln('Equipment                 Crystals');
   TextColor(3);
   writeln('~~~~~~~~~                 ~~~~~~~~');
   TextColor(11);
   for K:=1 to 12 do begin
    if K<=9 then write(PadStrDisp('-['+IntToStrDisp(K)+']  - '+itemnames[K],false,28))
    else write(PadStrDisp('-['+IntToStrDisp(K)+'] - '+itemnames[K],false,28));
    if Buf[1]='0' then writeln(PadStrDisp(IntToStrDisp(TermEquipCost[K]),true,6))
    else writeln(PadStrDisp(IntToStrDisp(TermEquipCost[K]*3),true,6));
   end;
   writeln;
  end;
  'o': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   TextColor(10);
   writeln('Supply Suits');
   TextColor(2);
   writeln('~~~~~~~~~~~~');
   TextColor(15);
   writeln('Suit : '+suitnames[K]);
   writeln;
   TextColor(11);
   writeln('-[B]  Buy a Suit');
   writeln('-[S]  Sell a Suit');
   writeln;
   writeln('-[*]  Back to Supply Room');
   writeln;
   TextColor(9);
   write('-<Supply Suits>  é ');
  end;
  'p': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   TextColor(9);
   writeln('Suits/Outfits             Crystals');
   TextColor(3);
   writeln('~~~~~~~~~~~~~             ~~~~~~~~');
   TextColor(11);
   for K:=1 to 2 do begin
    write(PadStrDisp('-['+IntToStrDisp(K)+']  - '+suitnames[K],false,28));
    if Buf[1]='0' then writeln(PadStrDisp(IntToStrDisp(TermSuitCost[K]),true,6))
    else writeln(PadStrDisp(IntToStrDisp(TermSuitCost[K]*3),true,6));
   end;
  end;
  'q': begin
   delete(TextStr,1,1);
   TextColor(10);
   writeln('Supply Weapons');
   TextColor(2);
   writeln('~~~~~~~~~~~~~~');
   TextColor(15);
   for I:=1 to 2 do begin
    NextTermToken(TextStr,Buf);
    val(Buf,K,J);
    write(handnames[K]+' / ');
    NextTermToken(TextStr,Buf);
    val(Buf,K,J);
    write(ammonames[K]+' / ');
    NextTermToken(TextStr,Buf);
    writeln(Buf+' Rds');
   end;
   writeln;
   TextColor(11);
   writeln('-[B]  Buy Weapon');
   writeln('-[S]  Sell Weapon');
   writeln;
   writeln('-[*]  Back to Supply Room');
   writeln;
   TextColor(9);
   write('-<Supply Weapons>  é ');
  end;
  'r': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   TextColor(9);
   writeln('Hand-to-Hand Weapons        Crystals');
   TextColor(3);
   writeln('~~~~~~~~~~~~~~~~~~~~        ~~~~~~~~');
   TextColor(11);
   for K:=1 to 6 do begin
    write(PadStrDisp('-['+IntToStrDisp(K)+']  - '+handnames[K],false,30));
    if Buf[1]='0' then writeln(PadStrDisp(IntToStrDisp(TermWpnCost[K]),true,6))
    else writeln(PadStrDisp(IntToStrDisp(TermWpnCost[K]*2),true,6));
   end;
   writeln;
   TextColor(9);
   writeln('Long-Range Weapons          Crystals');
   TextColor(3);
   writeln('~~~~~~~~~~~~~~~~~~          ~~~~~~~~');
   TextColor(11);
   for K:=7 to 12 do begin
    if K<10 then write(PadStrDisp('-['+IntToStrDisp(K)+']  - '+handnames[K+1],false,30))
    else write(PadStrDisp('-['+IntToStrDisp(K)+'] - '+handnames[K+1],false,30));
    if Buf[1]='0' then writeln(PadStrDisp(IntToStrDisp(TermWpnCost[K+1]),true,6))
    else writeln(PadStrDisp(IntToStrDisp(TermWpnCost[K+1]*2),true,6));
   end;
  end;
  's': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   TextColor(10);
   writeln('Squadrons Menu');
   TextColor(2);
   writeln('~~~~~~~~~~~~~~');
   TextColor(11);
   writeln('-[S]  Show Squadrons/Leaders');
   if K>0 then writeln('-[M]  Show Squadron Members');
   writeln;
   if K=0 then writeln('-[D]  Declare a Squadron')
   else if K<10 then writeln('-[Q]  Quit your Squadron')
   else writeln('-[L]  Leader Options');
   if K=0 then writeln('-[R]  Recruit to a Squadron');
   writeln;
   writeln('-[*]  Return to HQ');
   writeln;
   TextColor(9);
   write('-<Squadrons>  é ');
  end;
  't': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   TextColor(15);
   write('Sighting : ');
   TextColor(13);
   writeln(Buf);
   writeln;
   TextColor(11);
   write('-[L]  ');
   TextColor(3);
   writeln('Long-Range Combat');
   TextColor(11);
   write('-[H]  ');
   TextColor(3);
   writeln('Hand-to-Hand Combat');
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   if K=0 then begin
    TextColor(11);
    write('-[R]  ');
    TextColor(3);
    writeln('Run like hell!');
    TextColor(11);
    write('-[F]  ');
    TextColor(3);
    writeln('Full Surrender');
   end;
   writeln;
   TextColor(11);
   write('-[C]  ');
   TextColor(5);
   writeln('Check status');
   TextColor(11);
   write('-[V]  ');
   TextColor(5);
   writeln('View opponent');
   writeln;
   TextColor(11);
   write('-[M]  ');
   TextColor(7);
   writeln('Toggle Combat Modes');
   writeln;
   TextColor(9);
   write('-<Combat>  é ');
  end;
  'u': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,Buf);
   Line:=Buf;
   TextColor(15);
   write('Camp :[ ');
   TextColor(10);
   write(Buf);
   TextColor(15);
   writeln(' ]:');
   TextColor(4);
   for K:=1 to length(Buf)+10 do write('~');
   writeln;
   TextColor(3);
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   if K>0 then writeln('-[A]  Attack recruit');
   writeln('-[L]  Leave a message');
   writeln;
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   if K=0 then writeln('-[B]  Borrow camper''s items')
   else writeln('-[S]  Steal camper''s items');
   writeln('-[G]  Give camper items');
   writeln;
   writeln('-[V]  View '+Line);
   writeln('-[C]  Check your status');
   writeln;
   writeln('-[D]  Drop your items');
   writeln('-[P]  Pick up Items');
   writeln;
   writeln('-[*]  Leave campsite');
   writeln;
   TextColor(9);
   write('-<Camp>  é ');
  end;
  'v': begin
   delete(TextStr,1,1);
   TextColor(10);
   write('Hit Points   :[ ');
   TextColor(15);
   NextTermToken(TextStr,Buf);
   write(Buf+' ');
   NextTermToken(TextStr,Buf);
   writeln('('+Buf+')');
   TextColor(10);
   write('Applications :[ ');
   TextColor(15);
   NextTermToken(TextStr,Buf);
   write(Buf+' current, ');
   NextTermToken(TextStr,Buf);
   writeln(Buf+' total');
   TextColor(10);
   write('Radiation    :[ ');
   TextColor(15);
   NextTermToken(TextStr,Buf);
   writeln(Buf+'%');
   writeln;
   TextColor(15);
   write('Also, you are ');
   NextTermToken(TextStr,Buf);
   val(Buf,K,J);
   case K of
    0: writeln('not very hungry.');
    1: writeln('a little hungry.');
    2: writeln('hungry.');
    3: writeln('extremely hungry!');
    4: begin
     TextColor(12);
     write('DYING ');
     TextColor(15);
     writeln('of hunger!!');
    end;
   end;
   writeln;
   TextColor(14);
   writeln('-[Q]  Quick Heal');
   writeln('-[U]  Use an Application');
   NextTermToken(TextStr,Buf);
   if Buf='1' then writeln('-[R]  Use Rations');
   writeln('-[*]  Exit');
   writeln;
   TextColor(9);
   write('-<Medpacks>  é ');
  end;
 end;
end;
{ TermDrawHeader - ANSIterm draw header }
procedure TermDrawHeader(S3:string);
var I:integer;
 Slot:integer;                    { Slot }
 Line:string;                     { Current line of text }
 { Draw a bordered region on the terminal. }
 procedure TermDrawBox(Code:byte; Tmp:byte; S2:Str20);
 begin
  GotoXY(Code,Tmp);
  TextColor(11);
  write(S2);
  TextColor(3);
  write('é');
 end;
begin
 ClrScr;
 delete(S3,1,1);
 NextTermToken(S3,Line);
 val(Line,I,Slot);
 TextColor(lo(I));
 writeln('ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
 TextColor(11);
 write('Recruit   ');
 TextColor(3);
 write('é');
 TextColor(lo(I));
 GotoXY(34,2);
 write(' ³');
 GotoXY(1,3);
 write('ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÏÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ');
 TermDrawBox(1,4,'Location  ');
 TermDrawBox(28,4,'Strength   ');
 TermDrawBox(55,4,'Radiation     ');
 TermDrawBox(1,5,'Training  ');
 TermDrawBox(28,5,'Dexterity  ');
 TermDrawBox(55,5,'Hit Accuracy  ');
 TermDrawBox(1,6,'Squadron  ');
 TermDrawBox(28,6,'Hit Pts    ');
 TermDrawBox(55,6,'Bravery       ');
 GotoXY(1,7);
 TextColor(lo(I));
 write('ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 TermDrawBox(1,8,'Crystals  ');
 TermDrawBox(28,8,'Disease    ');
 TermDrawBox(55,8,'Total Kills   ');
 TermDrawBox(1,9,'Exp. Pts  ');
 TermDrawBox(28,9,'Level      ');
 TermDrawBox(55,9,'Hunger Level  ');
 GotoXY(1,10);
 TextColor(lo(I));
 write('ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ');
 TermDrawBox(1,11,'Weapon    ');
 TermDrawBox(1,12,'Weapon    ');
 GotoXY(1,13);
 TextColor(lo(I));
 write('ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 TermDrawBox(1,14,'Armor     ');
 TermDrawBox(1,15,'Outfit    ');
 GotoXY(1,16);
 TextColor(lo(I));
 write('ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
 for Slot:=1 to 3 do TermDrawBox(1,Slot+16,'Equipment ');
 GotoXY(1,20);
 TextColor(lo(I));
 write('ÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍÍ');
 GotoXY(1,22);
end;
{ GetDayIndexDisp - Get day index display }
procedure GetDayIndexDisp(var Num:byte);
var Line:Str80;                   { Current line of text }
begin
 Line:=copy(today.longdate,1,2);
 Num:=(pos(Line,'Su Mo Tu We Th Fr Sa')-1) div 3;
end;
{ SetDailyColor - Set daily color }
procedure SetDailyColor;
var I:byte;
begin
 GetDayIndexDisp(I);
 case I of
  0: TextColor(7);
  1: TextColor(12);
  2: TextColor(8);
  3: TextColor(15);
  4: TextColor(14);
  5: TextColor(13);
  6: TextColor(1);
 end;
end;
{ SetCursorVisible - Set cursor visible }
procedure SetCursorVisible(Flag:boolean);
var Regs:registers;               { Regs }
begin
 if Flag then begin
  if mem[$0:$449]=7 then Regs.cx:=3085
  else Regs.cx:=1543;
 end
 else Regs.cx:=8192;
 Regs.ax:=256;
 Intr(16,Regs);
end;
{ SetMapColor - Set map color }
procedure SetMapColor(Ch:char);
begin
 case Ch of
  '*': TextColor(132);
  'G': TextColor(1);
  'w': TextColor(2);
  '"','°': TextColor(3);
  'U','%': TextColor(4);
  '^','i','á','ó': TextColor(6);
  'O','²','Q': TextColor(7);
  'ä',' ': TextColor(8);
  '÷': TextColor(9);
  '-',#21: TextColor(10);
  '?','@','/','','Y','ë': TextColor(12);
  '#','c','ð': TextColor(13);
  '.','[','®','Ê','!','É','Ø': TextColor(14);
  'I','è','': TextColor(15);
 end;
end;
{ TerrainLegend - Terrain legend }
function TerrainLegend(Num:byte):Str30;
var Line:Str30;                   { Current line of text }
 I:byte;
begin
 Line:='?? = Unknown              ';
 case Num of
  1: begin
   if player.f117=4 then Line:='²²²= Solid Wall           '
   else Line:='OO = Impassable Rock      ';
  end;
  2: Line:='ww = Barren Wastelands    ';
  3: Line:='.. = Desert               ';
  4: Line:='"" = Swamp                ';
  5: Line:='^^ = Mountain             ';
  6: Line:='-- = Flat Terrain         ';
  7: Line:='UU = 20 Foot Pit          ';
  8: Line:='@v = Hole Down            ';
  9: Line:='®¯ = Airforce Base        ';
  10: Line:='ÊÊ = Missile Silo         ';
  11: Line:='%% = Radiation Mound      ';
  12: Line:='II = Unmarked Road        ';
  13: Line:='## = Hydrite Prison       ';
  14: Line:='@^ = Hole Up              ';
  15: Line:='÷÷ = Stream               ';
  16: Line:='°Ä°= Closed Door          ';
  17: Line:='²±²= Hidden Door          ';
  19: Line:='GG = Guard Location       ';
  20: Line:='#_ = Prison Cell Door     ';
  21: Line:=#21#21' = Gas Filled Area      ';
  22: Line:='áá = Rubble               ';
  23: Line:='ØØ = Fence                ';
  24: Line:=' ù = Empty Area           ';
  25: begin
   if player.f117=4 then Line:='óò = Entrance/Exit        '
   else Line:='É» = Base                 ';
  end;
  26: Line:='ii = Items                ';
  27: Line:='èè = Oracle               ';
  28: Line:='cc = Camper               ';
  29: Line:='@@ = Cyclone              ';
  30: begin
   GetDayIndexDisp(I);
   case I of
    1: Line:=')) = High Winds           ';
    2: Line:='## = Dust Storm           ';
    3: Line:='Õ¾ = Radiation Storm      ';
    4: Line:='// = Acid Rain            ';
    5: Line:='/\ = Electrical Storm     ';
    6: Line:='00 = Hail Storm           ';
   end;
  end;
  31: Line:='YY = Thumper              ';
  32: Line:=' = Nukem                ';
  33: Line:='ëë = Landmine             ';
  34: Line:='ä¯ = Transport Ship       ';
  35: Line:='[] = Main Complex         ';
  37: Line:='** = Unknown Thing/Person ';
  38: Line:=' = Aurora               ';
  39: Line:='ðð = Weapons Research Room';
  99: Line:='[] = Main Complex         ';
  else
   Line:='?? = Unknown              ';
 end;
 if ((Num=1) and (player.f117=4)) or (((Num=16) and (player.f117=4)) or ((Num=17) and (player.f117=4))) then delete(
  Line,4,
  23)
 else delete(Line,3,24);
 if not player.f299 and ((Num=7) or (((Num>=9) and (Num<=11)) or (((Num>=26) and (Num<=28)) or (((Num>=31) and (
  Num<=33)) or (
  Num=38))))) then Line:='??';
 TerrainLegend:=Line;
end;
{ TermDrawMap - ANSIterm draw map }
procedure TermDrawMap(TextStr:string);
var I:integer;
 J:byte;
 K:byte;
 Idx:byte;                        { Selected entry number }
 SlotList:array[1..9] of byte;    { Slot list }
 Line:string;                     { Current line of text }
 Buf:Str30;
 TmpStr:string;
begin
 SetCursorVisible(false);
 delete(TextStr,1,1);
 case TextStr[1] of
  'F': begin
   ClrScr;
   TextColor(1);
   writeln('ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   write('³ ');
   TextColor(5);
   write('ÖÄ');
   TextColor(13);
   write('Infrared');
   TextColor(5);
   write('Ä·');
   TextColor(13);
   write('     Compass      Sector Monitor     System Monitor           ');
   TextColor(1);
   writeln('³');
   write('³ ');
   TextColor(5);
   write('Ç          ¶     ~~~~~~~      ~~~~~~~~~~~~~~     ~~~~~~~~~~~~~~           ');
   TextColor(1);
   writeln('³');
   write('³ ');
   TextColor(5);
   write('Ç          ¶   [         ]    [ ]  ');
   TextColor(13);
   write('Items         Hit Points');
   TextColor(5);
   write(' [:            ');
   TextColor(1);
   writeln('³');
   write('³ ');
   TextColor(5);
   write('Ç          ¶                  [ ]  ');
   TextColor(13);
   write('Campers       Radiation  ');
   TextColor(5);
   write('[:            ');
   TextColor(1);
   writeln('³');
   write('³ ');
   TextColor(5);
   write('ÓÄÄÄ');
   TextColor(13);
   write('scan');
   TextColor(5);
   write('ÄÄÄ½    ');
   TextColor(13);
   write('Time :        ');
   TextColor(5);
   write('[ ]  ');
   TextColor(13);
   write('Bases         Condition  ');
   TextColor(5);
   write('[:            ');
   TextColor(1);
   writeln('³');
   writeln('ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
  end;
  'T': begin
   GotoXY(1,8);
   TextColor(1);
   writeln('ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
   writeln('³                                                                           ³');
   writeln('³                                                                           ³');
   writeln('ÀÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÙ');
  end;
  'M': begin
   delete(TextStr,1,1);
   if TextStr[1]='A' then player.f117:=4
   else player.f117:=1;
   delete(TextStr,1,1);
   if TextStr[1]='T' then player.f299:=true
   else player.f299:=false;
   delete(TextStr,1,1);
   Idx:=0;
   Line:='';
   J:=0;
   repeat
    inc(Idx);
    if TextStr[Idx] in ['0'..'9'] then Line:=Line+TextStr[Idx]
    else begin
     inc(J);
     SlotList[J]:=StrToIntDisp(Line);
     Line:='';
     if SlotList[J]=-1 then begin
      GotoXY(1,20);
      writeln('Error in receiving scanner values!');
      Delay(1000);
     end;
    end;
   until J=9;
   for Idx:=1 to 9 do begin
    case Idx of
     1: GotoXY(5,3);
     2: GotoXY(8,3);
     3: GotoXY(11,3);
     4: GotoXY(5,4);
     5: GotoXY(8,4);
     6: GotoXY(11,4);
     7: GotoXY(5,5);
     8: GotoXY(8,5);
     9: GotoXY(11,5);
    end;
    Buf:=TerrainLegend(SlotList[Idx]);
    if SlotList[Idx]=30 then SetDailyColor
    else SetMapColor(Buf[1]);
    if length(Buf)=2 then write(Buf+' ')
    else write(Buf);
   end;
   GotoXY(1,13);
  end;
  'O': begin
   delete(TextStr,1,1);
   for Idx:=1 to 8 do
    case Idx of
     1: begin
      GotoXY(20,4);
      TextColor(14);
      NextTermToken(TextStr,TmpStr);
      write(TmpStr+',');
     end;
     2: begin
      NextTermToken(TextStr,TmpStr);
      write(TmpStr+',');
     end;
     3: begin
      NextTermToken(TextStr,TmpStr);
      write(TmpStr+' ');
     end;
     4: begin
      GotoXY(26,6);
      TextColor(15);
      NextTermToken(TextStr,TmpStr);
      write(TmpStr+' ');
     end;
     5: begin
      GotoXY(66,4);
      TextColor(14);
      NextTermToken(TextStr,TmpStr);
      write(TmpStr+' ');
     end;
     6: begin
      NextTermToken(TextStr,TmpStr);
      write('('+TmpStr+')');
     end;
     7: begin
      GotoXY(66,5);
      NextTermToken(TextStr,TmpStr);
      val(TmpStr,K,I);
      if K>=40 then TextColor(12)
      else TextColor(14);
      write(TmpStr+'% ');
     end;
     8: begin
      GotoXY(66,6);
      TextColor(14);
      NextTermToken(TextStr,TmpStr);
      val(TmpStr,K,I);
      case K of
       0: write('Not Hungry');
       1: write('Bit Hungry');
       2: write('Hungry    ');
       3: begin
        TextColor(12);
        write('HUNGRY!   ');
       end;
       4: begin
        TextColor(140);
        write('STARVING!!');
       end;
      end;
     end;
    end;
   if TextStr[1]='I' then begin
    delete(TextStr,1,1);
    GotoXY(34,4);
    if TextStr[1]='0' then write(' ')
    else begin
     TextColor(12);
     write('û');
    end;
    delete(TextStr,1,2);
   end;
   if TextStr[1]='C' then begin
    delete(TextStr,1,1);
    GotoXY(34,5);
    if TextStr[1]='0' then write(' ')
    else begin
     TextColor(12);
     write('û');
    end;
    delete(TextStr,1,2);
   end;
   if TextStr[1]='B' then begin
    delete(TextStr,1,1);
    GotoXY(34,6);
    if TextStr[1]='0' then write(' ')
    else begin
     TextColor(12);
     write('û');
     delete(TextStr,1,2);
     NextTermToken(TextStr,TmpStr);
     val(TmpStr,K,I);
     GotoXY(1,K);
     NextTermToken(TextStr,TmpStr);
     TextColor(14);
     writeln(TmpStr+' is stationed nearby.');
    end;
   end;
  end;
  'D': begin
   delete(TextStr,1,1);
   NextTermToken(TextStr,TmpStr);
   val(TmpStr,Idx,I);
   GotoXY(3,9);
   writeln('                                                                          ');
   GotoXY(3,10);
   writeln('                                                                          ');
   GotoXY(3,9);
   TextColor(11);
   case Idx of
    2: begin
     writeln('Crumbling walls of ancient cities scatter the plains, and smoke lazily');
     GotoXY(3,10);
     writeln('rises from the destructed relics of the past.');
    end;
    3: begin
     writeln('Coldness creeps upon you like death in this vast range of empty desert.');
     GotoXY(3,10);
     writeln('Harsh winds rip sand against your body like tiny shards of glass.');
    end;
    4: begin
     writeln('The black muck from the swamp slithers between your toes as you make your');
     GotoXY(3,10);
     writeln('way through the bubbling slime.');
    end;
    5: begin
     writeln('High upon the scorched mountains, small blackening caves can be seen.');
     GotoXY(3,10);
     writeln('Possibly lurking within, horrible creatures wait for your trespassing.');
    end;
    6: writeln('A mist glides along the flat terrain and summons you forward.');
    7: begin
    end;
    8: writeln('A small hole in the ground leads down into a realm of darkness.');
    9: begin
     writeln('From the pre-war years, an Airforce Base lies half buried from nuclear');
     GotoXY(3,10);
     writeln('ash and metallic scraps.');
    end;
    10: writeln('A disabled missile silo remains intact from heavy bombing in this area.');
    11: begin
     writeln('In an effortless HeXonium attempt to clean the wastelands, radiation dumps');
     GotoXY(3,10);
     writeln('lay wretched with oozing radioactive substances forming.');
    end;
    12: writeln('This unmarked road is littered with dead shrubs and rotting vegatation.');
    13: writeln('Darkness swirls around the infamous and towering Hydrite Prison.');
    14: writeln('As you look up, you notice a small hole that leads upwards.');
    15: writeln('You cautiously wade through the black murky water of this shallow stream.');
   end;
  end;
  'P': begin
   delete(TextStr,1,1);
   GotoXY(3,9);
   writeln('                                                                          ');
   GotoXY(3,10);
   writeln('                                                                          ');
   GotoXY(3,9);
   TextColor(11);
   writeln('20 foot pit!');
  end;
 end;
 SetCursorVisible(true);
end;
{ TermDrawAnim - ANSIterm draw anim }
procedure TermDrawAnim(TextStr:string);
begin
 case TextStr[1] of
  '1': begin
   TextColor(6);
   writeln('You mosey on over to the bar and take a seat on a scuffed barstool.  The');
   writeln('slighty deformed keeper grunts, "Woth ja leeke?"  A Galacticom on the top');
   writeln('shelf behind him translates his jumble into "What would you like?"  You');
   writeln('start to wonder what ever happened to the old standard human language.');
   writeln;
   TextColor(10);
   writeln('"Give me the House Special," you smirk.');
   writeln;
   TextColor(2);
   writeln('The bartender stares at you with one eye and then drools in agreement.  He');
   writeln('vanishes from behind the bar and pops back up a few seconds later.  He');
   writeln('slides you the mysterious drink as he begins to chuckle.  White smoke');
   writeln('slithers from the bubbling green slime over onto the bar counter.');
   writeln;
   TextColor(10);
   writeln('"What do I owe you?" you inquire to the barman.  He promptly responds');
   writeln('with that same smirk on his face, "Youkla telph me."');
  end;
 end;
end;
{ VocInit - VOC initialize }
procedure VocInit;
begin
 VocStatusWord:=0;
 CallVoice(0,3,0,0,0,0);
 if VoxResult in [1..3] then halt(VoxResult+74);
 CallVoice(0,5,0,0,ofs(VocStatusWord),seg(VocStatusWord));
 SoundFxLoaded:=true;
end;
{ VocPlayBuf - VOC play buffer }
procedure VocPlayBuf(Num:integer; Idx:integer);
begin
 CallVoice(0,6,0,0,Idx,Num);
end;
{ VocStop - VOC stop }
procedure VocStop;
begin
 CallVoice(0,9,0,0,0,0);
end;
{ VocSetSpeaker - VOC set speaker }
procedure VocSetSpeaker(Num:integer);
begin
 CallVoice(Num,2,0,0,0,0);
end;
{ SetSoundPort - Set sound port }
procedure SetSoundPort(Num:integer);
begin
 case Num of
  210: SoundBasePort:=528;
  220: SoundBasePort:=544;
  230: SoundBasePort:=560;
  240: SoundBasePort:=576;
  250: SoundBasePort:=592;
  260: SoundBasePort:=608;
  280: SoundBasePort:=640;
 end;
 CallVoice(SoundBasePort,1,0,0,0,0);
end;
{ InitSoundFx - Initialize sound FX }
procedure InitSoundFx;
var BinFile:file;                 { Bin file handle }
 fill80:array[1..2] of byte;      { Preserve data segment spacing }
begin
 if SoundFxEnabled then begin
  if not FileExistsDisp('OOIIFX.DRV') then halt(47);
  assign(BinFile,'OOIIFX.DRV');
  reset(BinFile,1);
  VocDrvSize:=filesize(BinFile)+16;
  if memavail<VocDrvSize then halt(79);
  getmem(VoxDriver,word(VocDrvSize));
  if ofs(VoxDriver^)<>0 then VoxDriver:=ptr(seg(VoxDriver^)+1,0);
  blockread(BinFile,VoxDriver^,filesize(BinFile));
  close(BinFile);
  VocBufSize:=64010;
  if memavail<VocBufSize then halt(79);
  getmem(VocDataPtr,word(VocBufSize));
  if ofs(VocDataPtr^)<>0 then VocDataPtr:=ptr(seg(VocDataPtr^)+1,0);
 end;
 fillchar(sfx,900,0);
 VocSetSpeaker(SoundIrq);
 SetSoundPort(SoundBasePort);
 VocInit;
 if not FileExistsDisp('SOUND.FX') then halt(48);
 assign(SoundFxFile,'SOUND.FX');
 reset(SoundFxFile,1);
 blockread(SoundFxFile,sfx,900);
end;
{ VocPlay - VOC play }
procedure VocPlay(TextStr:string);
var I:integer;
 J:integer;
 fill104:array[1..2] of byte;     { Preserve data segment spacing }
 fill106:byte;                    { Preserve data segment spacing }
begin
 if DebugTraceOn then writeln('vocPlay: "'+TextStr+'"');
 J:=0;
 I:=0;
 repeat
  inc(I);
  if (sfx[I].f0=TextStr) and (J=0) then J:=I;
 until (I=50) or (J=I);
 if DebugTraceOn then writeln('b=',J);
 if J=0 then exit;
 if DebugTraceOn then begin
  writeln('indexvoc[b].length=',sfx[J].f13);
  writeln('indexvoc[b].start =',sfx[J].f9);
 end;
 if sfx[J].f13=0 then exit;
 seek(SoundFxFile,sfx[J].f9);
 repeat
  if DebugTraceOn then writeln('drstatus=',VocStatusWord);
 until VocStatusWord=0;
 blockread(SoundFxFile,VocDataPtr^,word(sfx[J].f13));
 VocPlayBuf(seg(VocDataPtr^),ofs(VocDataPtr^)+VocDataPtr^.dataofs);
end;
{ IncomingSoundVoc - Incoming sound VOC }
procedure IncomingSoundVoc(TextStr:string);
begin
 if not SoundFxEnabled then exit;
 if DebugTraceOn then writeln('IncomingSoundVoc: "'+TextStr+'"');
 delete(TextStr,1,1);
 case TextStr[1] of
  '1': VocPlay('WELCOME');
  '2': VocPlay('EXPLODE');
  '3': begin
   VocPlay('COUNTDN');
   VocPlay('EXPLODE');
  end;
  '4': VocPlay('CLONE');
  '5': begin
   randomize;
   case random(2) of
    0: VocPlay('DANGER1');
    1: VocPlay('DANGER2');
   end;
  end;
  '6': VocPlay('STEAM');
  '7': VocPlay('SCREAM1');
  '8': VocPlay('WATCH');
  '9': VocPlay('LEVELUP');
  'A': VocPlay('INFLAME');
  'B': begin
   randomize;
   case random(3) of
    0: VocPlay('HIT1');
    1: VocPlay('HIT2');
    2: VocPlay('HIT3');
   end;
  end;
  'C': VocPlay('TIMEISUP');
  'D': VocPlay('HEALING');
  'E': VocPlay('LRANGE2');
  'F': VocPlay('CACKLE');
  'G': VocPlay('TELEPORT');
  'H': VocPlay('GENETICS');
  'I': VocPlay('REMOTE');
  'J': VocPlay('AFBDOOR');
  'K': VocPlay('ALARM');
  'L': VocPlay('REVERSE');
  'M': VocPlay('AERIAL');
  'N': VocPlay('PHASER');
  'O': begin
   randomize;
   case random(3) of
    0: VocPlay('MISS1');
    1: VocPlay('MISS2');
    2: VocPlay('MISS3');
   end;
  end;
  'P': begin
   randomize;
   case random(2) of
    0: VocPlay('MUSIC1');
    1: VocPlay('MUSIC2');
   end;
  end;
  'Q': VocPlay('DEVICE');
  'R': VocPlay('DEATH');
  'S': VocPlay('GOOD');
  'T': VocPlay('YAHOO');
  'U': VocPlay('SCREAM2');
  'V': VocPlay('WAP');
  'W': VocPlay('ZIP');
  'X': VocPlay('LRANGE3');
  'Y': VocPlay('SNIP');
  'Z': VocPlay('POW');
  else
   if DebugTraceOn then writeln('OH NO!!!!!!!!!!!!!!!!! INVALID CODE!!!!!!!!!!!');
 end;
end;
{ SendTermCmd - Send ANSIterm cmd }
procedure SendTermCmd(TextStr:string);
var I:byte;
begin
 insert('«',TextStr,1);
 TextStr:=TextStr+'|';
 if not LocalMode then for I:=1 to length(TextStr) do if CommCarrier then CommSendChar(TextStr[I]);
 delete(TextStr,1,1);
 case TextStr[1] of
  'A'..'Z': TermShowArt(TextStr[1]);
  '0': TermShowArt(TextStr[1]);
  '1'..'9': TermDrawAnim(TextStr);
  'a'..'z': TermDrawScreen(TextStr);
  '!': TermDrawHeader(TextStr);
  '#': TermDrawMap(TextStr);
  '$': IncomingSoundVoc(TextStr);
 end;
end;
{ ShutdownSoundFx - Shutdown sound FX }
procedure ShutdownSoundFx;
begin
 if SoundFxLoaded then begin
  close(SoundFxFile);
  VocStop;
  freemem(VoxDriver,word(VocDrvSize));
  freemem(VocDataPtr,word(VocBufSize));
 end;
end;
procedure CallVoice(rax,rbx,rcx,rdx,rdi,res:word); external;
end.
