START   CLD
        JSR LIBINIT
        LDA #$00
        STA LEVEL
        LDA #$00
        JSR EMPTYBUF
        STA RECORD
        STA $08
        JSR RESET
        JSR TEXT80
        LDX #$00
TITLE   LDA BANNER,X
        BEQ PROMPT
        JSR CHAR
        INX
        BNE TITLE
PROMPT  JSR XCLOSE
        LDA $21
        CMP #$50
        BEQ READY80
        JSR TEXT80
READY80 NOP
        JSR UNDOALL
        JSR INIT
        TSX
        STX TOP
        LDA #$00
        STA ACTIVE
        STA IMPORTING
        STA INPUTTING
        STA REPLACE
        STA EDITOP
        STA STEPPING
        STA RUNNOW
        LDA VISUAL
        BEQ NOSCR
        JMP $1003
NOSCR   LDA RECORD
        BEQ NORMAL
        LDA #$2E
        BNE MARK
NORMAL  LDA #$3E
MARK    PHA
        JSR CHAR
        PLA
        PHA
        JSR CHAR
        PLA
        JSR CHAR
        LDA #$20
        JSR CHAR
        LDX #$00
KEY     STX CUR
        JSR WKEY
        LDX CUR
        AND #$7F
        CMP #$18
        BNE NOCLIP
        STX LINELEN
        JSR CR
        LDY #$00
REDRAW  CPY LINELEN
        BNE FAR28
        JMP KEY
FAR28  NOP
        LDA $2000,Y
        JSR CHAR
        INY
        BNE REDRAW
NOCLIP  CMP #$1B
        BNE FAR29
        JMP CANCEL
FAR29  NOP
        CMP #$15
        BNE FAR30
        JMP FORWARD
FAR30  NOP
        CMP #$0D
        BEQ ENTER
        CMP #$08
        BEQ BACK
        CMP #$7F
        BEQ BACK
        CMP #$20
        BCC KEY
        CPX #$7F
        BCS KEY
        JSR KEEPCHAR
        JSR CHAR
        INX
        BNE KEY
BACK    LDA EDITOP
        CMP #$01
        BNE FAR31
        JMP MOVELEFT
FAR31  NOP
        CPX #$00
        BEQ KEY
        DEX
        LDA #$08
        JSR CHAR
        LDA #$20
        JSR CHAR
        LDA #$08
        JSR CHAR
        JMP KEY
ENTER   LDA EDITOP
        CMP #$01
        BNE FRESH
        LDX LINELEN
FRESH   LDA #$00
        STA $2000,X
        JSR CR
        LDA INPUTTING
        BEQ NOTASK
        CMP #$02
        BNE INNUM
        JMP INSTRING
INNUM   JMP RESPONSE
NOTASK  LDA REPLACE
        BEQ ORDINARY
        LDA #$00
        STA CUR
        JSR PEEK
        CMP #$00
        BEQ BADREPL
        JMP DOCOPY
BADREPL JMP SYNTAX
ORDINARY LDA #$00
        STA CUR
        JSR PEEK
        CMP #$00
        BNE COMMAND
        JMP ENDBLOCK
COMMAND LDX #$00
MEMTRY  LDA $2000,X
        JSR UPPER
        CMP MEMKEY,X
        BNE NOTMEM
        INX
        CPX #$04
        BNE MEMTRY
        JMP GENTRYPT
MEMKEY  DFB $4D,$45,$4D,$00
NOTMEM  LDA #$00
        LDX #$00
MHELP   LDA $2000,X
        JSR UPPER
        CMP KHELP,X
        BNE NHELP
        INX
        CPX #$04
        BNE MHELP
        LDA $2004
        BEQ HELPNOW
        CMP #$20
        BNE NHELP
HELPNOW NOP
        JMP GENTRYPT
NHELP   NOP
        LDX #$00
MNEW   LDA $2000,X
        JSR UPPER
        CMP KNEW,X
        BNE NNEW
        INX
        CMP #$00
        BNE MNEW
        JMP CNEW
NNEW   NOP
        LDX #$00
MEDIT   LDA $2000,X
        JSR UPPER
        CMP KEDIT,X
        BNE NEDIT
        INX
        CMP #$00
        BNE MEDIT
        JMP CEDIT
NEDIT   NOP
        LDX #$00
MEND   LDA $2000,X
        JSR UPPER
        CMP KEND,X
        BNE NEND
        INX
        CMP #$00
        BNE MEND
        JMP CEND
NEND   NOP
        LDX #$00
MLIST   LDA $2000,X
        JSR UPPER
        CMP KLIST,X
        BNE NLIST
        INX
        CMP #$00
        BNE MLIST
        JMP CLIST
NLIST   NOP
        LDX #$00
MRUN   LDA $2000,X
        JSR UPPER
        CMP KRUN,X
        BNE NRUN
        INX
        CMP #$00
        BNE MRUN
        JMP CRUN
NRUN   LDX #$00
MUNDO   LDA $2000,X
        JSR UPPER
        CMP KUNDO,X
        BNE NUNDO
        INX
        CMP #$00
        BNE MUNDO
        LDA COUNT
        ORA COUNTH
        BEQ EMPTYUNDO
        LDA COUNT
        STA WHICH
        LDA COUNTH
        STA WHIGH
        LDA #$03
        STA EDITOP
        JMP LINEOP
EMPTYUNDO JMP PROMPT
KUNDO   DFB $55,$4E,$44,$4F,$00
NUNDO   JSR CHECKCMD
        LDX #$00
MCHANGE LDA $2000,X
        JSR UPPER
        CMP KCHANGE,X
        BEQ LONGER23
        JMP NCHANGE
LONGER23 NOP
        INX
        CPX #$07
        BNE MCHANGE
        LDA #$01
        STA EDITOP
GETNUM  LDA #$00
        STA WHICH
        STA WHIGH
READNUM LDA $2000,X
        SEC
        SBC #$30
        CMP #$0A
        BCS BADLINE
        STA OTHER
        LDA WHIGH
        CMP #$04
        BCS BADLINE
        ASL WHICH
        ROL WHIGH
        LDA WHICH
        STA $10
        LDA WHIGH
        STA $11
        ASL WHICH
        ROL WHIGH
        ASL WHICH
        ROL WHIGH
        CLC
        LDA WHICH
        ADC $10
        STA WHICH
        LDA WHIGH
        ADC $11
        STA WHIGH
        CLC
        LDA WHICH
        ADC OTHER
        STA WHICH
        BCC NEXTDIG
        INC WHIGH
NEXTDIG INX
        LDA $2000,X
        BNE READNUM
        LDA EDITOP
        CMP #$04
        BNE LONGER24
        JMP SETBREAK
LONGER24 NOP
        JMP LINEOP
BADLINE JMP SYNTAX
KCHANGE DFB $43,$48,$41,$4E,$47,$45,$20
WHICH   DFB $00
OTHER   DFB $00
REPLACE DFB $00
NCHANGE NOP
        LDA RECORD
        BEQ COMPILE
        LDA TAIL
        STA $08
        LDA TAILH
        STA $09
DOCOPY  JMP SPLICE
COMPILE JMP INTERACT
CNEW    JSR RESET
        LDA #$00
        JSR EMPTYBUF
CEND    LDA #$00
        STA DEFMODE
        STA RECORD
        JMP PROMPT
