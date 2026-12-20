        JMP FIDEFAULT
        JMP FIPART
        JMP FICLEAN
FICLEAN LDA #$00
        STA FIMODE
        RTS
FIDEFAULT LDA FIMODE
        BEQ FINEW
        JMP TYPEERR
FINEW   LDA #$52
        JMP FIMODESET
FIPART  JSR POP
        LDA $2D00,X
        CMP #$01
        BNE FIPBAD
        LDA $2900,X
        BMI FIREADALL
        BNE FIPBAD
        LDA $2800,X
        CMP #$FF
        BEQ FIPBAD
        STA FIMAX
        LDA #$00
        STA FILINE
        JMP FIRDREADY
FIREADALL JMP FIREAD
FIPBAD  JMP TYPEERR
FIMAX   DFB $00
; One logical file. Close ProDOS reference before returning from each operation.
FISTR   JSR OBJARG
        LDY #$FF
        LDA ($14),Y
        BEQ DIST7
        JMP TYPEERR
DIST7 NOP
        INY
        LDA ($14),Y
        RTS
FINAME  JSR FISTR
        CMP #$40
        BCC DIST8
        JMP TYPEERR
DIST8 NOP
        CMP #$00
        BNE DIST9
        JMP TYPEERR
DIST9 NOP
        STA $1B00
        TAY
FINCOPY LDA ($14),Y
        JSR CHECKPATH
DIST10 NOP
        JSR UPPER
        STA $1B00,Y
        DEY
        BNE FINCOPY
        STX FIREG
        JMP DPATH
FIINFO  JSR $BF00
        DFB $C4
        DA FIIP
        BIT $C082
        BCC DIST11
        JMP DISKERR
DIST11 NOP
        LDA FITYPE
        CMP #$04
        BEQ DIST12
        JMP TYPEERR
DIST12 NOP
        RTS
FIOPEN  LDA FIMODE
        BEQ DIST13
        JMP TYPEERR
DIST13 NOP
        JSR FISTR
        CMP #$01
        BEQ DIST14
        JMP TYPEERR
DIST14 NOP
        INY
        LDA ($14),Y
        JSR UPPER
FIMODESET STA FIWANT
        JSR FINAME
        LDA FIWANT
        CMP #$57
        BNE EXISTING
        JSR $BF00
        DFB $C0
        DA CREATEP
        BIT $C082
        BCC DIST15
        JMP DISKERR
DIST15 NOP
        JMP FIBEGIN
EXISTING CMP #$41
        BEQ VALIDMODE
        CMP #$52
        BEQ DIST16
        JMP TYPEERR
DIST16 NOP
VALIDMODE JSR FIINFO
FIBEGIN LDX $1B00
FIREMEM LDA $1B00,X
        STA FINAM,X
        DEX
        BPL FIREMEM
        LDA #$00
        STA FIPOS
        STA FIPOSH
        STA FIPOST
        LDA FIWANT
        STA FIMODE
        LDA #$01
        JMP FIRETURN
FIHANDLE JSR POP
        STX FIREG
        LDA $2D00,X
        CMP #$01
        BEQ DIST17
        JMP TYPEERR
DIST17 NOP
        LDA $2900,X
        BEQ DIST18
        JMP TYPEERR
DIST18 NOP
        LDA $2800,X
        CMP #$01
        BEQ DIST19
        JMP TYPEERR
DIST19 NOP
        LDA FIMODE
        BNE DIST20
        JMP TYPEERR
DIST20 NOP
        RTS
FICLOSE JSR FIHANDLE
        LDA #$00
        STA FIMODE
        JMP FIRETURN
FIREOPEN LDA #$00
        STA OVCACHE
        LDX FINAM
FICOPY  LDA FINAM,X
        STA $1B00,X
        DEX
        BPL FICOPY
        JSR FIINFO
        JSR OPENIT
        LDA REFNO
        STA FIMREF
        LDA #$10
        STA BUFHI
        LDA #$00
        STA REQH
        RTS
FIREAD  LDA #$00
        BEQ FIRD
