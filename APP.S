; Linked runtime. Restore the collection overlay from the auxiliary image.
        ORG $6F00
APPREST LDA #$00
        STA $08
        STA $10
        LDA #$20
        STA $09
        LDA #$10
        STA $11
        LDY #$00
ARBYTE  JSR ASRC
        STA ($10),Y
        INY
        BNE ARBYTE
        INC $09
        INC $11
        LDA $11
        CMP #$1B
        BNE ARBYTE
        JMP OVOK
APPMAIN LDX #$FF
        TXS
        STX TOP
        JSR RESET
        JSR INIT
        LDA #$00
        STA BPLO
        STA BPHI
        STA STEPPING
        STA INPUTTING
        STA EDITOP
        STA RECORD
        STA REPLACE
        STA IMPORTING
        STA VISUAL
        STA CAPTURE
        STA WITHON
        LDA #$01
        STA ACTIVE
        JSR $FB2F
        JSR TEXT80
        JSR $7400
APPDONE LDX #$FF
        TXS
        JSR CLEANFILE
        JSR CR
        LDX #$00
APPMORE LDA APPMSG,X
        BEQ APPWAIT
        JSR CHAR
        INX
        BNE APPMORE
APPWAIT JSR WKEY
        AND #$7F
        CMP #$0D
        BNE APPWAIT
        JMP APPMAIN
APPMSG DFB $52,$45,$54,$55,$52,$4E,$20,$54,$4F,$20,$52,$45,$50,$4C,$41,$59,$00