CEDIT   LDA #$00
        STA DIRECT
        STA DEFMODE
        LDA #$01
        STA RECORD
        JMP PROMPT
RESET   LDX #$00
        STX DIRECT
        STX DEFMODE
        STX NAMES
        TXA
WIPE    STA $2C00,X
        INX
        BNE WIPE
        RTS
CLIST   LDA #$02
        BNE BEGIN
CRUN    JSR CLEARCLASSES
        LDA #$00
        STA BRDEP
OLDRE   LDA #$01
BEGIN   STA ACTIVE
        LDA #$00
        STA RECORD
        STA ROW
        STA ROWH
        JSR FIRST
ANOTHER LDA IMPORTING
        BEQ FAR32
        JMP MOREMODULE
FAR32  JSR NEXTLINE
        BNE GETROW
        LDA ACTIVE
        CMP #$01
        BEQ LAST
        JMP PROMPT
LAST    JMP RUNLAST
GETROW  INC ROW
        BNE ROWOK
        INC ROWH
ROWOK   LDA XREF
        BNE PARSE
        JSR SHOWNUM
        LDY #$00
READROW JSR ASRC
        STA $2000,Y
        BEQ READY
        LDX ACTIVE
        CPX #$02
        BNE SKIPOUT
        JSR CHAR
SKIPOUT INY
        BNE READROW
READY   JSR ADVANCE
        LDA ACTIVE
        CMP #$01
        BEQ PARSE
        JSR CR
        JMP ANOTHER
; compile one statement at $4000
PARSE   JSR SCANBR
        LDA #$00
        STA CUR
        JSR PEEK
        LDA CUR
        STA INDENT
        JSR DOCS
        JSR CLASSLINE
        JSR PEEK
        CMP #$23
        BNE LONGER25
        JMP FINCOMMENT
LONGER25 NOP
        JSR BLOCK
        JSR PEEK
        LDX #$00
        JSR WORD
        BCC NOTPRINT
        JSR PEEK
        CMP #$28
        BEQ PRINTOK
        JMP SYNTAX
NOTPRINT JMP ASSIGN
PRINTOK INC CUR
        JSR PEEK
        CMP #$29
        BNE PRINTARG
        LDA #$08
        JSR PUT
        LDA #$00
        BEQ PRINTLAST
PRINTARG JSR EXPR
        JSR PEEK
        CMP #$2C
        BNE PRINTFINAL
        LDA #$22
        JSR PUT
        INC CUR
        JMP PRINTARG
PRINTFINAL LDA #$07
PRINTLAST NOP
        JSR PUT
CLOSE   JSR RIGHT
        JMP FINISH
ASSIGN  JSR PEEK
        JSR LETTERQ
        BCC BARE
        JSR NAME
        STA TARGET
        JMP ASSIGNPLUS
ORIGASSIGN JSR PEEK
        CMP #$5B
        BNE FAR33
        JMP MAYSET
FAR33  CMP #$2C
        BNE NOTMULTI
        JMP MULTI
NOTMULTI NOP
        CMP #$3D
        BNE BARE
        INC CUR
        JSR EXPR
        LDA TARGET
        JSR WRITEVAR
        LDA TARGET
        JSR PUT
        JMP FINISH
BARE    LDA INDENT
        STA CUR
        JSR EXPR
        LDA ACTIVE
        BEQ SHOWBARE
        LDA #$21
        BNE EMITBARE
SHOWBARE LDA #$07
EMITBARE NOP
        JSR PUT
FINISH  JSR PEEK
        CMP #$23
        BEQ FINCOMMENT
        CMP #$00
        BNE SYNTAX
FINCOMMENT LDA ACTIVE
        BEQ EXECUTE
        JMP ANOTHER
ENDPROG LDA DOCQ
        BNE SYNTAX
        LDA #$00
        STA INDENT
        JSR UNWIND
        LDA PREV
        CMP #$06
        BEQ SYNTAX
EXECUTE LDA #$00
        JSR PUT
        LDA ACTIVE
        BEQ LAUNCH
        LDA $0A
        STA LASTBC
        LDA $0B
        SEC
        SBC #$80
        STA LASTBCH
LAUNCH  JSR XCLOSE
        LDA $0B
        STA BCENDHI
        JSR $7400
QUIT    JMP PROMPT
SYNTAX  LDX TOP
        TXS
        JSR ERRDETAIL
        LDA #$3F
        JSR CHAR
        LDA #$53
        JSR CHAR
        JSR WHERE
        JMP PROMPT
RIGHT   JSR PEEK
        CMP #$29
        BNE SYNTAX
        INC CUR
        RTS
PUT     LDY #$00
        STA $C005
        STA ($0A),Y
        STA $C004
        INC $0A
        BNE PUTEND
        INC $0B
        LDA $0B
        CMP #$C0
        BCC LONG1
        JMP BCFULL
LONG1 NOP
PUTEND  RTS
INIT    LDA #$00
        LDX #$7F
CLEARFN STA $1D00,X
        DEX
        BPL CLEARFN
        STA $0A
        STA DEPTH
        STA GLOBALNUM
        STA QUALCOUNT
        STA CHAINKEEP
        STA BRDEP
        STA CLSACTIVE
        STA CTOR
        STA DOCQ
        STA INCOMP
        LDA #$80
        STA $0B
        RTS
CR      LDA #$0D
        JMP CHAR
PEEK    LDX CUR
        LDA $2000,X
        BNE PEEKOK
        JMP CONTROW
PEEKOK  NOP
        CMP #$20
        BNE UPPER
        INC CUR
        JMP PEEK
UPPER   CMP #$61
        BCC ASIS
        CMP #$7B
        BCS ASIS
        AND #$DF
ASIS    RTS
KHELP  DFB $48,$45,$4c,$50,$00
KNEW  DFB $4e,$45,$57,$00
KEDIT  DFB $45,$44,$49,$54,$00
KEND  DFB $45,$4e,$44,$00
KLIST  DFB $4c,$49,$53,$54,$00
KRUN  DFB $52,$55,$4e,$00
WORDS   DFB $50,$52,$49,$4E,$54,$00,$49,$46,$00,$45,$4C,$53,$45,$00,$49,$4E,$50,$55,$54,$00,$57,$48,$49,$4C,$45,$00,$46,$4F,$52,$00,$49,$4E,$00,$52,$41,$4E,$47,$45,$00,$4C,$45,$4E,$00,$53,$54,$52,$00,$44,$45,$46,$00,$52,$45,$54,$55,$52,$4E,$00,$53,$55,$4D,$00,$49,$4D,$50,$4F,$52,$54,$00,$46,$52,$4F,$4D,$00,$54,$52,$59,$00,$45,$58,$43,$45,$50,$54,$00,$5A,$45,$52,$4F,$44,$49,$56,$49,$53,$49,$4F,$4E,$45,$52,$52,$4F,$52,$00,$4E,$41,$4D,$45,$45,$52,$52,$4F,$52,$00,$4F,$56,$45,$52,$46,$4C,$4F,$57,$45,$52,$52,$4F,$52,$00,$45,$58,$43,$45,$50,$54,$49,$4F,$4E,$00,$4F,$52,$00,$41,$4E,$44,$00,$4E,$4F,$54,$00,$54,$52,$55,$45,$00,$46,$41,$4C,$53,$45,$00,$4E,$4F,$4E,$45,$00,$49,$53,$00,$42,$52,$45,$41,$4B,$00,$43,$4F,$4E,$54,$49,$4E,$55,$45,$00,$45,$4E,$55,$4D,$45,$52,$41,$54,$45,$00,$5A,$49,$50,$00,$57,$49,$54,$48,$00,$41,$53,$00,$50,$41,$53,$53,$00,$43,$4C,$41,$53,$53,$00
BANNER  DFB $50,$59,$54,$48,$4F,$4E,$20,$5D,$5B,$20,$34,$2E,$38,$0D,$0D,$54,$59,$50,$45,$20,$48,$45,$4C,$50,$20,$46,$4F,$52,$20,$43,$4F,$4D,$4D,$41,$4E,$44,$53,$0D,$00
TOP    DFB $00
ACTIVE    DFB $00
COUNT    DFB $00
RECORD    DFB $00
CUR    DFB $00
ROW    DFB $00
SIZE    DFB $00
TARGET    DFB $00
QUOTE    DFB $00
ARITH   JSR TERM
SUMLOOP JSR PEEK
        CMP #$2B
        BEQ ADDOP
        CMP #$2D
        BNE SUMEND
        LDA #$05
        BNE SUMOP
