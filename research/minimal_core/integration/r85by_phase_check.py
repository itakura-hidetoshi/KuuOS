"""Post-registration audit of exact next-symbol probabilities on one fixed phase.
No experiment thresholds or controller outputs are modified.
"""
from fractions import Fraction
import json

def audit():
    # History ending at j=7 mod 9. The next symbol is always 7 (2*8 mod 9).
    p = Fraction(497,1568)
    prior = None
    count = 0
    samples = {}
    for length in range(2,2049):
        probability = (1 + 15*p)/144
        if length%9 == 8:
            if prior is not None and probability <= prior:
                raise ValueError('fixed-phase separation failed')
            prior = probability
            count += 1
        if length & (length-1) == 0:
            samples[length] = [p.numerator.bit_length(), p.denominator.bit_length(),
                               probability.numerator.bit_length(),probability.denominator.bit_length()]
        # Bayes on observed symbol and subsequent uniform reset.
        posterior = 16*p/(1+15*p)
        p = (28*posterior+1)/32
    return dict(phaseCount=count, nextSymbol=7,
                columns=['uniform numerator','uniform denominator','prediction numerator','prediction denominator'],
                bitLengths=samples)

if __name__ == '__main__':
    print(json.dumps(audit(),sort_keys=True))
