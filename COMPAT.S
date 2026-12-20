        ORG $B500
; Support import-qualified calls. Detect module prefix before emitting a variable load.
RESOLVE STA SAVENAME
        LDA #$FF
        STA CONTEXT
        LDX CUR
        LDA $2000,X
        CMP #$2E
        BNE POSSOPEN
        JSR STEM
        JSR FINDMOD
        BCS BUILTINMODULE
        JMP SOURCEQUAL
BUILTINMODULE STX CONTEXT
        INC CUR
        JSR PEEK
        JSR LETTERQ
        BCS LONGER34
        JMP SYNTAX
LONGER34 NOP
        JSR NAME
        STA SAVENAME
        RTS
POSSOPEN LDA $2100
        CMP #$4F
        BNE EXISTRES
        LDA $2101
        CMP #$50
        BNE EXISTRES
        LDA $2102
        CMP #$45
        BNE EXISTRES
        LDA $2103
        CMP #$4E
        BNE EXISTRES
        LDA $2104
        BNE EXISTRES
        JSR AUTOFILE
EXISTRES LDA SAVENAME
        RTS
SAVENAME DFB $00
SAVERET DFB $00
SAVERETH DFB $00
STEM    LDY #$00
STEMLP  LDA $2100,Y
        BEQ STEMEND
        STA $1B01,Y
        INY
        CPY #$0B
        BNE STEMLP
STEMEND STY MODLEN
        RTS
FROMSTMT LDA INDENT
        ORA IMPORTING
        BEQ LONGER35
        JMP SYNTAX
LONGER35 NOP
        JSR PEEK
        JSR LETTERQ
        BCS LONGER36
        JMP SYNTAX
LONGER36 NOP
        JSR NAME
        JSR STEM
        JSR ENSURE
        JSR FINDMOD
        BCS LONGER37
        JMP SYNTAX
LONGER37 NOP
        STX CONTEXT
        JSR PEEK
        LDX #$3E
        JSR WORD
        BCS LONGER38
        JMP SYNTAX
LONGER38 NOP
        JSR PEEK
        JSR LETTERQ
        BCS LONGER39
        JMP SYNTAX
LONGER39 NOP
        JSR NAME
        TAX
        LDA #$FF
        STA PARAMS
        JSR EXTCALL
        JSR PEEK
        CMP #$00
        BEQ LONGER40
        JMP SYNTAX
LONGER40 NOP
        PLA
        PLA
        JMP FINISH
AUTOFILE LDA $2E82
        BEQ LOADAUTO
        LDA $3C04
        CMP #$46
        BEQ LONGER41
        JMP SYNTAX
LONGER41 NOP
        RTS
LOADAUTO NOP
        LDY #$04
FCOPY   LDA FILENAME,Y
        STA $1B00,Y
        DEY
        BNE FCOPY
        LDY #$04
        JMP ENSURE
FILENAME DFB $20,$46,$49,$4C,$45
AUTOSTR LDA $2E84
        BEQ LONGER42
        JMP PFEND
LONGER42 NOP
        LDY #$06
SCOPY   LDA STRNAME,Y
        STA $1B00,Y
        DEY
        BNE SCOPY
        LDY #$06
ENSURE  LDA IMPORTING
        BEQ LONGER43
        JMP SYNTAX
LONGER43 NOP
        JSR LIBIMPORT
        BCS LONGER44
        JMP SYNTAX
LONGER44 NOP
        RTS
STRNAME DFB $20,$53,$54,$52,$49,$4E,$47
POSTFIX JSR PEEK
        CMP #$2E
        BNE PFEND
        INC CUR
        JSR PEEK
        JSR LETTERQ
        BCS LONGER45
        JMP SYNTAX
LONGER45 NOP
        JSR NAME
        JSR XMETHOD
        PHA
        LDA $2100
        CMP #$41
        BNE NXAPP
        JMP APPPARSE
NXAPP   CMP #$57
        BEQ FILEDOT
        CMP #$43
        BEQ FILEDOT
        CMP #$52
        BNE STRDOT
        LDA $2102
        CMP #$41
        BEQ FILEDOT
STRDOT  JSR AUTOSTR
        LDA #$04
        STA CONTEXT
        JMP ARGCHECK