ADDOP   LDA #$04
SUMOP   PHA
        INC CUR
        JSR TERM
        PLA
        JSR PUT
        JMP SUMLOOP
SUMEND  RTS
TERM    JSR FACTOR
PROD    JSR PEEK
        CMP #$2A
        BEQ TIMES
        CMP #$25
        BEQ REM
        CMP #$2F
        BNE PRODEND
        INC CUR
        LDX CUR
        LDA $2000,X
        CMP #$2F
        BEQ FAR34
        JSR AUTOMATH
        LDA #$1E
        PHA
        JMP RFACTOR
FAR34  NOP
        LDA #$0E
        BNE MULOP
REM     LDA #$0F
        BNE MULOP
TIMES   LDX CUR
        LDA $2001,X
        CMP #$2A
        BNE REGMUL
        JSR AUTOMATH
        INC CUR
        LDA #$20
        BNE MULOP
REGMUL  LDA #$06
MULOP   PHA
        INC CUR
RFACTOR JSR FACTOR
        PLA
        JSR PUT
        JMP PROD
PRODEND RTS
INVALID JMP SYNTAX
FACTOR  TSX
        CPX #$30
        BCS DIST31
        JMP SYNTAX
DIST31 NOP
        JSR PEEK
        CMP #$2D
        BEQ PRIMARY
        CMP #$2B
        BEQ PRIMARY
        JSR PRIMARY
        JSR POSTALL
        JSR PEEK
        CMP #$2A
        BNE NOPOWER
        LDX CUR
        LDA $2001,X
        CMP #$2A
        BNE NOPOWER
        INC CUR
        INC CUR
        JSR AUTOMATH
        JSR FACTOR
        LDA #$20
        JMP PUT
NOPOWER RTS
PRIMARY TSX
        CPX #$30
        BCS FAR35
        JMP INVALID
FAR35  NOP
        JSR PEEK
        CMP #$28
        BNE UNARY
        JMP PAREN
UNARY   CMP #$2D
        BNE POSITIVE
        INC CUR
        LDA #$01
        JSR PUT
        LDA #$00
        JSR PUT
        LDA #$00
        JSR PUT
        JSR FACTOR
        LDA #$05
        JMP PUT
POSITIVE CMP #$2B
        BNE LETTER
        INC CUR
        JMP FACTOR
LETTER  CMP #$7B
        BNE BRK
        JMP BRACE
BRK     CMP #$5B
        BNE FAR36
        JMP LISTEXPR
FAR36  NOP
        CMP #$22
        BNE FAR37
        JMP QUOTED
FAR37  NOP
        CMP #$27
        BNE FAR38
        JMP QUOTED
FAR38  NOP
        JSR LETTERQ
        BCS FAR39
        JMP NUMERIC
FAR39  JSR NEWCTOR
        JSR FSTRING
        JSR CONSTKEY
        LDX #$0E
        JSR WORD
        BCC B19
        JSR PEEK
        CMP #$28
        BEQ FAR40
        JMP INVALID
FAR40  NOP
        INC CUR
        JSR PEEK
        CMP #$29
        BEQ NOARG
        LDA #$24
        PHA
        JMP ARGEX
NOARG   NOP
        JSR RIGHT
        LDA #$10
        JMP PUT
B19 LDX #$27
        JSR WORD
        BCC F19
        LDA #$13
        JMP SINGLEARG
F19     NOP
B20 LDX #$2B
        JSR WORD
        BCC F20
        LDA #$14
        JMP SINGLEARG
F20     NOP
B21 LDX #$02
        JSR WORD
        BCC F21
        LDA #$15
        JMP SINGLEARG
F21     NOP
VARIABLE LDX #$3A
        JSR WORD
        BCC GETNAME
        LDA #$1A
        JMP SINGLEARG
GETNAME JSR NAME
        JSR SPECIAL
        JSR RESOLVE
        PHA
        JSR PEEK
        CMP #$28
        BNE FAR41
        JMP CALLSITE
FAR41  LDA CONTEXT
        CMP #$03
        BNE LONGER26
        JMP PICONST
LONGER26 NOP
        LDA #$02
        JSR PUT
        PLA
        JSR PUT
        JSR PEEK
        CMP #$5B
        BNE NOINDEX
        JMP READINDEX
NOINDEX RTS
NUMERIC CMP #$30
        BCS FAR42
        JMP INVALID
FAR42  NOP
        CMP #$3A
        BCC FAR43
        JMP INVALID
FAR43  JSR CHECKDEC
        LDA #$00
        STA LOW
        STA HIGH
DECIMAL LDX CUR
        LDA $2000,X
        CMP #$30
        BCC CONSTANT
        CMP #$3A
        BCS CONSTANT
        AND #$0F
        STA DIGIT
        LDA HIGH
        CMP #$0C
        BCC SCALE
        BEQ DIGBOUND
        LDA INPUTTING
        BNE BIG
        JMP WIDENUM
DIGBOUND NOP
        LDA LOW
        CMP #$CC
        BCC SCALE
        LDA INPUTTING
        BNE INBOUND
        JMP WIDENUM
INBOUND LDA LOW
        CMP #$CD
        BCS BIG
SCALE   ASL LOW
        ROL HIGH
        LDA LOW
        STA RL
        LDA HIGH
        STA RH
        ASL LOW
        ROL HIGH
        ASL LOW
        ROL HIGH
        CLC
        LDA LOW
        ADC RL
        STA LOW
        LDA HIGH
        ADC RH
        STA HIGH
        CLC
        LDA LOW
        ADC DIGIT
        STA LOW
        LDA HIGH
        ADC #$00
        STA HIGH
        BMI BIG
        INC CUR
        JMP DECIMAL
BIG     JMP SYNTAX
CONSTANT LDA INPUTTING
        BEQ LITERAL
        JMP RECEIVE
LITERAL LDA #$01
        JSR PUT
        LDA LOW
        JSR PUT
        LDA HIGH
        JMP PUT

; Case insensitive names, up to eight bytes, 128 slots
LETTERQ CMP #$5F
        BEQ ALYES
        CMP #$41
        BCC NOTLET
        CMP #$5B
        BCS NOTLET
        SEC
        RTS
