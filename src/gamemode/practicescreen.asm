; practice mode select. pracPage: 0 = modes, 1 = linecap settings
PRAC_ROW_KILLX2 = 8
PRAC_ROW_SPEED = 9
PRAC_ROW_LINECAP = 10

gameMode_practice:
        lda #0
        sta seedEnabled
        sta pracPage
        jsr practiceDrawScreen
pracLoop:
        jsr practiceSprites
        jsr updateAudioWaitForNmiAndResetOamStaging
        lda pracPage
        beq @modes
        jmp pracLinecapControls
@modes:

        ldx #pracRow-pracRow
        ldy #11
        jsr pracMoveCursor

        lda newlyPressedButtons_player1
        and #BUTTON_B
        beq @notBack
        lda #$02
        sta soundEffectSlot1Init
        lda #GAMEMODE_GAMETYPEMENU
        sta gameMode
        rts
@notBack:
        lda newlyPressedButtons_player1
        and #BUTTON_START
        beq @notStart
        jmp practiceStart
@notStart:
        ; left / right changes the value on this row
        ldx pracRow
        lda pracMax,x
        beq pracLoop
        sta generalCounter
        lda pracVar,x
        tax
        jsr pracAdjust
        jmp pracLoop

; move the cursor at pracRow+x through y rows
pracMoveCursor:
        stx generalCounter3
        sty generalCounter
        dec generalCounter
        lda #BUTTON_DOWN
        jsr menuThrottle
        beq @notDown
        ldx generalCounter3
        jsr pracInc
@notDown:
        lda #BUTTON_UP
        jsr menuThrottle
        beq @done
        ldx generalCounter3
        jsr pracDec
@done:  rts

; change pracRow+x, range 0..generalCounter
pracAdjust: ; settings stop at their limits (only the pointer wraps)
        stx generalCounter3
        lda #BUTTON_RIGHT
        jsr menuThrottle
        beq @notRight
        ldx generalCounter3
        lda pracRow,x
        cmp generalCounter
        bcs @notRight
        inc pracRow,x
        lda #$01
        sta soundEffectSlot1Init
@notRight:
        lda #BUTTON_LEFT
        jsr menuThrottle
        beq @done
        ldx generalCounter3
        lda pracRow,x
        beq @done
        dec pracRow,x
        lda #$01
        sta soundEffectSlot1Init
@done:  rts

pracInc:
        lda #$01
        sta soundEffectSlot1Init
        lda pracRow,x
        cmp generalCounter
        bcc @add
        lda #$FF
@add:   clc
        adc #1
        sta pracRow,x
        rts

pracDec:
        lda #$01
        sta soundEffectSlot1Init
        lda pracRow,x
        bne @sub
        lda generalCounter
        clc
        adc #1
@sub:   sec
        sbc #1
        sta pracRow,x
        rts

pracLinecapControls:
        ldx #pracLinecapRow-pracRow
        ldy #4
        jsr pracMoveCursor
        lda newlyPressedButtons_player1
        and #BUTTON_B
        beq @stay
        lda #$02
        sta soundEffectSlot1Init
        lda #0
        sta pracPage
        jsr practiceDrawScreen
        jmp pracLoop
@stay:  lda pracLinecapRow
        cmp #3
        beq @lines
        tax
        lda pracLcMax,x
        sta generalCounter
        lda pracLcVar,x
        tax
        jsr pracAdjust
        jmp pracLoop
@lines: lda #BUTTON_RIGHT
        jsr menuThrottle
        beq @notMore
        jsr pracMoreLines
@notMore:
        lda #BUTTON_LEFT
        jsr menuThrottle
        beq @linesDone
        jsr pracFewerLines
@linesDone:
        jmp pracLoop

; lines are BCD (high, low) in steps of 10
pracMoreLines:
        lda pracLinecapLines
        cmp #$99
        bne @can
        lda pracLinecapLines+1
        cmp #$90
        bne @can
        rts
@can:
        lda #$01
        sta soundEffectSlot1Init
        lda pracLinecapLines+1
        clc
        adc #$10
        sta pracLinecapLines+1
        cmp #$A0
        bcc @done
        lda #0
        sta pracLinecapLines+1
        inc pracLinecapLines
        lda pracLinecapLines
        and #$0F
        cmp #$0A
        bcc @done
        lda pracLinecapLines
        clc
        adc #6
        cmp #$A0
        bcc @store
        lda #0
@store: sta pracLinecapLines
@done:  rts

pracFewerLines:
        lda pracLinecapLines
        ora pracLinecapLines+1
        bne @can
        rts
@can:
        lda #$01
        sta soundEffectSlot1Init
        lda pracLinecapLines+1
        sec
        sbc #$10
        bcs @low
        lda pracLinecapLines
        bne @borrow
        lda #$9A
@borrow:
        sec
        sbc #1
        sta pracLinecapLines
        and #$0F
        cmp #$0F
        bne @wrapLow
        lda pracLinecapLines
        sec
        sbc #6
        sta pracLinecapLines
@wrapLow:
        lda #$90
@low:   sta pracLinecapLines+1
        rts

