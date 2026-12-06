;-----------------------Equates-----------------------------
RAM_SIZE            EQU     $00010000               ;64KB RAM size
RAM_BASE            EQU     $00FF0000               ;RAM base address
STACK_TOP           EQU     RAM_SIZE+RAM_BASE       ;Stack top address (end of RAM)
VDP_DATA_PORT       EQU     $C00000                 ;VDP data port address
VDP_CONTROL_PORT    EQU     $C00004                 ;VDP control port address
IO_DATA1_PORT       EQU     $A10003                 ;Joypad 1 data port
IO_CTRL1_PORT       EQU     $A10009                 ;Joypad 1 control port

;VDP
VDPREG_MODE1        EQU     $8000                   ;Mode register 1
VDPREG_MODE2        EQU     $8100                   ; Mode register #2
VDPREG_MODE3        EQU     $8B00                   ; Mode register #3
VDPREG_MODE4        EQU     $8C00                   ; Mode register #4

VDPREG_PLANEA       EQU     $8200                   ; Plane A table address
VDPREG_PLANEB       EQU     $8400                   ; Plane B table address
VDPREG_SPRITE       EQU     $8500                   ; Sprite table address
VDPREG_WINDOW       EQU     $8300                   ; Window table address
VDPREG_HSCROLL      EQU     $8D00                   ; HScroll table address

VDPREG_SIZE         EQU     $9000                   ; Plane A and B size
VDPREG_WINX         EQU     $9100                   ; Window X split position
VDPREG_WINY         EQU     $9200                   ; Window Y split position
VDPREG_INCR         EQU     $8F00                   ; Autoincrement
VDPREG_BGCOL        EQU     $8700                   ; Background color
VDPREG_HRATE        EQU     $8A00                   ; HBlank interrupt rate

PLANEA_ADDR         EQU     $A000                   ;Plane A VRAM base address
PLANEB_ADDR         EQU     $C000                   ;Plane B VRAM base address
WINDOW_ADDR         EQU     $E000                   ;Window plane VRAM base address
SPRITE_TABLE_ADDR   EQU     $E800                   ;Sprite table VRAM base address
HSCROLL_TABLE_ADDR  EQU     $F000                   ;Hscroll table VRAM base address
    
VRAM_SIZE           EQU     65536                   ;VRAM size
CRAM_SIZE           EQU     128                     ;CRAM size
VSRAM_SIZE          EQU     80                      ;VSRAM size

;Scroll counters & dividers
SCROLL_B_DIV        EQU     4                       ;Plane B scroll divider
SCROLL_AX_DIV       EQU     1                       ;Plane A x-scroll divider
SCROLL_AY_DIV       EQU     2                       ;Plane A y-scroll divider



;Meteor sprite constants
METEOR_FRAME_COUNT  EQU     35                      ;Max animation frame index (0-35)

METEOR_L_X          EQU     128+35                  ;Left meteor start X
METEOR_L_Y          EQU     128+3                   ;Left meteor start Y
METEOR_R_X          EQU     128+225                 ;Right meteor start X
METEOR_R_Y          EQU     128+50                  ;Right meteor start Y


;Clock sprite constants
CLOCK_DIGIT_TILES   EQU     6                       ;2x3 tiles per digit (0-9 = 60 tiles)
CLOCK_SEP_TILES     EQU     3                       ;1x3 tiles per separator
CLOCK_SEP1_OFFSET   EQU     60                      ;Offset to 1st separator
CLOCK_SEP2_OFFSET   EQU     63                      ;Offset to 2nd separator

CLOCK_X             EQU     128+136                 ;Starting X for hours tens (h1)
CLOCK_Y             EQU     128+2                   ;Common Y for all clock sprites

CLOCK_DIGIT_W       EQU     16                      ;Digit width in pixels
CLOCK_SEP_W         EQU     8                       ;Separator width in pixels

CLOCK_H1_X          EQU     CLOCK_X 
CLOCK_H2_X          EQU     CLOCK_H1_X+CLOCK_DIGIT_W
CLOCK_SEP1_X        EQU     CLOCK_H2_X+CLOCK_DIGIT_W
CLOCK_M1_X          EQU     CLOCK_SEP1_X+CLOCK_SEP_W
CLOCK_M2_X          EQU     CLOCK_M1_X+CLOCK_DIGIT_W
CLOCK_SEP2_X        EQU     CLOCK_M2_X+CLOCK_DIGIT_W
CLOCK_S1_X          EQU     CLOCK_SEP2_X+CLOCK_SEP_W
CLOCK_S2_X          EQU     CLOCK_S1_X+CLOCK_DIGIT_W

;Buttons
BTN_UP              EQU     0                       ;Up button bit
BTN_DOWN            EQU     1                       ;Down button bit
BTN_LEFT            EQU     2                       ;Left button bit
BTN_RIGHT           EQU     3                       ;Right button bit














