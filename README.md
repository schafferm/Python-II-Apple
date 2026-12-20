# Python ][ 5.0 for the 128 KB Apple II

[Boot disk](releases/v5.0/Python-II-v5.0.dsk) · [Blank D2](releases/v5.0/Python-II-Data.dsk) · [Guide](releases/v5.0/Python-II-v5.0-guide.md) · [Source](releases/v5.0/Python-II-v5.0-source.zip) · [Tests](releases/v5.0/Python-II-v5.0-tests.zip) · [Apps](releases/v5.0/Python-II-v5.0-apps.zip) · [Checksums](releases/v5.0/SHA256SUMS)

This repository starts at the 4.8 release. The original archives are under releases/v4.8. The working tree renames aux.py to aux_test.py for Windows compatibility. Use a case-sensitive filesystem to build. Apple firmware and the standalone base.po build input are excluded. Review redistribution rights for Apple software on disk images before public distribution. No project license has been selected.

## Compatibility in 5.0

Use a fresh copy of the boot disk and the bundled libraries. Back up /RAM first. See Start here for details.

Try these commands at the prompt.

    print(list(zip("AB",[1,2])))
    print(list(enumerate("abc",start=1)))
    print(sorted([3,1,2]))
    print(int("FF",16))
    print(chr(65),ord("A"))
    print((3 << 4) | 2)

The results should be [('A', 1), ('B', 2)], [(1, 'a'), (2, 'b'), (3, 'c')], [1, 2, 3], 255, A 65 and 50.

- list and tuple accept small sequences. zip takes two inputs and stops at the shorter one. zip and enumerate used as values build lists immediately, so keep inputs small.
- sorted returns a copy for homogeneous small integers or strings. No key or reverse keyword. bool tests truth. float converts numbers. int accepts digit strings with a positional base from 2 through 36.
- ord and chr target ASCII. Integer &, |, ^, << and >> use a limited 16-bit representation. Desktop integers can grow beyond it.
- Unsupported or limited areas include complex numbers, infinities, arbitrary precision, chained comparisons and float formatting. Check the detailed comparison before relying on numerical equivalence.

## HGR import

Boot the complete 5.0 disk. Native libraries from 4.8 have different entry addresses. Use only the 5.0 libraries with this interpreter. Keep your existing D2 data disk.

    IMPORT HGR
    MODULES
    HGR.CLEAR()
    HGR.RECT(10,10,269,181)
    HGR.SHOW()

Expect OK and HGR 2048. Press a key to return from graphics. HGR occupies its own 2 KB region at $AC00–$B3FF while loaded, reducing the available object pool by eight pages. If live data blocks import, save your program before NEW. Very large edits that need this region for staging unload HGR. Import it again before use. NEW alone does not unload other libraries.


 
This 80-column build selects wide text automatically. No PR#3 is needed. SCREEN displays up to 72 source characters beside the line numbers. Press > to see the remainder and < to return. Low-resolution graphics use 40-column mixed mode. APPLE.TEXT() restores wide text. The startup and editor tests read interleaved main and auxiliary text memory in emulation. Physical hardware has not been tested.

Run python wide_test.py to check screen memory and graphics transitions. The build script retains the internal output filename Python-II-v5.0.dsk. Use the matching libraries from the new disk.


5.0 is the project release number. This is a 6502 implementation of a subset of Python 3. It runs on the Apple without a desktop compiler. The separate interpreter from 3.1 has been removed. The same compiler and bytecode VM run MANOR.PY, TOUR.PY and the compatibility programs.

## Start here

Back up RAM disk files before restarting. Use a 128 KB IIe or IIc with 80-column support and an empty standard ProDOS /RAM volume. Startup takes that volume offline for direct access to auxiliary RAM. If the check fails, startup stops. Boot a writable copy of Python-II-v5.0.dsk in drive 1. Keep it mounted because the runtime reads code and libraries from disk.

    LOAD TOUR.PY
    RUN

You should see

    You found the SILVER KEY.
    [1, 9, 25]
    FEDCBA
    No attic here.
    Square root of 81 = 9

LIST shows the source. CHANGE 1 edits its first line. SAVE MYTOUR.PY writes a new file. LOAD and NEW replace the stored program. Back up unsaved work first.

To play The Forgotten Manor, enter

    LOAD MANOR.PY
    RUN

Try GO NORTH, GET SILVER KEY, INVENTORY, GO EAST and OPEN CHEST. Use QUIT to return to the prompt. RUN restarts the game. The original source is in manor.py. Text files on the disk use carriage returns.

