MENU_VARS_HI = >menuVars
SUBMENU_CUSTOMPALETTE = $FE ; not used by this menu
MENU_VARS_PAGE = menuVars & $FF00

GAME_ACTIVE = $FF

NORAM = $00

MENU_TITLE_PPU = $2106
MENU_STRIPE_WIDTH = 20
MENU_ROWS = 17

CURSOR_SLEEP_1 = 33
CURSOR_SLEEP_2 = 44

; custom routines
.enum
RESET_DEFAULTS
CLEAR_SCOREBOARD
LOAD_VANILLA
LOAD_PRIDE
LOAD_WHITE
LOAD_BUGGED
.endenum

digitPtr = pointerAddr
stringSetPtr = pointerAddrB

udPointer = mathRAM
udAdjust = mathRAM + 2
udMin = mathRAM + 3
udMax = mathRAM + 4
; needs to be the same shape ud* above
lrPointer = mathRAM + 5
lrAdjust = mathRAM + 7
lrMin = mathRAM + 8
lrMax = mathRAM + 9
MENU_PTR_DISTANCE = lrPointer-udPointer

activeItem = mathRAM + 10
unpackedItemType = mathRAM + 11
unpackedItemValue = mathRAM + 12
pageItemCount = mathRAM + 13
originalPage = mathRAM + 14
nybbleTemp = mathRAM + 15
actualPage = mathRAM + 16


menuDataStart:
.include "menudata.asm"
.out .sprintf("Menu data: %d", *-menuDataStart)

; table of first items instead
; + table of item counts

VALUE_MASK = %00011111
TYPE_MASK = %11100000

; tttnnnnn
TYPE_CUSTOM = %00000000  ; n = custom routine
TYPE_NUMBER = %00100000  ; n = limit
TYPE_CHOICES = %01000000 ; n = wordlist index
TYPE_FF_OFF = %01100000  ; n = limit

TYPE_UNUSED = %10000000
TYPE_GAMEMODE = %10100000 ; n = mode
TYPE_DIGIT = %11000000
TYPE_SUBMENU = %11100000 ; n = menu index


BCD_MASK = $10
TYPE_BCD = TYPE_DIGIT | BCD_MASK
TYPE_HEX = TYPE_DIGIT
DIGIT_VALUE_MASK = $F

sleepToggle = tetriminoY

menuCode:
applyGoofy:
    ; x/y = lo/hi byte of buttons
    stx tmp1
    sty tmp2
    ldy #$0
    lda (tmp1),y
    asl
    and #$AA
    sta tmp3
    lda (tmp1),y
    and #$AA
    lsr
    ora tmp3
    sta (tmp1),y
@ret:
    rts

.include "../gamemode/counterpick.asm"
