BOX_q = 56
BOX_w = 57
BOX_e = 58
BOX_z = 61
BOX_x = 62
BOX_c = 63
BOX_a = 59
BOX_d = 60
BOX_bang = 82
; Mul T Party: home screen and best-of-5 match flow
.macro putText row, col, label
        lda #<label
        sta tmp1
        lda #>label
        sta tmp2
        ldy #>($2000+row*32+col)
        ldx #<($2000+row*32+col)
        jsr drawText
.endmacro

; scratch bytes left over from the old menu engine
homeRow = activeRow
focus = activeColumn    ; setup: row. match: 0 SEED, 1-6 digit, 7 format
winnerSel = menuStackPtr
homeMessage = vramRow
birdIndex = originalY
birdTimer = menuStack ; frames left of the READY hop
PHASE_SETUP = 0
PHASE_PICK = 1
PHASE_RESULT = 2
PHASE_OVER = 3

drawText:
        sty PPUADDR
        stx PPUADDR
        ldy #0
@next:  lda (tmp1),y
        cmp #$FE
        beq @done
        sta PPUDATA
        iny
        bne @next
@done:  rts

screenStart: ; x = nametable
        stx generalCounter
        jsr hideSpritesAndBackground
        ldx generalCounter
        jmp copyRleNametableToPpu

screenShow:
.if INES_MAPPER <> 0
        lda #CHRBankSet0
        jsr changeCHRBanks
.endif
        jsr resetScroll
        lda #NMIEnable
        sta currentPpuCtrl
        lda #RENDER_LEVEL_MENU
        sta renderMode
        jsr showSpriteAndBackground
        jmp updateAudioWaitForNmiAndResetOamStaging

pressed: ; a = buttons, z clear if newly pressed
        and newlyPressedButtons_player1
        rts

sfxMove:
        lda #$01
        sta soundEffectSlot1Init
        rts
sfxSelect:
        lda #$02
        sta soundEffectSlot1Init
        rts
sfxError:
        lda #$09
        sta soundEffectSlot1Init
        rts

; a = tile, x = attributes, at spriteXOffset/spriteYOffset, moves right 8
spr:    ldy oamStagingLength
        sta oamStaging+1,y
        txa
        sta oamStaging+2,y
        lda spriteYOffset
        sta oamStaging,y
        lda spriteXOffset
        sta oamStaging+3,y
        clc
        adc #8
        sta spriteXOffset
        iny
        iny
        iny
        iny
        sty oamStagingLength
        rts

; the blinking start pointer, two tiles
pill:   lda frameCounter
        and #$20
        lsr
        clc
        adc #$96 ; $96/$97 then $A6/$A7
        sta generalCounter3
        ldx #0
        jsr spr
        inc generalCounter3
        lda generalCounter3
        ldx #0
        jmp spr

; a = string number, 6 wide, attributes 1 (white)
sprString:
        sta generalCounter
        asl
        clc
        adc generalCounter
        asl
        sta generalCounter
        lda #6
        sta generalCounter2
@next:  ldx generalCounter
        lda spriteStrings,x
        cmp #$FF
        bne @show
        lda spriteXOffset
        clc
        adc #8
        sta spriteXOffset
        bne @skip
@show:  ldx #1
        jsr spr
@skip:  inc generalCounter
        dec generalCounter2
        bne @next
        rts

; a = string, x = sprite x, y = sprite y
sprStringAt:
        stx spriteXOffset
        sty spriteYOffset
        jmp sprString

; blinking < > pointing outwards. a = left x, x = right x, y = y
arrows:
        sta spriteXOffset
        stx generalCounter3
        sty spriteYOffset
        lda frameCounter
        and #$20
        beq @in
        dec spriteXOffset
        inc generalCounter3
@in:    lda #$27
        ldx #$40
        jsr spr
        lda generalCounter3
        sta spriteXOffset
        lda #$27
        ldx #0
        jmp spr

gameMode_gameTypeMenu:
        lda #0
        sta seedEnabled
        sta linecapWhen
        sta sxtoklFlag
        sta homeMessage
        jsr makeNotReady
        stagePatchThenWaitForNmi titlePalette
        ldx #RLE_NT_GAME_MENU
        jsr screenStart
        putText 10,6,txt0
        putText 11,6,txt1
        putText 12,6,txt2
        putText 13,6,txt3
        putText 15,6,txt4
        putText 17,6,txtUndo
        jsr screenShow
homeLoop:
        lda homeRow
        cmp #6
        bcc @rowOk
        lda #0
        sta homeRow
@rowOk:
        ldx homeRow
        lda homeRowY,x
        sta spriteYOffset
        cpx #2
        bcc @pill
        cpx #4
        bcs @pill
        ldy spriteYOffset
        lda #23
        ldx #33
        jsr arrows
        jmp @values
@pill:  lda #24
        sta spriteXOffset
        jsr pill
@values:
        lda picksFlag
        ldx #160
        ldy #95
        jsr sprStringAt
        lda goofyFlag
        clc
        adc #2
        ldx #160
        ldy #103
        jsr sprStringAt
        jsr updateAudioWaitForNmiAndResetOamStaging

        lda #BUTTON_DOWN
        jsr menuThrottle
        beq @notDown
        inc homeRow
        lda #0
        sta homeMessage
        jsr sfxMove
        lda homeRow
        cmp #6
        bcc @notDown
        lda #0
        sta homeRow
@notDown:
        lda #BUTTON_UP
        jsr menuThrottle
        beq @notUp
        lda #0
        sta homeMessage
        jsr sfxMove
        dec homeRow
        bpl @notUp
        lda #5
        sta homeRow
@notUp:
        ldx homeRow
        lda #BUTTON_LEFT+BUTTON_RIGHT
        jsr pressed
        beq @notSide
        cpx #2
        bne @notPicks
        lda picksFlag
        eor #1
        sta picksFlag
        jsr sfxMove
        jsr copyVarsToSram
        jmp homeLoop
