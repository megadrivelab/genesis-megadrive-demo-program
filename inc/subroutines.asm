;------------------------Subroutines--------------------------------


;--------------------Send_Scroll----------------------------
;Write scroll data to VDP  (d0)
Send_Scroll:
    
    SET_VRAM_WR_ADDR #HSCROLL_TABLE_ADDR
    MOVE.W scroll_a_x, d0       ;scroll_a_x -> low word
    SWAP d0                     ;Swap high and low words
    MOVE.W scroll_b_x, d0       ;scroll_b_x -> low word 
    MOVE.L d0, (a5)             ;Write H-scroll to VRAM
    
    SET_VSRAM_WR_ADDR #0
    MOVE.W scroll_a_y, (a5)     ;Write V-scroll to VSRAM
    RTS
    
    
    
;--------------------Update_Scroll--------------------------
;Update scroll offsets in RAM    
Update_Scroll: 

;Plane B x-scroll
    SUBQ.W #1, scroll_b_cnt                      ;Decrement divider counter
    BPL.S .done_bx                               ;Skip while counter >= 0
        MOVE.W #SCROLL_B_DIV, scroll_b_cnt       ;Reload divider counter
        SUBQ.W #1, scroll_b_x                    ;Plane B horizontal scroll
.done_bx

;Plane A x-scroll
    SUBQ.W #1, scroll_ax_cnt                     ;Decrement Plane A x divider counter
    BPL.S .done_ax                               ;Skip while counter >= 0
        MOVE.W #SCROLL_AX_DIV, scroll_ax_cnt     ;Reload Plane A x-divider counter
        MOVE.W (a3)+, scroll_a_x                 ;Read word from SINE_LUT into scroll_a_x
        
        CMPA.L #(SINE_LUT + SINE_LUT_SIZE), a3   ;End of table?
        BNE .done_ax
            LEA SINE_LUT, a3                      ;Reset pointer to start
.done_ax

;Plane A y-scroll
    SUBQ.W #1, scroll_ay_cnt                     ;Decrement Plane A y divider counter
    BPL.S .done_ay                               ;Skip while counter >= 0
        MOVE.W #SCROLL_AY_DIV, scroll_ay_cnt     ;Reload Plane A y-divider counter
        MOVE.W (a4)+, scroll_a_y                 ;Read word from SINE_LUT into scroll_a_y
        
        CMPA.L #(SINE_LUT + SINE_LUT_SIZE), a4   ;End of table?
        BNE .done_ay
            LEA SINE_LUT, a4                      ;Reset pointer to start
.done_ay
  
    RTS



;--------------------Send_SAT-------------------------------
Send_SAT:
    
    SET_VRAM_WR_ADDR #SPRITE_TABLE_ADDR
    LEA SAT_START, a0                       ;Load SAT address into a0
    MOVE.W #(SAT_SIZE / 4)-1, d0            ;d0 = loop counter
.SATWriteLoop                               ;VRAM write loop
    MOVE.L (a0)+, (a5)                      ;Send data to VDP
    DBF d0, .SATWriteLoop                   ;Repeat until d0 = -1

    RTS



;--------------------Animate_Meteors--------------------------
Animate_Meteors:
   ; Animate_Meteors
   SUBQ.W #1, meteor_cnt                                        ;Decrement animation delay counter
   BPL.S .CheckTriggers                                                 ;Skip while counter >= 0
       MOVE.W #5, meteor_cnt                                    ;Reload animation delay counter
;Meteor1
       TST.W meteor_l_frame                                     ;Check if left meteor is active
       BEQ.S .AnimNext                                          ;Skip if idle (frame = 0)
           SUBI.W #1, meteor_l_frame                            ;Decrement frame number
           SET_METEOR_FRAME spr_meteor_left,  meteor_l_frame    ;Update sprite tile in SAT
           ADDQ.W #2, spr_meteor_left_y                         ;Move meteor down dy 2px
.AnimNext
;Meteor2
       TST.W meteor_r_frame                                     ;Check if right meteor is active
       BEQ.S .CheckTriggers                                     ;Skip if idle (frame = 0)
           SUBI.W #1, meteor_r_frame                            ;Decrement frame number
           SET_METEOR_FRAME spr_meteor_right,  meteor_r_frame   ;Update sprite tile in SAT
           SUBQ.W #2, spr_meteor_right_x                        ;Move meteor left by 2px

.CheckTriggers
    ;Meteor triggers
    CMP.B #85, (scroll_b_x+1)                                   ;Check if Plane B scroll low byte = 85
    BNE.S .NextTrigger                                          ;Skip if not 85
        MOVE.W #METEOR_FRAME_COUNT, meteor_l_frame              ;Start left meteor animation
        MOVE.W #METEOR_L_Y, spr_meteor_left_y                   ;Reset left meteor Y position       
.NextTrigger
    CMP.B #110, (scroll_b_x+1)                                  ;Check if Plane B scroll low byte = 110
    BNE.S .DoneTrigger                                          ;Skip if not 110
        MOVE.W #METEOR_FRAME_COUNT, meteor_r_frame              ;Start right meteor animation
        MOVE.W #METEOR_R_X, spr_meteor_right_x                  ;Reset right meteor X position    
.DoneTrigger

    RTS