NOTLET  CLC
        RTS
ALNUM   JSR LETTERQ
        BCS ALYES
        CMP #$5F
        BEQ ALYES
        CMP #$30
        BCC NOTLET
        CMP #$3A
        BCS NOTLET
ALYES   SEC
        RTS
WORD    LDY CUR
WLOOP   LDA WORDS,X
        BEQ WEND
        LDA $2000,Y
        JSR UPPER
        CMP WORDS,X
        BNE NOTLET
        INX
        INY
        BNE WLOOP
WEND    LDA $2000,Y
        JSR UPPER
        JSR ALNUM
        BCS NOTLET
        STY CUR
        SEC
        RTS
; INPUT uses the normal line editor after compilation
ASK     STX RESTX
        LDA #$01
        STA INPUTTING
        LDA #$3F
        JSR CHAR
        LDA #$20
        JSR CHAR
        LDX #$00
        JMP KEY
RESPONSE LDA #$00
        STA CUR
        STA SIGN
        JSR PEEK
        CMP #$2D
        BNE UNSIGNED
        DEC SIGN
        INC CUR
        JSR PEEK
UNSIGNED JMP NUMERIC
RECEIVE JSR PEEK
        CMP #$00
        BEQ RECVOK
        JMP SYNTAX
RECVOK  NOP
        STA INPUTTING
        BIT SIGN
        BPL RECEIVED
        JSR NEG
RECEIVED LDX RESTX
        LDA LOW
        STA $2800,X
        LDA HIGH
        STA $2900,X
        JMP UP

; Frame arrays indexed by nesting depth. Body indent starts at FF.
BLOCK   JSR UNWIND
        LDA PREV
        CMP #$06
        BNE NORMALBLOCK
        JMP CEXCEPT
NORMALBLOCK NOP
        LDX #$09
        JSR WORD
        BCC NOELSE
        LDA PREV
        CMP #$01
        BEQ FAR44
        JMP BERR
FAR44  NOP
        LDA #$09
        JSR PUT
        JSR SAVEP
        JSR PATCH
        LDA #$02
        JMP OPEN
NOELSE  JSR ELIFTEST
        JSR TAGLINE
        JSR CONTROL
        LDX #$4A
        JSR WORD
        BCC NOTTRY
        JMP CTRY
NOTTRY  NOP
        LDX #$06
        JSR WORD
        BCC NOIF
        LDA #$01
        JMP TEST
BERR    JMP SYNTAX
NOIF    NOP

        LDX #$14
        JSR WORD
        BCC NOWHILE
        JSR SAVELOOP
        LDA ACTIVE
        BEQ WHSAVED
        SEC
        LDA $22A0,X
        SBC #$03
        STA $22A0,X
        BCS WHSAVED
        DEC $22C0,X
WHSAVED NOP
        LDA #$03
        JMP TEST
NOWHILE LDX #$1A
        JSR WORD
        BCC PLAIN
        JMP FORLOOP
PLAIN   LDX #$45
        JSR WORD
        BCC LONGER27
        JMP FROMSTMT
LONGER27 NOP
        LDX #$3E
        JSR WORD
        BCC FAR45
        JMP IMPORTFILE
FAR45  NOP
        LDX #$2F
        JSR WORD
        BCC FAR46
        JMP DEFINE
FAR46  NOP
        LDX #$33
        JSR WORD
        BCC FAR47
        JMP RETSTMT
FAR47  NOP

        RTS
TEST    STA KIND
        JSR EXPR
        JMP CONDITION
COMPARE JSR ARITH
        JSR CHECKIN
        JSR PEEK
        LDX #$A4
        JSR WORD
        BCS ISOP
        JSR PEEK
        CMP #$3C
        BEQ OP
        CMP #$3E
        BEQ OP
        CMP #$3D
        BEQ OP
        CMP #$21
        BEQ FAR48
        RTS
ISOP    JMP IDENTITY
FAR48  NOP
OP      STA OPER
        INC CUR
        LDA #$00
        STA EQFLAG
        LDX CUR
        LDA $2000,X
        CMP #$3D
        BNE OPEND
        INC CUR
        INC EQFLAG
OPEND   LDA OPER
        PHA
        LDA EQFLAG
        PHA
        JSR ARITH
        PLA
        STA EQFLAG
        PLA
        STA OPER
        LDA OPER
        CMP #$3C
        BEQ LT
        CMP #$3E
        BEQ GT
        LDA EQFLAG
        BNE FAR49
        JMP BERR
FAR49  NOP
        LDA #$0C
        JSR PUT
        LDA OPER
        CMP #$21
        BEQ INVERT
        BNE TOBOOL
GT      JSR SWAP
LT      LDA EQFLAG
        BEQ STRICT
        JSR SWAP
        LDA #$0B
        JSR PUT
INVERT  JSR PUSHZERO
        LDA #$0C
        JSR PUT
        JMP TOBOOL
STRICT  LDA #$0B
        JSR PUT
TOBOOL  LDA #$38
        JMP PUT
CONDITION LDA #$0A
        JSR PUT
        JSR SAVEP
        LDA KIND
OPEN    LDX DEPTH
        CPX #$20
        BCC FAR50
        JMP SYNTAX
FAR50  NOP
        STA $2240,X
        LDA #$00
        JSR CLEARFRAME
        LDA INDENT
        STA $2200,X
        LDA #$FF
        STA $2220,X
        INC DEPTH
        LDA ACTIVE
        BEQ HEADERERR
        JSR PEEK
        CMP #$3A
        BNE HEADERERR
        INC CUR
        PLA
        PLA
        JMP FINISH
HEADERERR JMP SYNTAX
SAVEP   LDX DEPTH
        LDA $0A
        STA $2260,X
        LDA $0B
        STA $2280,X
        LDA #$00
        JSR PUT
        LDA #$00
        JMP PUT
PATCH   LDY #$00
        LDA $0A
        STA $C005
        STA ($0E),Y
        STA $C004
        INY
        LDA $0B
        STA $C005
        STA ($0E),Y
        STA $C004
        RTS
UNWIND  LDA #$00
        STA PREV
        LDX DEPTH
        BEQ ROOT
        DEX
        LDA INDENT
        CMP $2200,X
        BEQ POPFRAME
        BCC POPFRAME
        LDY $2220,X
        CPY #$FF
        BEQ SETBODY
        CMP $2220,X
        BNE HEADERERR
SETBODY STA $2220,X
        RTS
ROOT    LDA INDENT
        BNE HEADERERR
        RTS
POPFRAME LDA $2220,X
        CMP #$FF
        BEQ HEADERERR
        STX DEPTH
        LDA $2240,X
        STA LASTK
        CMP #$05
        BNE OTHERFRAME
        JSR FNEND
        LDA #$17
        JSR PUT
        JMP NOLOOP
OTHERFRAME CMP #$07
        BNE XORDINARY
        LDA #$3F
        JSR PUT
        JMP FAR51
XORDINARY CMP #$06
        BEQ NOLOOP

        CMP #$03
        BCC NOLOOP
        CMP #$04
        BNE BACKEDGE
        JSR STEP
BACKEDGE LDA #$09
        JSR PUT
        LDX DEPTH
        LDA $22A0,X
        JSR PUT
        LDX DEPTH
        LDA $22C0,X
        JSR PUT