@notPicks:
        cpx #3
        bne @notSide
        lda goofyFlag
        eor #1
        sta goofyFlag
        ; swap what is already held so nothing counts as a new press
        ldx #<menuThrottleTmp
        ldy #>menuThrottleTmp
        jsr applyGoofy
        ldx #<heldButtons_player1
        ldy #>heldButtons_player1
        jsr applyGoofy
        jsr sfxMove
        jsr copyVarsToSram
        jmp homeLoop
@notSide:
        lda #BUTTON_START
        jsr pressed
        bne @start
        jmp homeLoop
@start: lda homeRow
        bne @notPractice
        jsr sfxSelect
        lda #GAMEMODE_PRACTICE
        sta gameMode
        rts
@notPractice:
        cmp #1
        bne @notMatch
        jsr sfxSelect
        lda #0
        sta focus
        sta winnerSel
        sta heartsAndReady
        lda #GAMEMODE_MATCH
        sta gameMode
        rts
@notMatch:
        cmp #4
        beq @wantReset
        cmp #5
        bne @done
        ; undo, with the same press-twice confirm
        jsr canUndo
        bcs @canUndo
        jsr sfxError
        jmp homeLoop
@canUndo:
        lda homeMessage
        cmp #1
        beq @undo
        lda #1
        sta homeMessage
        jsr sfxMove
        jmp homeLoop
@undo:  jsr undoResult
        lda #3
        sta homeMessage
        jsr sfxSelect
        jmp homeLoop
@wantReset:
        lda homeMessage
        cmp #1
        beq @reset
        lda #1
        sta homeMessage
        jsr sfxMove
        jmp homeLoop
@reset: jsr resetMatch
        lda #2
        sta homeMessage
        jsr sfxSelect
@done:  jmp homeLoop

; carry set if there is a recorded result (or a replay call) to take back
canUndo:
        lda matchPhase
        cmp #PHASE_PICK
        beq @decided
        cmp #PHASE_OVER
        bne @no
@decided:
        lda matchGames
        ora matchReplay
        beq @no
        sec
        rts
@no:    clc
        rts

; reopen the results screen for the last game
undoResult:
        ldx matchReplay
        beq @result
        dex
        stx formatIndex
        lda #0
        sta matchReplay
        beq @reopen
@result:
        dec matchGames
        ldx matchGames
        lda matchHistory,x
        pha
        and #$0F
        sta formatIndex
        lda #0
        sta matchHistory,x
        pla
        lsr
        lsr
        lsr
        lsr
        tax
        dec matchHomeWins,x
@reopen:
        lda #PHASE_RESULT
        sta matchPhase
        ldx #2
@seed:  lda matchLastSeed,x
        sta set_seed_input,x
        dex
        bpl @seed
        jmp copyVarsToSram

resetMatch:
        ldx #matchVarsEnd-matchPhase-1
        lda #0
@clear: sta matchPhase,x
        dex
        bpl @clear
        sta formatIndex
        sta set_seed_input
        sta set_seed_input+1
        sta set_seed_input+2
        jmp copyVarsToSram

gameMode_match:
        lda #0
        sta seedEnabled
        lda matchPhase
        bne @notSetup
        jmp setupScreen
@notSetup:
        cmp #PHASE_PICK
        bne @notPick
        jmp pickScreen
@notPick:
        cmp #PHASE_RESULT
        bne @over
        jmp resultScreen
@over:  jmp overScreen

goHome:
        jsr sfxSelect
        lda #GAMEMODE_GAMETYPEMENU
        sta gameMode
        rts

; ---------------- setup
setupScreen:
        stagePatchThenWaitForNmi setupPalette
        ldx #RLE_NT_BLANK
        jsr screenStart
        putText 3,13,txt5
        putText 6,7,txt6
        putText 10,6,txt7
        putText 13,6,txt8
        putText 15,6,txt9
        putText 20,9,txt10
        jsr screenShow
        lda #0
        sta focus
setupLoop:
        ldx focus
        lda setupRowY,x
        sta spriteYOffset
        lda #28
        sta spriteXOffset
        lda #$27
        ldx #0
        jsr spr
        lda matchDesignation
        clc
        adc #4
        ldx #160
        ldy #79
        jsr sprStringAt
        lda matchAwayBan
        jsr banString
        ldx #160
        ldy #103
        jsr sprStringAt
        lda matchHomeBan
        jsr banString
        ldx #160
        ldy #119
        jsr sprStringAt
        jsr updateAudioWaitForNmiAndResetOamStaging
        lda #BUTTON_B
        jsr pressed
        beq @notBack
        jmp goHome
@notBack:
        lda #BUTTON_DOWN
        jsr menuThrottle
        beq @notDown
        lda focus
        cmp #2
        bcs @notDown
        inc focus
        jsr sfxMove
@notDown:
        lda #BUTTON_UP
        jsr menuThrottle
        beq @notUp
        lda focus
        beq @notUp
        dec focus
        jsr sfxMove
@notUp:
        lda #BUTTON_RIGHT
        jsr menuThrottle
        beq @notRight
        ldx focus
        bne @banUp
        lda #1
        sta matchDesignation
        jsr sfxMove
        jmp @changed
@banUp: lda matchAwayBan-1,x
@again: cmp #5
        bcs @notRight
        clc
        adc #1
        sta generalCounter
        jsr otherBan
        cmp generalCounter
        bne @takeUp
        lda generalCounter
        bne @again
@takeUp:
        lda generalCounter
        sta matchAwayBan-1,x
        jsr sfxMove
        jmp @changed
@notRight:
        lda #BUTTON_LEFT
        jsr menuThrottle
        beq @notLeft
        ldx focus
        bne @banDown
        lda #0
        sta matchDesignation
        jsr sfxMove
        jmp @changed
@banDown:
        lda matchAwayBan-1,x
@more:  cmp #2
        bcc @notLeft
        sec
        sbc #1
        sta generalCounter
        jsr otherBan
        cmp generalCounter
        bne @takeDown
        lda generalCounter
        bne @more
