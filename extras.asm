; ============================================================
; extras.asm - LCG RNG, AI, Move History, Knight Puzzle, Stats
; ============================================================
INCLUDE Irvine32.inc
INCLUDE data.inc
.686                                ; enable CMOVcc (Pentium Pro+)

.data
sortI       DWORD 0
sortJ       DWORD 0
tempMove    Move <>
scaledVal   DWORD 0
scaledVal2  DWORD 0
searchChar  BYTE 0
inBuf2      BYTE 16 DUP(0)
pieceChars  BYTE " PNBRQK"          ; index 1..6 -> P,N,B,R,Q,K

.code

; ------------------------------------------------------------
; LCGNext: own Linear Congruential Generator.
; Returns EAX = new seed.
; ------------------------------------------------------------
LCGNext PROC
    mov eax, lcgSeed
    imul eax, eax, 1103515245
    add eax, 12345
    rol eax, 7
    mov lcgSeed, eax
    ret
LCGNext ENDP

; ------------------------------------------------------------
; GetAIMove: capture-first AI with LCG random fallback.
; Uses ENTER/LEAVE, CMOVG, BTS, DIV.
; Returns AL=1 if move chosen, 0 if no legal moves.
; ------------------------------------------------------------
GetAIMove PROC
    ENTER 48, 0
    push ebx
    push esi
    push edi

    ; Locals:
    ; [ebp-4]  bestCapVal
    ; [ebp-8]  bestFR
    ; [ebp-12] bestFC
    ; [ebp-16] bestTR
    ; [ebp-20] bestTC
    ; [ebp-24] randFR
    ; [ebp-28] randFC
    ; [ebp-32] randTR
    ; [ebp-36] randTC
    ; [ebp-40] randCount
    ; [ebp-44] r
    ; [ebp-48] c

    mov DWORD PTR [ebp-4], 0
    mov DWORD PTR [ebp-8], 0
    mov DWORD PTR [ebp-12], 0
    mov DWORD PTR [ebp-16], 0
    mov DWORD PTR [ebp-20], 0
    mov DWORD PTR [ebp-24], 0
    mov DWORD PTR [ebp-28], 0
    mov DWORD PTR [ebp-32], 0
    mov DWORD PTR [ebp-36], 0
    mov DWORD PTR [ebp-40], 0
    mov DWORD PTR [ebp-44], 0       ; r = 0

aiRowL:
    mov eax, [ebp-44]
    cmp eax, 8
    jge aiScanDone

    mov DWORD PTR [ebp-48], 0       ; c = 0
aiColL:
    mov eax, [ebp-48]
    cmp eax, 8
    jge aiNextRow

    mov eax, [ebp-44]
    shl eax, 3
    add eax, [ebp-48]
    lea esi, board
    cmp BYTE PTR [esi + eax*4 + 0], PT_EMPTY
    je  aiNextCol
    cmp BYTE PTR [esi + eax*4 + 1], COL_BLACK
    jne aiNextCol

    mov edi, 0                      ; tr = 0
aiTrL:
    cmp edi, 8
    jge aiNextCol
    mov ebx, 0                      ; tc = 0
aiTcL:
    cmp ebx, 8
    jge aiNextTr

    mov eax, [ebp-44]
    mov fromRow, al
    mov eax, [ebp-48]
    mov fromCol, al
    mov eax, edi
    mov toRow, al
    mov eax, ebx
    mov toCol, al

    invoke ValidateMove
    test al, al
    jz  aiNextTc

    inc DWORD PTR [ebp-40]

    mov eax, edi
    shl eax, 3
    add eax, ebx
    lea esi, board
    movzx edx, BYTE PTR [esi + eax*4 + 0]

    mov ecx, [ebp-4]
    cmp edx, ecx
    cmovg ecx, edx
    cmp edx, [ebp-4]
    jle aiNoBest
    mov DWORD PTR [ebp-4], ecx
    mov eax, [ebp-44]
    mov DWORD PTR [ebp-8], eax
    mov eax, [ebp-48]
    mov DWORD PTR [ebp-12], eax
    mov DWORD PTR [ebp-16], edi
    mov DWORD PTR [ebp-20], ebx
aiNoBest:

    call LCGNext
    xor edx, edx
    div DWORD PTR [ebp-40]
    test edx, edx
    jnz aiNextTc
    mov eax, [ebp-44]
    mov DWORD PTR [ebp-24], eax
    mov eax, [ebp-48]
    mov DWORD PTR [ebp-28], eax
    mov DWORD PTR [ebp-32], edi
    mov DWORD PTR [ebp-36], ebx

aiNextTc:
    inc ebx
    jmp aiTcL
aiNextTr:
    inc edi
    jmp aiTrL
aiNextCol:
    inc DWORD PTR [ebp-48]
    jmp aiColL
