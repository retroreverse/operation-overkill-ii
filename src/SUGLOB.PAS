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
 TMenu=record title:Str80; count:byte; x:byte; y:byte; width:byte; valwidth:byte; item:array[1..16] of string[30]; 
  value:array[1..16] of Str80; fg:byte; bg:byte; hifg:byte; hibg:byte; end;
var
 menus:array[0..5] of TMenu;          { Setup menu definitions (0..5) }
 MainMenuPick:byte;                   { Selected item on main setup menu }
 ConfirmAction:boolean;               { Yes/No dialog confirmation result }
 SetupAborted:boolean;                { True if user cancelled current menu }
 picks:Tarray_1_10_of_string_20_;     { Option labels for popup pick lists }
 msg:Tarray_1_10_of_string_80_;       { Text lines for popup message dialogs }
 ExitSetupFlag:boolean;               { True when user confirms exiting setup }
 str5fbc:Str80;
 str600e:Str80;
 str6060:Str80;
 str60b2:Str80;
 str6104:Str80;
 str6156:Str80;
 fill61A7:byte;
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