@takeDown:
        lda generalCounter
        sta matchAwayBan-1,x
        jsr sfxMove
@changed:
        jsr copyVarsToSram
        jmp setupLoop
@notLeft:
        lda #BUTTON_START
        jsr pressed
        bne @start
        jmp setupLoop
@start: lda matchAwayBan
        beq @no
        lda matchHomeBan
        beq @no
        lda picksFlag
        sta matchDivision
        lda #PHASE_PICK
        sta matchPhase
        jsr firstAvailable
        lda #0
        sta focus
        jsr sfxSelect
        jsr copyVarsToSram
        jmp pickScreen
@no:    jsr sfxError
        jmp setupLoop

otherBan: ; x = 1 (away) or 2 (home) -> a = the other side's ban
        cpx #1
        beq @home
        lda matchAwayBan
        rts
@home:  lda matchHomeBan
        rts

banString: ; a = 0 none, 1-5 format -> string number
        tay
        bne @named
        lda #7
        rts
@named: clc
        adc #7
        ldy picksFlag
        beq @gold
        adc #5
@gold:  rts

; ---------------- rules
picker: ; 0 home, 1 away
        ldx matchGames
        beq @first
        lda matchHistory-1,x
        lsr
        lsr
        lsr
        lsr
        eor #1
        rts
@first: lda #0
        rts

; formatIndex -> a: 0 free, 2 banned, 3 already won, 4 just played, 5 replay
availability:
        lda matchReplay
        beq @normal
        sec
        sbc #1
        cmp formatIndex
        beq @free
        lda #5
        rts
@normal:
        lda matchGames
        cmp #2
        bcs @unbanned
        lda formatIndex
        clc
        adc #1
        cmp matchAwayBan
        beq @banned
        cmp matchHomeBan
        beq @banned
@unbanned:
        jsr picker
        asl
        asl
        asl
        asl
        ora formatIndex
        ldx matchGames
        beq @free
@won:   cmp matchHistory-1,x
        beq @isWon
        dex
        bne @won
        ldx matchGames
        lda matchHistory-1,x
        and #$0F
        cmp formatIndex
        beq @last
@free:  lda #0
        rts
@banned:
        lda #2
        rts
@isWon: lda #3
        rts
@last:  lda #4
        rts

firstAvailable:
        lda matchReplay
        beq @search
        sec
        sbc #1
        sta formatIndex
        rts
@search:
        lda #0
        sta formatIndex
@try:   jsr availability
        cmp #0
        beq @done
        inc formatIndex
        lda formatIndex
        cmp #5
        bcc @try
        lda #0
        sta formatIndex
@done:  rts

preset: ; -> x = table index for formatIndex in this match's division
        lda formatIndex
        ldx matchDivision
        beq @gold
        clc
        adc #5
@gold:  tax
        rts

drawGameNumber: ; after "GAME "
        lda matchGames
        clc
        adc #1
        sta PPUDATA
        rts

; ---------------- pick
pickScreen:
        stagePatchThenWaitForNmi matchPalette
        ldx #RLE_NT_FORMAT_MENU
        jsr screenStart
        ; game number box
        putText 2,2,txt11
        putText 3,2,txt12
        putText 4,2,txt13
        lda #$20
        sta PPUADDR
        lda #$68
        sta PPUADDR
        jsr drawGameNumber
        putText 3,22,txt14
        putText 4,22,txt15
        lda #$20
        sta PPUADDR
        lda #$7B
        sta PPUADDR
        lda matchHomeWins
        sta PPUDATA
        lda #$20
        sta PPUADDR
        lda #$9B
        sta PPUADDR
        lda matchAwayWins
        sta PPUDATA
        jsr picker
        cmp matchDesignation
        bne @theirs
        cmp #0
        bne @yourAway
        putText 6,8,txt16
        jmp @picked
@yourAway:
        putText 6,8,txt17
        jmp @picked
@theirs:
        cmp #0
        bne @theirAway
        putText 6,7,txt18
        jmp @picked
@theirAway:
        putText 6,7,txt19
@picked:
        putText 8,6,txt20
        putText 10,8,txt21
        putText 11,8,txt22
        putText 12,8,txt22
        putText 13,8,txt23
        jsr showHighScores
        jsr screenShow
        lda #0
        sta birdTimer
pickLoop:
        ; seed digits, red with USED under them if already played
        jsr seedAttribute
        stx generalCounter4
        cpx #3
        bne @fresh
        lda #112
        sta spriteXOffset
        lda #72
        sta spriteYOffset
        ldy #0
@used:  sty generalCounter5
        lda usedText,y
        ldx #3
        jsr spr
        ldy generalCounter5
        iny
        cpy #4
        bne @used
@fresh:
        lda #160
        sta spriteXOffset
        lda #63
        sta spriteYOffset
        ldy #0
@digit: sty generalCounter5
        tya
        lsr
        tax
        lda set_seed_input,x
        bcs @low
        lsr
        lsr
        lsr
        lsr
@low:   and #$0F
        ldx generalCounter4
        jsr spr
        ldy generalCounter5
        iny
        cpy #6
        bne @digit
        lda focus
        bne @notLabel
        lda #36
        sta spriteXOffset
        lda #$27
        ldx #0
        jsr spr
        jmp @pointed
@notLabel:
        cmp #7
        beq @onFormat
        asl
        asl
        asl
        clc
        adc #152
        sta spriteXOffset
        sta generalCounter3
        lda #54
        sta spriteYOffset
        lda #$6B
        ldx #$80
        jsr spr
        lda generalCounter3
        sta spriteXOffset
        lda #72
        sta spriteYOffset
        lda #$6B
        ldx #0
        jsr spr
        jmp @pointed
@onFormat:
        lda matchReplay
        beq @formatArrows
        lda #46
        sta spriteXOffset
        lda #91
        sta spriteYOffset
        jsr pill
        jmp @pointed
@formatArrows:
        lda #50
        ldx #198
        ldy #91
        jsr arrows
