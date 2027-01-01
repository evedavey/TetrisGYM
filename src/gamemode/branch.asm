; 2nd and 3rd instances of playAndEndingHighScore_jmp used to be demo and startDemo respectively
branchOnGameMode:
        branchTo gameMode, \
            gameMode_bootScreen, \
            gameMode_waitScreen, \
            gameMode_gameTypeMenu, \
            gameMode_levelMenu, \
            gameMode_playAndEndingHighScore_jmp, \
            gameMode_practice, \
            gameMode_match, \
            gameMode_speedTest, \
            gameMode_waitScreen

.enum
GAMEMODE_BOOTSCREEN
GAMEMODE_WAITSCREEN
GAMEMODE_GAMETYPEMENU
GAMEMODE_LEVELMENU
GAMEMODE_PLAY
GAMEMODE_PRACTICE
GAMEMODE_MATCH
GAMEMODE_SPEEDTEST
GAMEMODE_CALIBRATE
.endenum



.include "bootscreen.asm"
gameMode_waitScreen:
        rts
.include "../menu/menu.asm"
.include "levelmenu.asm"

gameMode_playAndEndingHighScore_jmp:
        jmp branchOnGameModeState

.include "speedtest.asm"
.include "practicescreen.asm"