;--------------------Update_Clock--------------------------
Update_Clock:

    SUBQ.B #1, clock_counter                        ;Decrement 1-second frame divider
    BPL.W .Exit                                     ;Skip while counter >=0
        MOVE.B #59, clock_counter                   ;Reload 60-frame divider (59 - 0)
        ADDQ.B #1, clock_seconds                    ;Seconds++
        CMPI.B #60, clock_seconds                   ;Seconds = 60?
        BNE.S .UpdateSprites                        ;Exit if no overflow
            MOVE.B #0, clock_seconds                ;Reset seconds
            ADDQ.B #1, clock_minutes                ;Minutes++
            CMPI.B #60, clock_minutes               ;Minutes = 60?
            BNE.S .UpdateSprites                    ;Exit if no overflow
                MOVE.B #0, clock_minutes            ;Reset minutes
                ADDQ.B #1, clock_hours              ;Hours++
                CMPI.B #24, clock_hours             ;Hours = 24?
                BNE.S .UpdateSprites                ;Exit if no overflow
                    MOVE.B #0, clock_hours          ;Reset hours

.UpdateSprites

    BSR.W Update_Clock_Sprites                      ;Draw clock

.Exit
    RTS


;-----------------------------------Update_Clock_Sprites----------------------------(a0)(d0, d1)
Update_Clock_Sprites:
        LEA BCD_MUL6_TABLE, a0                      ;Load lookup table address
       
 ;Update hours sprites        
        MOVEQ #0, d0                                ;Clear d0
        MOVE.B clock_hours, d0                      ;Load hours -> d0
        ADD.B d0, d0                                ;d0 * 2 (word table offset)
        MOVE.W (a0, d0.w), d0                       ;Read tens & units tile offsets from table
        MOVE.W d0, d1                               ;Copy result to d1
        ANDI.W #$FF, d0                             ;Get units tile offset (low byte)
        LSR.W #8, d1                                ;Get tens tile offset (high byte)
        SET_CLOCK_SPR_TILE spr_clock_h2, d0         ;Update hours units sprite
        SET_CLOCK_SPR_TILE spr_clock_h1, d1         ;Update hours tens sprite
        
;Update minutes sprites        
        MOVEQ #0, d0                                ;Clear d0
        MOVE.B clock_minutes, d0                      ;Load minutes -> d0
        ADD.B d0, d0                                ;d0 * 2 (word table offset)
        MOVE.W (a0, d0.w), d0                       ;Read tens & units tile offsets from table
        MOVE.W d0, d1                               ;Copy result to d1
        ANDI.W #$FF, d0                             ;Get units tile offset (low byte)
        LSR.W #8, d1                                ;Get tens tile offset (high byte)
        SET_CLOCK_SPR_TILE spr_clock_m2, d0         ;Update minutes units sprite
        SET_CLOCK_SPR_TILE spr_clock_m1, d1         ;Update minutes tens sprite

;Update seconds sprites        
        MOVEQ #0, d0                                ;Clear d0
        MOVE.B clock_seconds, d0                    ;Load seconds -> d0
        ADD.B d0, d0                                ;d0 * 2 (word table offset)
        MOVE.W (a0, d0.w), d0                       ;Read tens & units tile offsets from table
        MOVE.W d0, d1                               ;Copy result to d1
        ANDI.W #$FF, d0                             ;Get units tile offset (low byte)
        LSR.W #8, d1                                ;Get tens tile offset (high byte)
        SET_CLOCK_SPR_TILE spr_clock_s2, d0         ;Update seconds units sprite
        SET_CLOCK_SPR_TILE spr_clock_s1, d1         ;Update seconds tens sprite
    RTS






;------------------------Read_Joypad-------------------------------
Read_Joypad:
    MOVE.B IO_DATA1_PORT, d0                        ;Read port
    NOT.B d0                                        ;Invert bits (1 - pressed, 0 - released)
    MOVE.B joypad_prev, d2                          ;Load old buttons -> d2
    MOVE.B d0, joypad_prev                          ;Save new buttons
    NOT.B d2                                        ;Invert old buttons
    AND.B d0, d2                                    ;Newly pressed buttons -> d2
    
;Up
    BTST #BTN_UP, d2                                ;Check UP button
    BEQ.S .Down                                     ;Skip if not pressed
        SET_SPRITE_LINK spr_meteor_right, #2        ;Show clock
    
.Down
    BTST #BTN_DOWN, d2                              ;Check DOWN button
    BEQ.S .Left                                     ;Skip if not pressed
        SET_SPRITE_LINK spr_meteor_right, #0        ;Hide clock
        
.Left
    BTST #BTN_LEFT, d2                              ;Check LEFT button
    BEQ.S .Right                                    ;Skip if not pressed
        ADDQ.B #1, clock_hours                      ;Hours++
        CMPI.B #24, clock_hours                     ;Hours = 24?
        BNE.S .UpdateHours                          ;Update sprites
            MOVE.B #0, clock_hours                  ;Reset hours
.UpdateHours
        BSR.W Update_Clock_Sprites                  ;Update clock sprites

   
.Right
    BTST #BTN_RIGHT, d2                             ;Check RIGHT button
    BEQ.S .Exit                                     ;Skip if not pressed
        ADDQ.B #1, clock_minutes                    ;Minutes++
        CMPI.B #60, clock_minutes                   ;Minutes = 60?
        BNE.S .UpdateMinutes                        ;Update sprites
            MOVE.B #0, clock_minutes                ;Reset minutes
.UpdateMinutes
        BSR.W Update_Clock_Sprites                  ;Update clock sprites
.Exit

    RTS









































