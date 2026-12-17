"""Post-hoc, not part of R85W CI. First re-opening after release."""
from hashlib import shake_256
from collections import Counter
import json

counts=Counter()
for i in range(256):
    raw=shake_256(('R85W-v1-%d'%i).encode()).digest(384)
    for j in range(4):
        for t in range(32,47):
            left=raw[8*t+(j-1)%4]&1
            right=raw[8*t+(j+1)%4]&1
            if left!=right:
                counts['left' if raw[8*t+4+j]%4==0 else 'right']+=1
                counts['period_%d'%(t+2)]+=1
                break
        else:counts['no_reopen']+=1
print(json.dumps(counts,sort_keys=True))
