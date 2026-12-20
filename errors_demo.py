def divide(x, y=2):
    return x//y
print(divide(12))
try:
    print(divide(12, 0))
except ZeroDivisionError:
    print("Cannot divide by zero")