aiNextRow:
    inc DWORD PTR [ebp-44]
    jmp aiRowL

aiScanDone:
    cmp DWORD PTR [ebp-40], 0
    je  aiNoMovesFound

    cmp DWORD PTR [ebp-4], 0
    jbe aiUseRand

    mov eax, [ebp-8]
    mov fromRow, al
    mov eax, [ebp-12]
    mov fromCol, al
    mov eax, [ebp-16]
    mov toRow, al
    mov eax, [ebp-20]
    mov toCol, al
    inc aiCaptures
    jmp aiFinish

aiUseRand:
    mov eax, [ebp-24]
    mov fromRow, al
    mov eax, [ebp-28]
    mov fromCol, al
    mov eax, [ebp-32]
    mov toRow, al
    mov eax, [ebp-36]
    mov toCol, al

aiFinish:
    inc aiMoves
    mov al, 1
    jmp aiExit

aiNoMovesFound:
    xor al, al

aiExit:
    pop edi
    pop esi
    pop ebx
    LEAVE
    ret
GetAIMove ENDP

; ------------------------------------------------------------
; ShowAllMoves (private): prints recorded moveHistory entries.
; ------------------------------------------------------------
ShowAllMoves PROC USES eax ebx edx esi
    invoke PrintString, ADDR sHistHdr
    xor ebx, ebx
shwL:
    cmp ebx, moveCount
    jae shwDone

    mov eax, ebx
    shl eax, 3
    lea esi, moveHistory
    add esi, eax

    mov eax, ebx
    inc eax
    call WriteInt
    mov al, '.'
    call WriteChar
    mov al, ' '
    call WriteChar

    movzx eax, [esi].Move.fromCol
    add al, 'a'
    call WriteChar
    mov al, '8'
    sub al, [esi].Move.fromRow
    call WriteChar
    mov al, '-'
    call WriteChar
    mov al, '>'
    call WriteChar

    movzx eax, [esi].Move.toCol
    add al, 'a'
    call WriteChar
    mov al, '8'
    sub al, [esi].Move.toRow
    call WriteChar

    mov al, ' '
    call WriteChar
    movzx eax, [esi].Move.pieceType
    lea edx, pieceChars
    add edx, eax
    mov al, [edx]
    call WriteChar

    cmp [esi].Move.capturedType, PT_EMPTY
    je  shwNext
    mov al, 'x'
    call WriteChar
    movzx eax, [esi].Move.capturedType
    lea edx, pieceChars
    add edx, eax
    mov al, [edx]
    call WriteChar
shwNext:
    call Crlf
    inc ebx
    jmp shwL
shwDone:
    invoke PrintString, ADDR sPause
    call ReadChar
    ret
ShowAllMoves ENDP

; ------------------------------------------------------------
; SortMoves (private): bubble sort moveHistory descending
; by capturedType using REP MOVSB struct swaps.
; ------------------------------------------------------------
SortMoves PROC USES eax ecx edx esi edi
    cmp moveCount, 2
    jb  sortDone

    mov sortI, 0
outerL:
    mov eax, sortI
    mov ecx, moveCount
    dec ecx
    cmp eax, ecx
    jae sortDone

    mov sortJ, 0
innerL:
    mov eax, sortJ
    mov ecx, moveCount
    dec ecx
    sub ecx, sortI
    cmp eax, ecx
    jae nextOuter

    mov eax, sortJ
    shl eax, 3
    lea esi, moveHistory
    add esi, eax
    lea edi, [esi + SIZEOF Move]

    mov al, [esi].Move.capturedType
    cmp al, [edi].Move.capturedType
    jae noSwap

    ; Swap 8 bytes using REP MOVSB
    push esi
    push edi
    lea edi, tempMove
    mov ecx, SIZEOF Move
    cld
    rep movsb
    pop edi
    pop esi

    mov eax, esi
    mov edx, edi
    mov esi, edx
    mov edi, eax
    mov ecx, SIZEOF Move
    rep movsb

    lea esi, tempMove
    mov ecx, SIZEOF Move
    rep movsb

noSwap:
    inc sortJ
    jmp innerL
nextOuter:
    inc sortI
    jmp outerL
sortDone:
    ret
SortMoves ENDP

; ------------------------------------------------------------
; SearchMoves (private): linear search moveHistory by pieceType
; using CMPSB.
; ------------------------------------------------------------
SearchMoves PROC USES eax ebx ecx edx esi edi
    invoke PrintString, ADDR sSearchPrompt
    call ReadChar
    call WriteChar
    call Crlf

    cmp al, 'a'
    jb  smUpper
    sub al, 32
