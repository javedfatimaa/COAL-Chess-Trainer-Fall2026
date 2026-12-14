; ============================================================
; board.asm - board init, display, rules, input parsing
; ============================================================
INCLUDE Irvine32.inc
INCLUDE data.inc

.data
inBuf       BYTE 16 DUP(0)
symWhite    BYTE ".PNBRQK"
symBlack    BYTE ".pnbrqk"
initBack    BYTE PT_ROOK,PT_KNIGHT,PT_BISHOP,PT_QUEEN,PT_KING
            BYTE PT_BISHOP,PT_KNIGHT,PT_ROOK

.code

; ------------------------------------------------------------
; InitBoard: clears board with REP STOSB and places pieces.
; ------------------------------------------------------------
InitBoard PROC
    push eax
    push ecx
    push edi
    push esi

    lea edi, board
    mov ecx, 64 * SIZEOF Piece
    xor eax, eax
    cld
    rep stosb

    ; Black back rank (row 0)
    lea esi, initBack
    lea edi, board
    mov ecx, 8
row0L:
    mov al, [esi]
    mov BYTE PTR [edi].Piece.pieceType, al
    mov BYTE PTR [edi].Piece.color, COL_BLACK
    inc esi
    add edi, SIZEOF Piece
    dec ecx
    jnz row0L

    ; Black pawns (row 1)
    lea edi, board + 8*SIZEOF Piece
    mov ecx, 8
row1L:
    mov BYTE PTR [edi].Piece.pieceType, PT_PAWN
    mov BYTE PTR [edi].Piece.color, COL_BLACK
    add edi, SIZEOF Piece
    dec ecx
    jnz row1L

    ; White pawns (row 6)
    lea edi, board + 48*SIZEOF Piece
    mov ecx, 8
row6L:
    mov BYTE PTR [edi].Piece.pieceType, PT_PAWN
    mov BYTE PTR [edi].Piece.color, COL_WHITE
    add edi, SIZEOF Piece
    dec ecx
    jnz row6L

    ; White back rank (row 7)
    lea esi, initBack
    lea edi, board + 56*SIZEOF Piece
    mov ecx, 8
row7L:
    mov al, [esi]
    mov BYTE PTR [edi].Piece.pieceType, al
    mov BYTE PTR [edi].Piece.color, COL_WHITE
    inc esi
    add edi, SIZEOF Piece
    dec ecx
    jnz row7L

    pop esi
    pop edi
    pop ecx
    pop eax
    ret
InitBoard ENDP

; ------------------------------------------------------------
; GetPieceChar (private): EAX = board index 0..63.
; Returns AL = symbol, AH = color attribute.
; ------------------------------------------------------------
GetPieceChar PROC
    push ebx
    push edx
    push esi

    lea esi, board
    movzx edx, BYTE PTR [esi + eax*4]       ; piece type
    movzx ebx, BYTE PTR [esi + eax*4 + 1]   ; piece color

    cmp ebx, COL_WHITE
    je  isWhiteP
    lea esi, symBlack
    mov ah, lightgray
    jmp gpDone
isWhiteP:
    lea esi, symWhite
    mov ah, white
gpDone:
    mov al, [esi + edx]

    pop esi
    pop edx
    pop ebx
    ret
GetPieceChar ENDP

; ------------------------------------------------------------
; DisplayBoard: clears screen and prints 8x8 board with
; file/rank labels and colored pieces.
; ------------------------------------------------------------
DisplayBoard PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    call Clrscr
    mov edx, OFFSET sFileHdr
    call WriteString

    xor ebx, ebx
rowLoop:
    cmp ebx, 8
    jge dispDone

    mov eax, 8
    sub eax, ebx
    call WriteInt
    mov al, ' '
    call WriteChar

    xor esi, esi
colLoop:
    cmp esi, 8
    jge rowDone

    mov eax, ebx
    shl eax, 3
    add eax, esi
    call GetPieceChar

    push eax
    movzx eax, ah
    call SetTextColor
    pop eax
    call WriteChar

    mov eax, lightgray
    call SetTextColor
    mov al, ' '
    call WriteChar

    inc esi
    jmp colLoop
rowDone:
    call Crlf
    inc ebx
    jmp rowLoop
dispDone:
    call Crlf
    mov eax, lightgray
    call SetTextColor

    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DisplayBoard ENDP

; ------------------------------------------------------------
; PrintString: writes null-terminated string to console.
; ------------------------------------------------------------
PrintString PROC msg:PTR BYTE
    push eax
    push edx
    mov edx, msg
    call WriteString
    pop edx
    pop eax
    ret
PrintString ENDP

; ------------------------------------------------------------
; PrintRules: Option 3. Uses LODSD to traverse array of
; string pointers (array of strings).
; ------------------------------------------------------------
PrintRules PROC USES eax ecx edx esi
    call Clrscr
    invoke PrintString, ADDR sRulesHdr
    mov ecx, rulesCount
    lea esi, rulesTable
ruleL:
    lodsd
    mov edx, eax
    call WriteString
    loop ruleL

    call Crlf
    invoke PrintString, ADDR sPause
    call ReadChar
    ret
PrintRules ENDP

; ------------------------------------------------------------
; ParseInput: parses 4-char string like "e2e4" into globals.
; Uses SCASB + REPNE to find null terminator.
; Returns AL=1 on success, 0 on failure.
; ------------------------------------------------------------
ParseInput PROC USES ebx ecx edx esi edi buf:PTR BYTE
    mov edi, buf
    mov ecx, 16
    xor eax, eax
    cld
    repne scasb
    mov eax, 16
    sub eax, ecx
    dec eax
    cmp eax, 4
    jne parseBad

    mov esi, buf

    mov al, [esi]
    cmp al, 'a'
    jb  parseBad
    cmp al, 'h'
    ja  parseBad
    sub al, 'a'
    mov fromCol, al

    mov al, [esi+1]
    cmp al, '1'
    jb  parseBad
    cmp al, '8'
    ja  parseBad
    mov bl, '8'
    sub bl, al
    mov fromRow, bl

    mov al, [esi+2]
    cmp al, 'a'
    jb  parseBad
    cmp al, 'h'
    ja  parseBad
    sub al, 'a'
    mov toCol, al

    mov al, [esi+3]
    cmp al, '1'
    jb  parseBad
    cmp al, '8'
    ja  parseBad
    mov bl, '8'
    sub bl, al
    mov toRow, bl

    mov al, 1
    ret
parseBad:
    xor al, al
    ret
ParseInput ENDP

; ------------------------------------------------------------
; ReadMove: clears inBuf with REP STOSB, prompts for move,
; reads string, and calls ParseInput.
; Returns AL=1 on parse success, 0 on failure.
; ------------------------------------------------------------
ReadMove PROC USES ecx edi
    lea edi, inBuf
    mov ecx, 16
    xor eax, eax
    cld
    rep stosb

    mov edx, OFFSET sEnterMove
    call WriteString
    mov edx, OFFSET inBuf
    mov ecx, 16
    call ReadString
    call Crlf

    invoke ParseInput, ADDR inBuf
    ret
ReadMove ENDP

END