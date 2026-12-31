{ =========================================================================== }
{  OOSETUP.PAS                                                                }
{  Operation: Overkill II v1.20 - Sysop Configuration Utility                 }
{ =========================================================================== }
{$S-,I+,R-,B-,V-,G-}
program OOSETUP;
uses oocrt,dos,FASTTTT5,KEYTTT5,WINTTT5,STRNTTT5,READTTT5,DIRTTT5,OOGLOBAL,OOANSI,ASYNC,OOCOMM,OOLIB,SUGLOB,SUHELP,
  LISTTTT5,
  MISCTTT5,SUINST,SUMENU;
const
{ --------------------------------------------------------------------------- }
{  TitleScreen - 80x25 VGA text+attribute backdrop (4,000 bytes)              }
{  Copied directly to $B800:0000 ($B000:0000 on mono) by DrawSetupTitle.      }
{  Each cell is 2 bytes: [CP437 char, VGA attr].                              }
{  Rows 02..06 cols 01..44 (attr=79, white on red) form the title banner box; }
{  the rest is CP437 shade-block art (32=' ', 176='.', 177=':', 178='%',      }
{  219='#') depicting the Operation: Overkill II wasteland backdrop.          }
{                                                                             }
{  ASCII Preview (80x25, 'R' = red banner box):                               }
{ 01 |                                                                                | }
{ 02 |RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR#########....:##%%.%:%%:..######### | }
{ 03 |RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR#########.....%..%%#%::..#.######## | }
{ 04 |RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR#########%.#..##.:.:#:...########## | }
{ 05 |RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR##########:..:##::.%%:...########## | }
{ 06 |RRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRR##########:..%:.%%:%:...#.######### | }
{ 07 |##################%..#:.##############################%::%#:##::.....########## | }
{ 08 |#################:..#...###############################%%#:.:%:......########## | }
{ 09 |.................#......................................:%%%.:................# | }
{ 10 |:..%..##....:%#:..........:::::::::::::::::::::::::::::::::.:.....::::::::::::# | }
{ 11 |......%#:#..%:#.#...........%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%.%%%%%%%%%%%%%%%%. | }
{ 12 |......%%%%.%#:#.#..:.........%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%.%% | }
{ 13 |:......%%%%:.#.#%.#%%..:...................:%...............................:%% | }
{ 14 |#.....:%%#:..##:%:.........................#%#.#%..............#%...........%:# | }
{ 15 |#.....%%#:%:.#.#:.#.:..................##..#......................%......%...%# | }
{ 16 |#:...%%#:%:.......::..:.......:.....:::..%........:::::::::::.#:..:...%#:.:..:. | }
{ 17 |%%.:%%#:%:.....:..#.#.##%::::%....%#..%#%..........:.:..:::::#.#..%.......#.... | }
{ 18 |#%%##::.:..#:..##::#...::..%%:::::::::::::::%:...:%#%...:%#..%#:............... | }
{ 19 |###::%.:..##:%:%..##%%#%::#%%%%::#:.:#::.%::::::%::%::::::%:::::::%:%%#:....... | }
{ 20 |:::%%.:..##..::..####..%:%%#%%%::::::::::::::::::::::::%#::::::::::............ | }
{ 21 |%%..:..###%::#::%::.#%%#%%%%%%:::%::::::::::%::::::::::::::::::::::::.......... | }
{ 22 |..:...###...:..%.%%%#...:.:.%:%:::::::::::%::::::::::::::::::::::::::.:..%%:... | }
{ 23 |:....###:.%:...%#:.%..:%###%::%::%%::::::::::::::::::::::::::::::::::.::%....%% | }
{ 24 |....####......%#%.#..%##::.:%%%%%%%%:::%::::::::::::::::::::::::::::.::........ | }
{ 25 |                                                                                | }
{ --------------------------------------------------------------------------- }
 titlescreen:array[1..4000] of byte=(
  { Row 01 }
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  { Row 02 }
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,176,112,176,112,176,112,176,112,177,120,219,119,219,119,
  178,112,178,120,176,15,178,120,177,112,178,8,178,120,177,8,176,8,176,8,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 03 }
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,219,4,219,4,219,4,219,4,219,4,219,4,
  219,4,219,4,219,4,176,112,176,112,176,112,176,112,176,120,178,120,176,120,
  176,112,178,120,178,120,219,120,178,8,177,8,177,8,176,8,176,8,219,0,
  176,8,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 04 }
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,219,4,219,4,219,4,219,4,219,4,219,4,
  219,4,219,4,219,4,178,120,176,112,219,119,176,112,176,112,219,119,219,119,
  176,112,177,112,176,8,177,120,219,120,177,112,176,8,176,8,176,8,219,0,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 05 }
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,219,4,219,4,219,4,219,4,219,4,219,4,
  219,4,219,4,219,4,219,4,177,120,176,120,176,112,177,120,219,119,219,119,
  177,120,177,112,176,15,178,112,178,8,177,8,176,8,176,8,176,8,219,0,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 06 }
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,32,79,
  32,79,32,79,32,79,32,79,219,4,219,4,219,4,219,4,219,4,219,4,
  219,4,219,4,219,4,219,4,177,112,176,15,176,15,178,120,177,120,176,112,
  178,120,178,112,177,112,178,8,177,8,176,8,176,8,176,8,219,0,176,8,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 07 }
  219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,
  219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,178,112,176,8,
  176,8,219,8,177,112,176,8,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,219,68,178,8,177,112,177,112,178,120,219,120,177,112,
  219,120,219,120,177,112,177,8,176,8,176,8,176,8,176,8,176,8,219,68,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 08 }
  219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,219,4,
  219,4,219,4,219,4,219,4,219,4,219,4,219,4,177,8,176,112,176,15,
  219,8,176,8,176,8,176,8,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,
  219,68,219,68,219,68,219,68,219,68,178,8,178,112,219,120,177,8,176,15,
  177,112,178,8,177,8,176,8,176,8,176,8,176,8,176,8,176,8,219,68,
  219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,219,68,32,15,
  { Row 09 }
  176,12,176,12,176,12,176,12,176,12,176,12,176,12,176,12,176,12,176,12,
  176,12,176,12,176,12,176,12,176,12,176,12,176,12,219,119,176,8,176,8,
  176,8,176,8,176,8,176,8,176,76,176,76,176,76,176,76,176,76,176,76,
  176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,
  176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,
  176,76,176,76,176,76,176,76,176,76,176,76,177,8,178,8,178,8,178,8,
  176,8,177,8,176,8,176,8,176,8,176,8,176,8,176,8,176,76,176,76,
  176,76,176,76,176,76,176,76,176,76,176,76,176,76,176,76,219,119,32,15,
  { Row 10 }
  177,15,176,8,176,8,178,8,176,8,176,8,219,8,219,119,176,8,176,112,
  176,8,176,8,177,120,178,8,219,8,177,112,176,8,176,8,176,8,176,8,
  176,8,176,8,176,8,176,8,176,8,176,8,177,76,177,76,177,76,177,76,
  177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,
  177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,
  177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,8,176,8,
  177,8,176,8,176,8,176,8,176,8,176,8,177,76,177,76,177,76,177,76,
  177,76,177,76,177,76,177,76,177,76,177,76,177,76,177,76,219,79,32,15,
  { Row 11 }
  176,127,176,8,176,8,176,8,176,8,176,8,178,112,219,120,177,8,219,8,
  176,8,176,8,178,112,177,112,219,119,176,15,219,119,176,8,176,8,176,8,
  176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,178,76,178,76,
  178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,
  178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,
  178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,
  178,76,176,8,178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,
  178,76,178,76,178,76,178,76,178,76,178,76,178,76,178,76,176,112,32,15,
  { Row 12 }
  176,112,176,8,176,8,176,8,176,8,176,8,178,8,178,112,178,8,178,8,
  176,8,178,8,219,8,177,120,219,119,176,8,219,119,176,8,176,8,177,120,
  176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,178,108,
  178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,
  178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,
  178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,
  178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,178,108,
  178,108,178,108,178,108,178,108,178,108,178,108,176,127,178,120,178,127,32,15,
  { Row 13 }
  177,0,176,8,176,8,176,8,176,8,176,8,176,8,178,8,178,112,178,112,
  178,112,177,112,176,15,219,119,176,127,219,119,178,8,176,8,219,8,178,120,
  178,112,176,8,176,8,177,8,176,8,176,8,176,8,176,8,176,8,176,8,
  176,8,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,177,127,178,120,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,176,78,176,78,176,78,177,112,178,15,178,15,32,15,
  { Row 14 }
  219,8,176,8,176,8,176,8,176,8,176,8,177,8,178,8,178,112,219,120,
  177,112,176,15,176,120,219,119,219,119,177,127,178,8,177,112,176,112,176,127,
  176,120,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,
  176,8,176,8,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,219,119,178,127,219,119,176,8,219,8,178,112,176,8,
  176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,219,119,178,127,176,78,176,78,176,78,176,78,176,78,
  176,78,176,78,176,78,176,78,176,78,176,78,178,127,177,8,219,8,32,15,
  { Row 15 }
  219,8,176,8,176,8,176,8,176,8,176,8,178,8,178,112,219,120,177,112,
  178,120,177,120,176,120,219,119,176,127,219,120,177,8,176,8,219,8,176,8,
  177,120,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,
  176,8,176,8,176,8,176,8,176,110,176,110,176,110,176,110,176,110,219,119,
  219,119,176,110,176,110,219,119,176,120,176,8,176,8,176,8,176,8,176,8,
  176,110,176,110,176,110,176,110,176,110,176,110,176,110,176,110,176,110,176,110,
  176,110,176,110,176,110,176,127,176,127,176,120,178,127,176,8,176,110,176,110,
  176,110,176,110,176,110,178,127,176,8,176,8,176,8,178,15,219,8,32,15,
  { Row 16 }
  219,8,177,8,176,8,176,8,176,8,178,8,178,112,219,120,177,112,178,120,
  177,120,176,120,176,112,176,8,176,8,176,8,176,8,176,8,177,8,177,112,
  176,120,176,15,177,112,176,8,176,8,176,8,176,8,176,8,176,8,176,8,
  177,120,176,15,176,8,176,8,176,8,176,8,177,78,177,78,177,78,176,112,
  176,15,178,120,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,
  177,78,177,78,177,78,177,78,177,78,177,78,177,78,177,78,177,78,177,78,
  177,78,176,120,219,127,177,127,176,127,176,127,177,8,176,8,176,8,176,8,
  178,8,219,8,177,8,176,8,177,120,176,8,176,8,177,112,176,8,32,15,
  { Row 17 }
  178,112,178,8,176,8,177,8,178,8,178,112,219,120,177,112,178,120,177,120,
  176,112,176,120,176,127,176,8,176,8,177,8,176,8,176,8,219,8,176,15,
  219,119,176,8,219,8,219,119,178,120,177,8,177,8,177,8,177,8,178,8,
  176,8,176,8,176,8,176,8,178,8,219,8,176,8,176,8,178,112,219,120,
  178,112,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,
  176,8,177,8,176,120,177,120,176,8,176,8,177,8,177,8,177,8,177,8,
  177,8,219,119,176,112,219,120,176,8,176,8,178,8,176,8,176,8,176,8,
  176,8,176,8,176,8,176,8,219,8,176,8,176,8,176,8,176,8,32,15,
  { Row 18 }
  219,8,178,112,178,112,219,120,219,120,177,112,177,112,176,15,177,120,176,112,
  176,120,219,119,177,120,176,8,176,8,219,8,219,8,177,112,177,120,219,119,
  176,127,176,127,176,8,177,8,177,112,176,8,176,8,178,112,178,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,178,8,177,8,176,8,176,8,176,8,177,8,
  178,8,219,8,178,8,176,8,176,8,176,8,177,8,178,112,219,120,176,8,
  176,8,178,112,219,120,177,8,176,8,176,8,176,8,176,8,176,8,176,8,
  176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,32,15,
  { Row 19 }
  219,8,219,8,219,8,177,112,177,112,178,120,176,15,177,120,176,112,176,120,
  219,119,219,119,177,120,178,112,177,112,178,120,176,15,176,112,219,119,219,119,
  178,127,178,8,219,8,178,120,177,112,177,112,219,120,178,112,178,8,178,8,
  178,8,177,8,177,8,219,8,177,8,176,8,177,8,219,8,177,8,177,8,
  176,8,178,112,177,8,177,8,177,8,177,8,177,8,177,8,178,8,177,8,
  177,8,178,8,177,8,177,8,177,8,177,8,177,8,177,8,178,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,178,8,177,8,178,8,178,8,
  219,8,177,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,32,15,
  { Row 20 }
  177,112,177,112,177,112,178,120,178,120,176,15,177,120,176,120,176,120,219,119,
  219,119,176,127,176,112,177,120,177,120,176,112,176,120,219,119,219,119,219,119,
  219,119,176,112,176,15,178,120,177,120,178,112,178,112,219,120,178,8,178,8,
  178,8,177,8,177,8,177,8,177,112,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,178,8,219,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,176,8,176,8,176,8,
  176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,32,15,
  { Row 21 }
  178,120,178,120,176,15,176,15,177,120,176,112,176,120,219,119,219,119,219,119,
  178,15,177,127,177,127,219,120,177,8,177,8,178,120,177,8,177,8,176,15,
  219,8,178,112,178,112,219,120,178,112,178,112,178,112,178,112,178,112,178,8,
  177,8,177,8,177,8,178,112,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,178,112,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,176,8,
  176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,32,15,
  { Row 22 }
  176,15,176,15,177,120,176,112,176,112,176,120,219,119,219,119,219,119,176,127,
  176,120,176,8,177,8,176,8,176,8,178,120,176,120,178,8,178,112,178,120,
  219,119,176,8,176,8,176,8,177,112,176,8,177,8,176,8,178,112,177,8,
  178,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,178,112,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,176,8,
  177,8,176,8,176,8,178,8,178,112,177,8,176,15,176,8,176,8,32,15,
  { Row 23 }
  177,120,176,112,176,112,176,120,176,120,219,119,219,119,219,119,177,8,176,8,
  178,112,177,8,176,8,176,8,176,8,178,112,219,120,177,112,176,120,178,8,
  176,8,176,8,177,8,178,112,219,120,219,120,219,120,178,120,177,8,177,8,
  178,8,177,8,177,8,178,8,178,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,176,8,
  177,8,177,8,178,8,176,8,176,8,176,8,176,8,178,8,178,8,32,15,
  { Row 24 }
  176,112,176,120,176,120,176,120,219,119,219,119,219,119,219,119,176,8,176,8,
  176,8,176,8,176,8,176,8,178,8,219,8,178,120,176,112,219,119,176,8,
  176,8,178,8,219,8,219,8,177,112,177,112,176,15,177,8,178,8,178,112,
  178,112,178,112,178,8,178,8,178,8,178,8,177,8,177,8,177,8,178,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,
  177,8,177,8,177,8,177,8,177,8,177,8,177,8,177,8,176,8,177,8,
  177,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,176,8,32,15,
  { Row 25 }
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,
  32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15,32,15);
procedure DrawMenuItem(Flag:boolean; TextStr:Str80; Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte); forward;
procedure SetHelpRequested; forward;
procedure RunMenuLoop(Num:byte; var Idx:byte); forward;
procedure EditSystemConfig; forward;
procedure EditGameConfig; forward;
procedure EditUtilitiesMenu; forward;
procedure DrawSetupTitle; forward;
procedure SetupMainLoop; forward;
{ DrawMenuItem - Draw menu item }
procedure DrawMenuItem(Flag:boolean; TextStr:Str80; Num:byte; Idx:byte; Mode:byte; PosX:byte; PosY:byte; Col:byte);
var I:byte;
 fill53:byte;                     { Preserve data segment spacing }
 fill54:array[1..80] of byte;     { Preserve data segment spacing }
begin
 GotoXY(Mode,PosX+PosY);
 TextColor(Num);
 TextBackground(Idx);
 for I:=length(TextStr) to Col do TextStr:=TextStr+' ';
 if not Flag then write('  ',TextStr)
 else write('Ø ',TextStr);
end;
{ SetHelpRequested - Set help requested }
procedure SetHelpRequested;
begin
 HelpRequested:=true;
end;
{ RunMenuLoop - Run menu loop }
procedure RunMenuLoop(Num:byte; var Idx:byte);
var I:byte;
 J:byte;
 K:byte;
 Code:byte;                       { Numeric result or status code }
 Tmp:byte;
 Found:boolean;                   { Indicates a matching entry }
 Ch:char;                         { Input character or menu response }
 Line:Str80;                      { Current line of text }
begin
 with menus[Num] do begin
  if x+width+valwidth>80 then Idx:=100;
  if y+count+4>24 then Idx:=100;
  if Idx<100 then begin
   if Idx=0 then begin
    DrawShadowBox(x,y,x+width+valwidth-1,y+count+3,fg,bg,2);
    TextColor(fg);
    TextBackground(bg);
    GotoXY(x+1,y+1);
    K:=(width+valwidth-1-1) shr 1-length(title) shr 1;
    for I:=1 to K do write(' ');
    write(title);
    GotoXY(x,y+1+1);
    write('«');
    for I:=1 to width+valwidth-1-1 do write('ƒ');
    write('∂');
   end;
   TextColor(fg);
   TextBackground(bg);
   for I:=1 to count do
    if length(item[I])>0 then begin
     GotoXY(x+1,y+1+1+I);
     write('   ',item[I]);
     if valwidth<>0 then begin
      for J:=length(item[I])+4 to width-1-1 do write(' ');
      Code:=WhereX;
      Tmp:=WhereY;
      for J:=1 to valwidth do write(' ');
      GotoXY(Code,Tmp);
      if length(value[I])>valwidth-3 then Line:=Squeeze('L',value[I],valwidth-3)
      else Line:=value[I];
      write('ÆØ ',Line);
     end;
    end;
   Found:=false;
   if Idx=0 then Idx:=1;
   GotoXY(x+1+1,y+3);
   Code:=WhereX;
   Tmp:=WhereY-1;
   DrawMenuItem(true,item[Idx],hifg,hibg,Code,Tmp,Idx,width-6);
   while not Found do begin
    repeat
     Ch:=GetKey;
     case Ch of
      'ª': ShowSetupHelp(Num,Idx);
      '»','Ä': begin
       DrawMenuItem(false,item[Idx],fg,bg,Code,Tmp,Idx,width-6);
       Idx:=Idx-1;
       if Idx<1 then Idx:=count;
       if length(item[Idx])<=0 then Idx:=Idx-1;
       DrawMenuItem(true,item[Idx],hifg,hibg,Code,Tmp,Idx,width-6);
      end;
      '–','Å': begin
       DrawMenuItem(false,item[Idx],fg,bg,Code,Tmp,Idx,width-6);
       Idx:=Idx+1;
       if Idx>count then Idx:=1;
       if length(item[Idx])<=0 then Idx:=Idx+1;
       DrawMenuItem(true,item[Idx],hifg,hibg,Code,Tmp,Idx,width-6);
      end;
      #27: Idx:=0;
      'Ñ': begin
       Idx:=0;
       Ch:=#27;
      end;
      #133: Ch:=#13;
     end;
    until Ch in [#13,#27];
    Found:=true;
   end;
  end;
 end;
end;
{ EditSystemConfig - Edit system config }
procedure EditSystemConfig;
var I:byte;
 Line:Str80;                      { Current line of text }
 Found:boolean;                   { Indicates a matching entry }
 Amt:longint;                     { Amount under consideration }
begin
 SaveScreen(3);
 I:=0;
 repeat
  RunMenuLoop(1,I);
  case I of
   1: menus[1].value[1]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,'^ Enter the name of the BBS ',
  menus[1].value[1]);
   2: begin
    menus[1].value[2]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-20,'^ OOII Registration Code ',
     menus[1].value[2]);
    Found:=true;
    Line:=menus[1].value[2];
    for Amt:=1 to length(Line) do if (Line[word(Amt)]<'0') or (Line[word(Amt)]>'9') then Found:=false;
    if not Found then menus[1].value[2]:='NONE';
   end;
   3: begin
   end;
   4: PickDirectory(menus[1].value[4]);
   5: begin
    Found:=false;
    while not Found do begin
     menus[1].value[5]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,'^ Enter the path to your BBS files ',
  menus[1].value[5]);
     Line:=menus[1].value[5];
     if Line[length(Line)]<>'\' then menus[1].value[5]:=menus[1].value[5]+'\';
     Line:=menus[1].value[5]+'OOTESTFI.LE';
     Found:=not PathMissing(Line);
     if not Found then begin
      msg[1]:='That PATH has been determined as invalid.  Please try again.';
      msg[2]:='';
      ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
     end;
    end;
   end;
   6: begin
    Found:=false;
    while not Found do begin
     menus[1].value[6]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,
  '^ Enter the path for the TOP10/FRONTIER ansi bulletins ',menus[1].value[6]);
     Line:=menus[1].value[6];
     if Line[length(Line)]<>'\' then menus[1].value[6]:=menus[1].value[6]+'\';
     Line:=menus[1].value[6]+'OOTESTFI.LE';
     Found:=not PathMissing(Line);
     if not Found then begin
      msg[1]:='That PATH has been determined as invalid.  Please try again.';
      msg[2]:='';
      ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
     end;
    end;
   end;
   7: begin
    Found:=false;
    while not Found do begin
     menus[1].value[7]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,
  '^ Enter the path for the TOP10/FRONTIER ascii bulletins ',menus[1].value[7]);
     Line:=menus[1].value[7];
     if Line[length(Line)]<>'\' then menus[1].value[7]:=menus[1].value[7]+'\';
     Line:=menus[1].value[7]+'OOTESTFI.LE';
     Found:=not PathMissing(Line);
     if not Found then begin
      msg[1]:='That PATH has been determined as invalid.  Please try again.';
      msg[2]:='';
      ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
     end;
    end;
   end;
   8: menus[1].value[8]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,20,
    ' Enter Pause string for the bulletins => ',
  menus[1].value[8]);
   9: begin
    SaveScreen(4);
    if menus[1].value[9]='YES' then Found:=true
    else Found:=false;
    Read_YN(5,19,' Are you running multiple copies of OOII at one time? ',2,Found);
    if Found then menus[1].value[9]:='YES'
    else menus[1].value[9]:='NO';
    RestoreScreen(4);
    DisposeScreen(4);
   end;
   10: begin
    picks[1]:='Direct Video Mode';
    picks[2]:='BIOS Calls For Video';
    PickFromList(36,12,2,picks,menus[1].fg,1,menus[1].hifg,menus[1].hibg,menus[1].value[10]);
    if menus[1].value[10]=picks[2] then menus[1].value[10]:='BIOS';
    if menus[1].value[10]=picks[1] then menus[1].value[10]:='DIRECT';
   end;
   11: begin
    picks[1]:='Regular Comm Support';
    picks[2]:='FOSSIL Installed';
    PickFromList(36,12,2,picks,menus[1].fg,1,menus[1].hifg,menus[1].hibg,menus[1].value[11]);
    if menus[1].value[11]=picks[2] then menus[1].value[11]:='FOSSIL';
    if menus[1].value[11]=picks[1] then menus[1].value[11]:='NORMAL';
   end;
   12: begin
    Amt:=EditIntField(15,19,menus[1].fg,1,menus[1].hifg,menus[1].hibg,10,32000,5,
  ' Enter the new value for Combat Delay => ',Str_to_Int(menus[1].value[12]));
    menus[1].value[12]:=Int_to_Str(Amt);
   end;
   13: begin
    SetHelpRequested;
    if HelpRequested then begin
     Found:=false;
     while not Found do begin
      menus[1].value[13]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,
       '^ Enter the path to OOII''s data files ',
  menus[1].value[13]);
      Line:=menus[1].value[13];
      if Line[length(Line)]<>'\' then menus[1].value[13]:=menus[1].value[13]+'\';
      Line:=menus[1].value[13]+'OOTESTFI.LE';
      Found:=not PathMissing(Line);
      if not Found then begin
       msg[1]:='That PATH has been determined as invalid.  Please try again.';
       msg[2]:='';
       ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
      end
      else begin
       DataPath:=menus[1].value[13];
       SaveScreen(4);
       RunFirstInstall(0);
       RestoreScreen(4);
       DisposeScreen(4);
      end;
     end;
    end
    else begin
     msg[1]:='This option is only available for registered versions of OOII.';
     msg[2]:='';
     ShowPopupMsg(msg,'[ UNAVAILABLE OPTION ]');
    end;
   end;
   14: begin
    SetHelpRequested;
    if HelpRequested then begin
     Found:=false;
     while not Found do begin
      menus[1].value[14]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,
       '^ Enter the path to OOII''s text files ',
  menus[1].value[14]);
      Line:=menus[1].value[14];
      if Line[length(Line)]<>'\' then menus[1].value[14]:=menus[1].value[14]+'\';
      Line:=menus[1].value[14]+'OOTESTFI.LE';
      Found:=not PathMissing(Line);
      if not Found then begin
       msg[1]:='That PATH has been determined as invalid.  Please try again.';
       msg[2]:='';
       ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
      end
      else begin
       TextFilePath:=menus[1].value[14];
       SaveScreen(4);
       RunFirstInstall(0);
       RestoreScreen(4);
       DisposeScreen(4);
      end;
     end;
    end
    else begin
     msg[1]:='This option is only available for registered versions of OOII.';
     msg[2]:='';
     ShowPopupMsg(msg,'[ UNAVAILABLE OPTION ]');
    end;
   end;
   15: begin
    Found:=false;
    while not Found do begin
     menus[1].value[15]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,
  '^ Enter the path to Overkill''s NEWS.ASC text file ',menus[1].value[15]);
     Line:=menus[1].value[15];
     if Line[length(Line)]<>'\' then menus[1].value[15]:=menus[1].value[15]+'\';
     Line:=menus[1].value[15]+'OOTESTFI.LE';
     Found:=not PathMissing(Line);
     if not Found then begin
      msg[1]:='That PATH has been determined as invalid.  Please try again.';
      msg[2]:='';
      ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
     end
     else begin
      NewsPath:=menus[1].value[15];
      SaveScreen(4);
      RunFirstInstall(0);
      RestoreScreen(4);
      DisposeScreen(4);
     end;
    end;
   end;
   16: begin
    SetHelpRequested;
    if HelpRequested then begin
     Found:=false;
     while not Found do begin
      menus[1].value[16]:=EditStringField(5,19,menus[1].fg,1,menus[1].hifg,1,-70,
  '^ Enter the path to Overkill''s BANNED.DAT data file ',menus[1].value[16]);
      Line:=menus[1].value[16];
      if Line[length(Line)]<>'\' then menus[1].value[16]:=menus[1].value[16]+'\';
      Line:=menus[1].value[16]+'OOTESTFI.LE';
      Found:=not PathMissing(Line);
      if not Found then begin
       msg[1]:='That PATH has been determined as invalid.  Please try again.';
       msg[2]:='';
       ShowPopupMsg(msg,'[ PATH NOT FOUND ]');
      end
      else begin
       NewsPath:=menus[1].value[16];
       SaveScreen(4);
       RunFirstInstall(0);
       RestoreScreen(4);
       DisposeScreen(4);
      end;
     end;
    end;
   end;
  end;
 until I=0;
 RestoreScreen(3);
 DisposeScreen(3);
end;
{ EditGameConfig - Edit game config }
procedure EditGameConfig;
var I:byte;
 Amt:longint;                     { Amount under consideration }
 J:integer;
 Line:string;                     { Current line of text }
 Buf:string[20];
 TmpStr:string[20];
 Done:boolean;                    { Loop termination flag }
 Found:boolean;                   { Indicates a matching entry }
 K:integer;
 Idx:integer;                     { Selected entry number }
 Num:integer;
 Code:integer;                    { Numeric result or status code }
begin
 SaveScreen(3);
 I:=0;
 repeat
  RunMenuLoop(2,I);
  case I of
   1: menus[2].value[1]:=EditStringField(11,14,menus[2].fg,1,menus[2].hifg,1,-20,' Enter the name of the Complex => ',
  menus[2].value[1]);
   2: begin
    if not SetupAborted and not ConfirmAction then begin
     msg[1]:='Once the game has been  initialized, it is usually best to keep';
     msg[2]:='all the game information and player information as is.  However,';
     msg[3]:='it is your option to change these configurations.';
     msg[4]:='';
     ShowPopupMsg(msg,'[ Change Advice! ]');
    end;
    DTTT.Colswide:=1;
    DTTT.ShowDetails:=false;
    DTTT.DisplayInfo:=false;
    DTTT.AllowToggle:=false;
    DTTT.AllowCD:=false;
    Line:=Display_Directory(DataPath+'*.MAP',J);
    if J<>1 then
     if J=0 then begin
      if (Line<>DataPath+'AFBS.MAP') and (Line<>DataPath+'PRISONS.MAP') then begin
       Done:=false;
       Amt:=length(Line)+1;
       repeat
        dec(Amt,1);
        if Line[word(Amt)]='\' then begin
         menus[2].value[2]:=copy(Line,Amt+1,length(Line)-Amt);
         Done:=true;
        end;
       until (Amt=1) or Done;
       if not Done then menus[2].value[2]:=Line;
      end
      else begin
       msg[1]:='The map files of PRISONS.MAP and AFBS.MAP are not terrain maps,';
       msg[2]:='and they are used as internal maps by  the game.  Please select';
       msg[3]:='a new set of maps.';
       msg[4]:='';
       ShowPopupMsg(msg,'[ INVALID MAP FILE ]');
      end;
     end
     else begin
      case J of
       2: msg[1]:='There was not enough memory to give a listing of the map files.';
       3: msg[1]:='The Map Files to be used must be in this directory.  None were found!';
       99: msg[1]:='An unexpected internal error occured.  Please inform us!';
      end;
      msg[2]:='';
      ShowPopupMsg(msg,'[ ERROR FINDING MAP FILE ]');
     end;
   end;
   3: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,5,120,3,
  ' Enter the max minutes a player can play in one session => ',Str_to_Int(menus[2].value[3]));
    menus[2].value[3]:=Int_to_Str(Amt);
   end;
   4: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,1,99,2,
  ' Enter the max times per day a player can enter the game => ',Str_to_Int(menus[2].value[4]));
    menus[2].value[4]:=Int_to_Str(Amt);
   end;
   5: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,0,100000,6,
  ' Enter the minutes a player must wait between plays => ',Str_to_Long(menus[2].value[5]));
    menus[2].value[5]:=Int_to_Str(Amt);
   end;
   6: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,0,100000,6,
     ' Enter the total minutes a user may play per day => ',
  Str_to_Long(menus[2].value[6]));
    menus[2].value[6]:=Int_to_Str(Amt);
   end;
   7: begin
    Found:=false;
    while not Found do begin
     Done:=false;
     while not Done do begin
      Buf:=copy(menus[2].value[7],1,5);
      Buf:=EditStringField(20,14,menus[2].fg,1,menus[2].hifg,1,-5,' Enter the beginning chat hour => ',Buf);
      if CheckDirExists(Buf,4) then Done:=true
      else begin
       msg[1]:='Invalid starting Chat Time entered - Press ESC to keep the default!';
       msg[2]:='';
       ShowPopupMsg(msg,'[ INVALID START CHAT TIME ]');
      end;
     end;
     Done:=false;
     while not Done do begin
      TmpStr:=copy(menus[2].value[7],pos('-',menus[2].value[7])+1+1,5);
      TmpStr:=EditStringField(20,14,menus[2].fg,1,menus[2].hifg,1,-5,' Enter the ending chat hour => ',TmpStr);
      if CheckDirExists(TmpStr,4) then Done:=true
      else begin
       msg[1]:='Invalid ending Chat Time entered - Press ESC to keep the default!';
       msg[2]:='';
       ShowPopupMsg(msg,'[ INVALID END CHAT TIME ]');
      end;
     end;
     K:=Str_to_Int(copy(Buf,1,2));
     Idx:=Str_to_Int(copy(Buf,pos(':',Buf)+1,2));
     Num:=Str_to_Int(copy(TmpStr,1,2));
     Code:=Str_to_Int(copy(TmpStr,pos(':',TmpStr)+1,2));
     if K<Num then Found:=true;
     if not Found and ((K=Num) and (Idx<Code)) then Found:=true;
     if not Found then begin
      msg[1]:='The starting Chat Time MUST be less than the ending Chat Time!';
      msg[2]:='';
      ShowPopupMsg(msg,'[ INVALID START CHAT TIME ]');
     end;
    end;
    menus[2].value[7]:=Buf+' - '+TmpStr;
   end;
   8: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,0,10,2,
  ' Enter the min level a player must be to be kidnapped => ',Str_to_Int(menus[2].value[8]));
    menus[2].value[8]:=Int_to_Str(Amt);
   end;
   9: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,1,365,3,
  ' Enter # days before a player is deleted from the game => ',Str_to_Int(menus[2].value[9]));
    menus[2].value[9]:=Int_to_Str(Amt);
   end;
   10: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,1,999,3,
  ' Enter the max times the Oracle can be found in a day => ',Str_to_Int(menus[2].value[10]));
    menus[2].value[10]:=Int_to_Str(Amt);
   end;
   11: begin
    Amt:=EditIntField(9,14,menus[2].fg,1,menus[2].hifg,1,1,10000,7,
     ' Enter the maximum length for the Frontier Log => ',
  Str_to_Long(menus[2].value[11]));
    menus[2].value[11]:=Int_to_Str(Amt);
   end;
   12: begin
    if (menus[2].value[12]='In Progress') or (menus[2].value[12]='Reset Game') then begin
     SaveScreen(4);
     RTTT.FCol:=14;
     RTTT.BCol:=4;
     RTTT.BoxFCol:=15;
     RTTT.BoxBCol:=4;
     RTTT.PFcol:=14;
     RTTT.PBCol:=4;
     Read_YN(10,14,' Do you really want to Reset/Restart the current game? ',2,ConfirmAction);
     if ConfirmAction then menus[2].value[12]:='Reset Game'
     else menus[2].value[12]:='In Progress';
     RestoreScreen(4);
     DisposeScreen(4);
    end;
   end;
   13: begin
    Amt:=EditIntField(7,14,menus[2].fg,1,menus[2].hifg,1,0,12,2,
  ' Enter the min average player level for Hydrite attacks => ',Str_to_Int(menus[2].value[13]));
    menus[2].value[13]:=Int_to_Str(Amt);
   end;
  end;
 until I=0;
 RestoreScreen(3);
 DisposeScreen(3);
end;
{ EditUtilitiesMenu - Edit utilities menu }
procedure EditUtilitiesMenu;
var I:byte;
 Amt:longint;                     { Amount under consideration }
begin
 SaveScreen(3);
 I:=0;
 repeat
  RunMenuLoop(3,I);
  if not SetupAborted and (not ConfirmAction and (I>0)) then begin
   msg[1]:='Once the game has been  initialized, it is usually best to keep';
   msg[2]:='all the game information and player information as is. However,';
   msg[3]:='it is your option to change these configurations.';
   msg[4]:='';
   ShowPopupMsg(msg,'[ Change Advice! ]');
  end;
  case I of
   1: begin
    Amt:=EditIntField(13,14,menus[3].fg,1,menus[3].hifg,1,1,40,2,' Enter the max number of bases a player can own => ',
  Str_to_Int(menus[3].value[1]));
    menus[3].value[1]:=Int_to_Str(Amt);
   end;
   2: begin
    Amt:=EditIntField(6,14,menus[3].fg,1,menus[3].hifg,1,0,100,3,
  ' Enter the number of Game Plays in the gaming room per play => ',Str_to_Int(menus[3].value[2]));
    menus[3].value[2]:=Int_to_Str(Amt);
   end;
   3: begin
    Amt:=EditIntField(9,14,menus[3].fg,1,menus[3].hifg,1,10,255,3,
  ' Enter number of moves in the wastelands until hungry => ',Str_to_Int(menus[3].value[3]));
    menus[3].value[3]:=Int_to_Str(Amt);
   end;
   4: begin
    Amt:=EditIntField(12,14,menus[3].fg,1,menus[3].hifg,1,30,128,3,
     ' Enter the total for starting player statistics => ',
  Str_to_Int(menus[3].value[4]));
    menus[3].value[4]:=Int_to_Str(Amt);
   end;
   5: begin
    Amt:=EditIntField(11,14,menus[3].fg,1,menus[3].hifg,1,1,1000000,7,
     ' Enter the value for players starting crystals => ',
  Str_to_Long(menus[3].value[5]));
    menus[3].value[5]:=Int_to_Str(Amt);
   end;
   6: begin
    for Amt:=1 to 10 do picks[word(Amt)]:='';
    for Amt:=1 to 6 do picks[word(Amt)]:=UpStr(handnames[Amt+7]);
    picks[7]:='NIL';
    PickFromList(32,10,7,picks,menus[3].fg,1,menus[3].hifg,1,menus[3].value[6]);
   end;
   7: begin
    for Amt:=1 to 10 do picks[word(Amt)]:='';
    for Amt:=1 to 6 do picks[word(Amt)]:=UpStr(handnames[word(Amt)]);
    picks[7]:='NIL';
    PickFromList(32,10,7,picks,menus[3].fg,1,menus[3].hifg,1,menus[3].value[7]);
   end;
   8: begin
    for Amt:=1 to 10 do picks[word(Amt)]:='';
    for Amt:=1 to 4 do picks[word(Amt)]:=UpStr(armournames[word(Amt)]);
    picks[5]:='NIL';
    PickFromList(32,10,5,picks,menus[3].fg,1,menus[3].hifg,1,menus[3].value[8]);
   end;
  end;
 until I=0;
 RestoreScreen(3);
 DisposeScreen(3);
end;
{ DrawSetupTitle - Draw setup title }
procedure DrawSetupTitle;
var scr:pointer;                  { Result from ptr }
 vseg:word;                       { Video memory segment }
 Slot:byte;                       { Slot }
 { Check whether the active display is monochrome. }
 function IsMonoDisplay:boolean;
 var Regs:registers;              { Regs }
 begin
  Intr(17,Regs);
  if Regs.ax and 48=48 then IsMonoDisplay:=true
  else IsMonoDisplay:=false;
 end;
begin
 if IsMonoDisplay then vseg:=45056
 else vseg:=47104;
 scr:=ptr(vseg,0);
 move(titlescreen,scr^,4000);
 Delay(500);
 TextBackground(4);
 for Slot:=1 to 3 do begin
  case Slot of
   1: TextColor(8);
   2: TextColor(7);
   3: TextColor(15);
  end;
  GotoXY(1,2);
  writeln('   ‹‹ﬂ  ‹‹ﬂ   ‹‹‹   ‹‹  ‹€‹  ‹  ‹   ‹‹');
  GotoXY(1,3);
  writeln('  €  € €  €  ﬂ‹‹‹  €‹‹€  €   €  €  €  €');
  GotoXY(1,4);
  writeln('  ﬂ‹‹ﬂ ﬂ‹‹ﬂ ﬂ‹‹‹‹ﬂ ﬂ‹‹‹  €‹ﬂ ﬂ‹‹ﬂ‹ €‹‹ﬂ');
  GotoXY(1,5);
  writeln(' ‹                                 €');
  GotoXY(1,6);
  writeln('  ﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂﬂ');
  Delay(150);
 end;
 Delay(500);
end;
{ SetupMainLoop - Setup main loop }
procedure SetupMainLoop;
begin
 DrawSetupTitle;
 SaveScreen(2);
 InitSetupMenus;
 ParseSetupArgs;
 ReadConfigFile;
 RunFirstInstall(1);
 randomize;
 case random(4)+1 of
  1: SlideRestoreScreen(2,Up);
  2: SlideRestoreScreen(2,Down);
  3: SlideRestoreScreen(2,Left);
  4: SlideRestoreScreen(2,Right);
 end;
 SetHelpRequested;
 Delay(300);
end;
begin
 checkbreak:=false;
 OffCursor;
 if UpStr(paramstr(2))='MAKEFILES' then begin
  ClrScr;
  ParseSetupArgs;
  ReadConfigFile;
  TextColor(10);
  writeln('Creating missing files...');
  GenerateMapFiles;
  writeln;
  writeln;
  OnCursor;
  halt;
 end;
 SetupMainLoop;
 if SetupAborted then CheckDiskSpace;
 FlushKeyBuffer;
 repeat
  repeat
   RunMenuLoop(0,MainMenuPick);
   case MainMenuPick of
    1: EditSystemConfig;
    2: EditGameConfig;
    3: EditUtilitiesMenu;
   end;
  until MainMenuPick=0;
  SaveScreen(3);
  RTTT.FCol:=14;
  RTTT.BCol:=1;
  RTTT.BoxFCol:=15;
  RTTT.BoxBCol:=1;
  RTTT.PFcol:=14;
  RTTT.PBCol:=1;
  Read_YN(24,18,' Do you want to exit OOSETUP? ',2,ExitSetupFlag);
  RestoreScreen(3);
  DisposeScreen(3);
 until ExitSetupFlag;
 PromptSaveChanges(ExitSetupFlag);
 if ExitSetupFlag then GenerateMapFiles;
 if SetupAborted or ((paramstr(2)='BATCH') or (paramstr(2)='batch')) then WriteDoorBatch;
 Reset_StartUp_Mode;
end.
