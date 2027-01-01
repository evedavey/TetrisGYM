render_mode_level_menu:
        lda gameMode
        cmp #GAMEMODE_LEVELMENU
        beq @levelScreen
        jsr renderCounterpick
        rts ; resetScroll happens in the NMI handler
@levelScreen:
        lda renderFlags
        and #RENDER_LINES
        beq @noCustomLevel
        lda #$21
        sta PPUADDR
        lda #$95
        sta PPUADDR
        lda customLevel
        jsr renderByteBCD
        lda #0
        sta renderFlags
@noCustomLevel:
