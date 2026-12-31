{ =========================================================================== }
{  SUHELP.PAS                                                                 }
{  Shadowed dialog boxes and context-sensitive help for OOSETUP               }
{ =========================================================================== }
unit SUHELP;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL,SUGLOB;
procedure DrawShadowBox(Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte; Row:byte);
procedure DrawShadowWindow(Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte; Row:byte);
procedure ShowPopupMsg(SlotList:Tarray_1_10_of_string_80_; TextStr:Str80);
procedure ShowSetupHelp(Num:byte; Idx:byte);
implementation
uses STRNTTT5,WINTTT5,FASTTTT5;
{ DrawShadowBox - Draw shadow box }
procedure DrawShadowBox(Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte; Row:byte);
begin
 GrowFBox(Num,Idx,Mode,PosX,PosY,Col,Row);
 Attrib(Mode+1,Idx+1,Mode+1,PosX+1,8,0);
 Attrib(Num+1,PosX+1,Mode,PosX+1,8,0);
end;
{ DrawShadowWindow - Draw shadow window }
procedure DrawShadowWindow(Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte; Row:byte);
begin
 GrowFBox(Num,Idx,Mode,PosX,PosY,Col,Row);
 Attrib(Mode+1,Idx+1,Mode+1,PosX+1,8,0);
 Attrib(Num+1,PosX+1,Mode,PosX+1,8,0);
 Window(Num+1,Idx+1,Mode-1,PosX-1);
 TextColor(PosY);
 TextBackground(Col);
end;
{ ShowPopupMsg - Show popup message }
procedure ShowPopupMsg(SlotList:Tarray_1_10_of_string_80_; TextStr:Str80);
var Found:boolean;                { Indicates a matching entry }
 I:integer;
 J:integer;
 K:integer;
 Idx:integer;                     { Selected entry number }
 Num:integer;
 Code:integer;                    { Numeric result or status code }
 Tmp:integer;
 Slot:integer;                    { Result from random }
 PosX:integer;                    { Position x }
 Ch:char;                         { Input character or menu response }
begin
 SaveScreen(4);
 Found:=false;
 I:=2;
 J:=1;
 K:=length(SlotList[1]);
 Idx:=1;
 while not Found and (I<=10) do begin
  if length(SlotList[I])>K then begin
   Idx:=I;
   K:=length(SlotList[I]);
  end;
  if length(SlotList[I])=0 then begin
   Found:=true;
   J:=I-1;
  end;
  I:=I+1;
 end;
 if I=11 then J:=10;
 randomize;
 case random(3)+1 of
  1: PosX:=4;
  2: PosX:=1;
  3: PosX:=2;
  4: PosX:=5;
 end;
 Num:=80-(K+5);
 Code:=24-(J+5);
 Tmp:=random(Num)+1;
 Slot:=random(Code)+1;
 DrawShadowBox(lo(Tmp),lo(Slot),Tmp+K+4,Slot+J+3,15,lo(PosX),2);
 TextColor(15);
 TextBackground(lo(PosX));
 WriteBetween(lo(Tmp),Tmp+K+4,lo(Slot),15,lo(PosX),TextStr);
 for I:=1 to J do begin
  GotoXY(Tmp+1+1,Slot+1+I);
  write(SlotList[I]);
 end;
 WriteBetween(lo(Tmp),Tmp+K+4,Slot+J+3,15,lo(PosX),'( Press a key to continue )');
 Ch:=ReadKey;
 RestoreScreen(4);
 DisposeScreen(4);