@pointed:
        lda heartsAndReady
        and #$80
        beq @notReady
        lda #108
        sta spriteXOffset
        lda #123
        sta spriteYOffset
        ldy #0
@ready: sty generalCounter5
        lda readyText,y
        ldx #2
        jsr spr
        ldy generalCounter5
        iny
        cpy #5
        bne @ready
@notReady:
        ; the bird is always there, and hops for half a second after READY
        lda birdTimer
        lsr
        lsr
        tax
        lda birdTimer
        beq @sitting
        dec birdTimer
@sitting:
        lda #90
        sec
        sbc hopHeight,x
        tay
        ldx #206
        lda #0
        sta generalCounter2
        jsr drawBird
        jsr updateAudioWaitForNmiAndResetOamStaging

        lda #BUTTON_SELECT
        jsr pressed
        beq @notSelect
        lda focus
        cmp #7
        beq @toggle
        jsr randomSeed
        jmp pickLoop
@toggle:
        lda heartsAndReady
        eor #$80
        sta heartsAndReady
        and #$80
        beq @noHop
        lda #31
        sta birdTimer
@noHop: jsr sfxMove
        jmp pickLoop
@notSelect:
        lda #BUTTON_B
        jsr pressed
        beq @notBack
        lda focus
        beq @leave
        cmp #7
        beq @leave
        lda #0
        sta focus
        jsr sfxSelect
        jmp pickLoop
@leave: lda #0
        sta heartsAndReady
        lda matchGames
        ora matchReplay
        beq @toSetup
        jmp goHome
@toSetup:
        lda #PHASE_SETUP
        sta matchPhase
        jsr sfxSelect
        jsr copyVarsToSram
        jmp setupScreen
@notBack:
        lda #BUTTON_START
        jsr pressed
        beq @notStart
        lda focus
        cmp #7
        beq @play
        lda #7
        sta focus
        jsr sfxSelect
        jmp pickLoop
@play:  jsr availability
        cmp #0
        bne @no
        lda set_seed_input
        beq :+
        jmp startMatchGame
:
        lda set_seed_input+1
        and #$FE
        beq :+
        jmp startMatchGame
:
@no:    jsr sfxError
        jmp pickLoop
@notStart:
        lda focus
        beq @onSeed
        cmp #7
        beq @format
        jmp @digits
@onSeed:
        lda #BUTTON_UP+BUTTON_DOWN
        jsr pressed
        beq @seedSide
        lda #7
        sta focus
        jsr sfxMove
        jmp pickLoop
@seedSide:
        lda #BUTTON_RIGHT
        jsr pressed
        beq @seedLeft
        lda #1
        sta focus
        jsr sfxMove
@seedLeft:
        lda #BUTTON_LEFT
        jsr pressed
        beq @again
        lda #6
        sta focus
        jsr sfxMove
@again: jmp pickLoop
@format:
        lda #BUTTON_UP+BUTTON_DOWN
        jsr pressed
        beq @formatSide
        lda #0
        sta focus
        jsr sfxMove
        jmp pickLoop
@formatSide:
        lda matchReplay
        bne @again
        lda #BUTTON_RIGHT
        jsr menuThrottle
        beq @formatLeft
        inc formatIndex
        jsr sfxMove
        lda formatIndex
        cmp #5
        bcc @formatLeft
        lda #0
        sta formatIndex
@formatLeft:
        lda #BUTTON_LEFT
        jsr menuThrottle
        beq @again
        jsr sfxMove
        dec formatIndex
        bpl @again
        lda #4
        sta formatIndex
        jmp pickLoop
@digits:
        lda #BUTTON_LEFT
        jsr menuThrottle
        beq @notLeft
        dec focus
        jsr sfxMove
@notLeft:
        lda #BUTTON_RIGHT
        jsr menuThrottle
        beq @notRight
        lda focus
        cmp #6
        bcs @notRight
        inc focus
        jsr sfxMove
@notRight:
        lda focus
        beq @again
        lda #BUTTON_UP
        jsr menuThrottle
        beq @notUp
        lda #1
        jsr changeDigit
@notUp: lda #BUTTON_DOWN
        jsr menuThrottle
        bne :+
        jmp @again
:
        lda #$0F
        jsr changeDigit
        jmp pickLoop

changeDigit: ; a = amount to add to the digit under the cursor
        sta generalCounter
        ldx focus
        dex
        txa
        lsr
        tax
        lda set_seed_input,x
        bcs @low
        lda generalCounter
        asl
        asl
        asl
        asl
        clc
        adc set_seed_input,x
        sta set_seed_input,x
        jmp sfxMove
@low:   clc
        adc generalCounter
        and #$0F
        sta generalCounter
        lda set_seed_input,x
        and #$F0
        ora generalCounter
        sta set_seed_input,x
        jmp sfxMove

seedAttribute: ; x = 3 (red) if this seed was just played, else 1
        ldx #2
@same:  lda set_seed_input,x
        cmp matchLastSeed,x
        bne @no
        dex
        bpl @same
        lda set_seed_input
        ora set_seed_input+1
        beq @no
        ldx #3
        rts
@no:    ldx #1
        rts

randomSeed:
        ldx #b_seed
        jsr generateNextPseudorandomNumber
        lda b_seed+1
        adc frameCounter
        sta set_seed_input+2
        lda rng_seed
        sbc frameCounter+1
        sta set_seed_input
        lda rng_seed+1
        adc b_seed
        sta set_seed_input+1
        lda set_seed_input
        bne @ok
        lda #$88
        sta set_seed_input
@ok:    jmp sfxMove

startMatchGame:
        lda #0 ; nothing saved on the cart may alter the sequence
        sta palpepFlag
        sta splitSquareFlag
        sta noLineClearDelayFlag
        ; the result screen is saved as the next step, so a reset or
        ; power cut mid game comes back there (choose REPLAY)
        lda #PHASE_RESULT
        sta matchPhase
        lda #0
        sta winnerSel
        sta heartsAndReady
        sta killX2Flag
        sta floorModifier
        sta transitionActive
        sta headStartFlag
        sta fillType
        sta linecapHow ; killscreen x2
        sta gameModeState
        ldx #2
