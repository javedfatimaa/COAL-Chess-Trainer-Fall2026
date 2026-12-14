; GitHub: https://github.com/javedfatimaa/COAL-Chess-Trainer-Fall2026
; ============================================================
; main.asm - entry point and 7-option menu
; ============================================================
INCLUDE Irvine32.inc
.stack 4096
INCLUDE data.inc

.code

main PROC
menuLoop:
    call Clrscr
    invoke PrintString, ADDR sTitle
    invoke PrintString, ADDR sMenu
    call Crlf
    mov edx, OFFSET sChoice
    call WriteString
    call ReadChar
    call WriteChar
    call Crlf

    cmp al, '1'
    je  optHH
    cmp al, '2'
    je  optAI
    cmp al, '3'
    je  optRules
    cmp al, '4'
    je  optHistory
    cmp al, '5'
    je  optPuzzle
    cmp al, '6'
    je  optStats
    cmp al, '7'
    je  optExit
    jmp menuLoop

optHH:
    mov gameMode, MODE_HUMAN_HUMAN
    invoke PlayGame
    jmp menuLoop

optAI:
    mov gameMode, MODE_HUMAN_AI
    invoke PlayGame
    jmp menuLoop

optRules:
    invoke PrintRules
    jmp menuLoop

optHistory:
    invoke MoveHistoryProc
    jmp menuLoop

optPuzzle:
    invoke KnightPuzzle
    jmp menuLoop

optStats:
    invoke StatsProc
    jmp menuLoop

optExit:
    invoke PrintString, ADDR sBye
    exit
main ENDP

END main