NOLOOP  JSR FIXCHAIN
        LDX DEPTH

        LDA $2260,X
        STA $0E
        LDA $2280,X
        STA $0F
        JSR PATCH
        LDA INDENT
        CMP $2200,X
        BEQ FAR51
        JMP UNWIND
FAR51  NOP
        LDA LASTK
        STA PREV
        RTS
SWAP    LDA #$11
        JMP PUT
PUSHZERO LDA #$01
        JSR PUT
        LDA #$00
        JSR PUT
        LDA #$00
        JMP PUT

; Range counters and stop values use compiler-only global slots.
FORLOOP JSR PEEK
        JSR LETTERQ
        BCC FORERR
        JSR NAME
        STA FCVAR
        LDA INCOMP
        BEQ NOTCOMP
        LDA #$34
        JSR PUT
        LDA FCVAR
        JSR PUT
        LDA #$18
        JSR PUT
        LDA #$00
        JSR PUT
NOTCOMP JSR PEEK
        CMP #$2C
        BNE NORMALIN
        JMP PAIRFOR
NORMALIN LDA #$00
        STA PAIRFLAG
        LDX #$1E
        JSR WORD
        BCC FORERR
        JSR PEEK
        LDX #$21
        JSR WORD
        BCS RANGEITER
        JMP EACH
RANGEITER NOP
        JSR PEEK
        CMP #$28
        BNE FORERR
        INC CUR
        JSR EXPR
        JSR PEEK
        CMP #$2C
        BEQ TWOARGS
        JSR PUSHZERO
        JSR SWAP
        JMP ARGEND
FORERR  JMP SYNTAX
TWOARGS INC CUR
        JSR EXPR
ARGEND  JSR RIGHT
        LDA #$00
        STA EACHFLAG
RANGEBOTH NOP
        LDA #$03
        JSR PUT
        JSR LIMIT
        JSR SETIDX
        JSR SAVELOOP
        JSR GETIDX
        LDA #$02
        JSR PUT
        JSR LIMIT
        LDA #$0B
        JSR PUT
        LDA #$0A
        JSR PUT
        JSR SAVEP
        JSR GETPAIR
        LDA #$03
        JSR PUT
        LDA FCVAR
        JSR PUT
        LDA INCOMP
        BEQ NORMALFOR
        RTS
NORMALFOR LDA #$04
        JMP OPEN
SAVELOOP LDX DEPTH
        LDA $0A
        STA $22A0,X
        LDA $0B
        STA $22C0,X
        RTS
STEP    JSR GETIDX
        LDA #$01
        JSR PUT
        LDA #$01
        JSR PUT
        LDA #$00
        JSR PUT
        LDA #$04
        JSR PUT
SETIDX  LDA #$03
        BNE IDX
GETIDX  LDA #$02
IDX     JSR PUT
        LDA DEPTH
        ORA #$80
        JMP PUT
LIMIT   LDA DEPTH
        ORA #$C0
        JMP PUT
FCVAR   DFB $00
NAMES   DFB $00
INPUTTING   DFB $00
RESTX   DFB $00
DEPTH   DFB $00
INDENT   DFB $00
PREV   DFB $00
LASTK   DFB $00
KIND   DFB $00
OPER   DFB $00
EQFLAG   DFB $00

CHECKCMD JSR XCMD
        JSR EXTRACMD
        JSR MODCOMMAND
        LDX #$00
CK0     LDA $2000,X
        JSR UPPER
        CMP CMD0,X
        BNE CKCHARFIN0
        INX
        CPX #$07
        BNE CK0
        LDA #$02
        STA EDITOP
        PLA
        PLA
        JMP GETNUM
CMD0    DFB $49,$4E,$53,$45,$52,$54,$20,$00
CKCHARFIN0  NOP
        LDX #$00
CK1     LDA $2000,X
        JSR UPPER
        CMP CMD1,X
        BNE CKCHARFIN1
        INX
        CPX #$07
        BNE CK1
        LDA #$03
        STA EDITOP
        PLA
        PLA
        JMP GETNUM
CMD1    DFB $44,$45,$4C,$45,$54,$45,$20,$00
CKCHARFIN1  NOP
        LDX #$00
CK2     LDA $2000,X
        JSR UPPER
        CMP CMD2,X
        BNE CKCHARFIN2
        INX
        CPX #$05
        BNE CK2
        LDA #$04
        STA EDITOP
        JMP DISKCMD
CMD2    DFB $53,$41,$56,$45,$20,$00
CKCHARFIN2  NOP
        LDX #$00
CK3     LDA $2000,X
        JSR UPPER
        CMP CMD3,X
        BNE CKCHARFIN3
        INX
        CPX #$05
        BNE CK3
        LDA #$05
        STA EDITOP
        JMP DISKCMD
CMD3    DFB $4C,$4F,$41,$44,$20,$00
CKCHARFIN3  NOP
        LDX #$00
CK4     LDA $2000,X
        JSR UPPER
        CMP CMD4,X
        BNE CKCHARFIN4
        INX
        CPX #$07
        BNE CK4
        JMP CATARG
        STA EDITOP
        JMP DISKCMD
CMD4    DFB $43,$41,$54,$41,$4C,$4F,$47,$00
CKCHARFIN4  NOP

        RTS
LINEOP  LDA WHICH
        ORA WHIGH
        BEQ BADROW
        JSR FIRST
SEEK    LDA WHICH
        BNE DECWH
        DEC WHIGH
DECWH   DEC WHICH
        LDA WHICH
        ORA WHIGH
        BEQ EDITPOS
        JSR ATEND
        BEQ BADROW
        JSR SKIPLINE
        JMP SEEK
BADROW  JMP SYNTAX
EDITPOS LDA EDITOP
        CMP #$02
        BEQ EDITOK
        JSR ATEND
        BEQ BADROW
        LDA EDITOP
        CMP #$03
        BNE EDITOK
        LDA #$00
        STA $2000
        JMP SPLICE
EDITOK  NOP
        LDA #$01
        STA REPLACE
        LDA #$3A
        JSR CHAR
        LDA #$20
        JSR CHAR
        LDX #$00
        LDA EDITOP
        CMP #$01
        BEQ FAR56
        JMP KEY
FAR56  NOP
        LDY #$00
PREFILL JSR ASRC
        BEQ FILLED
        STA $2000,Y
        JSR CHAR
        INY
        BNE PREFILL
FILLED  STY LINELEN
        TYA
        TAX
        JMP KEY
CANCEL  JSR CR
        JMP PROMPT
MOVELEFT CPX #$00
        BNE FAR57
        JMP KEY
FAR57  NOP
        DEX
        LDA #$08
        JSR CHAR
        JMP KEY
FORWARD LDA EDITOP
        CMP #$01
        BEQ FAR58
        JMP KEY
FAR58  NOP
        CPX LINELEN
        BCC FAR59
        JMP KEY
FAR59  NOP
        LDA $2000,X
        JSR CHAR
        INX
        JMP KEY
KEEPCHAR STA $2000,X
        CPX LINELEN
        BCC KCHARFIN
        STX LINELEN
        INC LINELEN
KCHARFIN    RTS
; Packed source lines with a single zero delimiter. TAIL is exclusive.
EMPTYBUF LDA #$20
        STA TAILH
        LDA #$00
        STA TAIL
        STA COUNTH
        STA COUNT
        STA LASTBC
        STA LASTBCH
        RTS
