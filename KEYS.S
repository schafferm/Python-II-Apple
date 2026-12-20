KEYCODE LDA $C000
        BMI KEYDOWN
        LDA #$00
KEYDOWN AND #$7F
        STA $2800,X
        LDA #$00
        STA $2900,X
        JMP UP
