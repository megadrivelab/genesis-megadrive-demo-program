*-----------------------------------------------------------
* Title      :
* Written by : Mega Drive Lab
* Date       :
* Description:
*-----------------------------------------------------------
*--------------------Register Usage-------------------------
 ;A0 FREE             |      D0 FREE
 ;A1 FREE             |      D1 FREE
 ;A2 FREE             |      D2 FREE
 ;A3 SINE_LUT_ptr     |      D3 FREE
 ;A4 SINE_LUT_ptr     |      D4 FREE
 ;A5 VDP_DATA_PORT    |      D5 FREE 
 ;A6 VDP_CONTROL_PORT |      D6 FREE 
 ;A7 SP               |      D7 FREE

;Equates
    include "inc\equates.inc"     
    
;Macros  
    include "inc\macros.asm"
 
 
;-----------------------Vector table------------------------
    ORG    $0000    ;Origin (Memory mapping)
        dc.l    STACK_TOP   ;Stack pointer
        dc.l    START       ;Program start address    
    ORG    $0078            ;Level 6 Interrupt Autovector (V-INT)
        dc.l    VBlankHandler
    ORG    $0100
        dc.l    'SEGA'      ;TMSS 


;------------------------ENTRY POINT------------------------
    ORG    $0400
    
   
START:                        ; first instruction of program
    CLEAR_RAM                 ;Clear 68K RAM   
    TMSS_UNLOCK               ;Unlock VDP if needed

;Hardware setup        
    LEA VDP_DATA_PORT, a5                   ;VDP_DATA_PORT_ADDRESS    -> a5
    LEA VDP_CONTROL_PORT, a6                ;VDP_CONTROL_PORT_ADDRESS -> a6
    LEA (SINE_LUT + SINE_LUT_SIZE/4), a3    ;Plane A x scroll ptr (+90 deg)
    LEA SINE_LUT, a4                        ;Plane A y scroll ptr (start)
    VDP_INIT                                ;Initialize VDP and load initial data into VRAM
    MOVE.B #$40, IO_CTRL1_PORT              ;Set TH pin as output
    MOVE.B #$40, IO_DATA1_PORT              ;Set TH = 1
    MOVE.W #$2300, sr                       ;Vblank, Hblank interrupt enable (interrupt priority = 3)

;Sprite table initialization (RAM)
;                    sprite_label,        x,          y,      h, v, next, pal, tile
    INIT_SPRITE_VAR spr_meteor_left,  METEOR_L_X, METEOR_L_Y, 3, 3,  1,    1,  TILE_IDX_METEORS
    INIT_SPRITE_VAR spr_meteor_right, METEOR_R_X, METEOR_R_Y, 3, 3,  2,    1,  TILE_IDX_METEORS 
    INIT_SPRITE_VAR spr_clock_h1,     CLOCK_H1_X,  CLOCK_Y,   1, 2,  3,    2,  TILE_IDX_CLOCK 
    INIT_SPRITE_VAR spr_clock_h2,     CLOCK_H2_X,  CLOCK_Y,   1, 2,  4,    2,  TILE_IDX_CLOCK 
    INIT_SPRITE_VAR spr_clock_sep1, CLOCK_SEP1_X,  CLOCK_Y,   0, 2,  5,    2,  (TILE_IDX_CLOCK+CLOCK_SEP1_OFFSET) 
    INIT_SPRITE_VAR spr_clock_m1,     CLOCK_M1_X,  CLOCK_Y,   1, 2,  6,    2,  TILE_IDX_CLOCK
    INIT_SPRITE_VAR spr_clock_m2,     CLOCK_M2_X,  CLOCK_Y,   1, 2,  7,    2,  TILE_IDX_CLOCK
    INIT_SPRITE_VAR spr_clock_sep2, CLOCK_SEP2_X,  CLOCK_Y,   0, 2,  8,    2,  (TILE_IDX_CLOCK+CLOCK_SEP1_OFFSET)
    INIT_SPRITE_VAR spr_clock_s1,     CLOCK_S1_X,  CLOCK_Y,   1, 2,  9,    2,  TILE_IDX_CLOCK
    INIT_SPRITE_VAR spr_clock_s2,     CLOCK_S2_X,  CLOCK_Y,   1, 2,  0,    2,  TILE_IDX_CLOCK







MAIN_LOOP:
;========================MAIN loop start====================

    TST.W vblank_flag         ;Check if VBlank occurred
    BEQ MAIN_LOOP             ;Wait until flag is non-zero
    MOVE.W #0, vblank_flag    ;Clear flag for next frame
 
;--------------------Send data to VDP-------------------
        BSR.W Send_Scroll         ;Write scroll data to VDP
        BSR.W Send_SAT            ;Copy sprite attribute table to VDP
    
;--------------------Process events and logic-----------
        BSR.W Update_Scroll       ;Update scroll offsets in RAM
        BSR.W Animate_Meteors     ;Animate meteor sprites
        BSR.W Update_Clock        ;Update clock time and sprites
        BSR.W Read_Joypad         ;Read joypad

;========================MAIN loop end======================
    BRA MAIN_LOOP       ;Branch Always







;Subroutines
        include "inc\subroutines.asm"


;------------------Vertical Interrupt Handler start---------
VBlankHandler:
    
    MOVE.W #1, vblank_flag      ;VBlank occurred
    
    RTE                         ;Return from interrupt