FIRST   LDA #$00
        STA $08
        LDA #$20
        STA $09
        RTS
ATEND   LDA $09
        CMP TAILH
        BNE NOTEND
        LDA $08
        CMP TAIL
NOTEND  RTS
SKIPLINE LDY #$00
FINDZERO JSR ASRC
        BEQ ADVANCE
        INY
        BNE FINDZERO
ADVANCE TYA
        SEC
        ADC $08
        STA $08
        BCC MOVEDPTR
        INC $09
MOVEDPTR RTS
; Preserve suffix in scratch before modifying the source.
SPLICE  LDA $08
        STA $12
        LDA $09
        STA $13
        LDA EDITOP
        CMP #$01
        BEQ SKIPOLD
        CMP #$03
        BNE NOSKIP
SKIPOLD JSR SKIPLINE
NOSKIP  SEC
        LDA TAIL
        SBC $08
        STA SUFFIX
        LDA TAILH
        SBC $09
        STA SUFFIXH
        LDY #$00
        LDA EDITOP
        CMP #$03
        BEQ NEWBYTES
MEASURE LDA $2000,Y
        INY
        CMP #$00
        BNE MEASURE
NEWBYTES STY LENGTHIN
        TYA
        CLC
        ADC $12
        STA NEWTAIL
        LDA $13
        ADC #$00
        STA NEWTAILH
        CLC
        LDA NEWTAIL
        ADC SUFFIX
        STA NEWTAIL
        LDA NEWTAILH
        ADC SUFFIXH
        STA NEWTAILH
        CMP #$80
        BCC ROOM
        BNE FULL
        LDA NEWTAIL
        BEQ ROOM
FULL    JMP SRCFULL
ROOM    JSR STAGE
        LDY #$00
COPYTAIL JSR ATEND
        BEQ INSERTNEW
        JSR ASRC
        JSR STAGEW
        JSR ADVANCE
        JSR INCSTAGE
        JMP COPYTAIL
INSERTNEW LDY #$00
PASTELINE CPY LENGTHIN
        BEQ PASTED
        LDA $2000,Y
        STA $C005
        STA ($12),Y
        STA $C004
        INY
        BNE PASTELINE
PASTED  TYA
        CLC
        ADC $12
        STA $08
        LDA $13
        ADC #$00
        STA $09
        LDA NEWTAIL
        STA TAIL
        LDA NEWTAILH
        STA TAILH
        JSR STAGE
        JSR RESTTAIL
        LDA EDITOP
        CMP #$01
        BEQ CHANGED
        CMP #$03
        BEQ REMOVE
        INC COUNT
        BNE CHANGED
        INC COUNTH
CHANGED JMP PROMPT
REMOVE  LDA COUNT
        BNE DECROWS
        DEC COUNTH
DECROWS DEC COUNT
        JMP PROMPT
RESTTAIL LDY #$00
RESTMORE JSR ATEND
        BEQ RESTOK
        JSR STAGER
        STA $C005
        STA ($08),Y
        STA $C004
        JSR ADVANCE
        JSR INCSTAGE
        JMP RESTMORE
RESTOK  RTS
STAGE   LDA #$00
        STA $10
        LDA #$80
        STA $11
        RTS
INCSTAGE INC $10
        BNE STAGED
        INC $11
STAGED  RTS
SHOWNUM LDA ACTIVE
        CMP #$02
        BNE STAGED
        JSR ROWNUM
        LDA #$20
        JMP CHAR
ROWNUM  LDA ROW
        LDY ROWH
        JMP DECOUT
EDITOP   DFB $00
LINELEN   DFB $00
WHIGH   DFB $00
COUNTH   DFB $00
ROWH   DFB $00
TAIL   DFB $00
TAILH   DFB $00
NEWTAIL   DFB $00
NEWTAILH   DFB $00
SUFFIX   DFB $00
SUFFIXH   DFB $00
LENGTHIN   DFB $00
LASTBC   DFB $00
LASTBCH   DFB $00
SINGLEARG PHA
        JSR PEEK
        CMP #$28
        BEQ FAR60
        JMP SYNTAX
FAR60  NOP
        INC CUR
ARGEX   JSR EXPR
        JSR RIGHT
        PLA
        JMP PUT
QUOTED  STA QUOTE
        LDA #$12
        JSR PUT
STRLOOP INC CUR
        LDX CUR
        LDA $2000,X
        BNE FAR61
        JMP SYNTAX
FAR61  NOP
        CMP QUOTE
        BEQ STRDONE
        CMP #$5C
        BNE RAWCHAR
        LDA $2001,X
        CMP #$6E
        BEQ NEWESC
        CMP #$5C
        BEQ SAVEESC
        CMP QUOTE
        BEQ SAVEESC
        LDA #$5C
        BNE RAWCHAR
NEWESC  LDA #$0D
SAVEESC INC CUR
RAWCHAR JSR PUT
        JMP STRLOOP
STRDONE INC CUR
        LDA #$00
        JMP PUT

; ProDOS TXT files in boot prefix. Build a Pascal name at $1B00.
DISKCMD PLA
        PLA
        LDA EDITOP
        CMP #$06
        BNE FAR62
        JMP CATALOG
FAR62  NOP
        LDY #$00
GETFILE LDA $2000,X
        BEQ ENDFILE
        JSR UPPER
        INY
        CPY #$40
        BCC FAR63
        JMP SYNTAX
FAR63  NOP
        CMP #$FF
        BNE FAR64
        JMP SYNTAX
FAR64  NOP
        STA $1B00,Y
        INX
        JMP GETFILE
ENDFILE CPY #$00
        BNE FAR65
        JMP SYNTAX
FAR65  NOP
        STY $1B00
        JSR DPATH
        LDA EDITOP
        CMP #$05
        BNE FAR66
        JMP LOADDISK
FAR66  JSR FIRST
        JSR ATEND
        BNE LONG2
        JMP SYNTAX
LONG2  JMP SAVEALL
OPENIT  JSR $BF00
        DFB $C8
        DA OPENP
        BIT $C082
        BCC FAR69
        JMP DISKERR
FAR69  NOP
        LDA REFNO
        STA IOREF
        STA CLOSEREF
        RTS
SHUT    PHP
        PHA
        JSR $BF00
        DFB $CC
        DA CLOSEP
        BIT $C082
        BCC FAR70
        JMP DISKERR
FAR70  NOP
        PLA
        PLP
        BCC FAR71
        JMP DISKERR
FAR71  NOP
        RTS
DISKERR LDX TOP
        TXS
        PHA
        LDA #$3F
        JSR CHAR
        LDA #$44
        JSR CHAR
        PLA
        JSR WHEX
        JSR WHERE
        JMP PROMPT
DISKOK  LDA #$4F
        JSR CHAR
        LDA #$4B
        JSR CHAR
        JSR CR
        JMP PROMPT
LOADDISK JMP LOADALL
GETDATA LDX #$10
        STX BUFHI
READBLOCK STA REQH
        LDA #$00
        STA REQL
        JSR $BF00
        DFB $CA
        DA IOP
        BIT $C082
        RTS
NEWLENH   DFB $00
CATALOG LDX #$09
CATLOAD LDA CATNAME,X
        STA $1B00,X
        DEX
        BPL CATLOAD
        JMP GOVLOAD