FIREADLINE LDA #$01
FIRD    STA FILINE
        LDA #$FE
        STA FIMAX
FIRDREADY NOP
        JSR FIHANDLE
        CMP #$52
        BEQ DIST21
        JMP TYPEERR
DIST21 NOP
        JSR ALLOC
        LDA $15
        STA FIPAGE
        JSR FIREOPEN
        JSR FISEEK
        LDA FIMAX
        STA REQL
        JSR $BF00
        DFB $CA
        DA IOP
        BIT $C082
        BCC FICLOSER
        CMP #$4C
        BNE FIERROR
        LDA #$00
        STA GOTL
        CLC
FICLOSER JSR SHUT
        LDA #$00
        STA $14
        LDA FIPAGE
        STA $15
        LDX #$00
        LDY #$00
FICOPYR CPX GOTL
        BEQ FIRDEND
        LDA $1000,X
        INX
        AND #$7F
        CMP #$0D
        BEQ FICR
        CMP #$0A
        BNE FIRDAPP
FICR    LDA FILINE
        BNE FIRDEND
        LDA #$0D
FIRDAPP INY
        STA ($14),Y
        JMP FICOPYR
FIRDEND TYA
        LDY #$00
        STA ($14),Y
        TXA
        CLC
        ADC FIPOS
        STA FIPOS
        BCC FIRDPUSH
        INC FIPOSH
        BNE FIRDPUSH
        INC FIPOST
FIRDPUSH LDX FIREG
        JMP OBJUP
FIERROR SEC
        JSR SHUT
        JMP TYPEERR
FISEEK  JSR $BF00
        DFB $CE
        DA FIMARK
        BIT $C082
        BCS FIERROR
        RTS
FIWRITE LDA #$00
        BEQ FIWR
FIWRITELN LDA #$01
FIWR    STA FILINE
        JSR FISTR
        STA FISIZE
        TAY
FIWCOPY CPY #$00
        BEQ FIWCOPIED
        LDA ($14),Y
        STA $0FFF,Y
        DEY
        JMP FIWCOPY
FIWCOPIED LDA FILINE
        BEQ FIWNOLF
        LDY FISIZE
        LDA #$0D
        STA $1000,Y
        INC FISIZE
FIWNOLF JSR FIHANDLE
        CMP #$52
        BNE DIST22
        JMP TYPEERR
DIST22 NOP
        JSR FIREOPEN
        JSR $BF00
        DFB $D1
        DA FIMARK
        BIT $C082
        BCS FIERROR
        JSR FISEEK
        LDA FISIZE
        STA REQL
        JSR $BF00
        DFB $CB
        DA IOP
        BIT $C082
        JSR SHUT
        LDA GOTL
FIRETURN LDX FIREG
        STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
FIDELETE LDA FIMODE
        BEQ DIST23
        JMP TYPEERR
DIST23 NOP
        JSR FINAME
        JSR FIINFO
        JSR $BF00
        DFB $C1
        DA PREFIXP
        BIT $C082
        BCC DIST24
        JMP DISKERR
DIST24 NOP
        LDA #$00
        JMP FIRETURN
FIRENAME LDA FIMODE
        BEQ DIST25
        JMP TYPEERR
DIST25 NOP
        JSR FINAME
        LDY $1B00
FIRENCOPY LDA $1B00,Y
        STA $1B40,Y
        DEY
        BPL FIRENCOPY
        JSR FINAME
        JSR FIINFO
        JSR $BF00
        DFB $C2
        DA FIRENP
        BIT $C082
        BCC DIST26
        JMP DISKERR
DIST26 NOP
        LDA #$00
        JMP FIRETURN
FIRENP  DFB $02,$00,$1B,$40,$1B
FIIP    DFB $0A,$00,$1B,$00
FITYPE  DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
FIMARK  DFB $02
FIMREF  DFB $00
FIPOS   DFB $00
FIPOSH  DFB $00
FIPOST  DFB $00
FIMODE  DFB $00
FIWANT  DFB $00
FILINE  DFB $00
FISIZE  DFB $00
FIREG   DFB $00
FIPAGE  DFB $00
FINAM   DFB $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
