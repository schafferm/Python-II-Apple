with open("PIECE.TXT","w") as f:
    f.write("ABCDE")
with open("PIECE.TXT") as f:
    print(f.read(2),f.read(3))
