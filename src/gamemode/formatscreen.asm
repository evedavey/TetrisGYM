; counterpick format select
formatScreen:
        lda newlyPressedButtons_player1
        sta newlyPressedButtons
        and #BUTTON_RIGHT
        beq @notRight
        inc formatIndex
        lda #1
        sta soundEffectSlot1Init
@notRight:
        lda newlyPressedButtons
        and #BUTTON_LEFT
        beq @notLeft
        dec formatIndex
        lda #1
        sta soundEffectSlot1Init
@notLeft:
        ; wrap 0-4
        lda formatIndex
        bpl @notUnder
        lda #4
@notUnder:
        cmp #5
        bcc @inRange
        lda #0
@inRange:
        sta formatIndex

        lda newlyPressedButtons
        and #BUTTON_B
        beq @notBack
        lda #$02
        sta soundEffectSlot1Init
        dec gameMode
        rts
@notBack:
        ; x = preset (0-4 gold, 5-9 silver)
        lda formatIndex
        ldy picksFlag
        beq @gold
        clc
        adc #5
@gold:
        tax
        lda newlyPressedButtons
        and #BUTTON_START
        beq @draw

        lda #1
        sta linecapWhen ; level
        lda #0
        sta linecapHow ; killscreen x2
        sta heartsAndReady
        sta gameModeState
        lda presetCap,x
        sta linecapLevel
        lda presetSxtokl,x
        sta sxtoklFlag
        lda presetLevel,x
        sta startLevel
        sta levelNumber
        lda #$02
        sta soundEffectSlot1Init
        jsr copyVarsToSram
        inc gameMode
        rts

@draw:
        ; blinking arrows, same tile and rhythm as the main menu
        lda frameCounter
        and #$20
        beq @still
        lda #1
@still: sta generalCounter
        ldy oamStagingLength
        lda #91
        sta oamStaging,y
        sta oamStaging+4,y
        lda #$27
        sta oamStaging+1,y
        sta oamStaging+5,y
        lda #$42 ; flipped, palette 2 (brown)
        sta oamStaging+2,y
        lda #$02
        sta oamStaging+6,y
        lda #50
        sec
        sbc generalCounter
        sta oamStaging+3,y
        lda #198
        clc
        adc generalCounter
        sta oamStaging+7,y
        tya
        clc
        adc #8
        sta oamStagingLength

        jsr handleReadyInput
        lda heartsAndReady
        and #$80
        beq @notReady
        ldy oamStagingLength
        ldx #0
@ready: lda #124
        sta oamStaging,y
        lda readyText,x
        sta oamStaging+1,y
        lda #1 ; green, as in practice
        sta oamStaging+2,y
        txa
        asl
        asl
        asl
        clc
        adc #108
        sta oamStaging+3,y
        iny
        iny
        iny
        iny
        inx
        cpx #5
        bne @ready
        sty oamStagingLength
@notReady:
        jsr updateAudioWaitForNmiAndResetOamStaging
        jmp formatScreen

; called from the level menu NMI while the format screen is up
renderFormat:
        lda formatIndex
        ldy picksFlag
        beq @gold
        clc
        adc #5
@gold:  tax
        lda #<presetBig
        clc
        adc bigOffset,x
        sta tmp1
        lda #>presetBig
        adc bigPage,x
        sta tmp2
        ldy #0
        lda #$69 ; row 11, col 9
        jsr @row
        lda #$89 ; row 12
        jsr @row
        lda #$21
        sta PPUADDR
        lda #$CD ; row 14, col 13
        sta PPUADDR
        ldx #0
        lda picksFlag
        beq @label
        ldx #6
@label: ldy #6
@copyLabel:
        lda divisionText,x
        sta PPUDATA
        inx
        dey
        bne @copyLabel
        rts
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

presetLevel:
        .byte 18,18,18,19,19,9,18,18,19,19
presetCap:
        .byte 29,34,39,39,49,19,19,29,29,39
presetSxtokl:
        .byte 0,0,0,1,1,0,0,0,0,1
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
divisionText:
        .byte $FF,$10,$18,$15,$0D,$FF ; GOLD
        .byte $1C,$12,$15,$1F,$0E,$1B ; SILVER
bigOffset:
        .byte 0,28,56,84,112,140,168,196,224,252
bigPage:
        .byte 0,0,0,0,0,0,0,0,0,0
readyText:
        .byte 'R','E','A','D','Y'
