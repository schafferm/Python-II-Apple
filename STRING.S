STARG   JSR OBJARG
        LDY #$FF
        LDA ($14),Y
        BEQ DIST1
        JMP TYPEERR
DIST1 NOP
        INY
        LDA ($14),Y
        RTS
STREAD  JSR STARG
        STA STLEN
        LDA $15
        STA $17
        LDY #$00
        STY $16
        STY STSTART
        RTS
STUPPER LDA #$01
        BNE STCASE
STLOWER LDA #$02
STCASE  PHA
        JSR ALLOC
        LDA $15
        STA STDEST
        JSR STREAD
        PLA
        STA STMODE
        JMP STCOPY
STSTRIP JSR ALLOC
        LDA $15
        STA STDEST
        JSR STREAD
STTRIM  CPY STLEN
        BEQ STTRIMEND
        INY
        LDA ($16),Y
        CMP #$20
        BNE STTRIMEND
        STY STSTART
        JMP STTRIM
STTRIMEND LDY STLEN
        CPY STSTART
        BEQ STPLAIN
        LDA ($16),Y
        CMP #$20
        BNE STPLAIN
        DEC STLEN
        JMP STTRIMEND
STBOUND JSR POP
        LDA $2D00,X
        CMP #$01
        BEQ DIST2
        JMP TYPEERR
DIST2 NOP
        LDA $2900,X
        BEQ DIST3
        JMP TYPEERR
DIST3 NOP
        LDA $2800,X
        RTS
STSLICE JSR ALLOC
        LDA $15
        STA STDEST
        JSR STBOUND
        STA STEND
        JSR STBOUND
        PHA
        JSR STREAD
        PLA
        STA STSTART
        LDA STEND
        CMP STLEN
        BCS STPLAIN
        STA STLEN
STPLAIN LDA #$00
        STA STMODE
STCOPY  LDA STDEST
        STA $15
        LDY #$00
        STY STCOUNT
STLOOP  LDY STSTART
        CPY STLEN
        BCS STDONE
        INY
        STY STSTART
        LDA ($16),Y
        LDY STMODE
        BEQ STSTORE
        CPY #$01
        BNE STLOW
        JSR UPPER
        JMP STSTORE
STLOW   CMP #$41
        BCC STSTORE
        CMP #$5B
        BCS STSTORE
        ORA #$20
STSTORE JSR STADD
        JMP STLOOP
STADD   INC STCOUNT
        LDY STCOUNT
        CPY #$FF
        BNE DIST4
        JMP TYPEERR
DIST4 NOP
        STA ($14),Y
        RTS
STDONE  LDA STCOUNT
        LDY #$00
        STA ($14),Y
        JMP OBJUP
STFIND  LDA #$00
        STA STDEST
        JMP STSEARCH
STREPLACE JSR ALLOC
        LDA $15
        STA STDEST
        JSR STARG
        LDA $15
        STA $1F
        STY $1E
STSEARCH JSR STARG
        STA STPAT
        LDA $15
        STA $1D
        STY $1C
        JSR STREAD
        LDA STDEST
        STA $15
        STY STCOUNT
        LDA STPAT
        BNE STSCAN
        LDA STDEST
        BEQ DIST5
        JMP TYPEERR
DIST5 NOP
        JMP STFOUND
STSCAN  LDA STSTART
        CMP STLEN
        BCS STNOMORE
        CLC
        ADC STPAT
        BCS STMISMATCH
        SEC
        SBC #$01
        CMP STLEN
        BCS STMISMATCH
        LDA STSTART
        STA $16
        LDY STPAT
STMATCH LDA ($16),Y
        CMP ($1C),Y
        BNE STMISMATCH
        DEY
        BNE STMATCH
        LDA STDEST
        BEQ STFOUND
STREPL  LDY #$00
        STY STPOS
STAPP   LDY #$00
        LDA ($1E),Y
        CMP STPOS
        BEQ STSTEP
        INC STPOS
        LDY STPOS
        LDA ($1E),Y
        JSR STADD
        JMP STAPP
STSTEP  CLC
        LDA STSTART
        ADC STPAT
        STA STSTART
        JMP STSCAN
STMISMATCH INC STSTART
        LDA STDEST
        BEQ STSCAN
        LDA #$00
        STA $16
        LDY STSTART
        LDA ($16),Y
        JSR STADD
        JMP STSCAN
STNOMORE LDA #$00
        STA $16
        LDA STDEST
        BEQ DIST6
        JMP STDONE
DIST6 NOP
        LDA #$FF
        STA $2800,X
        STA $2900,X
        JMP UP
STFOUND LDA #$00
        STA $16
        STA $2900,X
        LDA STSTART
        STA $2800,X
        JMP UP
STTEXTIN JSR ALLOC
        STX STREG
        LDA #$00
        STA STCOUNT
STGET   JSR WKEY
        AND #$7F
        CMP #$0D
        BEQ STFIN
        CMP #$08
        BEQ STBACK
        CMP #$7F
        BEQ STBACK
        CMP #$20
        BCC STGET
        JSR STADD
        JSR CHAR
        JMP STGET
STBACK  LDA STCOUNT
        BEQ STGET
        DEC STCOUNT
        LDA #$08
        JSR CHAR
        LDA #$20
        JSR CHAR
        LDA #$08
        JSR CHAR
        JMP STGET
STFIN   JSR CR
        LDX STREG
        JMP STDONE
STREG   DFB $00
STLEN   DFB $00
STCOUNT DFB $00
STPOS   DFB $00
STMODE  DFB $00
STSTART DFB $00
STEND   DFB $00
STDEST  DFB $00
STPAT   DFB $00
