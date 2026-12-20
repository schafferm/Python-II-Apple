; Nonblocking 6551, slot ROM reads and signature-gated TMS9914 byte I/O.
SCSTATUS JSR APSLOT
        LDA $C089,Y
        JMP APRESULT
SCCFG   JSR APBYTE
        STA APDATA
        JSR APSLOT
        LDA APDATA
        STA $C08B,Y
        LDA #$0B
        STA $C08A,Y
        JMP APZERO
SCRWRITE JSR OBJARG
        STA SCLEN
        LDY #$FF
        LDA ($14),Y
        BEQ SCOK
        JMP TYPEERR
SCOK    JSR APSLOT
        STY APOFF
        LDA #$00
        STA SCDONE
SCNEXT  LDY SCDONE
        CPY SCLEN
        BEQ SCEND
        INY
        LDA ($14),Y
        STA APDATA
        LDY APOFF
        LDA #$00
        STA SCCNT
SCWAIT  LDA $C089,Y
        AND #$10
        BNE SCREADY
        DEC SCCNT
        BNE SCWAIT
        BEQ SCEND
SCREADY LDA APDATA
        STA $C088,Y
        INC SCDONE
        JMP SCNEXT
SCEND   LDA SCDONE
        JMP APRESULT
SCLEN DFB $00
SCDONE DFB $00
SCCNT DFB $00
SLROM   JSR APBYTE
        STA $1C
        JSR APSLOT
        LDA APSNUM
        ORA #$C0
        STA $1D
        LDY #$00
        LDA ($1C),Y
        JMP APRESULT
IEEEPORT JSR APSLOT
        STY APOFF
        LDA APSNUM
        ORA #$C0
        STA $1D
        LDA #$38
        STA $1C
        LDY #$07
IECOMPARE LDA ($1C),Y
        CMP APSIG,Y
        BNE INOCARD
        DEY
        BPL IECOMPARE
        LDY APOFF
        RTS
INOCARD PLA
        PLA
        JMP APBAD
IEAUX   JSR APBYTE
        STA APDATA
        JSR IEEEPORT
        LDA APDATA
        STA $C083,Y
        JMP APZERO
IEADDR  JSR APBYTE
        CMP #$1F
        BCC IEVALID
        JMP TYPEERR
IEVALID STA APDATA
        JSR IEEEPORT
        LDA APDATA
        STA $C084,Y
        JMP APZERO
IESTATE JSR IEEEPORT
        LDA $C082,Y
        JMP APRESULT
IEPOLL  JSR IEEEPORT
        LDA $C080,Y
        ORA IEFLAGS,Y
        STA IEFLAGS,Y
        JMP APRESULT
IEIN    JSR IEEEPORT
        LDA $C080,Y
        ORA IEFLAGS,Y
        STA IEFLAGS,Y
        AND #$20
        BEQ IEBUSY
        LDA IEFLAGS,Y
        AND #$DF
        STA IEFLAGS,Y
        LDA $C087,Y
        JMP APRESULT
IEOUT   JSR APBYTE
        STA APDATA
        JSR IEEEPORT
        LDA $C080,Y
        ORA IEFLAGS,Y
        STA IEFLAGS,Y
        AND #$10
        BEQ IEBUSY
        LDA IEFLAGS,Y
        AND #$EF
        STA IEFLAGS,Y
        LDA APDATA
        STA $C087,Y
        JMP APRESULT
IEBUSY  JMP APBAD
IEFLAGS DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
