"""Pinned projection of R85DI for one out, one anchor. No parser authority."""
from pathlib import Path
import re
from hashlib import sha256
from grounded import Rule, packet

REV = '5b0636c1c2076fb00cbb30656047b89c11c39b3a'
PINS = ('78ba44feaedd381c5623c8e76c2c86a88ab862b4334ca4d59b8df2f9c3a56471',
        '48ccec2042d4a63bd5f3cece6b90ccf6e3684cd5f2ad96f7437f5b178286d055')


def extract(paths):
    texts = [Path(p).read_bytes() for p in paths]
    if tuple(sha256(t).hexdigest() for t in texts) != PINS:
        raise ValueError('HOLD: source drift')
    src = '\n'.join(t.decode() for t in texts)
    # Declaration names and atom meanings are an audited, finite adapter.
    # This intentionally does not elaborate arbitrary Lean terms.
    def signature(name):
        return re.search(r'^(?:theorem|def|abbrev) '+name+
                         r' .*?(?= := by|\n\n|\n(?:def|theorem))',src,re.M|re.S)[0]
    hints = {n: signature(n) for n in ('escape','accum','fromAccum','arbitraryCross',
                                       'notLive','R','matched','crossingIff')}
    rules = []
    for name, atom in [('escape','E'),('crossingIff','C')]:
        sig = hints[name]
        assert '↔' in sig
        args = ('F',) if '(force :' in sig else ()
        rules.extend([Rule(name+'.mpr','L',args+(atom,)),Rule(name+'.mp',atom,args+('L',))])
    assert 'margin out' in hints['fromAccum'] and 'accum out x' in hints['fromAccum']
    rules.append(Rule('fromAccum','L',('M','A')))
    return rules,hints


if __name__ == '__main__':
    import json,sys
    rules,hints = extract(sys.argv[1:])
    print(json.dumps(dict(packet=packet(rules, set(), 'L', set('EFMAC'), REV),
                          statements=hints),ensure_ascii=False,indent=2))