@remember:
        lda set_seed_input,x
        sta matchLastSeed,x
        dex
        bpl @remember
        jsr copyVarsToSram
        jsr preset
        lda #1
        sta linecapWhen ; level
        sta seedEnabled
        lda presetCap,x
        sta linecapLevel
        lda presetSxtokl,x
        sta sxtoklFlag
        lda presetLevel,x
        sta startLevel
        sta levelNumber
        lda #MODE_TETRIS
        sta practiseType
        jsr checkIfSeeded
        jsr sfxSelect
        lda #RENDER_IDLE
        sta renderMode
        lda #GAMEMODE_PLAY
        sta gameMode
        rts

; top left box during a match game, drawn with rendering off
matchGameBox:
        jsr preset
        txa
        clc
        adc #8
        sta generalCounter4
        jsr stringPointer
        lda #$20
        sta PPUADDR
        lda #$83
        sta PPUADDR
        ldy #0
        lda (tmp1),y
        iny
        cmp #$FF
        bne @fromStart
        cmp (tmp1),y
        beq @shift ; four characters: centre them
@fromStart:
        dey
@shift: ldx #6
@next:  cpy #6
        bcc @char
        lda #$FF
        bne @put
@char:  lda (tmp1),y
@put:   sta PPUDATA
        iny
        dex
        bne @next
        rts

; x = left, y = top, generalCounter2 = how far the head droops
; a (drawBirdFacing) = $40 to mirror
drawBird:
        lda #0
drawBirdFacing:
        sta generalCounter5
        stx generalCounter3
        sty generalCounter4
        ldx #0
@tile:  lda birdTiles,x ; column * 8
        pha
        lda generalCounter5
        beq @facing
        pla
        eor #$18 ; 0,8,16,24 -> 24,16,8,0
        pha
@facing:
        pla
        clc
        adc generalCounter3
        sta spriteXOffset
        lda birdTiles+1,x ; row * 8
        cmp #8
        bne @body
        clc ; the head's lower half sags half as far
        pha
        lda generalCounter2
        lsr
        sta generalCounter
        pla
        adc generalCounter
        bne @height
@body:  cmp #0
        bne @height
        lda generalCounter2
@height:
        clc
        adc generalCounter4
        sta spriteYOffset
        lda generalCounter5
        ora #$01 ; white and brown palette
        pha
        lda birdTiles+2,x
        sta generalCounter
        pla
        stx birdIndex
        tax
        lda generalCounter
        jsr spr
        ldx birdIndex
        inx
        inx
        inx
        cpx #birdTilesEnd-birdTiles
        bne @tile
        rts

; ---------------- result
resultScreen:
        stagePatchThenWaitForNmi matchPalette
        ldx #RLE_NT_FORMAT_MENU
        jsr screenStart
        putText 3,12,txt24
        putText 5,9,txtGame
        jsr drawGameNumber
        lda #$FF
        sta PPUDATA
        lda #$24
        sta PPUDATA
        jsr preset
        txa
        clc
        adc #8
        sta generalCounter4
        jsr stringPointer
        ldy #>($2000+5*32+17)
        ldx #<($2000+5*32+17)
        jsr drawSix
        lda #$E0 ; score on row 7
        ldx #$20
        jsr drawScore
        putText 9,13,txtWinner
        putText 10,8,txt21
        putText 11,8,txt22
        putText 12,8,txt23
        putText 14,8,txt27
        jsr showHighScores
        jsr screenShow
resultLoop:
        lda winnerSel
        clc
        adc #18 ; CHOOSE, HOME, AWAY, REPLAY
        ldx #104
        ldy #87
        jsr sprStringAt
        lda #50
        ldx #198
        ldy #87
        jsr arrows
        jsr updateAudioWaitForNmiAndResetOamStaging
        lda #BUTTON_B
        jsr pressed
        beq @notBack
        jmp goHome
@notBack:
        lda #BUTTON_RIGHT
        jsr menuThrottle
        beq @notRight
        lda winnerSel
        cmp #3
        bcs @notRight
        inc winnerSel
        jsr sfxMove
@notRight:
        lda #BUTTON_LEFT
        jsr menuThrottle
        beq @notLeft
        lda winnerSel
        cmp #2
        bcc @first
        dec winnerSel
        jsr sfxMove
        jmp resultLoop
@first: lda #1
        sta winnerSel
        jsr sfxMove
@notLeft:
        lda #BUTTON_START
        jsr pressed
        beq resultLoop
        lda winnerSel
        bne @confirm
        jsr sfxError
        jmp resultLoop
@confirm:
        cmp #3
        bne @winner
        ldx formatIndex
        inx
        stx matchReplay
        lda #PHASE_PICK
        sta matchPhase
        bne @save
@winner:
        sec
        sbc #1
        tay ; 0 home, 1 away
        ldx matchHomeWins,y
        inx
        txa
        sta matchHomeWins,y
        cmp #3
        lda #PHASE_PICK
        bcc @going
        lda #PHASE_OVER
@going: sta matchPhase
        tya
        asl
        asl
        asl
        asl
        ora formatIndex
        ldx matchGames
        sta matchHistory,x
        inc matchGames
        lda #0
        sta matchReplay
        jsr firstAvailable
@save:  lda #0 ; the seed stays loaded, shown as used
        sta focus
        jsr sfxSelect
        jsr copyVarsToSram
        jmp gameMode_match

stringPointer: ; generalCounter4 = string number -> tmp1/2
        lda generalCounter4
        asl
        clc
        adc generalCounter4
        asl
        clc
        adc #<spriteStrings
        sta tmp1
        lda #>spriteStrings
        adc #0
        sta tmp2
        rts

drawSix: ; y/x = ppu address, tmp1 = 6 tiles
        sty PPUADDR
        stx PPUADDR
        ldy #0
@next:  lda (tmp1),y
        sta PPUDATA
        iny
        cpy #6
        bne @next
        rts

