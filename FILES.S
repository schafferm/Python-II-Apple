        LDX #$07
CARG    LDA $2000,X
        JSR UPPER
        CMP #$00
        BEQ CREADY
        INX
        CMP #$20
        BEQ CARG
        CMP #$2C
        BEQ CARG
        CMP #$44
        BNE CTRYLONG
        LDA $2000,X
        INX
        CMP #$31
        BEQ CARG
        CMP #$32
        BNE CUSAGE
        INC CSECOND
        BNE CARG
CTRYLONG CMP #$2D
        BNE CFILTER
        LDA $2000,X
        JSR UPPER
        CMP #$4C
        BNE CUSAGE
        INX
        INC CLONG
        BNE CARG
CFILTER CMP #$2A
        BNE CUSAGE
        LDY #$00
CEXT    LDA $2000,X
        BEQ CREADY
        CMP #$20
        BEQ CARG
        CPY #$0F
        BCS CUSAGE
        JSR UPPER
        STA CPAT,Y
        INX
        INY
        STY CPLEN
        BNE CEXT
CUSAGE  JMP SYNTAX
CREADY  LDA CSECOND
        BEQ CFIRST
        LDA #$00
        STA $1B00
        JSR DSECOND
        JMP CGET
CFIRST  JSR $BF00
        DFB $C7
        DA PREFIXP
        BIT $C082
        BCC CGET
        JMP DISKERR
CGET    LDX $1B00
        LDA $1B00,X
        CMP #$2F
        BNE CFI
        DEC $1B00
CFI     JSR $BF00
        DFB $C4
        DA CIP
        BIT $C082
        BCS CHEAD
        SEC
        LDA CAUX
        SBC CUSED
        STA CFREE
        LDA CAUXH
        SBC CUSEDH
        STA CFREEH
CHEAD   LDX #$00
CHLOOP  INX
        LDA $1B00,X
        JSR CHAR
        CPX $1B00
        BCC CHLOOP
        JSR CR
        JSR OPENIT
        LDA #$94
        STA BUFHI
        LDA #$08
        JSR READBLOCK
        JSR SHUT
        LDA #$94
        STA $11
        LDA #$2B
        STA $10
CATENTRY LDY #$00
        LDA ($10),Y
        AND #$0F
        BEQ CNEXT
        STA STRLEN
        SEC
        SBC CPLEN
        BCC CNEXT
        TAY
        LDX #$00
CCHECK  CPX CPLEN
        BEQ CPRINT
        INY
        LDA ($10),Y
        CMP CPAT,X
        BNE CNEXT
        INX
        BNE CCHECK
CPRINT  INC CCOUNT
        LDY #$00
CNAME   INY
        LDA ($10),Y
        JSR CHAR
        CPY STRLEN
        BCC CNAME
        INC CCOL
        LDA CLONG
        BNE CPAD
        LDA CCOL
        CMP #$05
        BEQ CNL
CPAD    LDA #$20
        JSR CHAR
        INY
        CPY #$10
        BCC CPAD
        LDA CLONG
        BEQ CNEXT
        JSR CSIZE
CNL     JSR CR
        JSR CPAGE
        LDA #$00
        STA CCOL
CNEXT   CLC
        LDA $10
        ADC #$27
        STA $10
        BCC CBOUND
        INC $11
CBOUND  LDA $10
        CMP #$FF
        BNE CATENTRY
        LDA $11
        AND #$01
        BEQ CATENTRY
        INC $11
        LDA #$04
        STA $10
        LDA $11
        CMP #$9C
        BCS CTOTAL
        JMP CATENTRY
CTOTAL  LDA CCOL
        BEQ CTNUM
        JSR CR
CTNUM   LDA CCOUNT
        LDY #$00
        JSR DECOUT
        LDX #$00
        JSR CLABEL
        LDA CFREE
        LDY CFREEH
        JSR DECOUT
        LDX #$0B
        JSR CLABEL
        JSR CR
        JMP PROMPT
CLABEL  LDA CTXT,X
        BEQ CLEND
        JSR CHAR
        INX
        BNE CLABEL
CLEND   RTS
CSIZE   LDY #$17
        LDA ($10),Y
        BNE CBLOCK
        DEY
        LDA ($10),Y
        PHA
        DEY
        LDA ($10),Y
        STA CST
        PLA
        TAY
        LDA CST
        JSR DECOUT
        LDX #$18
        JMP CLABEL
CBLOCK  LDY #$14
        LDA ($10),Y
        PHA
        DEY
        LDA ($10),Y
        STA CST
        PLA
        TAY
        LDA CST
        JSR DECOUT
        LDX #$1F
        JMP CLABEL
CIP     DFB $0A,$00,$1B,$00,$00
CAUX    DFB $00
CAUXH   DFB $00,$00
CUSED   DFB $00
CUSEDH  DFB $00,$00,$00,$00,$00,$00,$00,$00,$00
CFREE   DFB $00
CFREEH  DFB $00
CST     DFB $00
CCOUNT  DFB $00
CCOL    DFB $00
CLONG   DFB $00
CSECOND DFB $00
CPLEN   DFB $00
CPAT    DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
CTXT    DFB $20,$46,$49,$4C,$45,$53,$20,$20,$20,$20,$00,$20,$42,$4C,$4F,$43,$4B,$53,$20,$46,$52,$45,$45,$00,$20,$42,$59,$54,$45,$53,$00,$20,$42,$4C,$4F,$43,$4B,$53,$00
CPAGE   LDA CLONG
        BEQ CPRET
        INC CROWS
        LDA CROWS
        CMP #$13
        BCC CPRET
        LDX #$00
CPMORE  LDA CPMESSAGE,X
        BEQ CPWAIT
        JSR CHAR
        INX
        BNE CPMORE
CPWAIT  JSR WKEY
        AND #$7F
        CMP #$1B
        BNE CPGO
        JSR CR
        JMP PROMPT
CPGO    LDA #$00
        STA CROWS
        JMP CR
CPRET   RTS
CROWS   DFB $00
CPMESSAGE DFB $4D,$4F,$52,$45,$20,$20,$53,$50,$41,$43,$45,$20,$20,$20,$45,$53,$43,$20,$53,$54,$4F,$50,$20,$00