smUpper:
    xor bl, bl
    cmp al, 'P'
    je  smP
    cmp al, 'N'
    je  smN
    cmp al, 'B'
    je  smB
    cmp al, 'R'
    je  smR
    cmp al, 'Q'
    je  smQ
    cmp al, 'K'
    je  smK
    jmp smBad
smP:
    mov bl, PT_PAWN
    jmp smHaveType
smN:
    mov bl, PT_KNIGHT
    jmp smHaveType
smB:
    mov bl, PT_BISHOP
    jmp smHaveType
smR:
    mov bl, PT_ROOK
    jmp smHaveType
smQ:
    mov bl, PT_QUEEN
    jmp smHaveType
smK:
    mov bl, PT_KING
    jmp smHaveType
smBad:
    invoke PrintString, ADDR sSearchNone
    invoke PrintString, ADDR sPause
    call ReadChar
    ret

smHaveType:
    mov searchChar, bl
    invoke PrintString, ADDR sSearchFound
    xor ebx, ebx
    xor ecx, ecx
smLoop:
    cmp ebx, moveCount
    jae smDone

    mov eax, ebx
    shl eax, 3
    lea esi, moveHistory
    add esi, eax
    add esi, 4                      ; offset of pieceType in Move
    lea edi, searchChar
    mov edx, ecx
    mov ecx, 1
    cld
    repe cmpsb
    mov ecx, edx
    jne smNext

    mov eax, ebx
    inc eax
    call WriteInt
    mov al, '.'
    call WriteChar
    mov al, ' '
    call WriteChar

    mov eax, ebx
    shl eax, 3
    lea esi, moveHistory
    add esi, eax
    movzx eax, [esi].Move.fromCol
    add al, 'a'
    call WriteChar
    mov al, '8'
    sub al, [esi].Move.fromRow
    call WriteChar
    mov al, '-'
    call WriteChar
    mov al, '>'
    call WriteChar
    movzx eax, [esi].Move.toCol
    add al, 'a'
    call WriteChar
    mov al, '8'
    sub al, [esi].Move.toRow
    call WriteChar
    call Crlf
    inc ecx
smNext:
    inc ebx
    jmp smLoop
smDone:
    test ecx, ecx
    jnz smPause
    invoke PrintString, ADDR sSearchNone
smPause:
    invoke PrintString, ADDR sPause
    call ReadChar
    ret
SearchMoves ENDP

; ------------------------------------------------------------
; MoveHistoryProc: Option 4 submenu.
; ------------------------------------------------------------
MoveHistoryProc PROC USES eax
mhMenu:
    call Clrscr
    invoke PrintString, ADDR sHistMenu
    call ReadChar
    call WriteChar
    call Crlf

    cmp al, '1'
    je  mhShow
    cmp al, '2'
    je  mhSort
    cmp al, '3'
    je  mhSearch
    cmp al, '4'
    je  mhDone
    jmp mhMenu

mhShow:
    call ShowAllMoves
    jmp mhMenu
mhSort:
    call SortMoves
    invoke PrintString, ADDR sSortDone
    invoke PrintString, ADDR sPause
    call ReadChar
    jmp mhMenu
mhSearch:
    call SearchMoves
    jmp mhMenu
mhDone:
    ret
MoveHistoryProc ENDP

; ------------------------------------------------------------
; KnightDFS: recursive DFS with backtracking.
; Returns EAX=1 if target reached, 0 otherwise.
; ------------------------------------------------------------
KnightDFS PROC USES ebx ecx edx esi edi curR:DWORD, curC:DWORD, tgtR:DWORD, tgtC:DWORD, depth:DWORD
    mov eax, curR
    cmp eax, tgtR
    jne dfsNotTarget
    mov eax, curC
    cmp eax, tgtC
    jne dfsNotTarget
    mov eax, 1
    ret
dfsNotTarget:

    cmp depth, 0
    jne dfsHasDepth
    xor eax, eax
    ret
dfsHasDepth:

    mov ebx, 0
knightL:
    cmp ebx, 8
    jge dfsFail

    lea esi, knightOffsets
    movsx eax, BYTE PTR [esi + ebx*2]
    add eax, curR

    movsx edx, BYTE PTR [esi + ebx*2 + 1]
    add edx, curC

    cmp eax, 0
    jl  knightNext
    cmp eax, 7
    jg  knightNext
    cmp edx, 0
    jl  knightNext
    cmp edx, 7
    jg  knightNext

    mov ecx, eax
    shl ecx, 3
    add ecx, edx

    lea esi, visited
    cmp BYTE PTR [esi + ecx], 0
    jne knightNext

    mov BYTE PTR [esi + ecx], 1

    mov edi, pathLen
    lea esi, pathRow
    mov BYTE PTR [esi + edi], al
    lea esi, pathCol
    mov BYTE PTR [esi + edi], dl
    inc pathLen

    mov ecx, depth
    dec ecx
    invoke KnightDFS, eax, edx, tgtR, tgtC, ecx
    cmp eax, 1
    je  dfsSuccess

    dec pathLen
    lea esi, knightOffsets
    movsx eax, BYTE PTR [esi + ebx*2]
    add eax, curR
    movsx edx, BYTE PTR [esi + ebx*2 + 1]
    add edx, curC
    mov ecx, eax
    shl ecx, 3
    add ecx, edx
    lea esi, visited
    mov BYTE PTR [esi + ecx], 0

