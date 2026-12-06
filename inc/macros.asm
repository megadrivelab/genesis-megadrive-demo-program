;SET_VRAM_WR_ADDR #$addr ($FFFF max) (d0)
;   0000_0000 0000_0000 A15A14A13A12_A11A10A9A8 A7A6A5A4_A3A2A1A0 ->
;-> 01A13A12_A11A10A9A8 A7A6A5A4_A3A2A1A0 0000_0000 0000_00A14A15       
SET_VRAM_WR_ADDR MACRO      ;VRAM write command
    MOVE.L \1, d0           ;Loading address into d0
    ROL.L #2, d0            ;Rotate left by 2 (Long)
    ADDQ.W #1, d0           ;Add 1 to d0
    ROR.W #2, d0            ;Rotate right by 2 (Word)
    SWAP d0                 ;Swap d0 words
    MOVE.L d0, (a6)         ;Write to VDP Control Port
    ENDM
    
;SET_CRAM_WR_ADDR #$addr ($7F max) (d0)
;   0000_0000 0000_0000 0000_0000 0A6A5A4_A3A1A0 ->
;-> 1100_0000 0A6A5A4_A3A2A1A0 0000_0000 0000_0000
SET_CRAM_WR_ADDR MACRO          ;CRAM write command
    MOVE.L \1, d0               ;Loading address into D0
    ORI.W #$C000, d0            ;Set bits 30,31 for CRAM write command
    SWAP d0                     ;Swap D0 words
    MOVE.L d0, (a6)             ;Write to VDP Control Port 
    ENDM    
    
;SET_VSRAM_WR_ADDR #$addr ($4F max) (d0)
;   0000_0000 0000_0000 0000_0000 0A6A5A4_A3A1A0 ->
;-> 0100_0000 0A6A5A4_A3A2A1A0 0000_0000 0001_0000
SET_VSRAM_WR_ADDR MACRO         ;VSRAM write command
    MOVE.L \1, d0               ;Loading address into D0
    SWAP d0                     ;Swap D0 words
    ORI.L #$40000010, d0        ;Set bits 30,4 for VSRAM write command
    MOVE.L d0, (a6)             ;Write to VDP Control Port 
    ENDM      
  
;DELAY #ms (max ~10 000 000ms) (d0)
DELAY MACRO                     ;Delay for milliseconds
    MOVE.L \1*425, d0           ;Load loop counter (425 cycles ~ 1ms)
.delayLoop\@
    SUBQ.L #1, d0               ;Decrement counter
    BNE .delayLoop\@            ;Branch if not zero
    ENDM


;VDP_INIT (d0,d1,d2)(a0)
;Initialize VDP and load initial data into VRAM    
VDP_INIT MACRO
 ;(Set VDP reg -> VDP_CONTROL_PORT)
    MOVE.W #VDPREG_MODE1|%00000100, (a6)                  ;(b2 - (1) normal operation)
    MOVE.W #VDPREG_MODE2|%01100100, (a6)                  ;(b6 - (1) Enable display), (b2 - (1) Mega Drive (mode 5) display), (b5 - enable vertical interrupts)
    MOVE.W #VDPREG_MODE3|%00000000, (a6)                  ;V/H scroll full screen
    MOVE.W #VDPREG_MODE4|%00000000, (a6)                  ;256 pixel (32 cell) wide mode (H32 mode)
    MOVE.W #VDPREG_BGCOL|%00000000, (a6)                  ;Background Colour: Palette 0, Colour 0
    MOVE.W #VDPREG_HRATE|%00000000, (a6)                  ;Number of scanlines between horizontal interrupts
    MOVE.W #VDPREG_SIZE|%00000011, (a6)                   ;Plane A,B size H128*V32 cells
    MOVE.W #VDPREG_INCR|%00000010, (a6)                   ;Auto-Increment Value 2
    MOVE.W #VDPREG_WINX|%00000000, (a6)                   ;Window Plane Horizontal Position, Not used 
    MOVE.W #VDPREG_WINY|%10010000, (a6)                   ;Window Plane Vertical Position, (b7 - (1) Draw from VP to bottom edge of screen), (VP=16) in units of 8 pixels
    MOVE.W #VDPREG_PLANEA|(PLANEA_ADDR>>10), (a6)         ;Plane A VRAM base address 
    MOVE.W #VDPREG_PLANEB|(PLANEB_ADDR>>13), (a6)         ;Plane B VRAM base address 
    MOVE.W #VDPREG_WINDOW|(WINDOW_ADDR>>10), (a6)         ;Window Plane VRAM base address
    MOVE.W #VDPREG_SPRITE|(SPRITE_TABLE_ADDR>>9), (a6)    ;Sprite VRAM base address
    MOVE.W #VDPREG_HSCROLL|(HSCROLL_TABLE_ADDR>>10), (a6) ;Horizontal scroll table VRAM base address

                            ;Clear VDP memory
                            
 ;Clear VRAM
    SET_VRAM_WR_ADDR #$0000                ;VRAM write command
    MOVEQ #0, d1                           ;Clear d1
    MOVE.W #(VRAM_SIZE/4)-1, d2            ;Loop counter = number of long words - 1
.ClearVram                                 ;VRAM clear loop
    MOVE.L d1, (a5)                        ;Write 0 to VDP data port
    DBF d2, .ClearVram                     ;Repeat until d2 = -1

 ;Clear CRAM
    SET_CRAM_WR_ADDR #$00                  ;CRAM write command
    MOVE.W #(CRAM_SIZE/4)-1, d2            ;d2 = loop counter