CATNAME DFB $09,$46,$49,$4C,$45,$53,$2E,$42,$49,$4E
PREFIXP DFB $01,$00,$1B
CREATEP DFB $07,$00,$1B,$C3,$04,$00,$00,$01,$00,$00,$00,$00
OPENP   DFB $03,$00,$1B,$00,$0C
REFNO   DFB $00
CLOSEP  DFB $01
CLOSEREF DFB $00
IOP     DFB $04
IOREF   DFB $00,$00
BUFHI   DFB $10
REQL    DFB $00
REQH    DFB $00
GOTL    DFB $00
GOTH    DFB $00
PASSNO  DFB $00
NEWLEN  DFB $00

DEFINE  LDA INDENT
        BEQ FAR77
        JMP SYNTAX
FAR77  LDA #$00
        STA GLOBALNUM
        JSR PEEK
        JSR LETTERQ
        BCS FAR78
        JMP SYNTAX
FAR78  NOP
        JSR NAME
        JSR INITNAME
        STA FUNC
        TAX
        LDA #$00
        STA $1F80,X
        JSR PEEK
        CMP #$28
        BEQ FAR79
        JMP SYNTAX
FAR79  NOP
        INC CUR
        LDA #$00
        STA PARAMS
        JSR PEEK
        CMP #$29
        BEQ DEFDONE
DEFPAR  JSR PEEK
        JSR LETTERQ
        BCS FAR80
        JMP SYNTAX
FAR80  NOP
        JSR NAME
        LDX PARAMS
        CPX #$08
        BCC FAR81
        JMP SYNTAX
FAR81  NOP
        STA $2110,X
        INC PARAMS
        JSR PEEK
        CMP #$3D
        BNE NODEFAULT
        JSR DEFAULTARG
        JMP DEFDONE
NODEFAULT CMP #$2C
        BNE DEFDONE
        INC CUR
        JMP DEFPAR
DEFDONE JSR RIGHT
        LDA #$09
        JSR PUT
        JSR SAVEP
        LDX FUNC
        LDA $0A
        STA $1C00,X
        LDA $0B
        STA $1D00,X
        JSR PARAMCOUNT
        STA $1E00,X
        JSR SAVEMETHOD
BIND    LDA PARAMS
        BEQ BODY
        JSR BINDSELF
        DEC PARAMS
        LDA #$03
        JSR PUT
        LDX PARAMS
        LDA $2110,X
        JSR PUT
        JMP BIND
BODY    LDA #$05
        JMP OPEN
RETSTMT LDA DEPTH
        BNE FAR82
        JMP SYNTAX
FAR82  NOP
        LDA $2240
        CMP #$05
        BEQ FAR83
        JMP SYNTAX
FAR83  NOP
        JSR EXPR
        LDA #$17
        JSR PUT
        PLA
        PLA
        JMP FINISH
CALLSITE LDA #$00
METHODARGS INC CUR
        LDY CONTEXT
        STY CTXTEMP
        TAY
        LDA CTXTEMP
        PHA
        TYA
        PHA
        JSR PEEK
        CMP #$29
        BEQ CALLEND
CALLARG JSR EXPR
        PLA
        CLC
        ADC #$01
        PHA
        JSR PEEK
        CMP #$2C
        BNE CALLEND
        INC CUR
        JMP CALLARG
CALLEND JSR RIGHT
        PLA
        STA PARAMS
        PLA
        STA CONTEXT
        PLA
        TAX
        LDA CONTEXT
        CMP #$FE
        BNE NOTDYN
        JMP EMITMETHOD
NOTDYN  CMP #$FF
        BEQ LONGER28
        JMP EXTCALL
LONGER28 LDA CLASSIDS,X
        BEQ REGULARFN
        LDA $1D00,X
        BNE REGULARFN
        JMP EMPTYCTOR
REGULARFN NOP
        LDA $1D00,X
        BNE FAR84
        JMP EXTCALL
FAR84  NOP
        LDA $1E00,X
        CMP PARAMS
        BEQ FAR85
        JSR USEDEFAULT
FAR85  NOP
        LDA #$16
        JSR PUT
        LDA $1C00,X
        JSR PUT
        LDA $1D00,X
        JSR PUT
        JMP CTORTAG
FUNC   DFB $00
PARAMS   DFB $00

LISTEXPR INC CUR
        JSR COMPSCAN
        LDA #$00
        PHA
        JSR PEEK
        CMP #$5D
        BEQ LISTEND
LISTARG JSR EXPR
        PLA
        CLC
        ADC #$01
        PHA
        JSR PEEK
        CMP #$2C
        BNE LISTEND
        INC CUR
        JSR PEEK
        CMP #$5D
        BNE LISTARG
LISTEND JSR RIGHTBR
        LDA #$18
        JSR PUT
        PLA
        JMP PUT
INDEXARG INC CUR
        JSR EXPR
RIGHTBR JSR PEEK
        CMP #$5D
        BEQ FAR86
        JMP SYNTAX
FAR86  NOP
        INC CUR
        RTS
MAYSET  LDA $0A
        STA OLDPC
        LDA $0B
        STA OLDHI
        LDA #$02
        JSR PUT
        LDA TARGET
        JSR PUT
MOREINDEX JSR READINDEX
        JSR PEEK
        CMP #$5B
        BEQ MOREINDEX
        CMP #$3D
        BEQ SETVAL
        LDA OLDPC
        STA $0A
        LDA OLDHI
        STA $0B
        JMP BARE
SETVAL  JSR UNPUT
        INC CUR
        JSR EXPR
        LDA #$1B
        JSR PUT
        JMP FINISH
; Include one file at a time, in the program's namespace.
IMPORTFILE NOP
FAR87  NOP
        LDA INDENT
        ORA IMPORTING
        BEQ FAR88
        JMP SYNTAX
FAR88  NOP
        JSR PEEK
        LDX CUR
        LDY #$00
MODULEKEY LDA $2000,X
        BEQ MODULEPATH
        JSR UPPER
        JSR ALNUM
        BCS FAR89
        JMP SYNTAX
FAR89  NOP
        INY
        CPY #$0D
        BCC FAR90
        JMP SYNTAX
FAR90  NOP
        STA $1B00,Y
        LDA $2000,X
        STA NMBASE,Y
        INX
        JMP MODULEKEY
MODULEPATH CPY #$00
        BNE FAR91
        JMP SYNTAX
FAR91  LDA #$00
        STA NMLIB,Y
        JSR LIBIMPORT
        BCC SOURCEPY
        PLA
        PLA
        LDA ACTIVE
        BNE DIST32
        JMP PROMPT
DIST32 NOP
        JMP ANOTHER
SOURCEPY JSR REMEMBERMOD
        LDA ACTIVE
        BNE DIST33
        JMP SYNTAX
DIST33 NOP
        LDY MODLEN
        LDA #$2E
        STA $1B01,Y
        LDA #$50
        STA $1B02,Y
        LDA #$59
        STA $1B03,Y
        TYA
        CLC
        ADC #$03
        STA $1B00
        JSR OPENIT
        LDA #$0B
        JSR GETDATA
        JSR SHUT
        LDA GOTH
        CMP #$0B
        BCC FAR92
        JMP SYNTAX
