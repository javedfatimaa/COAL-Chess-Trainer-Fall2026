# Chess Trainer (32-bit x86 MASM)

**Course:** CEL324 — Computer Organization and Assembly Language Lab  
**Semester:** Fall 2026  
**Department:** Computer Science, Bahria University, Islamabad  
**Environment:** Visual Studio + MASM32 + Irvine32 library (Win32 / x86)

| Member | Name | Registration No. |
|---|---|---|---|
| Member 1 | Fatima Javed | 01-134251-020 |
| Member 2 | Rabia Murtaza | 01-134251-073 |

**Repository:** `https://github.com/javedfatimaa/COAL-Chess-Trainer-Fall2026`

---

## 1. Project Idea

**Chess Trainer** is a menu-driven console chess application written in 32-bit x86 assembly language using MASM32 and the Irvine32 library. It supports two-player chess and a simple computer opponent, and also includes a knight-path puzzle solver, move history with sorting/searching, and an FPU-based statistics screen.

The project focuses on core chess rules (all six piece movements, captures, path blocking, and pawn promotion) and demonstrates low-level assembly concepts: structures, modular procedures, scaled memory addressing, string primitives, bit operations, recursion with backtracking, and floating-point arithmetic.

---

## 2. Features

| # | Menu Option | Description |
|---|---|---|
| 1 | **New Game (Human vs Human)** | Two-player turn-based chess on an 8×8 board with colored pieces and coordinates. |
| 2 | **New Game (Human vs Computer)** | Player controls White; computer plays Black using a capture-first heuristic with LCG random tie-breaking. |
| 3 | **View Rules** | Displays the rules implemented in this version. |
| 4 | **Move History** | Displays all recorded moves, sorts moves by captured piece value (descending), and searches moves by moving piece type. |
| 5 | **Knight-Path Puzzle** | User enters start and target squares; recursive DFS with backtracking finds a knight path. |
| 6 | **Statistics** | Uses the FPU to compute average moves per game and average AI captures per AI move. |
| 7 | **Exit** | Terminates the program. |

### Chess rules implemented
- All six piece movements (pawn, knight, bishop, rook, queen, king)
- Path blocking for sliding pieces (bishop, rook, queen)
- Captures and prevention of capturing own pieces
- Pawn double-step from starting rank and diagonal captures
- Pawn auto-promotion to Queen on reaching the last rank
- Turn alternation
- Win condition: capture the enemy king

### Explicitly out of scope (documented as future work)
- Castling
- En passant
- Check / checkmate / stalemate detection
- Undo / redo
- Save / load game (Win32 file I/O)
- Minimax / deeper AI search
- GUI

---

## 3. How to Play

- Moves are entered in the format `e2e4`:
  - First two characters: source square (`a`–`h`, `1`–`8`)
  - Last two characters: destination square
- Uppercase pieces are **White**; lowercase pieces are **Black**.
- White moves first.
- Type `7` at the main menu to exit.

Example:
```
Enter move (e.g. e2e4): e2e4
```

---

## 4. Project Structure

| File | Responsibility |
|---|---|
| `data.inc` | Shared constants, `Piece` and `Move` structures, macros, procedure prototypes, and `PUBLIC`/`EXTERN` declarations. |
| `data.asm` | Global data: board, move history, game state, strings, rules table, knight offsets, FPU constants. |
| `board.asm` | `InitBoard`, `DisplayBoard`, colored piece symbols, `PrintString`, `PrintRules`, `ParseInput`, `ReadMove`. |
| `moves.asm` | `ValidateMove` for all six pieces, `IsPathClear`, `ExecuteMove`, history recording, promotion, `KingExists`. |
| `game.asm` | `PlayGame` game loop, turn management, Human vs Human / Human vs AI flow, win check. |
| `extras.asm` | LCG RNG, AI move selection, move history display/sort/search, recursive knight DFS, FPU statistics. |
| `main.asm` | Entry point and 7-option menu dispatch. |

---

## 5. Assembly Concepts Demonstrated