## 4.4 · Finding commands and files

Type HELP for the index. HELP ALL opens the same index. Enter a number or topic after HELP to see a page, or use a question mark before a word to search the page text. Search ignores case. It returns matching topic names. Module calls have a separate index.

    HELP 2
    HELP ?disk
    HELP SAVE
    HELP SCREEN
    HELP OPERATORS
    HELP ERRORS
    LIBRARIES
    DIR(SOUND)
    HELP(SOUND.NOTE)

The command reference covers the prompt, editing, program execution, disk access, language examples, hardware and common errors. The function reference contains 91 module exports. DIR(STR) and DIR(LIST) show selected object methods. The reference is stored on the boot disk. Keep it mounted.

| Command | Display |
| --- | --- |
| CATALOG | Boot volume, five filenames per row, file count and free blocks |
| CATALOG D2 | Drive 2 on the boot controller |
| CATALOG *.PY | Names ending in .PY |
| CATALOG D2 *.PY -L | Filtered file sizes on drive 2 |

The star matches a prefix. You can use a different suffix, such as *.LIB. Detailed mode pauses after 19 entries. Press Space to continue or Escape to return. Sizes are in bytes through 65,535, then allocated blocks. Each free block represents 512 bytes. The release disk has 19 free blocks and five spare directory entries. Save your own programs to D2, especially larger files.

## 4.5 · Language changes

List and tuple concatenation, sequence repetition, numeric formatting and decimal values inside collections have changed. The compiler loads MATH for decimal literals, true division and exponentiation. A decimal exponent may range from -26 to 26, subject to runtime numeric limits. MATH also supplies the formatting for floats in collections. Keep it loaded while printing those values.

    print([1,2]*3 + [7])
    print(3*"Hi")
    print(1/2)
    print(dict(width=0.25, limit=1e-6))

Results on these inputs are [1, 2, 1, 2, 1, 2, 7], HiHiHi, 0.5 and {'width': 0.25, 'limit': 1e-06}. Sequence repetition accepts small integer counts through 255. Negative small counts produce an empty result. The normal object size limits still apply. Integer arithmetic is bounded, and Apple floating-point precision differs from desktop Python. Some forms of list(), zip(), tuple(), bitwise operations and nested expressions remain unsupported.

## 4.6 · High-resolution graphics

On a fresh boot, type LOAD LINES.PY and RUN. Press a key to return to text. To draw your own scene, enter these lines in EDIT, finish with END, then RUN.

    import hgr
    hgr.clear()
    hgr.rect(10,10,269,181)
    hgr.draw(10,10,269,181)
    hgr.draw(10,181,269,10)
    hgr.plotxy(140,96)
    hgr.show()

Coordinates start at the upper left. X runs from 0 to 279 and Y from 0 to 191. PEN(1) sets bits and PEN(0) clears them. Colors depend on display hardware. CLEAR() empties the queue and restores the drawing pen. SHOW() renders at most 128 queued commands to high-resolution page 2, waits for a key, then restores the borrowed memory and text display. This is a static drawing interface. There is no animation loop or direct frame buffer for Python code.

SHOW() needs compiled bytecode shorter than 8192 bytes. It uses auxiliary $A000–$BFFF to preserve main $4000–$5FFF. Interrupts are masked while that memory is borrowed, including the wait for a key. Avoid concurrent serial or interrupt-driven tasks. The normal editor size limit still applies. Clear the drawing queue before repeating a scene.

## 4.7 · Speaker and Mockingboard

After the graphics demo, try the following commands. HGR and SOUND can now be loaded together.

    LOAD CHIME.PY
    RUN

SOUND.NOTE(69,5) plays A4 for about half a second on a stock-speed machine. Use MIDI note numbers 48 through 84 and durations 1 through 50 in tenths of a second. SOUND.REST(2) pauses. SOUND.EFFECT(20,160,1) changes the delay between speaker toggles. Accelerator and emulator speed settings affect timing. The demo uses the built-in speaker only.

**Card owners only.** Verify the slot and compatible register layout before calling MBINIT. It writes directly to slot hardware without detecting the card. A wrong choice can disturb other devices. Only slots 4 and 5 are accepted. With a compatible Mockingboard confirmed in slot 4, use SOUND.MBINIT(4) followed by SOUND.MBPLAY(60,4). SOUND.MUTE() silences channel A. Only the first sound chip and channel A are supported. This driver was tested using simulated register writes. No physical audio output has been verified.

