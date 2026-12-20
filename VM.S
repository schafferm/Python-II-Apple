; Python ][ 0.95   NMOS 6502
; PC $06/07, stack depth X, values split across $2800/$2900
        ORG $7400
        CLD
        TSX
        STX SAVESP
        LDA #$00
        STA CAPTURE
        STA HANDHI
        STA OVCACHE
        STA LEVEL
        STA LOGTOP
        STA $14
        STA $16
        STA $18
        LDA $06
        STA SAVELO
        LDA $07
        STA SAVEHI
        LDX #$00
        TXA
        STA $06
        LDA #$80
        STA $07
NEXT    LDA $C000
        CMP #$83
        BNE GO
        BIT $C010
        LDA #$08
        JMP FAIL
GO      LDA #$00
        STA INTERVAL
        JSR FETCH
        CMP #$04
        BCS REGOP
        CMP #$02
        BNE NOTLOAD
        JMP LOAD
NOTLOAD BCS FASTSTORE
        CMP #$01
        BNE FASTHALT
        JMP PUSH
FASTSTORE JMP STORE
FASTHALT JMP HALT
REGOP   CMP #$1D
        BNE NOTNATIVE
        JMP BADOP
NOTNATIVE CMP #$1C
        BNE NOTROW
        JMP ROWOP
NOTROW  CMP #$22
        BNE OLDGO
        INC INTERVAL
        LDA #$07
OLDGO   NOP
        CMP #$1E
        BNE DIST27
        JMP MATHDIV
DIST27 NOP
        CMP #$1F
        BNE DIST28
        JMP MATHNUM
DIST28 NOP
        CMP #$20
        BNE DIST29
        JMP MATHPOW
DIST29 CMP #$36
        BCC BASEVM
        JMP EXTVM
BASEVM  CMP #$16
        BCS SKIPD
        PHA
        JSR MATHCHECK
        PLA
        CMP #$00
        BNE SKIPD
        JMP HALT
SKIPD   CMP #$04
        BNE SKIPE
        JMP ADD
SKIPE   CMP #$05
        BNE SKIPF
        JMP SUB
SKIPF   CMP #$06
        BNE SKIPG
        JMP MUL
SKIPG   CMP #$07
        BNE SKIPH
        JMP NUMBER
SKIPH   CMP #$08
        BNE SKIPI
        JMP TEXT
SKIPI   CMP #$09
        BNE SKIPJ
        JMP JUMP
SKIPJ   CMP #$0a
        BNE SKIPK
        JMP ZERO
SKIPK   CMP #$0b
        BNE SKIPL
        JMP LESS
SKIPL   CMP #$0c
        BNE SKIPM
        JMP EQUAL
SKIPM   CMP #$0d
        BNE SKIPN
        JMP FREE
SKIPN   CMP #$0E
        BNE SKIPO
        JMP DIVIDE
SKIPO   CMP #$0F
        BNE SKIPP
        JMP MODULO
SKIPP   CMP #$10
        BNE UNKNOWN
        JMP ASK
UNKNOWN CMP #$11
        BNE U18
        JMP FLIP
U18 CMP #$12
        BNE UNK18
        JMP LITSTR
UNK18    NOP
U19 CMP #$13
        BNE UNK19
        JMP LENGTH
UNK19    NOP
U20 CMP #$14
        BNE UNK20
        JMP TOSTR
UNK20    NOP
U21 CMP #$15
        BNE UNK21
        JMP TOINT
UNK21    NOP
U22 CMP #$16
        BNE UNK22
        JMP INVOKE
UNK22    NOP
U23 CMP #$17
        BNE UNK23
        JMP RETVAL
UNK23    NOP
U24 CMP #$1C
        BCS UNKNOWNB
        JMP OVER
UNKNOWNB CMP #$1C
        BNE BADOP
ROWOP   JSR FETCH
        STA ROW
        JSR FETCH
        STA ROWH
        JSR DBG
        JMP NEXT
BADOP   CMP #$1D
        BNE BADCODE
        JSR FETCH
        STA $1C
        JSR FETCH
        STA $1D
        JMP ($001C)
BADCODE CMP #$21
        BNE UNKN
        JSR POP
        JMP NEXT
UNKN    CMP #$23
        BNE NAPP
        JMP OVER
NAPP    CMP #$24
        BNE NOIN
        JMP INPROMPT
NOIN    CMP #$32
        BNE NCLEAR
        JSR FETCH
        STA HANDLO
        JSR FETCH
        STA HANDHI
        JSR FETCH
        STA HANDTYPE
        LDA LEVEL
        STA HANDLV
        STX HANDX
        JMP NEXT
NCLEAR  CMP #$33
        BNE NTRY
        LDA #$00
        STA HANDHI
        JMP NEXT
NTRY    CMP #$25
        BCC BADVM
        JMP OVER
BADVM   LDA #$01
        JMP FAIL
PUSH    JSR FETCH
        STA $2800,X
        JSR FETCH
        STA $2900,X
UP      LDA #$01
        STA $2D00,X
TAGUP   INX
        BNE MORE
        LDA #$03
        JMP FAIL
MORE    JMP NEXT
POP     DEX
        CPX #$FF
        BEQ EMPTY
        RTS
PAIR    JSR RAWPAIR
        LDA $2D00,X
        CMP #$01
        BEQ FAR1
        JMP TYPEERR
FAR1  NOP
        LDA $2CFF,X
        CMP #$01
        BEQ FAR2
        JMP TYPEERR
FAR2  NOP
        RTS
RAWPAIR JSR POP
        CPX #$00
        BEQ EMPTY
        RTS
EMPTY   LDA #$04
        JMP FAIL
LOOK    JSR FETCH
        TAY
        LDA $2C00,Y
        BNE FOUND
        LDA #$05
        JMP FAIL
FOUND   RTS
LOAD    JSR VISIBLE
        JSR ISCELL
        BCC OLDLOAD
        JMP EXPANDOBJ
OLDLOAD NOP
        LDA $2A00,Y
        STA $2800,X
        LDA $2B00,Y
        STA $2900,X
        LDA $2C00,Y
        STA $2D00,X
        JMP TAGUP
FREE    JSR LOOK
        LDA #$00
        STA $2C00,Y
        JMP NEXT
STORE   JSR POP
        JSR FETCH
        TAY
        JSR BACKUP
        JSR COMPACT
        LDA $2800,X
        STA $2A00,Y
        LDA $2900,X
        STA $2B00,Y
        LDA $2D00,X
        STA $2C00,Y
        JMP NEXT
ADD     JSR RAWPAIR
        LDA $2CFF,X
        CMP #$01
        BEQ FAR3
        JMP JOIN
FAR3  NOP
        CMP $2D00,X
        BEQ FAR4
        JMP TYPEERR
FAR4  NOP
        CLC
        LDA $27FF,X
        ADC $2800,X
        LDA $28FF,X
        ADC $2900,X
        BVS PROMADD
        JSR PLUS
        JMP NEXT
PROMADD INX
        LDA #$04
        JMP OVER
PLUS    CLC
        LDA $27FF,X
        ADC $2800,X
        STA $27FF,X
        LDA $28FF,X
        ADC $2900,X
        BVS RANGE
        STA $28FF,X
        RTS
SUB     JSR PAIR
        SEC
        LDA $27FF,X
        SBC $2800,X
        LDA $28FF,X
        SBC $2900,X
        BVC SUBOK
        INX
        LDA #$05
        JMP OVER
SUBOK   JSR MINUS
        JMP NEXT
MINUS   SEC
        LDA $27FF,X
        SBC $2800,X
        STA $27FF,X
        LDA $28FF,X
        SBC $2900,X
        BVS RANGE
        STA $28FF,X
        RTS
RANGE   JMP RANGEERR
        JMP FAIL
MUL     LDA #$06
        JMP OVER
NEG     SEC
        LDA #$00
        SBC LOW
        STA LOW
        LDA #$00
        SBC HIGH
        STA HIGH
        RTS
LESS    JSR PAIR
        SEC
        LDA $27FF,X
        SBC $2800,X
        LDA $28FF,X
        SBC $2900,X
        BVC COMP
        EOR #$80
COMP    BMI YES
        BPL NO
EQUAL   JSR EQPREP
        JSR EQPAIR
        LDA $27FF,X
        CMP $2800,X
        BNE NO
        LDA $28FF,X
        CMP $2900,X
        BEQ YES
NO      LDA #$00
        BEQ BOOL
YES     LDA #$01
BOOL    STA $27FF,X
        LDA #$00
        STA $28FF,X
        JMP NEXT
ZERO    JSR POP
        LDA $2D00,X
        CMP #$04
        BCC INTTEST
        STA $15
        LDY #$00
        LDA ($14),Y
        BNE FAR5
        JMP JUMP
FAR5  NOP
        JMP NOTZERO
INTTEST NOP
        LDA $2800,X
        ORA $2900,X
        BEQ JUMP
NOTZERO JSR FETCH
        JSR FETCH
        JMP NEXT
JUMP    JSR FETCH
        STA LOW
        JSR FETCH
        CMP #$80
        BCS VALID
        LDA #$02
        JMP FAIL
VALID   STA $07
        LDA LOW
        STA $06
        JMP NEXT
TEXT    JSR FETCH
        CMP #$00
        BNE FAR6
        JMP LINE
FAR6  NOP
        JSR CHAR
        JMP TEXT
NUMBER  JSR POP
        LDA $2D00,X
        CMP #$01
        BEQ FAR7
        CMP #$02
        BNE OBJSHOW
        LDA #$30
        JMP OVER
OBJSHOW CMP #$03
        BNE SHOBJ
        JMP SHNONE
SHOBJ   JMP SHOWOBJ
FAR7  NOP
FORMAT  NOP
        LDA $2800,X
        STA LOW
        LDA $2900,X
        STA HIGH
        BPL DIGITS
        JSR NEG
        LDA #$2D
        JSR CHAR
DIGITS  LDY #$04
        LDA #$00
        STA SEEN
PLACE   LDA #$30
        STA DIGIT
TRY     SEC
        LDA LOW
        SBC POWLO,Y
        STA TEMP
        LDA HIGH
        SBC POWHI,Y
        BCC FIN
        STA HIGH
        LDA TEMP
        STA LOW
        INC DIGIT
        JMP TRY
FIN     LDA DIGIT
        CMP #$30
        BNE EMIT
        CPY #$00
        BEQ EMIT
        BIT SEEN
        BPL CONT
EMIT    JSR CHAR
        LDA #$80
        STA SEEN
CONT    DEY
        BPL PLACE
        LDA CAPTURE
        BPL FAR8
        JMP FORMATTED
FAR8  NOP
        BEQ FAR9
        JMP $1003
FAR9  NOP
LINE    LDA INTERVAL
        BEQ NEWLINE
        LDA #$20
        BNE ENDOUT
NEWLINE LDA #$0D
ENDOUT  NOP
        JSR CHAR
        JMP NEXT
CHAR    BIT CAPTURE
        BPL FAR10
        JMP APPCHAR
FAR10  NOP
        STX TMPX
        STY TMPY
        ORA #$80
        LDY $21
        CPY #$50
        BNE WROM
        PHA
        JSR PRINT80
        PLA
        JMP WDONE
WROM    JSR $FDED
WDONE   NOP
        LDX TMPX
        LDY TMPY
        RTS
FAIL    STA ERR
        JSR CLEANFILE
        LDA #$00
        STA CAPTURE
        LDA HANDHI
        BEQ UNCAUGHT
        LDA ERR
        CMP #$08
        BEQ UNCAUGHT
        LDA HANDTYPE
        BEQ CAUGHT
        CMP ERR
        BNE UNCAUGHT
CAUGHT  JSR UNWINDEX
        LDX SAVESP
        TXS
        LDA HANDLO
        STA $06
        LDA HANDHI
        STA $07
        LDA #$00
        STA HANDHI
        LDX HANDX
        JMP NEXT
HANDLO  DFB $00
HANDHI  DFB $00
HANDTYPE DFB $00
UNCAUGHT JSR UNDOALL
        JSR DETAILERR
        LDA ERR
        CMP #$0A
        BCC UCODE
        LDA #$09
        STA ERR
UCODE   NOP
        JSR EXPLAIN
        LDA #$3F
        JSR CHAR
        LDA ERR
        ORA #$30
        JSR CHAR
        JSR WHERE
        LDA ERR
        SEC
        JMP RETURN
HALT    JSR CLEANFILE
        LDA #$00
        CLC
RETURN  LDX SAVESP
        TXS
        LDX SAVELO
        STX $06
        LDX SAVEHI
        STX $07
        RTS
POWLO   DFB $01,$0A,$64,$E8,$10
POWHI   DFB $00,$00,$00,$03,$27
SAVESP    DFB $00
SAVELO    DFB $00
SAVEHI    DFB $00
ERR    DFB $00
TMPX    DFB $00
TMPY    DFB $00
TEMP    DFB $00
DIGIT    DFB $00
SEEN    DFB $00
SIGN    DFB $00
HIGH    DFB $00
LOW    DFB $00
; Signed floor division. Magnitudes in LOW/HIGH and DENL/DENH.
MODULO  LDA #$01
        BNE DIVGO
DIVIDE  LDA #$00
DIVGO   STA MODE
        JSR PAIR
        LDA $2800,X
        STA LOW
        ORA $2900,X
        BNE NONZERO
        LDA #$07
        JMP FAIL
NONZERO LDA $2900,X
        STA HIGH
        STA DSIGN
        EOR $28FF,X
        STA SIGN
        BIT DSIGN
        BPL DENPOS
        JSR NEG
DENPOS  LDA LOW
        STA DENL
        LDA HIGH
        STA DENH
        LDA $27FF,X
        STA LOW
        LDA $28FF,X
        STA HIGH
        BPL NUMPOS
        JSR NEG
NUMPOS  LDA #$00
        STA RL
        STA RH
        LDY #$10
DLOOP   ASL LOW
        ROL HIGH
        ROL RL
        ROL RH
        SEC
        LDA RL
        SBC DENL
        STA TEMP
        LDA RH
        SBC DENH
        BCC DSKIP
        STA RH
        LDA TEMP
        STA RL
        INC LOW
DSKIP   DEY
        BNE DLOOP
        BIT SIGN
        BPL SELECT
        LDA RL
        ORA RH
        BEQ DNEG
        INC LOW
        BNE ADJUST
        INC HIGH
ADJUST  SEC
        LDA DENL
        SBC RL
        STA RL
        LDA DENH
        SBC RH
        STA RH
DNEG    JSR NEG
SELECT  LDA MODE
        BEQ QUOT
        LDA RL
        STA LOW
        LDA RH
        STA HIGH
        BIT DSIGN
        BPL DSTORE
        JSR NEG
        JMP DSTORE
QUOT    BIT SIGN
        BMI DSTORE
        LDA HIGH
        BPL DSTORE
        JMP RANGE
DSTORE  LDA LOW
        STA $27FF,X
        LDA HIGH
        STA $28FF,X
        JMP NEXT
MODE    DFB $00
DSIGN   DFB $00
DENL    DFB $00
DENH    DFB $00
RL      DFB $00
RH      DFB $00

FLIP    JSR RAWPAIR
        LDA $2D00,X
        LDY $2CFF,X
        STA $2CFF,X
        TYA
        STA $2D00,X
        LDA $2800,X
        LDY $27FF,X
        STA $27FF,X
        TYA
        STA $2800,X
        LDA $2900,X
        LDY $28FF,X
        STA $28FF,X
        TYA
        STA $2900,X
        JMP TAGUP

TYPEERR LDA #$09
        JMP FAIL
ALLOC   JSR CLEAREX
        LDY #$13
        LDA #$00
UNMARK  STA $2E30,Y
        DEY
        BPL UNMARK
        LDY #$00
GSCAN   LDA $2C00,Y
        BEQ GFREE
        JSR MARKOBJ
GFREE   INY
        BNE GSCAN
        LDY #$00
SSCAN   STY SCAN
        CPX SCAN
        BEQ CHOOSE
        LDA $2D00,Y
        JSR MARKOBJ
        INY
        JMP SSCAN
CHOOSE  LDY #$00
MARKLOG CPY LOGTOP
        BEQ CHOOSEPAGE
        LDA $2700,Y
        JSR MARKOBJ
        INY
        JMP MARKLOG
CHOOSEPAGE LDY #$36
TRYOBJ  LDA $2E00,Y
        ORA $2E80,Y
        BEQ ALLOCOK
        INY
        CPY #$44
        BNE TRYOBJ
        JMP MOREPAGES
ALLOCOK STY $15
        LDY #$FF
        LDA #$00
        STA ($14),Y
        INY
        STA ($14),Y
        RTS
MARKOBJ CMP #$30
        BCC MARKEND
        CMP #$44
        BCC MARKLOW
        JMP MARKHIGH
MARKLOW NOP
        STY SAVY
        TAY
        STA $2E00,Y
        JSR CHILDREN
        LDY SAVY
MARKEND RTS
LITSTR  JSR ALLOC
        LDA #$00
        STA STRLEN
STRNEXT JSR FETCH
        CMP #$00
        BEQ STREND
        INC STRLEN
        LDY STRLEN
        STA ($14),Y
        JMP STRNEXT
STREND  LDA STRLEN
        LDY #$00
        STA ($14),Y
        JSR INTERN
OBJUP   LDA $15
        STA $2D00,X
        JMP TAGUP
OBJARG  JSR POP
        LDA $2D00,X
        CMP #$30
        BCS FAR11
        JMP TYPEERR
FAR11  NOP
        STA $15
        LDY #$00
        LDA ($14),Y
        RTS
LENGTH  JSR OBJARG
        LDY #$FF
        PHA
        LDA ($14),Y
        CMP #$06
        PLA
        BCC LENN
        LSR A
LENN    NOP
        STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
SHOWOBJ STA $15
        LDY #$FF
        LDA ($14),Y
        BEQ FAR12
        LDA #$2F
        JMP OVER
FAR12  NOP
        INY
        LDA ($14),Y
        STA STRLEN
SHOWMORE CPY STRLEN
        BNE FAR13
        JMP LINE
FAR13  NOP
        INY
        LDA ($14),Y
        JSR CHAR
        JMP SHOWMORE
JOIN    JMP SQJOIN
SQCHECK LDA $2CFE,X
        JSR SQTYPE
        BCS SQMUL
        LDA $2CFF,X
        JSR SQTYPE
        BCS SQMUL
        LDA #$06
        JMP $1018
SQMUL   JSR ALLOC
        JMP SEQREP
TOSTR   JSR POP
        LDA $2D00,X
        CMP #$01
        BEQ FAR18
        JMP TEXTATOM
FAR18  NOP
        JSR ALLOC
        LDA #$80
        STA CAPTURE
        JMP FORMAT
APPCHAR STY SAVY
        PHA
        LDY #$00
        LDA ($14),Y
        CLC
        ADC #$01
        STA ($14),Y
        TAY
        PLA
        STA ($14),Y
        LDY SAVY
        RTS
FORMATTED LDA #$00
        STA CAPTURE
        JMP OBJUP
TOINT   JSR POP
        LDA $2D00,X
        CMP #$01
        BNE FAR19
        JMP UP
FAR19  NOP
        STA $15
        LDY #$FF
        LDA ($14),Y
        BEQ FAR20
        JMP TYPEERR
FAR20  NOP
        INY
        LDA ($14),Y
        CMP #$50
        BCC FAR21
        JMP TYPEERR
FAR21  NOP
        TAY
        LDA #$00
        STA $2000,Y
COPYINT CPY #$00
        BEQ GOTINT
        LDA ($14),Y
        STA $1FFF,Y
        DEY
        JMP COPYINT
GOTINT  STX RESTX
        INC INPUTTING
        JMP RESPONSE
CAPTURE   DFB $00
STRLEN   DFB $00
SCAN   DFB $00
SAVY   DFB $00

; VM calls save return addresses separately from the processor stack
INVOKE  JSR SAVEFRAME
        JMP JUMP
SAVEFRAME LDY LEVEL
        CPY #$40
        BCC FAR22
        JMP TYPEERR
FAR22  NOP
        LDA ROW
        STA $23C0,Y
        LDA ROWH
        STA $2F00,Y
        LDA LOGTOP
        STA $2380,Y
        CLC
        LDA $06
        ADC #$02
        STA $2300,Y
        LDA $07
        ADC #$00
        STA $2340,Y
        INC LEVEL
        RTS
BACKUP  LDA LEVEL
        BEQ BKEND
        STY SLOTID
        LDY LOGTOP
        STX REGX
        LDX LEVEL
SEARCH  TYA
        CMP $237F,X
        BEQ FIRSTWRITE
        DEY
        LDA $2400,Y
        CMP SLOTID
        BNE SEARCH
        BEQ BKDONE
FIRSTWRITE LDY LOGTOP
        CPY #$FF
        BCC FAR23
        JMP TYPEERR
FAR23  NOP
        INC LOGTOP
        LDX SLOTID
        TXA
        STA $2400,Y
        LDA $2A00,X
        STA $2500,Y
        LDA $2B00,X
        STA $2600,Y
        LDA $2C00,X
        STA $2700,Y
BKDONE  LDY SLOTID
        LDX REGX
BKEND   RTS
UNDOALL LDA LEVEL
        BEQ BKEND
        JSR RESTORE
        JMP UNDOALL
RETVAL  JSR RETURNEX
        JSR RESTORE
        LDY LEVEL
        LDA $23C0,Y
        STA ROW
        LDA $2F00,Y
        STA ROWH
        JMP NEXT
RESTORE STX REGX
        DEC LEVEL
        LDX LEVEL
        LDA $2300,X
        STA $06
        LDA $2340,X
        STA $07
        LDA $2380,X
        STA BASELOG
        LDY LOGTOP
RESTVAR CPY BASELOG
        BEQ RESTDONE
        DEY
        LDX $2400,Y
        LDA $2500,Y
        STA $2A00,X
        LDA $2600,Y
        STA $2B00,X
        LDA $2700,Y
        STA $2C00,X
        JMP RESTVAR
RESTDONE STY LOGTOP
        LDX REGX
        RTS
LEVEL   DFB $00
LOGTOP   DFB $00
SLOTID   DFB $00
REGX   DFB $00
BASELOG   DFB $00

MATHDIV JSR REQUIRE
        JMP $44C0
MATHNUM JSR REQUIRE
        JMP $44C3
MATHPOW JSR REQUIRE
        JMP $44C6
REQUIRE LDA $2E83
        BNE DIST30
        JMP TYPEERR
DIST30 NOP
        RTS
MATHCHECK CMP #$07
        BEQ SINGLEFP
        CMP #$14
        BEQ SINGLEFP
        CMP #$15
        BEQ SINGLEFP
        CMP #$04
        BCC SKIPFP
        CMP #$07
        BCC DOUBLEFP
        CMP #$0B
        BCC SKIPFP
        CMP #$0D
        BCS SKIPFP
DOUBLEFP LDA $2CFE,X
        JSR ISFLOAT
        BEQ HANDLEFP
SINGLEFP LDA $2CFF,X
        JSR ISFLOAT
        BNE SKIPFP
HANDLEFP PLA
        PLA
        PLA
        PHA
        JSR REQUIRE
        PLA
        JMP $44C9
SKIPFP  RTS
ISFLOAT CMP #$30
        BCC NOTFLOAT
        CMP #$B4
        BCS NOTFLOAT
        STA $17
        LDY #$FF
        LDA ($16),Y
        CMP #$07
        BNE FLOATCHECK
        PLA
        PLA
        PLA
        PLA
        PLA
        JMP OVER
FLOATCHECK CMP #$02
        RTS
NOTFLOAT LDA #$01
        RTS
INTERVAL DFB $00
; Load a collection overlay once per run and preserve VM stack depth.
OVER    STA OVOP
        STX OVX
        LDA OVCACHE
        BNE OVREADY
        LDX #$09
OVNAME  LDA OVFILE,X
        STA $1B00,X
        DEX
        BPL OVNAME
        LDX #$00
        JSR CACHEOPEN
        LDA #$0B
        JSR GETDATA
        JSR SHUT
        LDA GOTH
        CMP #$0B
        BEQ OVOK
        JMP TYPEERR
OVOK    INC OVCACHE
OVREADY LDX OVX
        LDA OVOP
        JMP $1000
OVFILE  DFB $09,$54,$59,$50,$45,$53,$2E,$42,$49,$4E
OVOP    DFB $00
OVX     DFB $00
OVCACHE DFB $00
; Mixed collections are flat. Preserve string elements while scanning roots.
CHILDREN LDA $1C
        PHA
        LDA $1D
        PHA
        STY $1D
        LDY #$00
        STY $1C
        DEY
        LDA ($1C),Y
        CMP #$07
        BCS KIDEND
        CMP #$03
        BCC KIDEND
        INY
        LDA ($1C),Y
        ORA #$40
        TAY
KID     CPY #$40
        BEQ KIDEND
        LDA ($1C),Y
        CMP #$30
        BCC NEXKID
        STY KPOS
        TAY
        JSR CHECKMARK
        BNE OLDMARK
        LDA KPOS
        PHA
        JSR CHILDREN
        PLA
        TAY
        JMP NEXKID
OLDMARK LDY KPOS
NEXKID  DEY
        JMP KID
KIDEND  PLA
        STA $1D
        PLA
        STA $1C
        RTS
KPOS    DFB $00
CACHEOPEN JMP OPENIT
ALTARGS CPX #$02
        BNE ALTERR
        LDA $3C04
        CMP #$46
        BNE ALTERR
        LDA $1C
        CMP #$10
        BNE ALTREAD
        LDA PARAMS
        CMP #$01
        BNE ALTERR
        LDX #$80
        BNE ALTEMIT
ALTREAD CMP #$1B
        BNE ALTERR
        LDA PARAMS
        CMP #$02
        BNE ALTERR
        LDX #$83
ALTEMIT LDA #$1D
        JSR PUT
        TXA
        JSR PUT
        LDA #$3C
        JMP PUT
ALTERR  JMP SYNTAX
