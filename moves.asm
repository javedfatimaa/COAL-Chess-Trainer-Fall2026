; GitHub: https://github.com/javedfatimaa/COAL-Chess-Trainer-Fall2026
; ============================================================
; moves.asm - validation, execution, history recording
; ============================================================
INCLUDE Irvine32.inc
INCLUDE data.inc

.data
dRow    SDWORD 0
dCol    SDWORD 0
aRow    DWORD 0
aCol    DWORD 0
sRow    BYTE 0
sCol    BYTE 0
cellFrom Piece <>
cellTo   Piece <>

.code

; ------------------------------------------------------------
; GetCellPtr (private): DL=row, CL=col -> EAX=ptr to Piece.
; ------------------------------------------------------------
GetCellPtr PROC USES ebx
    movzx eax, dl
    shl eax, 3
    movzx ebx, cl
    add eax, ebx
    lea ebx, board
    lea eax, [ebx + eax*4]
    ret
GetCellPtr ENDP

; ------------------------------------------------------------
; SignByte (private): EAX -> AL = -1 / 0 / 1
; ------------------------------------------------------------
SignByte PROC
    test eax, eax
    jz  sbZero
    js  sbNeg
    mov al, 1
    ret
sbZero:
    xor al, al
    ret
sbNeg:
    mov al, 0FFh
    ret
SignByte ENDP

; ------------------------------------------------------------
; AbsEax (private): EAX -> |EAX|
; ------------------------------------------------------------
AbsEax PROC
    test eax, eax
    jns abDone
    neg eax
abDone:
    ret
AbsEax ENDP

; ------------------------------------------------------------
; IsPathClear (private): returns AL=1 if squares between
; from and to are empty, 0 if blocked.
; ------------------------------------------------------------
IsPathClear PROC USES ebx ecx edx
    mov eax, dRow
    call SignByte
    mov sRow, al
    mov eax, dCol
    call SignByte
    mov sCol, al

    mov bl, fromRow
    mov cl, fromCol
pathL:
    mov al, sRow
    add bl, al
    mov al, sCol
    add cl, al
    cmp bl, toRow
    jne pathStep
    cmp cl, toCol
    je  pathOK
pathStep:
    mov dl, bl
    call GetCellPtr
    cmp BYTE PTR [eax].Piece.pieceType, PT_EMPTY
    jne pathBad
    jmp pathL
pathOK:
    mov al, 1
    ret
pathBad:
    xor al, al
    ret
IsPathClear ENDP

; ------------------------------------------------------------
; ValidateMove: validates globals from*/to*.
; Returns AL=1 valid, 0 invalid.
; ------------------------------------------------------------
ValidateMove PROC USES ebx ecx edx
    mov dl, fromRow
    mov cl, fromCol
    call GetCellPtr
    mov ebx, [eax]
    mov DWORD PTR cellFrom, ebx
    cmp cellFrom.pieceType, PT_EMPTY
    je  vmBad

    cmp currentTurn, COL_WHITE
    jne vmOwnerB
    cmp cellFrom.color, COL_WHITE
    jne vmBad
    jmp vmOwnerOK
vmOwnerB:
    cmp cellFrom.color, COL_BLACK
    jne vmBad
vmOwnerOK:

    mov dl, toRow
    mov cl, toCol
    call GetCellPtr
    mov ebx, [eax]
    mov DWORD PTR cellTo, ebx
    cmp cellTo.pieceType, PT_EMPTY
    je  vmTargetOK
    mov al, cellTo.color
    cmp al, currentTurn
    je  vmBad
vmTargetOK:

    movzx eax, toRow
    movzx ebx, fromRow
    sub eax, ebx
    mov dRow, eax
    movzx eax, toCol
    movzx ebx, fromCol
    sub eax, ebx
    mov dCol, eax

    cmp dRow, 0
    jne vmNotZero
    cmp dCol, 0
    je  vmBad
vmNotZero:
    mov eax, dRow
    call AbsEax
    mov aRow, eax
    mov eax, dCol
    call AbsEax
    mov aCol, eax

    mov al, cellFrom.pieceType
    cmp al, PT_PAWN
    je  vmPawn
    cmp al, PT_KNIGHT
    je  vmKnight
    cmp al, PT_BISHOP
    je  vmBishop
    cmp al, PT_ROOK
    je  vmRook
    cmp al, PT_QUEEN
    je  vmQueen
    cmp al, PT_KING
    je  vmKing
    jmp vmBad

vmPawn:
    cmp currentTurn, COL_WHITE
    jne vmPawnB
    cmp aCol, 0
    jne vmPawnCapW
    cmp cellTo.pieceType, PT_EMPTY
    jne vmBad
    cmp dRow, -1
    je  vmOK
    cmp dRow, -2
    jne vmBad
    cmp fromRow, 6
    jne vmBad
    mov dl, 5
    mov cl, fromCol
    call GetCellPtr
    cmp BYTE PTR [eax].Piece.pieceType, PT_EMPTY
    jne vmBad
    jmp vmOK
vmPawnCapW:
    cmp aCol, 1
    jne vmBad
    cmp dRow, -1
    jne vmBad
    cmp cellTo.pieceType, PT_EMPTY
    je  vmBad
    jmp vmOK