;------------------Vertical Interrupt Handler end-----------




;-------------------------DATA------------------------------

;Palettes
; Palette 0: Background
; Palette 1: Meteors
; Palette 2: Clock
PALETTEDATA:
    include "data\palettedata.asm"
PALETTEDATA_END:
PALETTEDATA_SIZE EQU (PALETTEDATA_END-PALETTEDATA)

;Tiledata
TILEDATA:
    include "data\tiledata.asm"              ;Tiles: Background
TILEDATA_METEORS:    
    include "data\tiles_meteors.asm"         ;Sprite tiles: Meteors (576 tiles, 36 frames, 4x4 tiles per frame)
TILEDATA_CLOCK:    
    include "data\tiles_clock.asm"           ;Sprite tiles: Clock (66 tiles: 10 digits 2x3 + 2 separators 1x3)
TILEDATA_END:
TILEDATA_SIZE EQU (TILEDATA_END-TILEDATA)

;Base VRAM tile indices
TILE_IDX_METEORS    EQU    ((TILEDATA_METEORS-TILEDATA)/32) ;Base VRAM tile index for meteors
TILE_IDX_CLOCK      EQU     ((TILEDATA_CLOCK-TILEDATA)/32)  ;Base VRAM tile index for clock


;Tilemaps: B (128*28) -> A (128*28) -> Window (32*28)
MAPDATA:
    include "data\mapdata.asm"   
PLANE_B_TABLE_SIZE EQU (128*28*2)       ;128*28 tiles, 2 bytes each
PLANE_A_TABLE_SIZE EQU (128*28*2)       ;128*28 tiles, 2 bytes each
WINDOW_TABLE_SIZE EQU (32*28*2)   

;Sine lookup table 576 signed words (-15 to +15) for plane scrolling
SINE_LUT:
    include "data\sine_lut.asm"  
SINE_LUT_END:
SINE_LUT_SIZE   EQU     (SINE_LUT_END-SINE_LUT)

BCD_MUL6_TABLE
      ; 0-9
    DC.W $0000, $0006, $000C, $0012, $0018, $001E, $0024, $002A, $0030, $0036
    ; 10-19
    DC.W $0600, $0606, $060C, $0612, $0618, $061E, $0624, $062A, $0630, $0636
    ; 20-29
    DC.W $0C00, $0C06, $0C0C, $0C12, $0C18, $0C1E, $0C24, $0C2A, $0C30, $0C36
    ; 30-39
    DC.W $1200, $1206, $120C, $1212, $1218, $121E, $1224, $122A, $1230, $1236
    ; 40-49  
    DC.W $1800, $1806, $180C, $1812, $1818, $181E, $1824, $182A, $1830, $1836
    ; 50-59
    DC.W $1E00, $1E06, $1E0C, $1E12, $1E18, $1E1E, $1E24, $1E2A, $1E30, $1E36




;--------------------RAM Variables-------------------------
    ORG     RAM_BASE
    
vblank_flag         ds.w    1       ; 1 = Vblank triggered (cleared by main loop)

scroll_a_x          ds.w    1       ;Plane A horizontal offset
scroll_a_y          ds.w    1       ;Plane A vertical offset
scroll_b_x          ds.w    1       ;Plane B horizontal offset

scroll_b_cnt        ds.w    1       ;Plane B scroll counter
scroll_ax_cnt       ds.w    1       ;Plane A x scroll counter
scroll_ay_cnt       ds.w    1       ;Plane A y scroll counter

meteor_cnt          ds.w    1       ;Meteor frame delay counter
meteor_l_frame      ds.w    1       ;Left meteor frame (0 = idle, 1-35 = active)
meteor_r_frame      ds.w    1       ;Right meteor frame (0 = idle, 1-35 = active)

;-------------------SAT sprite table------------------------

SAT_START:

spr_meteor_left     ds.w    4       ; #0: Meteor (top-left)
spr_meteor_right    ds.w    4       ; #1: Meteor (top-right)

spr_clock_h1        ds.w    4       ; #2: Clock hours (tens)
spr_clock_h2        ds.w    4       ; #3: Clock hours (units)
spr_clock_sep1      ds.w    4       ; #4: Clock separator
spr_clock_m1        ds.w    4       ; #5: Clock minutes (tens)
spr_clock_m2        ds.w    4       ; #6: Clock minutes (units)
spr_clock_sep2      ds.w    4       ; #7: Clock separator
spr_clock_s1        ds.w    4       ; #8: Clock seconds (tens)
spr_clock_s2        ds.w    4       ; #9: Clock seconds (units)

SAT_END:
SAT_SIZE    EQU     (SAT_END-SAT_START)

spr_meteor_left_y   EQU  spr_meteor_left     ;spr_meteor_left Y position (+0)
spr_meteor_right_x  EQU  spr_meteor_right+6  ;spr_meteor_right X position (+6)


clock_counter       ds.b    1       ;1-second frame divider (60->0)
clock_hours         ds.b    1       ;Hours (0-23)
clock_minutes       ds.b    1       ;Minutes (0-59)
clock_seconds       ds.b    1       ;Seconds (0-59)

joypad_prev         ds.w    1       ;Old button state 



        END    START        ; last line of source




























*~Font name~Courier New~
*~Font size~14~
*~Tab type~1~
*~Tab size~4~