FAR92  NOP
        CLC
        ADC #$10
        STA GOTH
        INC IMPORTING
        LDA #$10
        STA $1B
        LDA #$00
        STA $1A
        PLA
        PLA
MOREMODULE LDX #$00
MODCHAR LDA $1B
        CMP GOTH
        BNE MODREAD
        LDA $1A
        CMP GOTL
        BNE MODREAD
        LDA #$00
        STA IMPORTING
        CPX #$00
        BNE FAR93
        JMP ANOTHER
FAR93  NOP
        JMP MODPARSE
MODREAD LDY #$00
        LDA ($1A),Y
        INC $1A
        BNE MODNEXT
        INC $1B
MODNEXT AND #$7F
        CMP #$0D
        BEQ MODEOL
        CMP #$0A
        BEQ MODEOL
        CMP #$20
        BCS FAR94
        JMP SYNTAX
FAR94  NOP
        CPX #$4F
        BCC FAR95
        JMP SYNTAX
FAR95  NOP
        STA $2000,X
        INX
        JMP MODCHAR
MODEOL  CPX #$00
        BEQ MOREMODULE
MODPARSE LDA #$00
        STA $2000,X
        JMP PARSE
IMPORTING   DFB $00
OLDPC   DFB $00
OLDHI   DFB $00

TAGLINE LDA ACTIVE
        BEQ NOTAG
        LDA #$1C
        JSR PUT
        LDA ROW
        JSR PUT
        LDA ROWH
        JMP PUT
NOTAG   RTS
WHERE   LDA ACTIVE
        CMP #$01
        BEQ LONG9
        JMP CR
LONG9 NOP
        LDX #$00
ATMSG   LDA LINEMSG,X
        BEQ ATLINE
        JSR CHAR
        INX
        BNE ATMSG
ATLINE  JSR ROWNUM
        JMP CR
SRCFULL LDX #$00
        BEQ PRINTERR
BCFULL  LDX #$0C
PRINTERR TXA
        LDX TOP
        TXS
        TAX
ERRMORE LDA LIMITMSG,X
        BEQ ERREND
        JSR CHAR
        INX
        BNE ERRMORE
ERREND  JSR WHERE
        JMP PROMPT
DECOUT  STA DLO
        STY DHI
        LDA #$00
        STA DSEEN
        LDY #$04
DPLACE  LDX #$30
DIGTRY  SEC
        LDA DLO
        SBC POWLO,Y
        STA DTMP
        LDA DHI
        SBC POWHI,Y
        BCC DIGFIN
        STA DHI
        LDA DTMP
        STA DLO
        INX
        BNE DIGTRY
DIGFIN  CPX #$30
        BNE DIGEMIT
        CPY #$00
        BEQ DIGEMIT
        LDA DSEEN
        BEQ DIGCONT
DIGEMIT STX DSEEN
        TXA
        JSR CHAR
DIGCONT DEY
        BPL DPLACE
        RTS
DLO   DFB $00
DHI   DFB $00
DTMP   DFB $00
DSEEN   DFB $00
ERRSTACK   DFB $00
LINEMSG DFB $20,$4C,$49,$4E,$45,$20,$00
LIMITMSG DFB $53,$4F,$55,$52,$43,$45,$20,$46,$55,$4C,$4C,$00,$42,$59,$54,$45,$43,$4F,$44,$45,$20,$46,$55,$4C,$4C,$00

; Direct definitions occupy the editor buffer. Never run a loaded file implicitly.
INTERACT LDX #$2F
        JSR WORD
        BCC IDIRECT
        LDA DIRECT
        BNE IDEF
        LDA COUNT
        ORA COUNTH
        BNE IPARSE
IDEF    LDA #$01
        STA DIRECT
        STA DEFMODE
        STA RECORD
        JMP NCHANGE
IDIRECT LDA DIRECT
        BEQ IPARSE
        LDX #$00
ISAVE   LDA $2000,X
        STA $2120,X
        INX
        CMP #$00
        BNE ISAVE
        INC RUNNOW
        JMP CRUN
IPARSE  JMP PARSE
ENDBLOCK LDA DEFMODE
        BNE IDEFEND
        JMP PROMPT
IDEFEND    LDA #$00
        STA DEFMODE
        STA RECORD
        JMP CRUN
RUNLAST LDA RUNNOW
        BEQ IFIN
        LDA #$00
        STA RUNNOW
        STA INDENT
        JSR UNWIND
        LDA #$00
        STA ACTIVE
        LDX #$00
IRESTORE LDA $2120,X
        STA $2000,X
        INX
        CMP #$00
        BNE IRESTORE
        JMP PARSE
IFIN    JMP ENDPROG
RUNNOW  DFB $00
DEFMODE DFB $00
DIRECT  DFB $00

; One top-level exception handler, typed or bare.
CTRY    NOP
        LDA #$32
        JSR PUT
        JSR SAVEP
        LDA #$00
        JSR PUT
        LDA #$06
        JMP OPEN
CEXCEPT LDX #$4E
        JSR WORD
        BCC CERR
        JSR PEEK
        CMP #$3A
        BEQ CANY
        LDX #$7F
        JSR WORD
        BCS CANY
        LDX #$55
        JSR WORD
        BCC CNZ
        LDA #$07
        BNE CTYPE
CNZ     LDX #$67
        JSR WORD
        BCC CNN
        LDA #$05
        BNE CTYPE
CNN     JSR ERRTOKEN
        BCS CTYPE
        LDX #$71
        JSR WORD
        BCC CERR
        LDA #$06
        BNE CTYPE
CANY    LDA #$00
CTYPE   LDY #$02
        STA $C005
        STA ($0E),Y
        STA $C004
        LDA #$33
        JSR PUT
        JMP FAR44
CERR    JMP SYNTAX
BCENDHI DFB $00
; Encode a small signed decimal exponent after the mantissa.
EXPTEST JSR UPPER
        CMP #$45
        BEQ EXPNUM
        JMP REALFIN
EXPNUM  INC CUR
        LDA DOTS
        CMP #$02
        BCS EXPBAD
        LDA #$01
        STA DOTS
        LDA #$45
        JSR PUT
        LDA #$00
        STA EXPVALUE
        STA EXPSIGN
        LDX CUR
        LDA $2000,X
        CMP #$2D
        BNE EXPPLUS
        INC EXPSIGN
        BNE EXPSKIP
EXPPLUS CMP #$2B
        BNE EXPGET
EXPSKIP INC CUR
EXPGET  LDX CUR
        JSR EXPDIG
        BCS EXPBAD
EXPAGAIN STA EXPTMP
        LDA EXPVALUE
        CMP #$03
        BCS EXPBAD
        ASL A
        STA EXPVALUE
        ASL A
        ASL A
        ADC EXPVALUE
        ADC EXPTMP
        CMP #$1B
        BCS EXPBAD
        STA EXPVALUE
        INX
        JSR EXPDIG
        BCC EXPAGAIN
        STX CUR
        LDA EXPVALUE
        LDY EXPSIGN
        BEQ EXPPUT
        ORA #$80
EXPPUT  JSR PUT
        JMP REALFIN
EXPDIG  LDA $2000,X
        SEC
        SBC #$30
        CMP #$0A
        RTS
EXPBAD  JMP SYNTAX
EXPSIGN DFB $00
EXPVALUE DFB $00
EXPTMP DFB $00
