# Writing a Python ][ extension

For a pure source library, save DEF statements as TOOLS.PY. In a second stored program use IMPORT TOOLS before your first call. Use a distinct base name. Source imports share the namespace and compile each run. The native interface below applies to binary modules only.

## Create an independent bytecode library

In the source folder for your version, run python make_triple.py on your computer. Copy TRIPLE.PYC as raw binary (ProDOS BIN $06, no header added) into the root of a writable disk with a ProDOS disk utility. At the Apple II prompt use

    IMPORT TRIPLE
    TRIPLE(14)
    MODULES
    UNLOAD TRIPLE

Expect 42. If TWICE is already loaded, issue UNLOAD TWICE first. These two modules share slot 0. No changes to PYTHON.SYSTEM are needed. The example shows a single-expression bytecode function, not a general Python bytecode compiler.

## Disk format

Use uppercase letters and digits for short names, with a leading letter. Maximum base name 11 characters. Populate unused bytes with zeros. Integers in the header are unsigned. Addresses are little endian.

| Offset | Contents |
| --- | --- |
| 0 | $D2 magic |
| 1 | Region number 0 through 5 |
| 2 | Module ABI value 233 for v5.0 |
| 3 | Export count, up to 20 |
| 4–15 | Uppercase file stem padded with zeros |
| 16 onward | 11-byte export entries |

An export has an eight-byte uppercase name padded with zeros, a one-byte positional argument count and a two-byte entry address. Keep the entire table in the first page and before the code. Reserve exactly the required file length, including the header. Names are global and case insensitive. Use unique names. Program DEFs take precedence, then modules in slot order. Loading a file trusts its contents. No filesystem or instruction sandbox is provided.

| Region | Start | Bytes | Shipped example |
| --- | --- | --- | --- |
| 0 | $3A00 | 256 | TWICE.PYC |
| 1 | $3B00 | 256 | KEYS.DRV, OS, TIME or SYS |
| 2 | $3C00 | 2048 | FILE, APPLE, STATISTICS, JSON, RANDOM, ITERTOOLS or COLLECTIONS |
| 3 | $4400 | 2048 | MATH.LIB |
| 4 | $4C00 | 1024 | STRING.LIB |
| 5 | $AC00 | 2048 | HGR.LIB |

Region 0 uses inline bytecode. The entry points to a nonzero one-byte length followed by that many bytecode bytes. The compiler appends those instructions after the arguments. Leave exactly one result. Do not insert HALT or RETURN. The entire sequence must fit in the page. For example, 01 03 00 06 pushes integer 3 and multiplies it by the argument.

Regions 1–5 use NMOS 6502 code linked at the specified address. Region 3 is reserved for the math library with mandatory jump entries at $44C0, $44C3, $44C6, $44C9, $44CC and $44CF in 5.0. Do not substitute arbitrary code there. All binary extensions must be rebuilt against the matching version.

## Native example

See KEYS.S and the module() function in build.py. assemble.py builds the runtime symbol table. The CPU jumps to the entry, with X holding the depth of the VM stack, and $06/$07 pointing at the following instruction. Pop arguments from right to left with JSR POP. Stack low and high bytes are at $2800,X and $2900,X. The tag at $2D00,X is 1 for integers or the page of a live object. Validate types and sizes. A routine returning an integer writes the low and high bytes at the new X and jumps to UP to tag and push the result. Never RTS from the top level of a native entry. A native extension has full machine access. Preserve interpreter pointers and clear decimal mode before returning. Test against a disposable disk first.

SOUND, SERIAL, IEEE and SLOTS each occupy region 2. Unload any other region 2 module first. See README.md for hardware limitations.
