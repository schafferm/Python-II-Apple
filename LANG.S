        ORG $3000
NAME    LDY #$0F
        LDA #$00
NPAD    STA $2100,Y
        DEY
        BPL NPAD
        INY
NCHAR   LDX CUR
        LDA $2000,X
        JSR UPPER
        JSR ALNUM
        BCC NFIND
        CPY #$10
        BCS NERR
        STA $2100,Y
        INC CUR
        INY
        BNE NCHAR
NFIND   LDA #$00
        LDY $2108
        BEQ NNARROW
        LDA #$01
NNARROW STA NWIDE
        LDX #$00
        STX $0C
        LDA #$70
        STA $0D
NSLOT   CPX NAMES
        BEQ NADD
        LDA $1E80,X
        CMP NWIDE
        BNE NMISS
        JSR NLAST
NCMP    LDA ($0C),Y
        CMP $2100,Y
        BNE NMISS
        DEY
        BPL NCMP
        TXA
        RTS
NMISS   LDA $1E80,X
        BEQ NSHORT
        INX
        LDA #$10
        BNE NSIZE
NSHORT  LDA #$08
NSIZE   CLC
        ADC $0C
        STA $0C
        BCC NINC
        INC $0D
NINC    INX
        JMP NSLOT
NERR    JMP SYNTAX
NADD    CPX #$80
        BCS NERR
        LDA NWIDE
        STA $1E80,X
        BEQ NADD1
        CPX #$7F
        BCS NERR
        INC NAMES
NADD1   INC NAMES
        JSR NLAST
NCOPY   LDA $2100,Y
        STA ($0C),Y
        DEY
        BPL NCOPY
        TXA
        RTS
NLAST   LDY #$07
        LDA NWIDE
        BEQ NRET
        LDY #$0F
NRET    RTS
NWIDE   DFB $00
; Multiple RHS values evaluated before any store, up to eight destinations.
MULTI   LDX #$00
        LDA TARGET
MULTARGET STA MDEST,X
        INX
        STX MCOUNT
        JSR PEEK
        CMP #$3D
        BEQ MRHS
        CMP #$2C
        BNE MERROR
        INC CUR
        JSR PEEK
        JSR LETTERQ
        BCC MERROR
        JSR NAME
        LDX MCOUNT
        CPX #$08
        BCS MERROR
        JMP MULTARGET
MRHS    LDA MCOUNT
        STA MTOTAL
        STA MLEFT
MVALUE  INC CUR
        JSR EXPR
        DEC MLEFT
        BEQ MSTORE
        JSR PEEK
        CMP #$2C
        BEQ MVALUE
MERROR  JMP SYNTAX
MSTORE  DEC MCOUNT
        LDX MCOUNT
        LDA MDEST,X
MDUP    INX
        CPX MTOTAL
        BEQ MWRITE
        CMP MDEST,X
        BNE MDUP
        LDA #$21
        JSR PUT
        JMP MCONT
MWRITE  PHA
        LDA #$03
        JSR PUT
        PLA
        JSR PUT
MCONT   NOP
        LDA MCOUNT
        BNE MSTORE
        JMP FINISH
MTOTAL  DFB $00
MCOUNT  DFB $00
MLEFT   DFB $00
MDEST   DFB $00,$00,$00,$00,$00,$00,$00,$00
; Append a signed word to a list (split arrays, last byte reserved).
APPPARSE PLA
        LDX #$06
APPCMP  LDA $2100,X
        CMP APPKEY,X
        BNE MERROR
        DEX
        BPL APPCMP
        LDA #$23
        JMP SINGLEARG
APPKEY  DFB $41,$50,$50,$45,$4E,$44,$00
APTYPE  JMP TYPEERR
INPROMPT JSR OBJARG
        STA STRLEN
        LDY #$FF
        LDA ($14),Y
        BNE APTYPE
        INY
INMORE  CPY STRLEN
        BEQ INREAD
        INY
        LDA ($14),Y
        JSR CHAR
        JMP INMORE
INREAD  STX RESTX
        LDA #$02
        STA INPUTTING
        LDX #$00
        JMP KEY