end;
{ ShowSetupHelp - Show setup help }
procedure ShowSetupHelp(Num:byte; Idx:byte);
begin
 case Num of
  0: begin
   case Idx of
    1: begin
     msg[1]:='The SYSTEM INFORMATION  section is  where  various  options';
     msg[2]:='pertaining to  your  hardware  and bulletin board  are set.';
     msg[3]:='These options can be seen by selecting this option and more';
     msg[4]:='help relating to each option will be displayed there.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ SYSTEM HELP ]');
    end;
    2: begin
     msg[1]:='The GAME INFORMATION section is where the information regarding';
     msg[2]:='various comparison checks and names  can be set.  These options';
     msg[3]:='can be seen more clearly by selecting this option but generally';
     msg[4]:='will  control  the restrictions  that are  imposed upon players';
     msg[5]:='during game play.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ GAME HELP ]');
    end;
    3: begin
     msg[1]:='The PLAYER INFORMATION  section is where  the information  regarding';
     msg[2]:='starting  values for new players  and  comparisons that  effect each';
     msg[3]:='individual player  are found.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ PLAYER HELP ]');
    end;
   end;
  end;
  1: begin
   case Idx of
    1: begin
     msg[1]:='The BBS NAME is the  name of your BBS  system.  This can be';
     msg[2]:='just about anything, as long as it is 70 characters or less.';
     msg[3]:='';
     ShowPopupMsg(msg,'[ BBS NAME HELP ]');
    end;
    2: begin
     msg[1]:='The OOII REGISTRATION CODE is the number that you are given when';
     msg[2]:='you register  your copy of Operation:  Overkill.  This number is';
     msg[3]:='2 lines. If you have not registered your copy of Operation:';
     msg[4]:='Operation: Overkill, then "NONE" should appear in this section.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ REGISTRATION NUMBER HELP ]');
    end;
    3: begin
     msg[1]:='The OOII REGISRATION CODE is the number that you are given when';
     msg[2]:='you register  your copy of Operation:  Overkill.  This number is';
     msg[3]:='2 lines. If you have not registered your copy of Operation:';
     msg[4]:='Operation: Overkill, then "NONE" should appear in this section.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ 1.* UPDATE HELP ]');
    end;
    4: begin
     msg[1]:='The BBS TYPE is the  type of bulletin  board software  that you';
     msg[2]:='use.  The current supported configurations are listed when this';
     msg[3]:='option is selected and if you find that your software is not in';
     msg[4]:='this list, then please contact the authors to  find out what is';
     msg[5]:='necessary to get your system in the supported list.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ BBS TYPE HELP ]');
    end;
    5: begin
     msg[1]:='PATH  TO BBS refers  to the  location where  Operation: Overkill';
     msg[2]:='should look to find the files relating to your BBS system.  This';
     msg[3]:='field will only be used to create the sample door batch file for';
     msg[4]:='your  system and nothing  else.  If you run  more than one node,';
     msg[5]:='simply fill in your main root directory of your BBS system.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ PATH TO BBS HELP ]');
    end;
    6: begin
     msg[1]:='Operation: Overkill has the ability to create an ANSI bulletin of the';
     msg[2]:='Top-10  Players (TOP10.ANS) and the  Frontier Log (FRONTIER.ANS).  If';
     msg[3]:='you want these bulletins to be  created, enter the path name  for the';
     msg[4]:='files to be created in, or enter "NONE" to disable this feature.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ ANSI BULLETINS HELP ]');
    end;
    7: begin
     msg[1]:='Operation: Overkill has the ability to create an ASCII bulletin of the';
     msg[2]:='Top-10 Players (TOP10.ASC) and the Frontier Log (FRONTIER.ASC). If you';
     msg[3]:='want these bulletins to be created, enter the path name  for the files';
     msg[4]:='to be created in, or enter "NONE" to disable this feature.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ ASCII BULLETINS HELP ]');
    end;
    8: begin
     msg[1]:='Different bulletin  board packages use different  character sets';
     msg[2]:='to  signify a  PAUSE during the  display of  bulletins.  To this';
     msg[3]:='regard, the string to  be used for pausing can be selected here.';
     msg[4]:='This string will be added into the TOPTEN bulletins between each';
     msg[5]:='of the sections.  If you do  not want  any pause then enter NONE';
     msg[6]:='for the PAUSE STRING.  The maximum  length of this string is 20.';
     msg[7]:='';
     ShowPopupMsg(msg,'[ PAUSE STRING HELP ]');
    end;
    9: begin
     msg[1]:='Several BBS systems run multiple copies of the  software at the same time.';
     msg[2]:='This is generally  done by  use of a network system or  multitasking soft-';
     msg[3]:='ware.  If your  system has more than one  node that can access  Operation:';
     msg[4]:='Overkill ][ at the same time, then you  should answer YES to this  option,';
     msg[5]:='otherwise, you should answer NO.  By answering YES, you will be preventing';
     msg[6]:='multiple copies of OOII from accessing the data files at one time and will';
     msg[7]:='prevent the  game from corrupting  the data  files.  MULTI-NODE  OPERATION';
     msg[8]:='does not mean  that more than one player  can play at once.  It means that';
     msg[9]:='the game will need to  watch for multiple  players trying  to play  at the';
     msg[10]:='same time.';
     ShowPopupMsg(msg,'[ MULTINODE HELP ]');
    end;
    10: begin
     msg[1]:='Those  who use  multitasking  software  may need to  switch to';
     msg[2]:='BIOS video output.  This tells the computer to direct all out-';
     msg[3]:='put to DOS first.  BIOS video can prevent "Bleed-Through" from';
     msg[4]:='one window to the next in a  multitasking environment,  but at';
     msg[5]:='the same time, it may slow down the overall speed of the game.';
     msg[6]:='If you see "Bleed-Through", you may need to set this option to';
     msg[7]:='BIOS, otherwise DIRECT video is generally best.';
     msg[8]:='';
     ShowPopupMsg(msg,'[ VIDEO HELP ]');
    end;
    11: begin
     msg[1]:='Operation: Overkill ][ uses two types of communications';
     msg[2]:='routines.  One  is normal  communications output  which';
     msg[3]:='directs  output directly  through  the  Com Ports.  The';
     msg[4]:='other is the  FOSSIL  routines.  If your system  uses a';
     msg[5]:='FOSSIL  driver (such as X00.SYS, OPUSCOMM, or BNU) then';
     msg[6]:='it is necessary  for you to use this  option.  Also, if';
     msg[7]:='your system  can maintain a sustained locked  baud rate';
     msg[8]:='9600 or higher, then the use of a FOSSIL is recommended.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ MODEM SUPPORT HELP ]');
    end;
    12: begin
     msg[1]:='Since different machines run at different speeds, the';
     msg[2]:='COMBAT FIGHT DELAY  needs to be set for your machine.';
     msg[3]:='The  higher this  value is set, the slower the action';
     msg[4]:='combat will run. Try these settings for your machine:';
     msg[5]:=' ';
     msg[6]:='386/33mhz = 40; 386/40 = 50;';
     msg[7]:='486/33mhz = 60; 486/66 = 80;  Pentium = 100';
     msg[8]:=' ';
     msg[9]:='If you find that the combat is too fast, increase this';
     msg[10]:='value up to as high as 32000.';
     ShowPopupMsg(msg,'[ FIGHT DELAY HELP ]');
    end;
    13,14: begin
     case Idx of
      13: begin
       msg[1]:='PATH TO OOII DATA FILES  refers to the location where Operation:';
       msg[2]:='Overkill looks to find its game data files, such as USERFILE.OO,';
       msg[3]:='ITEMS.OO, BASES.OO, SQUADRON.OO, FRONTIER.OO, etc.';
      end;
      14: begin
       msg[1]:='PATH TO OOII TEXT FILES  refers to the location where Operation:';
       msg[2]:='Overkill looks to find its  game text files, such as ASSIST.ASC,';
       msg[3]:='LOGON.ASC/ANS, INVNTORY.ASC, DISEASES.ASC, etc.(*.ANS/ASC files)';
      end;
     end;
     msg[4]:='The maximum length of this path is 70 characters.';
     msg[5]:='';
     msg[6]:='Examples: \OOII\';
     msg[7]:='          D:\DOORS\OOII\';
     msg[8]:='';
     ShowPopupMsg(msg,'[ PATH TO OOII FILES ]');
    end;
    15: begin
     msg[1]:='PATH TO NEWS.ASC TEXT FILE refers to the location where Operation:';
     msg[2]:='Overkill looks to find the ascii file NEWS.ASC.  This  is the news';
     msg[3]:='bulletin that is displayed at logon to all users.';
     msg[4]:='';
     msg[5]:='Examples: \OOII\';
     msg[6]:='          D:\DOORS\OOII\';
     msg[7]:='';
     ShowPopupMsg(msg,'[ PATH TO NEWS.ASC TEXT FILE ]');
    end;
    16: begin
     msg[1]:='PATH TO BANNED.DAT DATA FILE refers to the location where Operation:';
     msg[2]:='Overkill looks to find the file BANNED.DAT.  This file contains the';
     msg[3]:='real  names of players who are "banned" (or prevented) from playing';
     msg[4]:='the game.  This could  be used to lockout  users from accessing the';
     msg[5]:='game.  This file can be edited with any standard text editior.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ PATH TO BANNED.DAT DATA FILE ]');
    end;
    17: begin
     msg[1]:='The MEMORY MANAGER USAGE field can be set to XMS (Extended Memory),';
     msg[2]:='EMS (Expanded Memory), or NONE  (Conventional Memory).  If your BBS';
     msg[3]:='environment has room to utilize upper memory above 640k and doesn''t';
     msg[4]:='conflict with other programs  already in upper  memory, you can set';
     msg[5]:='this field to XMS (for the fastest  results) or to EMS (faster than';
     msg[6]:='access Conventional  Memory).  If you  do not wish to  utilize your';
     msg[7]:='your  systems  extra memory (or do not have  any extra memory), set';
     msg[8]:='this field to NONE.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ MEMORY MANAGER USAGE ]');
    end;
   end;
  end;
  2: begin
   case Idx of
    1: begin
     msg[1]:='The COMPLEX NAME is the name used for';
     msg[2]:='the Main  Complex in the  game.  This';
     msg[3]:='name  can be  just about  anything as';
     msg[4]:='long as it is 20  characters or less.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ COMPLEX NAME HELP ]');
    end;
    2: begin
     msg[1]:='The NAME OF THE MAP FILE is the name of the  file that';
     msg[2]:='is to be used  for the terrain map in the  game.  This';
     msg[3]:='file must be in the data directory (if one is assigned)';
     msg[4]:='for this this option to be changed.';
     msg[5]:='  ';
     msg[6]:='The default map file is ZAVERUS.MAP.  Other map  files';
     msg[7]:='are included in the package  and must be unarchived in';
     msg[8]:='in order to be used.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ MAP FILE HELP ]');
    end;
    3: begin
     msg[1]:='The NUMBER OF MINUTES PER PLAY is  the total';
     msg[2]:='number  minutes a player is  allowed to play';
     msg[3]:='each time they enter  the game.  This can be';
     msg[4]:='anywhere between five minutes and two hours.';
     msg[5]:='This parameter is listed in minutes.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ MINUTES PER DAY HELP ]');
    end;
    4: begin
     msg[1]:='The TIMES  PER DAY  TO PLAY  refers  to';
     msg[2]:='the number of times a player is allowed';
     msg[3]:='to enter  the game  each day.  This can';
     msg[4]:='range between 1 and 99 times per day.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ PLAYS PER DAY HELP ]');
    end;
    5: begin
     msg[1]:='The MINUTES  BETWEEN PLAYS  refers to  the minutes  a';
     msg[2]:='player must wait before he/she can re-enter the game.';
     msg[3]:='The  default is  set to  4 hours  to allow  for  fair';
     msg[4]:='competition  and a  chance for  other users  to play.';
     msg[5]:='';
     ShowPopupMsg(msg,'[ TOTAL TIME PER DAY HELP ]');
    end;
    6: begin
     msg[1]:='The  TOTAL TIME  PER DAY  refers to the number of';
     msg[2]:='minutes that a player can utilize over the course';
     msg[3]:='of 24 hours, from 0:00 to 23:59 hours.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ TOTAL TIME PER DAY HELP ]');
    end;
    7: begin
     msg[1]:='During the game, a player can PAGE the sysop by using the';
     msg[2]:='"!" key.  This is restricted between the  START CHAT TIME';
     msg[3]:='and the ENDING CHAT TIME  and is listed by military time.';
     msg[4]:='The one  restriction  is that  the starting  time MUST be';
     msg[5]:='before the  ending time.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ CHAT TIME HELP ]');
    end;
    8: begin
     msg[1]:='During the game, the enemies of the Human race';
     msg[2]:='may attempt to kidnap players and take them as';
     msg[3]:='prisoners of war.  To prevent new players from';
     msg[4]:='being kidnapped, the Sysop can set the minimum';
     msg[5]:='level that a player can be kidnapped. The best';
     msg[6]:='value has been found to be level 4.';
     msg[7]:='';
     ShowPopupMsg(msg,'[ KIDNAPPING HELP ]');
    end;
    9: begin
     msg[1]:='In order to  keep the  records  clean of  players';
     msg[2]:='that have decided to try  the game and then later';
     msg[3]:='for some reason  decide not to play anymore, OOII';
     msg[4]:='does cleanup of old players.  If a player has not';
     msg[5]:='entered the game for this many days, their record';
     msg[6]:='will be deleted from the game so that new players';
     msg[7]:='that want to  play can use this space to play the';
     msg[8]:='game.  It can range between 1 and 365 days but is';
     msg[9]:='generally set to 21 days (three weeks).';
     msg[10]:='';
     ShowPopupMsg(msg,'[ DELETING PLAYER HELP ]');
    end;
    10: begin
     msg[1]:='During the game, an  entity can  be encountered  called';
     msg[2]:='the Oracle.  The oracle  generally assists  lower level';
     msg[3]:='players, increases  some stats  and/or  gives  words of';
     msg[4]:='wisdom to the players.  To prevent excessive use of the';
     msg[5]:='Oracle ("Oracle Hunting") to  pump up  players stats, a';
     msg[6]:='threshold value for the maximum number of times per day';
     msg[7]:='that the Oracle can be encountered should be set before';
     msg[8]:='he gets upset.  This value is best set at 10 but may be';
     msg[9]:='changed between 1 and 99 by the Sysop.';
     msg[10]:='';
     ShowPopupMsg(msg,'[ ORACLE HELP ]');
    end;
    11: begin
     msg[1]:='During the  game, things  that happen to the  players in';
     msg[2]:='the game are recorded  into the  Frontier Log.  This log';
     msg[3]:='is viewable by all players but can grow to large lengths';
     msg[4]:='if not maintained.  This is the  maximum number of lines';
     msg[5]:='that the Frontier Log can grow before being truncated.';
     msg[6]:='150 lines is the default log length.';
     msg[7]:='';
     ShowPopupMsg(msg,'[ FRONTIER LOG HELP ]');
    end;
    12: begin
     msg[1]:='This  is the  current  status  of the  game in  this';
     msg[2]:='directory  and will  show FIRST  INSTALL  if no data';
     msg[3]:='files are found.  If the game is IN  PROGRESS, it''ll';
     msg[4]:='be shown as such but can be changed to the option of';
     msg[5]:='RESET GAME.  If changed, RESET GAME can be converted';
     msg[6]:='back, but if left as RESET GAME, all data files will';
     msg[7]:='be erased, and the game  will be reset  upon exit of';
     msg[8]:='OOSETUP.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ STATUS HELP ]');
    end;
    13: begin
     msg[1]:='During the game, the enemies of the Human race';
     msg[2]:='may  attempt to attack the  Complex where  the';
     msg[3]:='players are camped.  The average  player level';
     msg[4]:='determines whether the  Complex is attacked or';
     msg[5]:='not.  If the average player level is  equal to';
     msg[6]:='or above this  minimum value, the Complex will';
     msg[7]:='be attacked by the Hydrites. The default value';
     msg[8]:='for this field is 4.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ AVERAGE PLAYER LEVEL HELP ]');
    end;
   end;
  end;
  3: begin
   case Idx of
    1: begin
     msg[1]:='Each  player can  build a  Base of  operations in the';
     msg[2]:='wastelands.  However,  there is  a limit of  40 Bases';
     msg[3]:='at any  one time  in the game.  Therefore, it is best';
     msg[4]:='to  limit the MAXIMUM  NUMBER  OF BASES that a player';
     msg[5]:='can build at any one time in the game.  This prevents';
     msg[6]:='one player from owning too many bases and leaves some';
     msg[7]:='openings for  newer players  to create bases  without';
     msg[8]:='exceeding the 40 limit.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ MAX BASES HELP ]');
    end;
    2: begin
     msg[1]:='In the Main Complex of the  game, there is a  Gaming Room';
     msg[2]:='where players can join in on competitive games with other';
     msg[3]:='players.  Generally, most players  do not spend excessive';
     msg[4]:='amounts of  time here but can abuse the use of the  Games';
     msg[5]:='Room to get wealthy.  Therefore, a limit is generally set';
     msg[6]:='at 10 games but can be changed to any value between 0 and';
     msg[7]:='and 100 game plays.  This is a per play value.';
     msg[8]:='';
     ShowPopupMsg(msg,'[ GAME PLAYS HELP ]');
    end;
    3: begin
     msg[1]:='During  game play, a player that travels  around the';
     msg[2]:='wastelands can  move TURNS UNTIL HUNGRY before it is';
     msg[3]:='necessary to eat rations.  This is  generally set to';
     msg[4]:='around 75 but can be changed to any value between 10';
     msg[5]:='and 255 moves.  This value is best left at default.';
     msg[6]:='';
     ShowPopupMsg(msg,'[ TURNS UNTIL HUNGRY HELP ]');
    end;
    4: begin
     msg[1]:='When  players first  create  their  characters, their  total';
     msg[2]:='statistics  (Strength+Dexterity+Health) will  be a variation';
     msg[3]:='of the STARTING STATISTICS  TOTAL.  In the  past, this value';
     msg[4]:='has been set to 56 which allows players  to start with stats';
     msg[5]:='of about  19 for each  attribute.  The Sysop may  decide  to';
     msg[6]:='have games  with less  powerful  or more  powerful  starting';
     msg[7]:='characters, therefore this value can be changed to any value';
     msg[8]:='between 3 and 128.  A value of 3 would give players a STR of';
     msg[9]:='1, DEX of 1, HEALTH of 1, which is  far too low.  Please use';
     msg[10]:='good judgement if this value is changed.';
     ShowPopupMsg(msg,'[ STATS HELP ]');
    end;
    5: begin
     msg[1]:='Each new player in the game generally gets  about';
     msg[2]:='2000 water crystals to spend.  The Sysop may wish';
     msg[3]:='for players to have more starting equipment, thus';
     msg[4]:='giving them more starting crystals to spend.  The';
     msg[5]:='default amount gives players  enough crystals for';
     msg[6]:='the basic supplies.  This value can be changed to';
     msg[7]:='any value between 1 and 1000000.';
     msg[8]:='';
     ShowPopupMsg(msg,'[ CRYSTALS HELP ]');
    end;
    6: begin
     msg[1]:='Generally, each  player  will start the game  with no';
     msg[2]:='long range weapon.  However, this  can be  changed to';
     msg[3]:='any one  of the  weapons  that can be purchased  from';
     msg[4]:='Supply if the  Sysop  desires.  Special weapons  MUST';
     msg[5]:='be earned and can not be  given to  starting players.';
     msg[6]:='Each weapon that requires ammo will receive 50 rounds';
     msg[7]:='initially; more ammo must be purchased.';
     msg[8]:='';
     ShowPopupMsg(msg,'[ LONG RANGE WEAPON HELP ]');
    end;
    7: begin
     msg[1]:='Generally, each  player  will start the game  with no';
     msg[2]:='hand-to-hand weapon.  However, this can be changed to';
     msg[3]:='any one  of the  weapons  that can be purchased  from';
     msg[4]:='Supply if the  Sysop  desires.  Special weapons  MUST';
     msg[5]:='be earned and can not be  given to  starting players.';
     msg[6]:='Each weapon that requires ammo will receive 50 rounds';
     msg[7]:='initially; more ammo must be purchased.';
     msg[8]:='';
     ShowPopupMsg(msg,'[ HAND TO HAND WEAPON HELP ]');
    end;
    8: begin
     msg[1]:='Generally, each player will start the  game without';
     msg[2]:='any armor.  However, this can  be changed to any of';
     msg[3]:='types of armor that can be purchased from Supply if';
     msg[4]:='the sysop wants.  Secret and  special armor MUST be';
     msg[5]:='earned and can not be given to starting players. It';
     msg[6]:='is sometimes also better to not give players better';
     msg[7]:='armor but to increase the starting crystals and let';
     msg[8]:='the players select their starting armor.';
     msg[9]:='';
     ShowPopupMsg(msg,'[ ARMOR HELP ]');
    end;
   end;
  end;
 end;
end;
end.
