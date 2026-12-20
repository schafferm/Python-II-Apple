try:
    print({"x":1}["y"])
except KeyError:
    print("missing")
