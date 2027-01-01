; A+B+Select+Start
gameModeState_checkForResetKeyCombo:
        lda seedEnabled
        bne @disabled ; no reset combo during a match game
        lda heldButtons_player1
        cmp #BUTTON_A+BUTTON_B+BUTTON_START+BUTTON_SELECT
        beq @reset
        inc gameModeState
        cmp #BUTTON_LEFT+BUTTON_DOWN+BUTTON_RIGHT
        bne @continue
        jmp updateAudioWaitForNmiAndResetOamStaging
@continue:
        rts
@disabled:
        inc gameModeState
        lda heldButtons_player1
        cmp #BUTTON_LEFT+BUTTON_DOWN+BUTTON_RIGHT
        bne @continue
        jmp updateAudioWaitForNmiAndResetOamStaging

@reset: jsr updateAudio2
        lda #RENDER_IDLE
        sta renderMode
        lda qualFlag
        ; store 0 if qual, 2 if not
        eor #$01
        asl
        sta gameMode
        lda #GAMEMODE_PRACTICE
        sta gameMode
        rts
