{ =========================================================================== }
{  SUGLOB.PAS                                                                 }
{  Shared menu structures and state variables for OOSETUP                     }
{ =========================================================================== }
unit SUGLOB;
{$S-,I+,R-,B-,V-,G-,F-}
interface
uses oocrt,dos,OOGLOBAL;
type
 Tarray_1_10_of_string_20_=array[1..10] of string[20];
 Tarray_1_10_of_string_80_=array[1..10] of Str80;
 TMenu=record title:Str80; { +0x00 Title }
   count:byte; { +0x51 Count }
   x:byte; { +0x52 Horizontal coordinate }
   y:byte; { +0x53 Vertical coordinate }
   width:byte; { +0x54 Horizontal extent }
   valwidth:byte; { +0x55 Valwidth }
   item:array[1..16] of string[30];  { +0x56 Item }
  value:array[1..16] of Str80; { Value }
   fg:byte; { Foreground }
   bg:byte; { Background }
   hifg:byte; { Hifg }
   hibg:byte; { Hibg }
   end;
var
 menus:array[0..5] of TMenu;          { Setup menu definitions (0..5) }
 MainMenuPick:byte;                   { Selected item on main setup menu }
 ConfirmAction:boolean;               { Yes/No dialog confirmation result }
 SetupAborted:boolean;                { True if user cancelled current menu }
 picks:Tarray_1_10_of_string_20_;     { Option labels for popup pick lists }
 msg:Tarray_1_10_of_string_80_;       { Text lines for popup message dialogs }
 ExitSetupFlag:boolean;               { True when user confirms exiting setup }
 str5fbc:Str80;                   { Used by ReadConfigFile }
 str600e:Str80;                   { Used by ReadConfigFile }
 str6060:Str80;                   { Used by ReadConfigFile }
 str60b2:Str80;                   { Used by ReadConfigFile }
 str6104:Str80;                   { Used by ReadConfigFile }
 str6156:Str80;                   { Str6156 }
 fill61A7:byte;                   { Preserve data segment spacing }
 InitItemIdx:byte;                    { Loop counter for unit initialization }
implementation
begin
 ConfirmAction:=false;
 SetupAborted:=false;
 ExitSetupFlag:=false;
 for MainMenuPick:=1 to 5 do begin
  with menus[MainMenuPick] do begin
   title:='';
   count:=0;
   x:=0;
   y:=0;
   width:=0;
   valwidth:=0;
   for InitItemIdx:=1 to 16 do item[InitItemIdx]:='';
   for InitItemIdx:=1 to 16 do value[InitItemIdx]:='';
   fg:=15;
   bg:=9;
   hifg:=14;
   hibg:=13;
  end;
 end;
 MainMenuPick:=0;
end.
