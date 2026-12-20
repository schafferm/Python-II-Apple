def times(n,k=2):
    if n==0:
        return 1
    return k*times(n-1,k)
print(times(6))
