; ============================================================
; data.inc - constants, structs, macros, prototypes, externs
; ============================================================

BOARD_SIZE      EQU 8
BOARD_CELLS     EQU 64
MAX_MOVES       EQU 256

; Conditional assembly toggle
DEBUG_MODE      EQU 0

; Piece types (value also serves as capture score)
PT_EMPTY        EQU 0
PT_PAWN         EQU 1
PT_KNIGHT       EQU 2
PT_BISHOP       EQU 3
PT_ROOK         EQU 4
PT_QUEEN        EQU 5
PT_KING         EQU 6

; Colors
COL_WHITE       EQU 0
COL_BLACK       EQU 1

; Piece.flags bits
PF_CAPTURED     EQU 00000001b
PF_PROMOTED     EQU 00000010b
PF_MOVED        EQU 00000100b

; Move.flags bits
MF_CAPTURE      EQU 00000001b
MF_PROMOTE      EQU 00000010b
MF_CHECK        EQU 00000100b

; Game modes
MODE_HUMAN_HUMAN EQU 0
MODE_HUMAN_AI    EQU 1

; ---- Structures ----
; Piece = 4 bytes -> scaled index *4 works cleanly
Piece STRUCT
    pieceType   BYTE ?      ; PT_* (renamed from type because TYPE is reserved)
    color       BYTE ?      ; COL_*
    flags       BYTE ?      ; PF_*
    pad         BYTE ?
Piece ENDS

; Move = 8 bytes -> scaled index *8 works cleanly
Move STRUCT
    fromRow      BYTE ?
    fromCol      BYTE ?
    toRow        BYTE ?
    toCol        BYTE ?
    pieceType    BYTE ?     ; PT_* of moving piece
    capturedType BYTE ?     ; PT_* captured (0 = none)
    flags        BYTE ?     ; MF_*
    pad          BYTE ?
Move ENDS

; ---- Macros ----
PRINT_MSG MACRO msgLabel
    invoke PrintString, ADDR msgLabel
ENDM

; ---- Procedure prototypes ----
InitBoard       PROTO
DisplayBoard    PROTO
PrintString     PROTO  msg:PTR BYTE
PrintRules      PROTO
ReadMove        PROTO
ParseInput      PROTO  buf:PTR BYTE
ValidateMove    PROTO
ExecuteMove     PROTO
KingExists      PROTO  color:DWORD
PlayGame        PROTO
GetAIMove       PROTO
LCGNext         PROTO
MoveHistoryProc PROTO
KnightPuzzle    PROTO
KnightDFS       PROTO  curR:DWORD, curC:DWORD, tgtR:DWORD, tgtC:DWORD, depth:DWORD
StatsProc       PROTO

; ---- Global symbols: PUBLIC in data.asm, EXTERN elsewhere ----
IFNDEF DEFINE_GLOBALS
DEFINE_GLOBALS EQU 0
ENDIF

IF DEFINE_GLOBALS
    PUBLIC board, moveHistory, moveCount
    PUBLIC currentTurn, gameMode, gameOver
    PUBLIC fromRow, fromCol, toRow, toCol
    PUBLIC totalGames, totalMoves, aiMoves, aiCaptures
    PUBLIC lcgSeed, pathLen, visited, pathRow, pathCol
    PUBLIC knightOffsets
    PUBLIC sTitle, sMenu, sChoice, sBye, sPause, sFileHdr
    PUBLIC sEnterMove, sBadFormat, sBadMove, sAITurn, sNoAIMove
    PUBLIC sWhiteTurn, sBlackTurn, sWhiteWin, sBlackWin
    PUBLIC sRulesHdr, rulesCount, rulesTable
    PUBLIC sHistMenu, sHistHdr, sSortDone, sSearchPrompt
    PUBLIC sSearchFound, sSearchNone
    PUBLIC sPuzzlePrompt, sPuzzleFound, sPuzzleNone
    PUBLIC sStatsHdr, sStatsMoves, sStatsAICap
    PUBLIC sDebugMode
    PUBLIC fHundred, fHalf
ELSE
    EXTERN board:Piece
    EXTERN moveHistory:Move
    EXTERN moveCount:DWORD
    EXTERN currentTurn:BYTE
    EXTERN gameMode:BYTE
    EXTERN gameOver:BYTE
    EXTERN fromRow:BYTE, fromCol:BYTE, toRow:BYTE, toCol:BYTE
    EXTERN totalGames:DWORD, totalMoves:DWORD
    EXTERN aiMoves:DWORD, aiCaptures:DWORD
    EXTERN lcgSeed:DWORD
    EXTERN pathLen:DWORD
    EXTERN visited:BYTE
    EXTERN pathRow:BYTE, pathCol:BYTE
    EXTERN knightOffsets:BYTE
    EXTERN sTitle:BYTE, sMenu:BYTE, sChoice:BYTE, sBye:BYTE, sPause:BYTE
    EXTERN sFileHdr:BYTE
    EXTERN sEnterMove:BYTE, sBadFormat:BYTE, sBadMove:BYTE
    EXTERN sAITurn:BYTE, sNoAIMove:BYTE
    EXTERN sWhiteTurn:BYTE, sBlackTurn:BYTE
    EXTERN sWhiteWin:BYTE, sBlackWin:BYTE
    EXTERN sRulesHdr:BYTE, rulesCount:DWORD, rulesTable:DWORD
    EXTERN sHistMenu:BYTE, sHistHdr:BYTE, sSortDone:BYTE
    EXTERN sSearchPrompt:BYTE, sSearchFound:BYTE, sSearchNone:BYTE
    EXTERN sPuzzlePrompt:BYTE, sPuzzleFound:BYTE, sPuzzleNone:BYTE
    EXTERN sStatsHdr:BYTE, sStatsMoves:BYTE, sStatsAICap:BYTE
    EXTERN sDebugMode:BYTE
    EXTERN fHundred:REAL4, fHalf:REAL4
ENDIF