practiceStart:
        lda #$02
        sta soundEffectSlot1Init
        lda pracRow
        cmp #PRAC_ROW_LINECAP
        bne @mode
        lda #1
        sta pracPage
        jsr practiceDrawScreen
        jmp pracLoop
@mode:  jsr copyVarsToSram
        lda #0
        sta sxtoklFlag
        sta floorModifier
        sta headStartFlag
        sta fillType
        sta killX2Flag
        sta heightOrRows
        sta typeBSeedFlag
        sta transitionActive
        sta heartsAndReady
        lda pracLinecapWhen
        sta linecapWhen
        lda pracLinecapHow
        sta linecapHow
        lda pracLinecapLevel
        sta linecapLevel
        lda pracLinecapLines
        sta linecapLines
        lda pracLinecapLines+1
        sta linecapLines+1
        lda #BTYPE_START_LINES
        sta bTypeLines
        lda pracDrought
        sta droughtModifier
        lda pracTapQty
        sta tapqtyModifier
        ; G and above: same heights, no line clear animation (as in v6)
        ldy #0
        cmp #$10
        bcc @animated
        iny
@animated:
        sty noLineClearDelayFlag

        ldx pracRow
        lda pracMode,x
        sta practiseType
        cpx #1
        bne @notB
        lda pracTypeB
        sta heightModifier
@notB:  cpx #3
        bne @notTransition
        inc transitionActive
        lda pracTransition
        cmp #$10
        bne @notTransition
        inc sxtoklFlag
@notTransition:
        cpx #4
        bne @notFloor
        lda pracFloor
        sta floorModifier
@notFloor:
        cpx #7
        bne @notChecker
        lda pracChecker
        sta heightModifier
@notChecker:
        cpx #PRAC_ROW_KILLX2
        bne @notKillX2
        inc killX2Flag
@notKillX2:
        jsr checkIfSeeded
        ldx pracRow
        cpx #PRAC_ROW_SPEED
        bne @level
        lda #GAMEMODE_SPEEDTEST
        sta gameMode
        rts
@level: cpx #PRAC_ROW_KILLX2
        bne @levelSelect
        ; as in v6: straight into level 29
        lda #RENDER_IDLE
        sta renderMode
        lda #0
        sta gameModeState
        lda #29
        sta startLevel
        sta levelNumber
        lda #GAMEMODE_PLAY
        sta gameMode
        rts
@levelSelect:
        lda #GAMEMODE_LEVELMENU
        sta gameMode
        rts

practiceDrawScreen:
        jsr hideSpritesAndBackground
        stagePatchThenWaitForNmi practicePalette
        ldx #RLE_NT_PRACTICE
        lda pracPage
        beq @draw
        ldx #RLE_NT_LINECAP
@draw:  jsr copyRleNametableToPpu
.if INES_MAPPER <> 0
        lda #CHRBankSet0
        jsr changeCHRBanks
.endif
        jsr resetScroll
        lda #NMIEnable
        sta currentPpuCtrl
        lda #RENDER_IDLE
        sta renderMode
        jsr showSpriteAndBackground
        jmp updateAudioWaitForNmiAndResetOamStaging

; generalCounter2 = x, generalCounter4 = y
pracSprite: ; a = tile, x preserved
        ldy oamStagingLength
        sta oamStaging+1,y
        lda generalCounter4
        sta oamStaging,y
        lda #1
        sta oamStaging+2,y
        lda generalCounter2
        sta oamStaging+3,y
        clc
        adc #8
        sta generalCounter2
        tya
        clc
        adc #4
        sta oamStagingLength
        rts

practiceSprites:
        ; pointer
        ldx pracRow
        lda pracRowY,x
        ldx pracPage
        beq @cursor
        ldx pracLinecapRow
        lda pracLcY,x
@cursor:
        ldy oamStagingLength
        sta oamStaging,y
        lda #$27
        sta oamStaging+1,y
        lda #0
        sta oamStaging+2,y
        lda #28
        sta oamStaging+3,y
        tya
        clc
        adc #4
        sta oamStagingLength

        lda pracPage
        bne @linecap
        ; one character per setting, as in v6
        ldx #1
@value: lda pracMax,x
        beq @noValue
        lda pracRowY,x
        sta generalCounter4
        lda #200
        sta generalCounter2
        ldy pracVar,x
        lda pracRow,y
        jsr pracSprite
@noValue:
        inx
        cpx #PRAC_ROW_LINECAP
        bne @value
        lda #167
        sta generalCounter4
        ldx pracLinecapWhen
        jmp pracShowString

@linecap:
        lda pracLcY
        sta generalCounter4
        ldx pracLinecapWhen
        jsr pracShowString
        lda pracLcY+1
        sta generalCounter4
        lda pracLinecapHow
        clc
        adc #3
        tax
        jsr pracShowString
        ; level, in decimal
        lda pracLcY+2
        sta generalCounter4
        lda #192
        sta generalCounter2
        lda pracLinecapLevel
        ldx #0
@tens:  cmp #10
        bcc @units
        sbc #10
        inx
        bne @tens