drawScore: ; a = low, x = high byte of the row. "HOME n - n AWAY"
        sta generalCounter3
        stx generalCounter2
        lda #<txt28
        sta tmp1
        lda #>txt28
        sta tmp2
        lda generalCounter3
        clc
        adc #8
        tax
        ldy generalCounter2
        jsr drawText
        lda #13
        ldx matchHomeWins
        jsr @digit
        lda #17
        ldx matchAwayWins
@digit: clc
        adc generalCounter3
        ldy generalCounter2
        sty PPUADDR
        sta PPUADDR
        stx PPUDATA
        rts

; ---------------- match over
overScreen:
        stagePatchThenWaitForNmi setupPalette
        ldx #RLE_NT_BLANK
        jsr screenStart
        putText 3,11,txt29
        lda matchHomeWins
        cmp #3
        bne @awayWon
        putText 6,11,txt30
        lda #0
        beq @who
@awayWon:
        putText 6,11,txt31
        lda #1
@who:   cmp matchDesignation
        bne @lost
        putText 8,12,txt32
        jmp @said
@lost:
        putText 8,15,txt33
@said:
        lda #$80 ; score on row 12
        ldx #$21
        jsr drawScore
        putText 24,6,txt34
        ; one line per game: number, format, winner
        lda #0
        sta generalCounter5
        lda #$CA
        sta generalCounter3 ; row 14, col 10
        lda #$21
        sta generalCounter2
@game:  lda generalCounter2
        sta PPUADDR
        lda generalCounter3
        sta PPUADDR
        ldx generalCounter5
        inx
        stx PPUDATA
        lda #$FF
        sta PPUDATA
        dex
        lda matchHistory,x
        and #$0F
        ldy matchDivision
        beq @gold
        clc
        adc #5
@gold:  clc
        adc #8
        sta generalCounter4
        jsr stringPointer
        ldy #0
@name:  lda (tmp1),y
        sta PPUDATA
        iny
        cpy #6
        bne @name
        lda #$FF
        sta PPUDATA
        ldx generalCounter5
        lda matchHistory,x
        lsr
        lsr
        lsr
        lsr
        clc
        adc #4
        sta generalCounter4
        jsr stringPointer
        ldy #0
@win:   lda (tmp1),y
        sta PPUDATA
        iny
        cpy #6
        bne @win
        lda generalCounter3
        clc
        adc #$40
        sta generalCounter3
        lda generalCounter2
        adc #0
        sta generalCounter2
        inc generalCounter5
        lda generalCounter5
        cmp matchGames
        bne @game
        jsr screenShow
overLoop:
        lda matchHomeWins ; designation 0 = home, 1 = away
        cmp #3
        lda #0
        bcs @homeWon
        lda #1
@homeWon:
        cmp matchDesignation
        bne @slump
        lda frameCounter ; dance: bounce and turn about
        lsr
        lsr
        and #$07
        tax
        lda frameCounter
        and #$40
        sta generalCounter5
        lda #192
        sec
        sbc hopHeight,x
        tay
        lda #0
        beq @show
@slump: lda #0 ; head down, slow sigh
        sta generalCounter5
        ldy #4
        lda frameCounter
        and #$40
        beq @sigh
        iny
@sigh:  tya
        ldy #192
@show:  sta generalCounter2
        lda generalCounter5
        ldx #204
        jsr drawBirdFacing
        jsr updateAudioWaitForNmiAndResetOamStaging
        lda #BUTTON_START+BUTTON_B
        jsr pressed
        beq overLoop
        jmp goHome

; ---------------- called from the level menu NMI on these screens
renderCounterpick:
        lda gameMode
        cmp #GAMEMODE_GAMETYPEMENU
        bne @notHome
        lda #$22 ; row 19
        sta PPUADDR
        lda #$66
        sta PPUADDR
        ldx #0
        ldy homeMessage
        beq @message
@skip:  txa
        clc
        adc #20
        tax
        dey
        bne @skip
@message:
        ldy #20
@copyMessage:
        lda homeMessages,x
        sta PPUDATA
        inx
        dey
        bne @copyMessage
        rts
@notHome:
        cmp #GAMEMODE_MATCH
        bne @done
        lda matchPhase
        cmp #PHASE_PICK
        bne @done
        jsr preset
        lda #<presetBig
        clc
        adc bigOffset,x
        sta tmp1
        lda #>presetBig
        adc bigPage,x
        sta tmp2
        ldy #0
        lda #$69 ; row 11
        jsr @row
        lda #$89 ; row 12
        jsr @row
        ; grey out what can't be picked
        jsr availability
        sta generalCounter
        ldx #$30
        cmp #0
        beq @colour
        ldx #$00
@colour:
        lda #$3F
        sta PPUADDR
        lda #$0D ; palette 3 is only used by the format panel
        sta PPUADDR
        stx PPUDATA
        ; reason (or division) on row 14
        lda generalCounter
        bne @reason
        lda matchReplay
        beq @division
        lda #5
        bne @reason
@division:
        lda matchDivision
@reason:
        asl
        sta generalCounter
        asl
        asl
        asl
        sec
        sbc generalCounter ; x14
        tax
        lda #$21
        sta PPUADDR
        lda #$C9
        sta PPUADDR
        ldy #14
@copyReason:
        lda reasonText,x
        sta PPUDATA
        inx
        dey
        bne @copyReason
@done:  rts
@row:   ldx #$21
        stx PPUADDR
        sta PPUADDR
        ldx #14
@copy:  lda (tmp1),y
        sta PPUDATA
        iny
        dex
        bne @copy
        rts

hopHeight: .byte 0,3,6,8,8,6,3,0
birdTiles:
        .byte 8,0,$E8
        .byte 16,0,$E9
        .byte 24,0,$EA
        .byte 8,8,$EB
        .byte 16,8,$EC
        .byte 24,8,$ED
        .byte 0,16,$EE
        .byte 8,16,$F0
        .byte 16,16,$F1
        .byte 24,16,$F2
        .byte 0,24,$F3
        .byte 8,24,$F4
        .byte 16,24,$F5