knightNext:
    inc ebx
    jmp knightL

dfsSuccess:
    mov eax, 1
    ret
dfsFail:
    xor eax, eax
    ret
KnightDFS ENDP

; ------------------------------------------------------------
; KnightPuzzle: Option 5. Reads start/target squares, runs DFS,
; prints found path.
; ------------------------------------------------------------
KnightPuzzle PROC USES eax ebx ecx edx esi edi
    call Clrscr
    invoke PrintString, ADDR sPuzzlePrompt
    mov edx, OFFSET inBuf2
    mov ecx, 16
    call ReadString
    call Crlf

    invoke ParseInput, ADDR inBuf2
    cmp al, 0
    je  kpBad

    lea edi, visited
    mov ecx, 64
    xor eax, eax
    cld
    rep stosb

    mov pathLen, 1
    mov al, fromRow
    mov pathRow, al
    mov al, fromCol
    mov pathCol, al

    movzx eax, fromRow
    shl eax, 3
    movzx edx, fromCol
    add eax, edx
    lea esi, visited
    mov BYTE PTR [esi + eax], 1

    movzx eax, fromRow
    movzx ebx, fromCol
    movzx ecx, toRow
    movzx edx, toCol
    invoke KnightDFS, eax, ebx, ecx, edx, 15
    cmp eax, 1
    jne kpNone

    invoke PrintString, ADDR sPuzzleFound
    xor ebx, ebx
kpPrintL:
    cmp ebx, pathLen
    jae kpDone

    lea esi, pathCol
    movzx eax, BYTE PTR [esi + ebx]
    add al, 'a'
    call WriteChar

    lea esi, pathRow
    mov al, '8'
    sub al, BYTE PTR [esi + ebx]
    call WriteChar

    inc ebx
    cmp ebx, pathLen
    jae kpPrintL
    mov al, ' '
    call WriteChar
    mov al, '-'
    call WriteChar
    mov al, '>'
    call WriteChar
    mov al, ' '
    call WriteChar
    jmp kpPrintL

kpNone:
    invoke PrintString, ADDR sPuzzleNone
kpDone:
    call Crlf
    invoke PrintString, ADDR sPause
    call ReadChar
    ret
kpBad:
    invoke PrintString, ADDR sBadFormat
    invoke PrintString, ADDR sPause
    call ReadChar
    ret
KnightPuzzle ENDP

; ------------------------------------------------------------
; PrintScaled (private): prints EAX / 100 formatted as X.YY.
; ------------------------------------------------------------
PrintScaled PROC USES eax ebx edx
    xor edx, edx
    mov ebx, 100
    div ebx
    call WriteInt
    mov al, '.'
    call WriteChar
    cmp edx, 10
    jae psTwoDig
    push edx
    mov al, '0'
    call WriteChar
    pop edx
psTwoDig:
    mov eax, edx
    call WriteInt
    ret
PrintScaled ENDP

; ------------------------------------------------------------
; StatsProc: Option 6. Uses FPU FLD/FADD/FMUL/FSTP to compute
; averages from move counters.
; ------------------------------------------------------------
StatsProc PROC USES eax ebx ecx edx
    call Clrscr
    invoke PrintString, ADDR sStatsHdr

    ; Average moves per game
    invoke PrintString, ADDR sStatsMoves
    mov eax, totalGames
    test eax, eax
    jnz sgHaveGames
    mov eax, 1
sgHaveGames:
    fild totalMoves
    fild totalGames
    fdivp st(1), st(0)
    fld fHundred
    fmulp st(1), st(0)
    fadd fHalf
    fistp scaledVal
    mov eax, scaledVal
    call PrintScaled
    call Crlf

    ; Average AI captures per AI move
    invoke PrintString, ADDR sStatsAICap
    mov eax, aiMoves
    test eax, eax
    jnz sgHaveAI
    mov eax, 1
sgHaveAI:
    fild aiCaptures
    fild aiMoves
    fdivp st(1), st(0)
    fld fHundred
    fmulp st(1), st(0)
    fadd fHalf
    fistp scaledVal2
    mov eax, scaledVal2
    call PrintScaled
    call Crlf

    call Crlf
    invoke PrintString, ADDR sPause
    call ReadChar
    ret
StatsProc ENDP

END