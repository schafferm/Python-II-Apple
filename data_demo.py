names = "Apple,Pear,Plum".split(",")
print(" / ".join(names))
prices = {"Apple": 3, "Pear": 2, "Plum": 5}
for fruit in names:
    print(fruit, prices[fruit])
squares = [i*i for i in range(6)]
print(squares[1:5])
print(50000 * 3)
