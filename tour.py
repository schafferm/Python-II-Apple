import math
rooms = {
    "Library": {"item": "silver key"},
    "Kitchen": {"item": "apple"},
}
class Item:
    def __init__(self,name):
        self.name=name
    def describe(self):
        return self.name
class Treasure(Item):
    def describe(self):
        return self.name.upper()
t=Treasure(rooms["Library"]["item"])
print(f"You found the {t.describe()}.")
print([i*i for i in range(6) if i%2])
print("ABCDEF"[::-1])
try:
    print(rooms["Attic"])
except KeyError:
    print("No attic here.")
print("Square root of 81 = {}".format(math.isqrt(81)))