INSTRING LDA #$00
        STA INPUTTING
        LDX RESTX
        JSR ALLOC
INCOPY  LDA $2000,Y
        BEQ INEND
        INY
        STA ($14),Y
        JMP INCOPY
INEND   TYA
        LDY #$00
        STA ($14),Y
        JMP OBJUP
; Standalone triple-quoted documentation and blank lines.
DOCS    LDA DOCQ
        BNE DOCSCAN
        JSR PEEK
        CMP #$00
        BEQ DOCDROP
        CMP #$22
        BEQ DOCSTART
        CMP #$27
        BNE DOCRET
DOCSTART CMP $2001,X
        BNE DOCRET
        CMP $2002,X
        BNE DOCRET
        STA DOCQ
        INX
        INX
        INX
DOCSCAN LDA $2000,X
        BEQ DOCDROP
        INX
        CMP DOCQ
        BNE DOCSCAN
        CMP $2000,X
        BNE DOCSCAN
        CMP $2001,X
        BNE DOCSCAN
        INX
        INX
        STX CUR
        LDA #$00
        STA DOCQ
        JSR PEEK
        CMP #$00
        BEQ DOCDROP
        CMP #$23
        BEQ DOCDROP
        JMP SYNTAX
DOCDROP PLA
        PLA
        JMP FINCOMMENT
DOCRET  RTS
DOCQ    DFB $00
; __name__ is a text literal in the compiled expression.
SPECIAL PHA
        LDX #$07
ISNAME  LDA $2100,X
        CMP NAMEKEY,X
        BNE NORMALID
        DEX
        BPL ISNAME
        LDA $2108
        BNE NORMALID
        PLA
        PLA
        PLA
        LDA #$12
        JSR PUT
        LDX #$00
        LDA IMPORTING
        BEQ NMMAIN
        LDX #$09
NMMAIN  LDA NAMETEXT,X
        PHA
        JSR PUT
        INX
        PLA
        BNE NMMAIN
        RTS
NORMALID PLA
        RTS
NAMEKEY DFB $5F,$5F,$4E,$41,$4D,$45,$5F,$5F
NAMETEXT DFB $5F,$5F,$6D,$61,$69,$6E,$5F,$5F
NMBASE  DFB $00
NMLIB   DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
; String equality used in IF and WHILE.
EQPAIR  LDA $2CFF,X
        CMP #$30
        BCS EQTEXT
        JMP PAIR
EQTEXT  JSR RAWPAIR
        LDA $2D00,X
        STA $15
        LDA $2CFF,X
        CMP #$30
        BCC EQBAD
        STA $17
        LDY #$FF
        LDA ($14),Y
        ORA ($16),Y
        BNE EQBAD
        INY
        LDA ($14),Y
        TAY
EQLOOP  LDA ($14),Y
        CMP ($16),Y
        BNE EQFALSE
        DEY
        CPY #$FF
        BNE EQLOOP
        SEC
        BCS EQRESULT
EQFALSE CLC
EQRESULT PLA
        PLA
        LDA #$01
        STA $2CFF,X
        BCS EQTRUE
        JMP NO
EQTRUE  JMP YES
EQBAD   JMP TYPEERR
ERRDETAIL LDA ACTIVE
        CMP #$01
        BNE ERRDONE
        LDX #$00
ERRPUT  LDA ERRWORD,X
        BEQ ERRPOS
        JSR CHAR
        INX
        BNE ERRPUT
ERRPOS  LDA CUR
        CLC
        ADC #$01
        LDY #$00
        JSR DECOUT
        JMP CR
ERRDONE RTS
ERRWORD DFB $20,$53,$59,$4E,$54,$41,$58,$20,$4E,$45,$41,$52,$20,$43,$4F,$4C,$20,$00

RANGEERR LDX #$00
RSHOW   LDA RTEXT,X
        BEQ RFINISH
        JSR CHAR
        INX
        BNE RSHOW
RFINISH LDA #$06
        JMP FAIL
RTEXT   DFB $31,$36,$2D,$42,$49,$54,$20,$49,$4E,$54,$45,$47,$45,$52,$20,$4F,$55,$54,$20,$4F,$46,$20,$52,$41,$4E,$47,$45,$0D,$00
; Method syntax compiled directly to VM operations.
METHODS PHA
        LDX #$00
        LDA #$25
        STA MOP