.ClearCram                                 ;CRAM clear loop
    MOVE.L d1, (a5)                        ;Write 0 to VDP data port
    DBF d2, .ClearCram                     ;Repeat until d2 = -1

 ;Clear VSRAM
    SET_VSRAM_WR_ADDR #$00                 ;VSRAM write command
    MOVE.W #(VSRAM_SIZE/4)-1, d2           ;d2 = loop counter
.ClearVSram                                ;VSRAM clear loop
    MOVE.L d1, (a5)                        ;Write 0 to VDP data port
    DBF d2, .ClearVSram                    ;Repeat until d2 = -1

                            ;Writing data
                            
 ;Writing data to CRAM
    SET_CRAM_WR_ADDR #$00                  ;Write to CRAM
    LEA PALETTEDATA, a0                    ;Load data address into a0
    MOVE.W #(PALETTEDATA_SIZE / 2)-1, d1   ;d1 = loop counter
.CramWriteLoop
    MOVE.W (a0)+, (a5)                     ;Send data to VDP
    DBF d1, .CramWriteLoop                 ;Repeat until d1 = -1


 ;Writing tile data to VRAM
    SET_VRAM_WR_ADDR #$0000                ;VRAM write command
    LEA TILEDATA, a0                       ;Load data address into a0
    MOVE.W #(TILEDATA_SIZE / 4)-1, d1      ;d1 = loop counter
.TiledataWriteLoop                         ;VRAM write loop
    MOVE.L (a0)+, (a5)                     ;Send data to VDP
    DBF d1, .TiledataWriteLoop             ;Repeat until d1 = -1

 ;Writing tilemaps to VRAM
    SET_VRAM_WR_ADDR #PLANEB_ADDR          ;VRAM write command for Plane B name table
    LEA MAPDATA, a0                        ;Load data address into a0
    MOVE.W #(PLANE_B_TABLE_SIZE / 4)-1, d1 ;d1 = loop counter
.PlaneBWriteLoop                           ;VRAM write loop
    MOVE.L (a0)+, (a5)                     ;Send data to VDP
    DBF d1, .PlaneBWriteLoop               ;Repeat until d1 = -1
 
    SET_VRAM_WR_ADDR #PLANEA_ADDR          ;VRAM write command for Plane A name table    
    MOVE.W #(PLANE_A_TABLE_SIZE / 4)-1, d1 ;d1 = loop counter
.PlaneAWriteLoop                           ;VRAM write loop
    MOVE.L (a0)+, (a5)                     ;Send data to VDP
    DBF d1, .PlaneAWriteLoop               ;Repeat until d1 = -1 

    SET_VRAM_WR_ADDR #WINDOW_ADDR          ;VRAM write command  for Window name table  
    MOVE.W #(WINDOW_TABLE_SIZE / 4)-1, d1  ;d1 = loop counter
.WindowPlaneWriteLoop                      ;VRAM write loop
    MOVE.L (a0)+, (a5)                     ;Send data to VDP
    DBF d1, .WindowPlaneWriteLoop          ;Repeat until d1 = -1 
    ENDM 
    

;TMSS_UNLOCK
TMSS_UNLOCK MACRO
    MOVE.B $00A10001, d0      ;Read hardware version
    ANDI.B #$0F, d0           ;Mask version bits (D3-D0)
    BEQ .Skip                 ;Skip if revision 0
    MOVE.L #'SEGA', $00A14000 ;Unlock VDP
.Skip 
    ENDM


;CLEAR_RAM  (d0,d1)(a0)
CLEAR_RAM MACRO                     ;Clears full main RAM
    LEA RAM_BASE, a0                ;Load RAM start address into a0
    MOVEQ #0, d0                    ;Clear d0
    MOVE.W #(RAM_SIZE / 4)-1, d1    ;d1 = loop counter
.ClearRamLoop
    MOVE.L d0, (a0)+                ;Write to  RAM
    DBF d1, .ClearRamLoop           ;Repeat until d1 = -1
    ENDM


;INIT_SPRITE_VAR sprite_label, x_pos(0-511), y_pos(0-1023), h_size(0-3), v_size(0-3), next_sprite_num, palette_num(0-3), tile_num
INIT_SPRITE_VAR MACRO
    MOVE.W #\3, \1                               ;Set Y position
    MOVE.W #\2, (\1 + 6)                         ;Set X position
    MOVE.B #\6, (\1 + 3)                         ;Set next sprite link
    MOVE.B #(\5 + (\4 << 2)), (\1 + 2)           ;Set sprite size (H and V)
    MOVE.W #($8000 + (\7 << 13) + \8), (\1 + 4)  ;Set priority, palette, and tile index
    ENDM


;SET_METEOR_FRAME sprite_label, frame_var (d0)
SET_METEOR_FRAME MACRO
    MOVE.W \2, d0                ;Load frame number (0-35)
    LSL.W #4, d0                 ;Multiply by 16 (4x4 tiles per frame)
    ADD.W #TILE_IDX_METEORS, d0  ;Add base meteor VRAM tile
    ANDI.W #$F800, (\1 + 4)      ;Clear old tile index
    OR.W d0, (\1 + 4)            ;Write new tile index to SAT
    ENDM



;SET_CLOCK_SPR_TILE sprite_label, tile_offset
;Sets tile index for a clock sprite in SAT
SET_CLOCK_SPR_TILE MACRO
    MOVE.W \2, d0               ;Tile offset -> d0
    ADDI.W #TILE_IDX_CLOCK, d0  ;Add base clock VRAM tile index
    ANDI.W #$F800, (\1 + 4)     ;Clear old tile index
    OR.W d0, (\1 + 4)           ;Write new tile index to SAT
    ENDM


;SET_SPRITE_LINK sprite_label, next_index
SET_SPRITE_LINK MACRO
    MOVE.B \2, 3+\1             ;Write next sprite index
    ENDM

























    
    