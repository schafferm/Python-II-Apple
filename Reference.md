# Python ][ • v4.8

See README.md for 4.8 features, memory limits and startup precautions. Read it before booting.

## First boot

Use Python-II-v4.8.dsk in drive 1 of a 128 KB Apple IIe or IIc. 80-column text starts automatically. Each 140 KB image has a ProDOS filesystem in DOS sector order. Make a writable working copy and keep the original. Ensure your emulator or floppy emulator persists writes to the copy.

Type these commands at the prompt, pressing Return after each.

    CATALOG
    LOAD DEMO.PY
    LIST
    RUN

The demo loads the included MATH library from disk. It prints [2, 3, 4], then the sum 9, then 4, 9 and 16 on separate lines. Try VALUES[1]=10 followed by PRINT(VALUES) and SUM(VALUES). RUN reinitializes the demo list.

## Try editing line 257

Save any work first. BIG.PY adds one to X 300 times and prints the result. It deliberately uses 302 lines to exercise the editor.

    LOAD BIG.PY
    RUN
    MEM

Expect 300, then the following display.

    LINES: 302
    SOURCE FREE: 22763
    LAST RUN CODE: 3315
    CODE FREE: 13068

Type CHANGE 257 and press Return. With X=X+1 displayed, press the left arrow once, type 5 and press Return. RUN should now print 304. On a writable copy use SAVE TEST257.PY to keep the edit. LOAD BIG.PY restores the example. Avoid LIST on the whole stress test unless you want all 302 lines to scroll.

## How capacity works

One source byte is used per character, including indentation, plus one byte per line. X=1 consumes four bytes. There is no separate fixed line-count limit. MEM reports live source space and bytecode statistics from the most recent completed compilation for RUN. Editing does not recompile until RUN. LOAD and NEW reset these statistics. The code area doubles as temporary storage between runs. CODE FREE is a budget estimate against that previous compilation, not the computer's total unused RAM.

SOURCE FULL means the requested edit or file exceeds the source buffer. A successful SAVE does not guarantee that a program will compile. BYTECODE FULL means the compiled program and any imported code exceed the separate bytecode budget. Reduce program complexity or split it into independently run programs. A simple line can generate more code than its source length. Imported .PY source modules retain the previous size limit of less than 2,816 bytes each. Main program files use CR line endings, with LF and CRLF also accepted within the 24,576-byte input file limit. Prefer CR for full-size files.

For stored programs, diagnostics include a source line number, for example ?7 LINE 300 for a zero divisor. An imported module is attributed to its IMPORT line. Structural errors can be detected on the following line or at end of program. Use CHANGE with the reported number and check indentation above it.

The language extension occupies $3000–$35FF. The main interpreter is at $7400, compiler and VM extensions at $5000–$6EFF, sequence helpers at $B400, and disk scratch at $9400–$9BFF and additional object pages at $9C00–$B3FF. Packed source and standard bytecode live in auxiliary memory at $2000–$7FFF and $8000–$BFFF. The simulated disk tests use temporary in-memory changes.

## Working with the editor • 0.6 and later

EDIT starts appending. The ... prompt accepts source lines. END returns to immediate mode. Type commands at the left margin without trailing spaces. LIST shows line numbers for reference. Never type the line numbers into the program. Use spaces for indentation. An example follows.

    NEW
    EDIT
    NAME="MICHAEL"
    PRINT("HI "+NAME)
    END
    LIST
    RUN

- CHANGE 2 displays the old line with the cursor at its end. Left and right arrows move within the text. Type over the characters you want to change. Return commits the entire buffer including any suffix. Control-X cuts the suffix at the cursor. At the end of a line press Control-X after moving left to shorten it. To replace an entire line, move to its beginning and press Control-X. Escape cancels.
- INSERT 2 prompts for a new line before line 2. DELETE 2 removes line 2 immediately. LIST again after either operation because subsequent lines move.
- UNDO removes the last line only. It does not reverse a deletion or a change. Outside CHANGE, the left arrow erases the preceding character.
- NEW clears the program and variables without confirmation. RUN keeps global variables between runs. Control-C checks for a break between VM instructions. Finish INPUT with Return.
- Limits are 24,576 source bytes, 127 characters per stored line, 128 name slots per session, 16 characters per name. Names longer than eight characters use two slots. Begin names with a letter or underscore and continue with letters, digits or underscores. Avoid keywords. Commands and names are case insensitive. Early displays work best in uppercase.

## Language

