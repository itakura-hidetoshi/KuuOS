"""R85K. Filters have no environment, price, time horizon, or evaluator input."""
from math import gcd
class Filters:
    def __init__(self):
        self.shared=self.renewal=(1,1,1)
        self.axes=[(1,1,1)]*3
        self.waiting=None

    def forecast(self,i,x):
        if self.waiting is not None or i not in range(3) or x not in (-1,1):
            raise ValueError('input order')
        self.waiting=(i,x)
        total=sum(self.renewal)
        self.renewal=tuple(93*w+total for w in self.renewal)
        def probability(weights):
            a,b,c=weights
            s=a+b+c
            n,d=4*s+x*(a-c),8*s
            g=gcd(n,d)
            return n//g,d//g
        # Each rational represents both labels on i. Four other labels are fair.
        return ((1,2),probability(self.shared),probability(self.axes[i]),probability(self.renewal))

    def observe(self,y):
        if self.waiting is None or y not in (-1,1):raise ValueError('feedback order')
        i,x=self.waiting
        self.waiting=None
        def step(weights):
            a,b,c=weights
            return a*(4+x*y),4*b,c*(4-x*y)
        self.shared=step(self.shared)
        self.axes[i]=step(self.axes[i])
        self.renewal=step(self.renewal)