MLOOK   LDY #$00
MLP     LDA METHODTEXT,X
        CMP $2100,Y
        BNE MMISS
        INX
        INY
        CMP #$00
        BNE MLP
        PLA
        PLA
        PLA
        LDA MOP
        PHA
        JSR PEEK
        CMP #$28
        BNE MPBAD
        INC CUR
        JSR PEEK
        CMP #$29
        BNE MARG
        PLA
        CMP #$25
        BNE MPBAD
        INC CUR
        LDA #$26
        JMP MDONE
MARG    JSR EXPR
        JSR RIGHT
        PLA
MDONE   JSR PUT
        JMP POSTFIX
MMISS   LDA METHODTEXT,X
        INX
        CMP #$00
        BNE MMISS
        INC MOP
        LDA MOP
        CMP #$26
        BNE MMORE
        INC MOP
MMORE   LDA METHODTEXT,X
        BNE MLOOK
        PLA
        RTS
MPBAD   JMP SYNTAX
MOP     DFB $00
METHODTEXT DFB $53,$50,$4C,$49,$54,$00,$4A,$4F,$49,$4E,$00,$53,$54,$41,$52,$54,$53,$57,$49,$54,$48,$00,$45,$4E,$44,$53,$57,$49,$54,$48,$00,$43,$4F,$55,$4E,$54,$00,$00
; Grouping and tuple literals. Braces choose dict or set on first pair.
PAREN   INC CUR
        JSR PEEK
        CMP #$29
        BNE PARG
        LDA #$00
        PHA
        JMP PEND
PARG    JSR EXPR
        JSR PEEK
        CMP #$2C
        BEQ PTUP
        JMP RIGHT
PTUP    LDA #$01
        PHA
PNEXT   INC CUR
        JSR PEEK
        CMP #$29
        BEQ PEND
        JSR EXPR
        PLA
        CLC
        ADC #$01
        PHA
        JSR PEEK
        CMP #$2C
        BEQ PNEXT
PEND    JSR RIGHT
        LDA #$2B
        JSR PUT
        PLA
        JMP PUT
BRACE   INC CUR
        JSR PEEK
        CMP #$7D
        BNE BNEW
        LDA #$2D
        PHA
        LDA #$00
        PHA
        BEQ BDONE
BNEW    JSR EXPR
        JSR PEEK
        CMP #$3A
        BEQ BDICT
        LDA #$2C
        PHA
        LDA #$01
        PHA
        BNE BSEP
BDICT   LDA #$2D
        PHA
        LDA #$01
        PHA
BVAL    INC CUR
        JSR EXPR
        PLA
        CLC
        ADC #$01
        PHA
BSEP    JSR PEEK
        CMP #$7D
        BEQ BDONE
        CMP #$2C
        BNE BFAIL
        INC CUR
        JSR PEEK
        CMP #$7D
        BEQ BDONE
        JSR EXPR
        PLA
        CLC
        ADC #$01
        TAY
        PLA
        PHA
        TAX
        TYA
        PHA
        CPX #$2C
        BEQ BSEP
        JSR PEEK
        CMP #$3A
        BEQ BVAL
BFAIL   JMP SYNTAX
BDONE   INC CUR
        PLA
        TAX
        PLA
        JSR PUT
        TXA
        JMP PUT
READINDEX JMP SLICEREAD
UNPUT   LDA $0A
        BNE UDEC
        DEC $0B
UDEC    DEC $0A
        LDY #$00
        JSR AOUT
        CMP #$19
        BNE BFAIL
        RTS
; for x in a sequence. Hidden slots parallel the range counter slots.
EACH    JSR PUSHZERO
        JSR EXPR
        LDA #$03
        JSR EACHOP
        LDA #$02
        JSR EACHOP
        LDA #$13
        JSR PUT
        LDA #$01
        STA EACHFLAG
        JMP RANGEBOTH
EACHOP  JSR PUT
        LDA DEPTH
        ORA #$A0
        JMP PUT