vmPawnB:
    cmp aCol, 0
    jne vmPawnCapB
    cmp cellTo.pieceType, PT_EMPTY
    jne vmBad
    cmp dRow, 1
    je  vmOK
    cmp dRow, 2
    jne vmBad
    cmp fromRow, 1
    jne vmBad
    mov dl, 2
    mov cl, fromCol
    call GetCellPtr
    cmp BYTE PTR [eax].Piece.pieceType, PT_EMPTY
    jne vmBad
    jmp vmOK
vmPawnCapB:
    cmp aCol, 1
    jne vmBad
    cmp dRow, 1
    jne vmBad
    cmp cellTo.pieceType, PT_EMPTY
    je  vmBad
    jmp vmOK

vmKnight:
    cmp aRow, 1
    jne vmKn2
    cmp aCol, 2
    je  vmOK
    jmp vmBad
vmKn2:
    cmp aRow, 2
    jne vmBad
    cmp aCol, 1
    je  vmOK
    jmp vmBad

vmBishop:
    mov eax, aRow
    cmp eax, aCol
    jne vmBad
    call IsPathClear
    cmp al, 1
    jne vmBad
    jmp vmOK

vmRook:
    cmp dRow, 0
    je  vmRookPath
    cmp dCol, 0
    je  vmRookPath
    jmp vmBad
vmRookPath:
    call IsPathClear
    cmp al, 1
    jne vmBad
    jmp vmOK

vmQueen:
    cmp dRow, 0
    je  vmQueenPath
    cmp dCol, 0
    je  vmQueenPath
    mov eax, aRow
    cmp eax, aCol
    je  vmQueenPath
    jmp vmBad
vmQueenPath:
    call IsPathClear
    cmp al, 1
    jne vmBad
    jmp vmOK

vmKing:
    cmp aRow, 1
    ja  vmBad
    cmp aCol, 1
    ja  vmBad
    jmp vmOK

vmOK:
    mov al, 1
    ret
vmBad:
    xor al, al
    ret
ValidateMove ENDP

; ------------------------------------------------------------
; ExecuteMove: moves piece, records Move struct in history,
; sets capture/promotion flags using BTS, auto-promotes pawns.
; ------------------------------------------------------------
ExecuteMove PROC USES eax ebx ecx edx edi esi
    mov dl, fromRow
    mov cl, fromCol
    call GetCellPtr
    mov esi, eax
    mov ebx, [esi]
    mov DWORD PTR cellFrom, ebx

    mov dl, toRow
    mov cl, toCol
    call GetCellPtr
    mov edi, eax
    mov ebx, [edi]
    mov DWORD PTR cellTo, ebx

    mov eax, moveCount
    cmp eax, MAX_MOVES
    jae exSkipHist
    lea edx, moveHistory
    mov ecx, eax
    shl ecx, 3
    add edx, ecx
    mov al, fromRow
    mov [edx].Move.fromRow, al
    mov al, fromCol
    mov [edx].Move.fromCol, al
    mov al, toRow
    mov [edx].Move.toRow, al
    mov al, toCol
    mov [edx].Move.toCol, al
    mov al, cellFrom.pieceType
    mov [edx].Move.pieceType, al
    mov al, cellTo.pieceType
    mov [edx].Move.capturedType, al
    mov BYTE PTR [edx].Move.flags, 0

    cmp cellTo.pieceType, PT_EMPTY
    je  exNoCapFlag
    movzx eax, BYTE PTR [edx].Move.flags
    bts eax, 0
    mov BYTE PTR [edx].Move.flags, al
exNoCapFlag:
    inc moveCount
exSkipHist:
    inc totalMoves

    mov DWORD PTR [esi], 0
    mov ebx, DWORD PTR cellFrom
    mov [edi], ebx

    cmp cellFrom.pieceType, PT_PAWN
    jne exDone
    cmp currentTurn, COL_WHITE
    jne exChkB
    cmp toRow, 0
    jne exDone
    jmp exPromote
exChkB:
    cmp toRow, 7
    jne exDone
exPromote:
    mov BYTE PTR [edi].Piece.pieceType, PT_QUEEN
    or  BYTE PTR [edi].Piece.flags, PF_PROMOTED

    cmp moveCount, 0
    je  exDone
    mov eax, moveCount
    dec eax
    shl eax, 3
    lea edx, moveHistory
    add edx, eax
    movzx eax, BYTE PTR [edx].Move.flags
    bts eax, 1
    mov BYTE PTR [edx].Move.flags, al
exDone:
    ret
ExecuteMove ENDP

; ------------------------------------------------------------
; KingExists: color in EAX/param. Returns AL=1 if king exists.
; ------------------------------------------------------------
KingExists PROC USES ebx ecx edx color:DWORD
    mov edx, color
    mov ecx, 64
    lea ebx, board
kxL:
    cmp BYTE PTR [ebx].Piece.pieceType, PT_KING
    jne kxNext
    cmp BYTE PTR [ebx].Piece.color, dl
    jne kxNext
    mov al, 1
    ret
kxNext:
    add ebx, SIZEOF Piece
    dec ecx
    jnz kxL
    xor al, al
    ret
KingExists ENDP

END