FILEDOT JSR AUTOFILE
        LDA #$02
        STA CONTEXT
ARGCHECK JSR PEEK
        CMP #$28
        BEQ LONGER46
        JMP SYNTAX
LONGER46 NOP
        PLA
        STA DOTNAME
        JSR CALLMETHOD
        JMP POSTFIX
CALLMETHOD LDA DOTNAME
        PHA
        LDA #$01
        JMP METHODARGS
DOTNAME DFB $00
PFEND   RTS

EXTRACMD LDX #$00
BRECHECK LDA $2000,X
        JSR UPPER
        CMP BRKEY,X
        BNE TRYSCREEN
        INX
        CPX #$06
        BNE BRECHECK
        LDA #$04
        STA EDITOP
        JMP GETNUM
TRYSCREEN LDX #$00
SCRCHECK LDA $2000,X
        JSR UPPER
        CMP SCRKEY,X
        BEQ GOK
        JMP GTRY
GOK     NOP
        INX
        CPX #$07
        BNE SCRCHECK
        LDX TOP
        TXS
        LDX #$0A
SCRLOAD LDA SCRFILE,X
        STA $1B00,X
        DEX
        BPL SCRLOAD
        LDX #$01
        JSR CACHEOPEN
        LDA #$0A
        JSR GETDATA
        JSR SHUT
        LDA GOTH
        CMP #$09
        BEQ LONGER47
        JMP SYNTAX
LONGER47 NOP
        JMP $1000
NOCMD   RTS
SETBREAK LDX TOP
        TXS
        LDA WHICH
        STA BPLO
        LDA WHIGH
        STA BPHI
        JMP DISKOK
DBG     LDA STEPPING
        BNE DBSTOP
        LDA ROW
        CMP BPLO
        BNE NOCMD
        LDA ROWH
        CMP BPHI
        BNE NOCMD
DBSTOP  STX DBX
        LDA #$23
        JSR CHAR
        JSR ROWNUM
        LDX #$00
DBSHOW  LDA DBCMD,X
        JSR CHAR
        INX
        CPX #$10
        BNE DBSHOW
        JSR WKEY
        AND #$7F
        JSR UPPER
        PHA
        JSR CR
        PLA
        CMP #$1B
        BEQ DBABORT
        CMP #$03
        BEQ DBABORT
        CMP #$53
        BNE DBCONT
        INC STEPPING
        JMP DBBACK
DBCONT  LDA #$00
        STA STEPPING
DBBACK  LDX DBX
        RTS
DBABORT LDA #$08
        JMP FAIL
BRKEY   DFB $42,$52,$45,$41,$4B,$20
SCRKEY  DFB $53,$43,$52,$45,$45,$4E,$00
SCRFILE DFB $0A,$45,$44,$49,$54,$4F,$52,$2E,$42,$49,$4E
DBCMD   DFB $20,$53,$20,$53,$54,$45,$50,$20,$43,$20,$47,$4F,$20,$45,$53,$43
DBX     DFB $00
BPHI    DFB $00
BPLO    DFB $00
STEPPING DFB $00
VISUAL  DFB $00

GTRY    LDY #$00
GSTART  LDX #$00
GMATCH  LDA $2000,X
        JSR UPPER
        CMP GKEYS,Y
        BNE GNEXT
        INX
        INY
        LDA GKEYS,Y
        CMP #$FF
        BNE GMATCH
        LDX TOP
        TXS
GENTRYPT LDX #$09
GLOAD   LDA GFILE,X
        STA $1B00,X
        DEX
        BPL GLOAD
GOVLOAD LDX #$02
        JSR CACHEOPEN
        LDA #$09
        JSR GETDATA
        JSR SHUT
        LDA GOTH
        CMP #$09
        BNE GFAIL
        JMP $1000
GFAIL   JMP SYNTAX
GNEXT   LDA GKEYS,Y
        INY
        CMP #$FF
        BNE GNEXT
        LDA GKEYS,Y
        BNE GSTART
        RTS
GKEYS   DFB $44,$49,$52,$28,$FF,$48,$45,$4C,$50,$28,$FF,$4C,$49,$42,$52,$41,$52,$49,$45,$53,$00,$FF,$00
GFILE   DFB $09,$47,$55,$49,$44,$45,$2E,$42,$49,$4E
