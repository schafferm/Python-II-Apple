; OS lives in the small driver slot so FILE may coexist.
OSMKDIR JSR OSPATH
        JSR $BF00
        DFB $C0
        DA OSDIRP
        BIT $C082
        BCS OSERROR
        LDX OSREG
        LDA #$3C
        JMP LOGVM
OSERROR JMP DISKERR
OSDIRP  DFB $07,$00,$1B,$C3,$0F,$00,$00,$0D,$00,$00,$00,$00
OSGETCWD STX OSREG
        JSR $BF00
        DFB $C7
        DA PREFIXP
        BIT $C082
        BCS OSERROR
        LDX OSREG
        JSR ALLOC
        LDY $1B00
OSCOPY  LDA $1B00,Y
        STA ($14),Y
        DEY
        BPL OSCOPY
        JMP OBJUP
OSPATH  JSR OBJARG
        STX OSREG
        CMP #$40
        BCS OSPBAD
        CMP #$00
        BEQ OSPBAD
        TAY
OSPN    LDA ($14),Y
        JSR CHECKPATH
        JSR UPPER
        STA $1B00,Y
        DEY
        BNE OSPN
        LDA ($14),Y
        STA $1B00
        JMP DPATH
OSPBAD  JMP TYPEERR
OSREG   DFB $00
OSLISTDIR JSR OSPATH
        JMP DIRLIST