This is an experimental Python subset assembled for an NMOS 6502. The Apple compiles source lines to its own bytecode. Expressions work at the prompt. Enter indented blocks in EDIT. INPUT() reads an integer. INPUT(prompt) reads text, which INT can convert to a signed decimal integer. Integer literals through 2147483647, addition, subtraction, multiplication and comparisons support 32-bit values. Use 16-bit inputs for //, %, ranges, input conversions and SUM. Operators include + - * // % and parentheses. Compare with == != < <= > >= in IF or WHILE headers. ELSE is optional. RANGE(stop) and RANGE(start,stop) take unit steps. PRINT accepts comma-separated expressions. Strings support single or double quotes, +, LEN, INT and STR for integer formatting. Strings hold up to 254 bytes. See README.md for object allocation and library reservations. String equality and inequality work in conditions. List comparisons are unsupported.

## Saving and loading • 0.7 and later

    SAVE HELLO.PY
    CATALOG
    NEW
    LOAD HELLO.PY
    RUN

SAVE writes the stored source as a ProDOS TXT file with carriage returns. Variables and prompt history are not saved. Use D2: for drive 2 or omit the prefix for the boot volume. Choose a new filename of up to 15 characters beginning with a letter, followed by letters, digits or periods. Relative subdirectory paths are supported up to 63 characters. SAVE refuses to overwrite. Use SAVE HELLO2.PY for the next revision. Back up before loading because a successful LOAD replaces program and variables. Blank lines are dropped. A failed write may leave an incomplete file. Use a fresh name and check the saved copy before clearing the original.

## Functions • 0.8 and later

    NEW
    EDIT
    DEF FACT(N):
      IF N<2:
        RETURN 1
      RETURN N*FACT(N-1)
    PRINT(FACT(6))
    END
    RUN

Expected result is 720. Define functions at top level before calling them. Use up to eight positional arguments. RETURN takes an expression. Fall-through returns None. Assignments and parameters temporarily shadow earlier bindings and are restored at return. Functions look past caller locals for global names. List mutations are shared. Up to 64 active calls and 255 saved bindings, subject to stack and program limits.

## Lists and libraries • 0.9

Integer lists allow positive and negative indexing by variable name, item replacement, LEN and SUM. Use values.append(x) to add a scalar in place. Maximum 126 small integers or 63 mixed items, subject to available objects. Contiguous slices use inclusive start and exclusive end indices. Example of a user library follows.

    NEW
    EDIT
    DEF DOUBLE(X):
      RETURN X*2
    END
    SAVE TOOLS.PY
    NEW
    EDIT
    IMPORT TOOLS
    PRINT(DOUBLE(31))
    END
    RUN

Expected result is 62. IMPORT reads a trusted file from the boot directory at compile time, adding its code directly into the current namespace. Use DOUBLE(31) or TOOLS.DOUBLE(31). No nested imports, Python packages or desktop Python bytecode. MATH.LIB takes priority over MATH.PY starting with v0.93. Unload TWICE before using DOUBLE as a name for your own program. The program and imported code share 16 KB of bytecode space (16,383 usable bytes including the halt instruction). Only run trusted source. IEEE.LIB provides experimental byte and register access. See README.md.

## Error guide

?S covers syntax, indentation, oversized input and compiler limits. ?5 means undefined name, ?6 overflow, ?7 zero divisor, ?8 interrupted, ?9 invalid type, index or resource limit. ?D followed by hexadecimal digits is a ProDOS error. ?D47 means duplicate name. ?D46 means file missing. ?D2B means write protected. If you hit a limit, save before using NEW.

## Source and verification

The source package includes VM.S, REPL.S, the two-pass assembler, image builder and tests. For development use Python 3.10+ with py65 1.2.0. Start in the extracted source folder. Run python modules.py to check the extensions with plus.rom installed. Supply the original ProDOS_2_4_3.po as base.po from https://github.com/ProDOS-8/ProDOS8-Releases/releases/tag/2.4.3 . The disks retain the ProDOS 8 2.4.3 boot blocks and operating system from that release. ProDOS is Apple software. The interpreter is a separate PYTHON.SYSTEM program.

    python -m pip install py65==1.2.0
    python build.py

Output goes to out/. Use a different location for working disks. The tests rebuild out/ each time. For python check.py supply your Apple II Plus 12288-byte ROM as plus.rom. The test runs ProDOS with simulated block storage, language-card memory and keyboard, then checks screen memory. Restart tests retain modified storage in memory. For python floppy.py also supply a 256-byte Disk II 16-sector ROM as disk2.rom. It verifies the initial Disk II boot through loading PRODOS using simulated nibble reads and track selection. Run python large.py with plus.rom for the capacity and editing tests. These tests do not reproduce mechanical drive timing or a complete physical floppy write. Apple firmware ROMs are not bundled.
