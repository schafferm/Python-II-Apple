def div(n):
    try:
        return 6//n
    except ZeroDivisionError:
        return 13
print(div(0),div(2))
