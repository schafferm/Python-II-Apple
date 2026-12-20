class Base:
    def __init__(self,n):
        self.n=n
class Child(Base):
    def twice(self):
        return self.n*2
b=Child(6)
print(b.twice())
