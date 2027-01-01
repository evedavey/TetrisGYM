
; menu variables, maintained by hand
; (layout matches COMBO GYM; add new ones at the end)


set_seed_input: .res 3 ; seed
seedEnabled: .res 1 ; Seed Enabled
linecapWhen: .res 1 ; linecap
linecapHow: .res 1 ; linecap how
linecapLevel: .res 1 ; linecap level
linecapLines: .res 2 ; linecap lines
dasOnlyFlag: .res 1 ; das only
tetrisOnlyFlag: .res 1 ; tetris only
vitsScoreFlag: .res 1 ; vits scoring
crashModifier: .res 1 ; crash
strictFlag: .res 1 ; strict crash
disablePauseFlag: .res 1 ; disable pause
debugFlag: .res 1 ; block tool
goofyFlag: .res 1 ; goofy foot
swapDutyCyclesFlag: .res 1 ; retron audio
qualFlag: .res 1 ; qual
palFlag: .res 1 ; pal mode
keyboardFlag: .res 1 ; keyboard
disableScoreSaving: .res 1 ; no high scores
floorModifier: .res 1 ; floor
crunchLeftModifier: .res 1 ; crunch left
crunchRightModifier: .res 1 ; crunch right
invisibleOptionFlag: .res 1 ; invisible
mirrorHorizFlag: .res 1 ; mirror horiz
mirrorVertFlag: .res 1 ; mirror vert
splitSquareFlag: .res 1 ; split squares
teppozFlag: .res 1 ; teppoz
palpepFlag: .res 1 ; palpep
sxtoklFlag: .res 1 ; sxtokl
scoringModifier: .res 1 ; scoring
modernLinesFlag: .res 1 ; 4 digit lines
hzFlag: .res 1 ; HZ DISPLAY
inputDisplayFlag: .res 1 ; Input Display
darkModifier: .res 1 ; dark mode
disableFlashFlag: .res 1 ; Disable Flash
paceModifier: .res 1 ; Pace *100k
trtFlag: .res 1 ; tetris rate
dasMeterFlag: .res 1 ; das meter
gameTimerFlag: .res 1 ; game timer
secretGradingFlag: .res 1 ; Secret Grading
ghostPieceFlag: .res 1 ; ghost
nextBoxStart: .res 1 ; next piece
paletteModifier: .res 1 ; palette
dasModifier: .res 1 ; delay
arrModifier: .res 1 ; arrrr
entryChargeModifier: .res 1 ; entry charge
noWallChargeFlag: .res 1 ; no wall charge
disableDasFlag: .res 1 ; disable das
no5TapFlag: .res 1 ; no 5 taps
hardDropFlag: .res 1 ; hardDrop
presetModifier: .res 1 ; setup
heightModifier: .res 1 ; height
rowsModifier: .res 1 ; rows
heightOrRows: .res 1 ; height/rows
b_seed_input: .res 2 ; bseed
typeBSeedFlag: .res 1 ; bseed enabled
bTypeLines: .res 1 ; lines
tapLeftModifier: .res 1 ; left
tapRightModifier: .res 1 ; right
tapLeftColumn: .res 1 ; left column
tapRightColumn: .res 1 ; right column
practisePiece: .res 1 ; piece
marathonScoreFlag: .res 1 ; fixed score
marathonLevelModifier: .res 1 ; level up
tapqtyModifier: .res 1 ; height
noLineClearDelayFlag: .res 1 ; no line clear
garbageModifier: .res 1 ; mode
droughtModifier: .res 1 ; modifier
lowStackRowModifier: .res 1 ; height
headStartFlag: .res 1 ; enabled
startScore: .res 1 ; score *100k
startLines: .res 1 ; lines *10
fillType: .res 1 ; fill type
customLevel0: .res 3 ; 0
customLevel1: .res 3 ; 1
customLevel2: .res 3 ; 2
customLevel3: .res 3 ; 3
customLevel4: .res 3 ; 4
customLevel5: .res 3 ; 5
customLevel6: .res 3 ; 6
customLevel7: .res 3 ; 7
customLevel8: .res 3 ; 8
customLevel9: .res 3 ; 9
buggedModifier: .res 1 ; bug offset

; counterpick
picksFlag: .res 1
formatIndex: .res 1


; best of 5 progress (saved, cleared by RESET MATCH SETTINGS)
matchPhase: .res 1
matchDesignation: .res 1 ; 0 home, 1 away
matchDivision: .res 1
matchAwayBan: .res 1     ; 0 none, else format + 1
matchHomeBan: .res 1
matchGames: .res 1
matchHomeWins: .res 1
matchAwayWins: .res 1
matchReplay: .res 1      ; 0 none, else format + 1
matchHistory: .res 5     ; format, winner in high nybble
matchLastSeed: .res 3    ; seed of the last game started
matchVarsEnd:
