        ORG $9C00
; After a large edit clears bindings the compact cells can stage 3 KB.
CELLSTAGE SEC
        SBC #$BF
        STA $11
        PLA
        STA $C005
        STA ($10),Y
        STA $C004
        JMP CELLUNDO
CELLREAD SEC
        SBC #$BF
        STA $11
        JSR ASTAGE
CELLUNDO PHA
        LDA $11
        CLC
        ADC #$BF
        STA $11
        PLA
        RTS
; A name followed by '(' selects a builtin. Ordinary names retain their context.
NEWCTOR LDY #$00
BNSTART LDX CUR
BNMATCH LDA BNTABLE,Y
        BEQ BNOPEN
        LDA $2000,X
        JSR UPPER
        CMP BNTABLE,Y
        BNE BNSKIP
        INX
        INY
        BNE BNMATCH
BNOPEN  LDA $2000,X
        CMP #$20
        BNE BNCHECK
        INX
        BNE BNOPEN
BNCHECK CMP #$28
        BEQ BNFOUND
BNSKIP  LDA BNTABLE,Y
        INY
        CMP #$00
        BNE BNSKIP
        INY
        LDA BNTABLE,Y
        BNE BNSTART
        JMP PEEK
BNFOUND STX CUR
        INY
        LDA BNTABLE,Y
        CMP #$01
        BNE BNNODICT
        INC CUR
        JMP MAKEKW
BNNODICT STA BNOP
        PLA
        PLA
        LDA BNOP
        CMP #$02
        BNE BNNORANGE
        JMP MAKEVEC
BNNORANGE INC CUR
        PHA
        JSR PEEK
        CMP #$29
        BNE BNFIRST
        PLA
        INC CUR
        CMP #$68
        BEQ BNEMPTY
        CMP #$69
        BNE BNERR
        LDA #$2B
        BNE BNZERO
BNEMPTY LDA #$18
BNZERO  JSR PUT
        LDA #$00
        JMP PUT
BNERR   JMP SYNTAX
BNFIRST JSR EXPR
        JSR PEEK
        CMP #$2C
        BEQ BNPAIR
        PLA
        CMP #$6A
        BEQ BNERR
        CMP #$6B
        BNE BNSINGLE
        JSR PUSHZERO
        LDA #$6B
BNSINGLE CMP #$6C
        BNE BNINT
        JSR AUTOMATH
        LDA #$6C
BNINT   CMP #$6D
        BNE BNEND
        LDA #$15
BNEND   PHA
        JSR RIGHT
        PLA
        JMP PUT
BNPAIR  INC CUR
        PLA
        CMP #$6A
        BEQ BNSECOND
        CMP #$6D
        BEQ BNSECOND
        CMP #$6B
        BNE BNERR
        JSR PEEK
        LDX CUR
        LDY #$00
BNKEY   LDA $2000,X
        JSR UPPER
        CMP BNSTARTKEY,Y
        BNE BNPOS
        INX
        INY
        CPY #$06
        BNE BNKEY
        STX CUR
BNPOS   LDA #$6B
BNSECOND PHA
        JSR EXPR
        JMP BNEND2
BNEND2  JSR RIGHT
        PLA
        JMP PUT
BNOP    DFB $00
BNSTARTKEY DFB $53,$54,$41,$52,$54,$3D
BNTABLE DFB $44,$49,$43,$54,$00,$01,$52,$41,$4E,$47,$45,$00,$02,$4C,$49,$53,$54,$00,$68,$54,$55,$50,$4C,$45,$00,$69,$5A,$49,$50,$00,$6A,$45,$4E,$55,$4D,$45,$52,$41,$54,$45,$00,$6B,$46,$4C,$4F,$41,$54,$00,$6C,$49,$4E,$54,$00,$6D,$4F,$52,$44,$00,$6E,$43,$48,$52,$00,$6F,$42,$4F,$4F,$4C,$00,$70,$53,$4F,$52,$54,$45,$44,$00,$71,$00
BITOR JSR BITXOR
BITORLOOP JSR PEEK
        CMP #$7C
        BNE BITOREND
        INC CUR
        JSR BITXOR
        LDA #$72
        JSR PUT
        JMP BITORLOOP
BITOREND RTS
BITXOR JSR BITAND
BITXORLOOP JSR PEEK
        CMP #$5E
        BNE BITXOREND
        INC CUR
        JSR BITAND
        LDA #$73
        JSR PUT
        JMP BITXORLOOP
BITXOREND RTS
BITAND JSR BITSHIFT
BITANDLOOP JSR PEEK
        CMP #$26
        BNE BITANDEND
        INC CUR
        JSR BITSHIFT
        LDA #$74
        JSR PUT
        JMP BITANDLOOP
BITANDEND RTS
BITSHIFT JSR ARITH
BVSNEXT  JSR PEEK
        CMP #$3C
        BEQ BSHIFTOK
        CMP #$3E
        BNE BSSTOP
BSHIFTOK LDX CUR
        CMP $2001,X
        BNE BSSTOP
        CMP #$3E
        LDA #$75
        ADC #$00
        PHA
        INC CUR
        INC CUR
        JSR ARITH
        PLA
        JSR PUT
        JMP BVSNEXT
BSSTOP  RTS
BUILTINVM CMP #$72
        BCS BVBIT
        JMP BVSEQ
BVBIT   JSR PAIR
        DEX
        LDA OVOP
        CMP #$75
        BCS BVSHIFT
        LDY #$02
BVBLOOP LDA OVOP
        CMP #$72
        BEQ BVOR
        CMP #$73
        BEQ BVXOR
        LDA $2800,X
        AND $2801,X
        JMP BVSAVE
BVOR    LDA $2800,X
        ORA $2801,X
        JMP BVSAVE
BVXOR   LDA $2800,X
        EOR $2801,X
BVSAVE  STA $2800,X
        DEY
        BEQ BVHRET
        LDA $2800,X
        PHA
        LDA $2900,X
        STA $2800,X
        LDA $2901,X
        STA $2801,X
        JSR BVHIGH
        LDA $2800,X
        STA $2900,X
        PLA
        STA $2800,X
BVUP    JMP UP
BVHRET  RTS
BVHIGH  JMP BVBLOOP
BVSHIFT LDA $2901,X
        BNE BVBAD
        LDY $2801,X
        BEQ BVUP
BVSLP   LDA OVOP
        CMP #$75
        BNE BVRIGHT
        LDA $2900,X
        ASL A
        EOR $2900,X
        BMI BVOV
        ASL $2800,X
        ROL $2900,X
        JMP BVCONT
BVRIGHT LDA $2900,X
        ASL A
        ROR $2900,X
        ROR $2800,X
BVCONT  DEY
        BNE BVSLP
        JMP UP
BVOV    JMP RANGEERR
BVBAD   JMP TYPEERR
BVSEQ   CMP #$6C
        BNE BVNFC
        JMP $44CF
BVNFC   CMP #$6D
        BNE BVNI
        JMP BVBASE
BVNI    CMP #$6E
        BNE BVNC
        JSR OBJARG
        CMP #$01
        BNE BVFAIL
        LDY #$FF
        LDA ($14),Y
        BNE BVFAIL
        LDY #$01
        LDA ($14),Y
        STA $2800,X
        DEY
        TYA
        STA $2900,X
        JMP UP
BVNC    CMP #$6F
        BNE BVNB
        JSR POP
        LDA $2D00,X
        CMP #$01
        BNE BVFAIL
        LDA $2900,X
        BNE BVFAIL
        LDA $2800,X
        BMI BVFAIL
        JSR BVCHAR
        JMP OBJUP
BVNB    CMP #$70
        BNE BVINIT
        LDA #$38
        JMP LOGCHECK
BVFAIL  JMP TYPEERR
BVCHAR  PHA
        JSR ALLOC
        LDY #$01
        PLA
        STA ($14),Y
        DEY
        LDA #$01
        STA ($14),Y
        RTS
; Keep the arguments, output list and partial pair rooted above the stack.
BVINIT  STX BVTOP
        CPX #$F9
        BCS BVFAIL
        DEX
        LDA OVOP
        CMP #$6B
        BEQ BVENUM
        CMP #$6A
        BNE BVONE
        JSR BVINFO
        STA BVCOUNT
        DEX
        STX BVSTART
        JSR BVINFO
        CMP BVCOUNT
        BCS BVREADY
        BCC BVLEN
BVENUM  LDA $2D00,X
        CMP #$01
        BNE BVFAIL
        LDA $2800,X
        STA BVINDEX
        LDA $2900,X
        STA BVINDEXH
        DEX
BVONE   STX BVSTART
        JSR BVINFO
BVLEN   STA BVCOUNT
BVREADY LDX BVTOP
        LDA #$00
        STA BVI
        LDA #$01
        LDY OVOP
        CPY #$69
        BNE BVALLOC
        LDA #$04
BVALLOC JSR BVNEW
        STA BVDEST
BVLOOP  LDA BVI
        CMP BVCOUNT
        BCC BVITEM
        LDX BVSTART
        LDA BVDEST
        STA $15
        LDY OVOP
        CPY #$71
        BNE BVDONE
        JMP BVSORT
BVDONE  JMP OBJUP
BVITEM  INC BVI
        LDX BVTOP
        INX
        LDA OVOP
        CMP #$6A
        BEQ BVPAIR
        CMP #$6B
        BEQ BVPAIR
        JSR BVFIRST
        JMP BVAPP
BVPAIR  LDA #$04
        JSR BVNEW
        STA BVPAIRID
        INX
        LDA OVOP
        CMP #$6A
        BEQ BVA
        LDA BVINDEX
        STA $2800,X
        LDA BVINDEXH
        STA $2900,X
        LDA #$01
        STA $2D00,X
        INC BVINDEX
        BNE BVAOK
        INC BVINDEXH
        JMP BVAOK
BVA     JSR BVFIRST
BVAOK   LDA BVPAIRID
        JSR BVADD
        LDY BVSTART
        LDA OVOP
        CMP #$6B
        BEQ BVB
        INY
BVB     JSR BVGET
        LDA BVPAIRID
        JSR BVADD
        DEX
BVAPP   LDA BVDEST
        JSR BVADD
        JMP BVLOOP
BVNEW   PHA
        JSR ALLOC
        LDY #$FF
        PLA
        STA ($14),Y
        LDA $15
        STA $2D00,X
        RTS
BVADD   STA $15
        JSR $1006
        JMP $1009
BVINFO  LDA $2D00,X
        CMP #$30
        BCC BVBADSEQ
        STA $15
        JSR $1006
        LDA $1015
        CMP #$02
        BEQ BVBADSEQ
        CMP #$07
        BCS BVBADSEQ
        CMP #$06
        LDA $1016
        BCC BVIRET
        LSR A
BVIRET  RTS
BVBADSEQ JMP TYPEERR
BVFIRST LDY BVSTART
BVGET   LDA $2D00,Y
        STA $15
        JSR $1006
        LDA $1015
        BEQ BVSTRING
        CMP #$06
        LDA BVI
        BCC BVPOS
        ASL A
        SEC
        SBC #$01
BVPOS   STA $1017
        JMP $100C
BVSTRING LDY BVI
        LDA ($14),Y
        JSR BVCHAR
        LDA $15
        STA $2D00,X
        RTS
BVCOUNT DFB $00
BVTOP   DFB $00
BVSTART DFB $00
BVINDEX DFB $00
BVINDEXH DFB $00
BVDEST  DFB $00
BVPAIRID DFB $00
BVI     DFB $00
; Convert signed ASCII numerals in bases 2..36. Guard 16-bit overflow.
BVBASE  JSR POP
        LDA $2D00,X
        CMP #$01
        BNE BNUMFAIL
        LDA $2900,X
        BNE BNUMFAIL
        LDA $2800,X
        CMP #$02
        BCC BNUMFAIL
        CMP #$25
        BCS BNUMFAIL
        STA BNBASE
        JSR OBJARG
        STA BNLEN
        LDY #$FF
        LDA ($14),Y
        BNE BNUMFAIL
        STA BNSIGN
        STA $2800,X
        STA $2900,X
        LDY #$01
BNLEAD  CPY BNLEN
        BCC BNLCHAR
        BNE BNUMFAIL
BNLCHAR LDA ($14),Y
        CMP #$20
        BNE BNMARK
        INY
        BNE BNLEAD
BNMARK  CMP #$2D
        BNE BNPLUS
        INC BNSIGN
        INY
        BNE BNDIG
BNPLUS  CMP #$2B
        BNE BNDIG
        INY
BNDIG   CPY BNLEN
        BCC BNREAD
        BNE BNUMFAIL
BNREAD  LDA ($14),Y
        JSR UPPER
        CMP #$41
        BCC BNDEC
        SEC
        SBC #$41
        CLC
        ADC #$0A
        JMP BNVALID
BNDEC   SEC
        SBC #$30
        CMP #$0A
        BCS BNUMFAIL
BNVALID CMP BNBASE
        BCC BNSUM
BNUMFAIL JMP TYPEERR
BNBIG   JMP RANGEERR
BNSUM   STA BNL
        LDA #$00
        STA BNH
        LDA BNBASE
        STA BNCNT
BNMULT  CLC
        LDA BNL
        ADC $2800,X
        STA BNL
        LDA BNH
        ADC $2900,X
        BCS BNBIG
        STA BNH
        DEC BNCNT
        BNE BNMULT
        LDA BNL
        STA $2800,X
        LDA BNH
        STA $2900,X
        CPY BNLEN
        BEQ BNENDN
        INY
        LDA ($14),Y
        CMP #$20
        BNE BNDIG
BNTRAIL CPY BNLEN
        BEQ BNENDN
        INY
        LDA ($14),Y
        CMP #$20
        BEQ BNTRAIL
        BNE BNUMFAIL
BNENDN  LDA BNSIGN
        BEQ BNPOSN
        SEC
        LDA #$00
        SBC BNL
        STA $2800,X
        LDA #$00
        SBC BNH
        STA $2900,X
        BMI BNRET
        ORA $2800,X
        BEQ BNRET
        BNE BNBIG
BNPOSN  LDA BNH
        BMI BNBIG
BNRET   JMP UP
BNL     DFB $00
BNH     DFB $00
BNLEN   DFB $00
BNBASE  DFB $00
BNSIGN  DFB $00
BNCNT   DFB $00
; Stable sort over the newly allocated result, retaining the input.
BVSORT  LDA BVCOUNT
        CMP #$02
        BCS BSDO
BSRET   JMP OBJUP
BSDO    LDY #$FF
        LDA ($14),Y
        STA BSTAG
        LDA #$01
        STA BSI
BSLOOP  LDY BSI
        LDA BSTAG
        CMP #$01
        BNE BSSTR
        LDA ($14),Y
        INY
        CMP ($14),Y
        TYA
        ORA #$80
        TAY
        LDA ($14),Y
        DEY
        STA BSVAL
        LDA ($14),Y
        SBC BSVAL
        BVC BSCOR
        EOR #$80
BSCOR   BMI SORTNX
        LDY BSI
        JSR BSSWAP
        LDY BSI
        TYA
        ORA #$80
        TAY
        JSR BSSWAP
        JMP SORTNX
BSSTR   TYA
        ORA #$40
        TAY
        LDA ($14),Y
        CMP #$30
        BCC BSERR
        STA $17
        INY
        LDA ($14),Y
        CMP #$30
        BCC BSERR
        STA $19
        LDY #$FF
        LDA ($16),Y
        ORA ($18),Y
        BNE BSERR
        INY
        LDA ($16),Y
        STA BSLEN
        LDA ($18),Y
        STA BSRLEN
BSCHAR  CPY BSLEN
        BEQ SORTNX
        CPY BSRLEN
        BEQ BSFLIP
        INY
        LDA ($16),Y
        CMP ($18),Y
        BEQ BSCHAR
        BCC SORTNX
BSFLIP  LDA BSI
        ORA #$40
        TAY
        JSR BSSWAP
SORTNX  INC BSI
        LDA BSI
        CMP BVCOUNT
        BCS BSSHRINK
        JMP BSLOOP
BSSHRINK NOP
        DEC BVCOUNT
        JMP BVSORT
BSERR   JMP TYPEERR
BSSWAP  LDA ($14),Y
        PHA
        INY
        LDA ($14),Y
        DEY
        STA ($14),Y
        PLA
        INY
        STA ($14),Y
        RTS
BSVAL   DFB $00
BSTAG   DFB $00
BSI     DFB $00
BSLEN   DFB $00
BSRLEN  DFB $00
