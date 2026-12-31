gameMode_bootScreen: ; boot
        ; ABSS goes to gameTypeMenu instead of here

        ; reset cursors
        lda #MODE_TETRIS
        sta practiseType

        ; levelMenu stuff
        lda #0
        sta levelControlMode

        ; detect region
        jsr updateAudioAndWaitForNmi
        jsr checkRegion

        jsr detectKeyboard
        ; practice screen defaults
        lda #0
        ldx #practiceVarsEnd-pracRow-1
@clearPractice:
        sta pracRow,x
        dex
        bpl @clearPractice
        lda #INITIAL_LINECAP_LEVEL
        sta pracLinecapLevel
        lda #INITIAL_LINECAP_LINES_HI
        sta pracLinecapLines
        lda #INITIAL_LINECAP_LINES_LO
        sta pracLinecapLines+1
        lda #GAMEMODE_GAMETYPEMENU
        sta gameMode
        rts