Register reference for the driver is the [Mockingboard documentation](https://downloads.reactivemicro.com/Apple%20II%20Items/Hardware/Phasor/2018-03-20%20-%20Mockingboard%20Docs.pdf).

## 4.8 · Full-screen editing

Try LOAD TOUR.PY and SCREEN. Press F, type SILVER, and press Return. The selected row is marked with >. Escape returns to the prompt. Save to a fresh name to keep the original.

| Key | Action |
| --- | --- |
| J / K or down / up | Next / previous line |
| N / P | Next / previous page |
| H / E | First / last line |
| L | Enter a line number, then Return |
| < / > or left / right | Scroll horizontally |
| F / G | Find from the selected row / repeat starting on the next row |
| T | Enter target text, then replacement text on the selected line |
| C / V | Copy a whole line / paste before the selected line |
| Return / I / D | Edit / insert / confirm deletion |
| B / R / Escape | Set breakpoint / run / exit |

Search matches exact case and spaces and stops at the end. T changes the first match on the current line. It rejects results longer than 127 characters. Empty replacement text removes the match. The clipboard and search are local to the current SCREEN session. In line edit mode, arrows move the cursor, typing overwrites, Ctrl-X cuts from the cursor to the end, Return commits and Escape cancels. UNDO drops the last program line only. Save before making extensive edits.

## Earlier changes since 3.9

The previous four milestones are included.

| Milestone | Changes |
| --- | --- |
| 4.0 | Faster VM dispatch, SCREEN navigation, error details, dict(key=value), list(), list(range(n)), improved display of None and booleans in collections |
| 4.1 | SERIAL, IEEE and SLOTS libraries |
| 4.2 | Stream larger source files with XRUN from ProDOS drives, including mounted expansion storage |
| 4.3 | Build a standalone ProDOS application on a desktop using the Apple II compiler in emulation |

To play Orchard Run, LOAD SNAKE.PY and RUN. Press Space to start. Use WASD or arrows, P to pause and Q to quit. In SCREEN use H and E for the beginning and end, < and > to scroll horizontally and Escape to leave.

## Drive 2

Mount a writable copy of Python-II-Data.dsk in drive 2 on the boot controller. It is a blank ProDOS volume named PYDATA. Keep drive 1 mounted. Give each mounted disk a distinct volume name. Try this on a fresh copy.

    LOAD TOUR.PY
    SAVE D2:WORK.PY
    CATALOG D2
    NEW
    LOAD WORK.PY,D2
    RUN

SAVE WORK.PY,D2 and SAVE D2:WORK.PY select the same destination. SAVE needs a new name. Use D1: for drive 1. The selection applies to that command only. Imports still come from the boot directory. A missing or unreadable disk can produce a ?D error. Check the catalog and your saved file before discarding edits.

In EDIT, enter this example once on a fresh data disk and finish with END followed by RUN.

    import os
    os.mkdir("D2:SUB")
    with open("D2:SUB/LOG.TXT","w") as f:
        f.write("DRIVE TWO")
    with open("D2:SUB/LOG.TXT") as f:
        print(f.read())
    print(os.listdir("D2:SUB"))

Use XRUN D2:WORK.PY to compile and run directly from disk in 1 KB chunks. This clears globals and leaves the editor source in place. S1: through S7: select the first ProDOS drive in a slot. XRUN S4:BIGRUN.PY requires your own BIGRUN.PY on a mounted slot 4 volume. A simulated slot 4 disk and D2 each ran a 33,052-byte test containing mostly comments. Streaming bypasses the editor size limit. The bytecode and object limits still apply. Expansion support requires a ProDOS volume. Raw expansion RAM is not used as a larger heap.

## Hardware libraries

Use DIR(SERIAL), DIR(IEEE), DIR(SLOTS) and HELP(SERIAL.INIT) to inspect calls before connecting equipment. Each module occupies region 2. Use UNLOAD SERIAL before importing IEEE, for example.

- SERIAL targets a Super Serial Card with a 6551. INIT selects 9600 8N1. CONFIG and STATUS expose control and status. SEND and RECV return -1 when unavailable. WRITESTR reports bytes sent.
- IEEE checks for the supported 341-0059 ROM signature. BUS, STATE, ADDRESS, AUX, POLL, GETBYTE and PUTBYTE expose TMS9914 operations. This is low-level access. Instrument addressing sequences and a complete GPIB controller are outside this release.
- SLOTS provides ROM, INBYTE and OUTBYTE. Only use a known card and its documented register map. Even reads can affect hardware. Wrong writes can disrupt disk operations or attached equipment. Tests used simulated registers only.

## Standalone applications

The apps archive contains TOUR, MANOR and ORCHARD. Boot one .dsk in drive 1 with the same 128 KB and empty /RAM precautions. Press Return at the replay prompt. Each disk holds ProDOS and one .SYSTEM file.

From the source directory with the build prerequisites below, run

    python linkapp.py tour.py MYTOUR

Use a name of 1–8 letters or digits beginning with a letter. Supply any additional source modules after the name. Use trusted ASCII input, spaces for indentation and at most 127 characters per line. The desktop linker runs the 6502 compiler in emulation and packages bytecode, VM and required libraries in out/MYTOUR.SYSTEM and out/MYTOUR.dsk. It generates VM bytecode, not native instructions for each statement. External data files must be supplied separately. Source and imports must fit the staging disk and the linked image must fit the loader. Large programs may need shortening.

## Verification of 5.0

The simulated Apple II passed all 250 project regression programs. Of 500 externally sourced expression probes, 422 matched desktop Python output exactly, 12 returned errors and 66 gave different output. The 4.8.1 baseline matched 367, with 71 errors and 62 differences. Precision and formatting account for many differences. These probes are short print expressions adapted from SciPy, SymPy, Matplotlib and mpmath tests. They informed development and do not represent 500 complete programs or a percentage of the Python language. See external.csv and bench/ for results, sources and licenses.

All 367 previously exact expressions stayed exact. Of the 66 different results, 61 scalar values were close using math.isclose with relative tolerance 1e-7 and absolute tolerance 1e-12. These still count as different. The other five involve range display, set ordering, control-character escaping and decimal formatting in a dictionary. See comparison.csv. The 90% exact target remains open. The editable source limit remains 24 KB. No 25% speedup is claimed.

Tests also checked the interleaved text banks, all 91 library help entries, large files on D2, keyboard editing, gameplay and the three linked applications. The graphics test compared the 280 by 192 bitmap with an independent reference and checked restoration of 8192 bytes. The speaker test measured the time between simulated toggles for A4. The Mockingboard test inspected register writes. These are software tests. Real floppy drives, audio, expansion cards and display hardware still need validation.

## Earlier milestones

| Milestone | Implemented scope |
| --- | --- |
| 3.2 | One compiler and VM, automatic continuation inside delimiters in stored source, sharing of immutable literals, tracing of nested objects and 38 object pages before library reservations |
| 3.3 | String and list slicing with signed steps, expression fields in f-strings, doubled braces in f-strings, sequential {} fields in .format(), string membership |
| 3.4 | Nested list and dictionary expressions, trailing list and dictionary commas, None in collections, filtered list comprehensions with one generator |
| 3.5 | Recursive calls, caller shadowing, explicit global declarations for simple or augmented assignments, one trailing integer default |
| 3.6 | Typed exceptions including KeyError and IndexError, explicit raise for selected types, catching an exception inside a function or in its caller |
| 3.7 | Single inheritance, inherited constructors, method lookup through the parent chain and overridden methods |
| 3.8 | Small OS, RANDOM, JSON, TIME, SYS, ITERTOOLS and COLLECTIONS modules alongside MATH, STATISTICS and STRING |
| 3.9 | Relative ProDOS paths, subdirectory creation and listing, saved source modules with qualified calls, rebuilt extension ABI |

## Using libraries

Try LIBRARIES, DIR(MATH), HELP(MATH.SQRT) and MODULES. The first three read disk documentation. MODULES shows resident modules. Use UNLOAD followed by the module name to release its region after closing files. NEW leaves loaded modules in place. If a program requires a conflicting module, unload the old one first. A fresh boot starts without loaded modules.

| Shared region | One at a time |
| --- | --- |
| 0 | TWICE or another inline bytecode module |
| 1 | OS, TIME, SYS or KEYS |
| 2 | SOUND, SERIAL, IEEE, SLOTS, FILE, STATISTICS, APPLE, JSON, RANDOM, ITERTOOLS or COLLECTIONS |
| 3 | MATH |
| 4 | STRING |
| 5 | HGR |

The native module ABI is 233. Rebuild older custom binaries before use. Only load trusted programs and libraries. See Extensions.md for details. These libraries implement selected operations.

- os.getcwd() returns the ProDOS prefix. os.mkdir(path) creates a new directory. os.listdir(path) handles small subdirectories up to four blocks, subject to free object pages. Directory entries are returned in disk order.
- random.seed(n), random.randint(a,b) and random.choice(seq) support games. Use nonnegative byte endpoints and an inclusive width up to 255. The sequence differs from desktop Python.
- json.dumps and json.loads support simple ASCII scalar values, signed small integers, Boolean values and null. Only quote, backslash and newline escapes are supported. Use trusted input. This is a limited converter without full JSON validation.
- time.sleep(n) uses a software delay for whole seconds at stock speed. Accelerators change timing. sys.exit() returns to the prompt.
- itertools.islice(seq,start,stop) creates a slice in memory. collections.Counter accepts small integer lists and returns a frequency dictionary with up to 31 different keys. Missing keys follow dictionary behavior.
- Use import math before statistics for mean or even-length median. Keep integer sums within signed 16-bit range. See STATS.PY.

## Files and external source

From a clean session use the following once on a writable disk.

    NEW
    EDIT
    import os
    os.mkdir("WORK")
    with open("WORK/LOG.TXT","w") as f:
        f.write("Hello")
    print(os.listdir("WORK"))
    END
    RUN
    SAVE WORK/DEMO.PY

Use relative paths up to 63 characters with ProDOS components of at most 15 characters. Use a fresh filename for each write. Only one text file can be open at a time. Exit with blocks normally. Avoid jumps across a with block. SAVE and LOAD accept subdirectory paths. Keep imported source files at the volume root.

    NEW
    EDIT
    def triple(x):
        return x*3
    END
    SAVE TOOLS.PY
    NEW
    EDIT
    import tools
    print(tools.triple(8))
    END
    RUN

Expected output is 24. Imported definitions share the main namespace, so use unique function names. Qualified names are aliases. No nested imports, package search, pip or desktop bytecode.

## Limits worth knowing

- 24,576 bytes of packed source, 127 characters per stored line, 16,383 usable bytecode bytes and 112 compact cells for short strings and wide integers. MEM reports capacity. Loading native modules can reserve object pages. Up to 44 pages are shared between live objects, temporaries and native libraries. The last 12 pages are borrowed from unloaded MATH and STRING. Import libraries before creating large collections. Editing or loading more than 18 KB through the staging buffer may clear variable bindings. Save source before large changes.
- Names are case insensitive, limited to 16 characters and drawn from 128 slots. Lists of small integers hold at most 126 items. Mixed collections use up to 63 entries, with two entries per dictionary pair. String payloads are at most 254 bytes. Slice steps are nonzero signed bytes. Raw line continuation is for stored programs. Keep comprehension generators on one line.
- Limited formatting includes ordinary expressions and sequential fields. No general format specifications, conversions or named format arguments. Strings use Apple text conventions. Arithmetic has fixed widths and division may need MATH.
- Use one active try handler and one except clause. Nested handlers, finally, custom exceptions and exception payloads are outside this version. Explicit raise accepts TypeError, ValueError, KeyError or IndexError. Unhandled type, value, key and index failures share the legacy ?9 diagnostic.
- Use up to 32 method definitions and a single base per class. Define methods before use. Constructors initialize simple dictionary-backed fields. Avoid calling virtual methods from constructors. Multiple inheritance, super(), decorators, descriptors, closures and general keyword arguments are outside this version.
- The physical IIe, IIc, disk drives and IEEE-488 hardware still need testing. Retain your previous release as a backup and test on a copy.

## Test disks and rebuilding

The test ZIP contains 42 bootable disks with six cases each except the last. Disk 1 holds P001.PY through P006.PY. Disk 42 holds P247.PY through P250.PY. These disks omit the two new demo files to make room for tests. Use the CSV to find each case. Boot the matching disk, then enter LOAD P001.PY and RUN with the desired filename. File tests need fresh writable copies.

The source archive includes the assembler, assembly, test runner and input programs. Supply the ProDOS image and ROMs described in Reference.md. Use Python 3.12 with py65 1.2.0 in a clean extracted folder.

    python build.py
    python d2.py
    python testdisks.py
    python suite.py
    python run_tests.py
    python independent.py

These commands rebuild out/. Use copies for development. suite.py starts a fresh 6502 simulation per program, decodes a generated disk, runs LOAD and RUN, and compares text with isolated desktop Python. It ignores blank display lines and right padding. This is a selected regression set. It gives no percentage for general Python compatibility. The Manor test compares the character stream after stripping keyboard echo and prompts. The machine models auxiliary banking, keyboard and block storage using Apple II Plus firmware. A separate check simulates Disk II bootstrap reads. See Test-results.txt for the recorded runs.
