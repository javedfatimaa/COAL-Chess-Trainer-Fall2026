; ============================================================
; game.asm - game loop for Human-Human and Human-AI
; ============================================================
INCLUDE Irvine32.inc
INCLUDE data.inc

.code

; ------------------------------------------------------------
; PlayGame: main chess loop driven by global gameMode.
; Ends when either king is captured (missing).
; ------------------------------------------------------------
PlayGame PROC USES eax
    inc totalGames
    invoke InitBoard
    mov currentTurn, COL_WHITE
    mov gameOver, 0

playLoop:
    cmp gameOver, 1
    je  gameDone

    invoke DisplayBoard

    IF DEBUG_MODE
        invoke PrintString, ADDR sDebugMode
    ENDIF

    cmp currentTurn, COL_WHITE
    jne checkBlack

    invoke PrintString, ADDR sWhiteTurn
    jmp humanMove

checkBlack:
    cmp gameMode, MODE_HUMAN_AI
    jne humanBlack

    invoke PrintString, ADDR sAITurn
    invoke GetAIMove
    cmp al, 0
    je  aiNoMoves
    call Crlf
    jmp moveReady

aiNoMoves:
    invoke PrintString, ADDR sNoAIMove
    mov gameOver, 1
    jmp gameDone

humanBlack:
    invoke PrintString, ADDR sBlackTurn

humanMove:
    invoke ReadMove
    cmp al, 0
    je  badFormat

    invoke ValidateMove
    cmp al, 0
    je  badMove

moveReady:
    invoke ExecuteMove

    invoke KingExists, COL_WHITE
    cmp al, 0
    je  gameOverScreen
    invoke KingExists, COL_BLACK
    cmp al, 0
    je  gameOverScreen

    xor currentTurn, 1
    jmp playLoop

badFormat:
    invoke PrintString, ADDR sBadFormat
    jmp humanMove
badMove:
    invoke PrintString, ADDR sBadMove
    jmp humanMove

gameOverScreen:
    invoke DisplayBoard
    invoke KingExists, COL_WHITE
    test al, al
    jz  blackWon
    invoke PrintString, ADDR sWhiteWin
    jmp showWin
blackWon:
    invoke PrintString, ADDR sBlackWin
showWin:
    invoke PrintString, ADDR sPause
    call ReadChar
    mov gameOver, 1

gameDone:
    ret
PlayGame ENDP

END