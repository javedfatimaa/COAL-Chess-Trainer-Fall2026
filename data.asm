; ============================================================
; data.asm - shared global data
; ============================================================
INCLUDE Irvine32.inc

DEFINE_GLOBALS EQU 1
INCLUDE data.inc

.data

board           Piece 64 DUP(<>)
moveHistory     Move MAX_MOVES DUP(<>)
moveCount       DWORD 0

currentTurn     BYTE COL_WHITE
gameMode        BYTE MODE_HUMAN_HUMAN
gameOver        BYTE 0

fromRow         BYTE 0
fromCol         BYTE 0
toRow           BYTE 0
toCol           BYTE 0

totalGames      DWORD 0
totalMoves      DWORD 0
aiMoves         DWORD 0
aiCaptures      DWORD 0

lcgSeed         DWORD 123456789

; Knight puzzle data: 2D BYTE array (8 pairs of dRow/dCol)
knightOffsets   BYTE -2,-1, -2,1, -1,-2, -1,2, 1,-2, 1,2, 2,-1, 2,1
visited         BYTE 64 DUP(0)
pathRow         BYTE 16 DUP(0)
pathCol         BYTE 16 DUP(0)
pathLen         DWORD 0

; FPU constants
fHundred        REAL4 100.0
fHalf           REAL4 0.5

; ---- Strings ----
sTitle          BYTE "========== CHESS TRAINER ==========",0Dh,0Ah,0
sMenu           BYTE "1) New Game (Human vs Human)",0Dh,0Ah
                BYTE "2) New Game (Human vs Computer)",0Dh,0Ah
                BYTE "3) View Rules",0Dh,0Ah
                BYTE "4) Move History",0Dh,0Ah
                BYTE "5) Knight-Path Puzzle",0Dh,0Ah
                BYTE "6) Statistics",0Dh,0Ah
                BYTE "7) Exit",0Dh,0Ah,0
sChoice         BYTE "Choice: ",0
sFileHdr        BYTE "  a b c d e f g h",0Dh,0Ah,0
sEnterMove      BYTE "Enter move (e.g. e2e4): ",0
sBadFormat      BYTE "Bad format. Type 4 chars like e2e4.",0Dh,0Ah,0
sBadMove        BYTE "Invalid move. Try again.",0Dh,0Ah,0
sWhiteTurn      BYTE 0Dh,0Ah,"WHITE's turn",0Dh,0Ah,0
sBlackTurn      BYTE 0Dh,0Ah,"BLACK's turn",0Dh,0Ah,0
sAITurn         BYTE 0Dh,0Ah,"Computer (BLACK) is moving...",0Dh,0Ah,0
sNoAIMove       BYTE 0Dh,0Ah,"Computer has no legal moves! Game over.",0Dh,0Ah,0
sWhiteWin       BYTE 0Dh,0Ah,"WHITE wins! Black king captured.",0Dh,0Ah,0
sBlackWin       BYTE 0Dh,0Ah,"BLACK wins! White king captured.",0Dh,0Ah,0
sPause          BYTE "Press any key to continue...",0
sBye            BYTE "Goodbye!",0Dh,0Ah,0
sDebugMode      BYTE "[DEBUG] Turn/mode info active",0Dh,0Ah,0

; Rules screen strings + array of string pointers
sRulesHdr       BYTE "========== CHESS RULES ==========",0Dh,0Ah,0
sRule0          BYTE "1. White moves first; players alternate turns.",0Dh,0Ah,0
sRule1          BYTE "2. Pawn: forward 1, or 2 from start rank; captures diagonally.",0Dh,0Ah,0
sRule2          BYTE "3. Knight: L-shape (2+1); jumps over pieces.",0Dh,0Ah,0
sRule3          BYTE "4. Bishop: diagonals; path must be clear.",0Dh,0Ah,0
sRule4          BYTE "5. Rook: rows/columns; path must be clear.",0Dh,0Ah,0
sRule5          BYTE "6. Queen: rook + bishop movement.",0Dh,0Ah,0
sRule6          BYTE "7. King: 1 square any direction.",0Dh,0Ah,0
sRule7          BYTE "8. Pawn reaching last rank auto-promotes to Queen.",0Dh,0Ah
                BYTE "9. Win condition: capture the enemy king.",0Dh,0Ah
                BYTE "10. No castling / en passant / checkmate in this version.",0Dh,0Ah,0

rulesCount      DWORD 8
rulesTable      DWORD OFFSET sRule0, OFFSET sRule1, OFFSET sRule2
                DWORD OFFSET sRule3, OFFSET sRule4, OFFSET sRule5
                DWORD OFFSET sRule6, OFFSET sRule7

; History strings
sHistMenu       BYTE "===== MOVE HISTORY =====",0Dh,0Ah
                BYTE "1) Show all moves",0Dh,0Ah
                BYTE "2) Sort by capture value",0Dh,0Ah
                BYTE "3) Search by piece type",0Dh,0Ah
                BYTE "4) Back",0Dh,0Ah
                BYTE "Choice: ",0
sHistHdr        BYTE "===== MOVE LIST =====",0Dh,0Ah,0
sSortDone       BYTE "Sorted by capture value (descending).",0Dh,0Ah,0
sSearchPrompt   BYTE "Enter piece type (P,N,B,R,Q,K): ",0
sSearchFound    BYTE "Matching moves:",0Dh,0Ah,0
sSearchNone     BYTE "No moves found for that piece type.",0Dh,0Ah,0

; Puzzle strings
sPuzzlePrompt   BYTE "Enter start and target squares (e.g. a1h8): ",0
sPuzzleFound    BYTE "Knight path found:",0Dh,0Ah,0
sPuzzleNone     BYTE "No path found within depth limit.",0Dh,0Ah,0

; Stats strings
sStatsHdr       BYTE "========== STATISTICS ==========",0Dh,0Ah,0
sStatsMoves     BYTE "Average moves per game: ",0
sStatsAICap     BYTE "Average AI captures per AI move: ",0

END