birdTilesEnd:
homeRowY:  .byte 79,87,95,103,119,135
setupRowY: .byte 79,103,119
readyText: .byte 'R','E','A','D','Y'
usedText:  .byte 'U','S','E','D'
txt0: .byte $19,$1B,$0A,$0C,$1D,$12,$0C,$0E,$FE ; PRACTICE
txt1: .byte $16,$0A,$1D,$0C,$11,$FE ; MATCH
txt2: .byte $19,$12,$0C,$14,$1C,$FE ; PICKS
txt3: .byte $10,$18,$18,$0F,$22,$FF,$0F,$18,$18,$1D,$FE ; GOOFY FOOT
txt4: .byte $1B,$0E,$1C,$0E,$1D,$FF,$16,$0A,$1D,$0C,$11,$FF,$1C,$0E,$1D,$1D,$12,$17,$10,$1C,$FE ; RESET MATCH SETTINGS
txt5: .byte $1C,$0E,$1D,$1E,$19,$FE ; SETUP
txt6: .byte $0B,$18,$1D,$11,$FF,$19,$15,$0A,$22,$0E,$1B,$1C,$FF,$0E,$17,$1D,$0E,$1B,$FE ; BOTH PLAYERS ENTER
txt7: .byte $22,$18,$1E,$FF,$0A,$1B,$0E,$FE ; YOU ARE
txt8: .byte $0A,$20,$0A,$22,$FF,$0B,$0A,$17,$FE ; AWAY BAN
txt9: .byte $11,$18,$16,$0E,$FF,$0B,$0A,$17,$FE ; HOME BAN
txt10: .byte $1C,$1D,$0A,$1B,$1D,$FF,$1D,$18,$FF,$0B,$0E,$10,$12,$17,$FE ; START TO BEGIN
txt11: .byte BOX_q,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_e,$FE ; qwwwwwwe
txt12: .byte BOX_a,$10,$0A,$16,$0E,$FF,$FF,BOX_d,$FE ; aGAME  d
txt13: .byte BOX_z,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_c,$FE ; zxxxxxxc
txt14: .byte $11,$18,$16,$0E,$FF,$FE ; HOME 
txt15: .byte $0A,$20,$0A,$22,$FF,$FE ; AWAY 
txt16: .byte $22,$18,$1E,$1B,$FF,$19,$12,$0C,$14,$FF,$24,$FF,$11,$18,$16,$0E,$FE ; YOUR PICK - HOME
txt17: .byte $22,$18,$1E,$1B,$FF,$19,$12,$0C,$14,$FF,$24,$FF,$0A,$20,$0A,$22,$FE ; YOUR PICK - AWAY
txt18: .byte $1D,$11,$0E,$12,$1B,$FF,$19,$12,$0C,$14,$FF,$24,$FF,$11,$18,$16,$0E,$FE ; THEIR PICK - HOME
txt19: .byte $1D,$11,$0E,$12,$1B,$FF,$19,$12,$0C,$14,$FF,$24,$FF,$0A,$20,$0A,$22,$FE ; THEIR PICK - AWAY
txt20: .byte $1C,$0E,$0E,$0D,$FE ; SEED
txt21: .byte BOX_q,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_w,BOX_e,$FE ; qwwwwwwwwwwwwwwe
txt22: .byte BOX_a,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,BOX_d,$FE ; a              d
txt23: .byte BOX_z,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_x,BOX_c,$FE ; zxxxxxxxxxxxxxxc
txt24: .byte $1B,$0E,$1C,$1E,$15,$1D,$1C,$FE ; RESULTS
txt25: .byte $10,$0A,$16,$0E,$FF,$FE ; GAME 
txt26: .byte $0F,$18,$1B,$16,$0A,$1D,$FE ; FORMAT
txt27: .byte $1C,$1D,$0A,$1B,$1D,$FF,$1D,$18,$FF,$0C,$18,$17,$0F,$12,$1B,$16,$FE ; START TO CONFIRM
txt28: .byte $11,$18,$16,$0E,$FF,$FF,$FF,$24,$FF,$FF,$FF,$0A,$20,$0A,$22,$FE ; HOME - AWAY
txt29: .byte $16,$0A,$1D,$0C,$11,$FF,$18,$1F,$0E,$1B,$FE ; MATCH OVER
txt30: .byte $11,$18,$16,$0E,$FF,$20,$12,$17,$1C,$FE ; HOME WINS
txt31: .byte $0A,$20,$0A,$22,$FF,$20,$12,$17,$1C,$FE ; AWAY WINS
txt32: .byte $22,$18,$1E,$FF,$20,$12,$17,BOX_bang,$FE ; YOU WIN!
txt33: .byte $10,$10,$FE ; GG
txt34: .byte $1C,$1D,$0A,$1B,$1D,$FF,$0F,$18,$1B,$FF,$16,$0A,$12,$17,$FF,$16,$0E,$17,$1E,$FE ; START FOR MAIN MENU
txtWinner: .byte $20,$12,$17,$17,$0E,$1B,$FE
txtUndo: .byte $1E,$17,$0D,$18,$FF,$15,$0A,$1C,$1D,$FF,$1B,$0E,$1C,$1E,$15,$1D,$FE
txtGame: .byte $10,$0A,$16,$0E,$FF,$FE
spriteStrings:
        .byte $FF,$FF,$10,$18,$15,$0D ; GOLD
        .byte $1C,$12,$15,$1F,$0E,$1B ; SILVER
        .byte $FF,$FF,$FF,$18,$0F,$0F ; OFF
        .byte $FF,$FF,$FF,$FF,$18,$17 ; ON
        .byte $FF,$FF,$11,$18,$16,$0E ; HOME
        .byte $FF,$FF,$0A,$20,$0A,$22 ; AWAY
        .byte $1B,$0E,$19,$15,$0A,$22 ; REPLAY
        .byte $24,$24,$24,$24,$24,$24 ; ------
        .byte $FF,$01,$08,$24,$02,$09 ; 18-29
        .byte $FF,$01,$08,$24,$03,$04 ; 18-34
        .byte $FF,$01,$08,$24,$03,$09 ; 18-39
        .byte $01,$09,$1D,$24,$03,$09 ; 19T-39
        .byte $01,$09,$1D,$24,$04,$09 ; 19T-49
        .byte $FF,$FF,$09,$24,$01,$09 ; 9-19
        .byte $FF,$01,$08,$24,$01,$09 ; 18-19
        .byte $FF,$01,$08,$24,$02,$09 ; 18-29
        .byte $FF,$01,$09,$24,$02,$09 ; 19-29
        .byte $01,$09,$1D,$24,$03,$09 ; 19T-39
        .byte $0C,$11,$18,$18,$1C,$0E ; CHOOSE
        .byte $FF,$11,$18,$16,$0E,$FF ; HOME
        .byte $FF,$0A,$20,$0A,$22,$FF ; AWAY
        .byte $1B,$0E,$19,$15,$0A,$22 ; REPLAY