GETELEMENT LDA EACHFLAG
        BEQ ERANGE
        LDA #$02
        JSR EACHOP
        JSR GETIDX
        LDA #$19
        JMP PUT
ERANGE  JMP GETIDX
EACHFLAG DFB $00
; Single generator list comprehensions. The accumulator remains on the VM stack.
COMPSCAN LDA INCOMP
        BNE CNOT
        LDA CUR
        STA COMPSTART
        TAX
CSEARCH LDA $2000,X
        BEQ CNOT
        CMP #$5D
        BEQ CNOT
        CMP #$22
        BEQ CNOT
        CMP #$27
        BEQ CNOT
        CMP #$20
        BNE CNEXT
        INX
        STX CUR
        LDX #$1A
        JSR WORD
        BCS COMPYES
        LDX CUR
        LDA COMPSTART
        STA CUR
        JMP CSEARCH
CNEXT   INX
        BNE CSEARCH
CNOT    RTS
COMPYES PLA
        PLA
        INC INCOMP
        JSR FORLOOP
        JSR FILTER
        JSR RIGHTBR
        LDA CUR
        PHA
        LDA COMPSTART
        STA CUR
        JSR EXPR
        JSR PEEK
        LDX #$1A
        JSR WORD
        BCC COMPERR
        PLA
        STA CUR
        LDA #$31
        JSR PUT
        JSR FILTEREND
        JSR STEP
        LDA #$09
        JSR PUT
        LDX DEPTH
        LDA $22A0,X
        JSR PUT
        LDA $22C0,X
        JSR PUT
        LDA $2260,X
        STA $0E
        LDA $2280,X
        STA $0F
        DEC INCOMP
        JSR PATCH
        LDA #$35
        JSR PUT
        LDA FCVAR
        JMP PUT
COMPERR JMP SYNTAX
COMPSTART DFB $00
INCOMP DFB $00
; One optional trailing nonnegative integer parameter.
DEFAULTARG INC CUR
        JSR PEEK
        LDA $0A
        PHA
        LDA $0B
        PHA
        JSR PEEK
        JSR NUMERIC
        PLA
        STA $0B
        PLA
        STA $0A
        LDX FUNC
        LDA LOW
        STA $1F00,X
        LDA HIGH
        ORA #$80
        STA $1F80,X
        RTS
USEDEFAULT SEC
        SBC #$01
        CMP PARAMS
        BNE COMPERR
        LDA $1F80,X
        BPL COMPERR
        LDA #$01
        JSR PUT
        LDA $1F00,X
        JSR PUT
        LDA $1F80,X
        AND #$7F
        JMP PUT
WIDENUM JSR LITERAL
WNUMLOOP LDX CUR
        LDA $2000,X
        CMP #$30
        BCC WNUMEND
        CMP #$3A
        BCS WNUMEND
        AND #$0F
        PHA
        LDA #$01
        JSR PUT
        LDA #$0A
        JSR PUT
        LDA #$00
        JSR PUT
        LDA #$06
        JSR PUT
        LDA #$01
        JSR PUT
        PLA
        JSR PUT
        LDA #$00
        JSR PUT
        LDA #$04
        JSR PUT
        INC CUR
        JMP WNUMLOOP
WNUMEND RTS

; Read a key with an inverse-space cursor, preserving the underlying character.
WKEY    LDA $21
        CMP #$50
        BEQ WK80
        JMP $FD0C
WK80    TXA
        PHA
        LDX $25
        JSR WADDR
        JSR WSELECT
        LDA ($28),Y
        PHA
        LDA #$20
        STA ($28),Y
        JSR WMAIN
WKWAIT  LDA $C000
        BPL WKWAIT
        STA WKBYTE
        BIT $C010
        JSR WSELECT
        PLA
        STA ($28),Y
        JSR WMAIN
        PLA
        TAX
        LDA WKBYTE
        RTS
WKBYTE  DFB $00
WHEX    PHA
        LSR A
        LSR A
        LSR A
        LSR A
        JSR WNIB
        PLA
        AND #$0F
WNIB    CMP #$0A
        BCC WDIG
        ADC #$06
WDIG    CLC
        ADC #$30
        JMP CHAR
