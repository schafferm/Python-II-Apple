def fail(n):
    return 5//n
try:
    print(fail(0))
except ZeroDivisionError:
    print("caught")