| Concept | Where Used |
|---|---|
| Data segment, arrays, strings | `board`, `moveHistory`, menu strings, rules table (`data.asm`, `data.inc`) |
| Registers and scaled addressing | `[ebx + eax*4]`, `[esi + eax*4 + 1]` in `moves.asm`, `board.asm`, `extras.asm` |
| Arithmetic (`MOV/ADD/SUB/MUL/DIV/INC/DEC`) | Index math, move counters, statistics, LCG |
| Comparisons and jumps (`CMP/JE/JNE/JG/JL`) | Menu, move validation, loops |
| Loops (`LOOP`, `JMP`) | Board init, display, rules, DFS |
| `PROC/ENDP/CALL/RET` | Every procedure |
| `PUSH/POP`, `USES` | Register preservation throughout |
| `PROTO`, `INVOKE`, `ADDR` | Cross-module procedure calls |
| `STRUCT` and arrays of structs | `Piece` (4 bytes), `Move` (8 bytes) |
| `PUBLIC`/`EXTERN` + `.inc` | Multi-module layout |
| Macros (`MACRO/ENDM`) | `PRINT_MSG` |
| Conditional assembly (`IF/ELSE/ENDIF`) | `IF DEBUG_MODE`, `IF DEFINE_GLOBALS` |
| Stack frames / locals | `ENTER 48, 0` and `LEAVE` in `GetAIMove` |
| String primitives | `REP STOSB` (board clear, buffer clear), `REPNE SCASB` (parse length), `REP MOVSB` (move swap), `CMPSB` (history search), `LODSD` (rules table) |
| Bit operations | `BTS` (capture/promotion flags), `TEST`, `AND`, `OR`, `SHL`, `SHR`, `XOR` |
| `CMOVG` | Best-capture selection in `GetAIMove` (`.686` mode) |
| FPU | `FILD`, `FLD`, `FDIVP`, `FMULP`, `FADD`, `FISTP` in `StatsProc` |
| Recursion + backtracking | `KnightDFS` |
| Graph traversal (DFS) | Knight-path puzzle with visited array |
| Sorting and searching | `SortMoves` (bubble sort), `SearchMoves` (linear search) |
| Own LCG RNG | `LCGNext` |
| Win32/Irvine console I/O | `Clrscr`, `WriteString`, `WriteChar`, `WriteInt`, `SetTextColor`, `ReadString`, `ReadChar` |

---

## 6. Build and Run

### Requirements
- Visual Studio with **x86 (Win32)** build tools
- MASM assembler
- Irvine32 library configured (usually `C:\Irvine`)

### Steps
1. Open the solution in Visual Studio.
2. Add all `.asm` files and `data.inc` to the project.
3. For each `.asm` file, set **Properties → Item Type → Microsoft Macro Assembler**.
4. Ensure the include path contains the Irvine folder (e.g. `C:\Irvine`).
5. Ensure the linker input includes `Irvine32.lib`.
6. Build for **Win32 / x86** (not x64).
7. Run `main.asm` as the entry point (`END main`).

> Note: Visual Studio may show a harmless warning `MSB8028` about intermediate directories; it does not affect the build.

---

## 7. Testing Checklist

- [ ] Menu displays all 7 options.
- [ ] Option 3 displays the rules screen.
- [ ] Option 1: legal pawn move, illegal move rejection, bad format rejection, capture, promotion to queen.
- [ ] Option 2: computer makes a legal move (captures first when available, otherwise random via LCG).
- [ ] Option 4: history list, sort by captured piece value, search by piece type.
- [ ] Option 5: knight path between valid squares (e.g. `a1h8` or `a1b3`).
- [ ] Option 6: statistics values display without crashing.
- [ ] King capture ends the game and shows the correct winner.

---

## 8. Known Limitations and Future Work

- Move history currently accumulates across games within one program session (not cleared on a new game).
- No castling, en passant, check/checkmate/stalemate detection.
- AI is 1-ply capture-first only; no minimax.
- No save/load feature (Win32 file I/O was intentionally cut from scope).
- No GUI.
- Move timings are not measured; statistics use move and capture counters only.

---

## 9. Division of Work

| Member | Responsibilities |
|---|---|
| Member 1 | `main.asm`, `board.asm`, `game.asm`, knight-path puzzle, FPU statistics |
| Member 2 | `moves.asm`, AI (`GetAIMove`, `LCGNext`), move history display/sort/search |
| Shared | `data.inc`, `data.asm` coordination |

Commit history on GitHub shows contributions from both members.

---

## 10. References

- Kip Irvine, *Assembly Language for x86 Processors*, 7th/8th Edition
- Irvine32 library documentation
- Microsoft MASM documentation
- Course lecture notes, CEL324 COAL Lab, Fall 2026