reasonText:
        .byte $FF,$FF,$FF,$FF,$FF,$10,$18,$15,$0D,$FF,$FF,$FF,$FF,$FF ; GOLD
        .byte $FF,$FF,$FF,$FF,$1C,$12,$15,$1F,$0E,$1B,$FF,$FF,$FF,$FF ; SILVER
        .byte $FF,$FF,$FF,$FF,$0B,$0A,$17,$17,$0E,$0D,$FF,$FF,$FF,$FF ; BANNED
        .byte $FF,$0A,$15,$1B,$0E,$0A,$0D,$22,$FF,$20,$18,$17,$FF,$FF ; ALREADY WON
        .byte $FF,$13,$1E,$1C,$1D,$FF,$19,$15,$0A,$22,$0E,$0D,$FF,$FF ; JUST PLAYED
        .byte $FF,$FF,$FF,$FF,$1B,$0E,$19,$15,$0A,$22,$FF,$FF,$FF,$FF ; REPLAY
homeMessages:
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 
        .byte $FF,$FF,$1C,$1D,$0A,$1B,$1D,$FF,$1D,$18,$FF,$0C,$18,$17,$0F,$12,$1B,$16,$FF,$FF ; START TO CONFIRM
        .byte $FF,$FF,$FF,$FF,$16,$0A,$1D,$0C,$11,$FF,$1B,$0E,$1C,$0E,$1D,$FF,$FF,$FF,$FF,$FF ; MATCH RESET
        .byte $FF,$FF,$1B,$0E,$1C,$1E,$15,$1D,$FF,$1B,$0E,$18,$19,$0E,$17,$0E,$0D,$FF,$FF,$FF ; RESULT REOPENED
presetBig: ; top row then bottom row
        ; 18-29
        .byte $FF,$FF,$74,$75,$88,$89,$95,$98,$78,$79,$8B,$8C,$FF,$FF
        .byte $FF,$FF,$76,$77,$8A,$7F,$99,$9A,$7A,$7B,$8D,$8E,$FF,$FF
        ; 18-34
        .byte $FF,$FF,$74,$75,$88,$89,$95,$98,$7C,$7D,$84,$85,$FF,$FF
        .byte $FF,$FF,$76,$77,$8A,$7F,$99,$9A,$7E,$7F,$86,$87,$FF,$FF
        ; 18-39
        .byte $FF,$FF,$74,$75,$88,$89,$95,$98,$7C,$7D,$8B,$8C,$FF,$FF
        .byte $FF,$FF,$76,$77,$8A,$7F,$99,$9A,$7E,$7F,$8D,$8E,$FF,$FF
        ; 19T-39
        .byte $FF,$74,$75,$8B,$8C,$8F,$92,$95,$98,$7C,$7D,$8B,$8C,$FF
        .byte $FF,$76,$77,$8D,$8E,$93,$94,$99,$9A,$7E,$7F,$8D,$8E,$FF
        ; 19T-49
        .byte $FF,$74,$75,$8B,$8C,$8F,$92,$95,$98,$84,$85,$8B,$8C,$FF
        .byte $FF,$76,$77,$8D,$8E,$93,$94,$99,$9A,$86,$87,$8D,$8E,$FF
        ; 9-19
        .byte $FF,$FF,$FF,$8B,$8C,$95,$98,$74,$75,$8B,$8C,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$8D,$8E,$99,$9A,$76,$77,$8D,$8E,$FF,$FF,$FF
        ; 18-19
        .byte $FF,$FF,$74,$75,$88,$89,$95,$98,$74,$75,$8B,$8C,$FF,$FF
        .byte $FF,$FF,$76,$77,$8A,$7F,$99,$9A,$76,$77,$8D,$8E,$FF,$FF
        ; 18-29
        .byte $FF,$FF,$74,$75,$88,$89,$95,$98,$78,$79,$8B,$8C,$FF,$FF
        .byte $FF,$FF,$76,$77,$8A,$7F,$99,$9A,$7A,$7B,$8D,$8E,$FF,$FF
        ; 19-29
        .byte $FF,$FF,$74,$75,$8B,$8C,$95,$98,$78,$79,$8B,$8C,$FF,$FF
        .byte $FF,$FF,$76,$77,$8D,$8E,$99,$9A,$7A,$7B,$8D,$8E,$FF,$FF
        ; 19T-39
        .byte $FF,$74,$75,$8B,$8C,$8F,$92,$95,$98,$7C,$7D,$8B,$8C,$FF
        .byte $FF,$76,$77,$8D,$8E,$93,$94,$99,$9A,$7E,$7F,$8D,$8E,$FF
bigOffset:
        .byte 0,28,56,84,112,140,168,196,224,252
bigPage:
        .byte 0,0,0,0,0,0,0,0,0,0
presetLevel:
        .byte 18,18,18,19,19,9,18,18,19,19
presetCap:
        .byte 29,34,39,39,49,19,19,29,29,39
presetSxtokl:
        .byte 0,0,0,1,1,0,0,0,0,1