@units: pha
        txa
        jsr pracSprite
        pla
        jsr pracSprite
        ; lines
        lda pracLcY+3
        sta generalCounter4
        lda #176
        sta generalCounter2
        lda pracLinecapLines
        jsr pracByte
        lda pracLinecapLines+1
pracByte:
        pha
        lsr
        lsr
        lsr
        lsr
        jsr pracSprite
        pla
        and #$0F
        jmp pracSprite

; right aligned strings are 5 wide, four bytes apart plus x
pracShowString:
        stx generalCounter3
        txa
        asl
        asl
        clc
        adc generalCounter3
        tax
        lda #168
        sta generalCounter2
        lda #5
        sta generalCounter5
@next:  lda pracStrings,x
        cmp #$FF
        bne @show
        lda generalCounter2
        clc
        adc #8
        sta generalCounter2
        jmp @skip
@show:  jsr pracSprite
@skip:  inx
        dec generalCounter5
        bne @next
        rts
pracStrings:
        .byte $FF,$FF,$18,$0F,$0F ; OFF
        .byte $15,$0E,$1F,$0E,$15 ; LEVEL
        .byte $15,$12,$17,$0E,$1C ; LINES
        .byte $FF,$14,$1C,$69,$02 ; KS*2
        .byte $0F,$15,$18,$18,$1B ; FLOOR
        .byte $12,$17,$1F,$12,$23 ; INVIZ
        .byte $FF,$11,$0A,$15,$1D ; HALT
pracMode:
        .byte MODE_TETRIS,MODE_TYPEB,MODE_TAP,MODE_TETRIS,MODE_TETRIS,MODE_DROUGHT,MODE_TAPQTY,MODE_CHECKERBOARD,MODE_KILLX2,MODE_SPEED_TEST,MODE_TETRIS
pracVar:
        .byte pracRow-pracRow,pracTypeB-pracRow,pracQtap-pracRow,pracTransition-pracRow,pracFloor-pracRow,pracDrought-pracRow,pracTapQty-pracRow,pracChecker-pracRow,pracRow-pracRow,pracRow-pracRow,pracLinecapWhen-pracRow
pracMax: ; v6 limits, 0 = no setting
        .byte 0,8,32,16,12,18,31,8,0,0,2
pracRowY:
        .byte 79,87,95,103,111,119,127,135,143,151,167
pracLcY:
        .byte 79,95,111,127
pracLcVar:
        .byte pracLinecapWhen-pracRow,pracLinecapHow-pracRow,pracLinecapLevel-pracRow
pracLcMax:
        .byte 2,3,99

; top left box during practice games, drawn with rendering off
practiceGameBox:
        ldx #0
@row:   lda #$20
        sta PPUADDR
        lda practiceBoxAddr,x
        sta PPUADDR
        lda practiceBoxLeft,x
        sta PPUDATA
        cpx #2
        beq @name
        lda practiceBoxFill,x
        ldy #8
@fill:  sta PPUDATA
        dey
        bne @fill
        beq @right
@name:  lda #$FF
        sta PPUDATA
        lda pracRow
        cmp #5
        bne @short
        ldy #0
@long:  lda droughtName,y
        sta PPUDATA
        iny
        cpy #7
        bne @long
        beq @right
@short: jsr practiceName
        lda #$FF
        sta PPUDATA
@right: lda practiceBoxRight,x
        sta PPUDATA
        inx
        cpx #4
        bne @row
        lda #$20 ; "PRACTICE" over the second row
        sta PPUADDR
        lda #$82
        sta PPUADDR
        ldy #0
@title: lda practiceTitle,y
        sta PPUDATA
        iny
        cpy #8
        bne @title
        rts

; write the 6 character mode name for pracRow, x preserved
practiceName:
        lda pracRow
        asl
        sta generalCounter
        asl
        clc
        adc generalCounter
        tay
        lda #6
        sta generalCounter
@char:  lda practiceNames,y
        sta PPUDATA
        iny
        dec generalCounter
        bne @char
        rts

practiceBoxAddr:  .byte $61,$81,$A1,$C1
practiceBoxLeft:  .byte $74,$35,$35,$76
practiceBoxFill:  .byte $34,$FF,$FF,$37
practiceBoxRight: .byte $75,$36,$36,$77
practiceTitle:
        .byte $19,$1B,$0A,$0C,$1D,$12,$0C,$0E
practiceNames:
        .byte $1D,$0E,$1D,$1B,$12,$1C ; TETRIS
        .byte $0B,$24,$1D,$22,$19,$0E ; B-TYPE
        .byte $1A,$0C,$14,$1D,$0A,$19 ; QCKTAP
        .byte $1D,$1B,$17,$1C,$1D,$17 ; TRNSTN
        .byte $0F,$15,$18,$18,$1B,$FF ; FLOOR 
        .byte $0D,$1B,$10,$11,$1D,$FF ; DRGHT 
        .byte $1D,$0A,$19,$1A,$1D,$22 ; TAPQTY
        .byte $0C,$14,$1B,$0B,$1B,$0D ; CKRBRD
        .byte $14,$12,$15,$15,$21,$02 ; KILLX2
droughtName:
        .byte $0D,$1B,$18,$1E,$10,$11,$1D
