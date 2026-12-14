namespace Ch12V7

def Bridges {P E : Type} (other : P → P → E → Prop)
    (self : P → E → Prop) : Prop :=
  ∀ a b e, other a b e → self a e

theorem blockedForRole {P E : Type} {other : P → P → E → Prop}
    {self : P → E → Prop} (bridge : Bridges other self) (a b : P) (e : E)
    (notSelf : ¬ self a e) : ¬ other a b e :=
  fun h => notSelf (bridge a b e h)

def ordinaryOther (a b : Bool) (_ : Unit) : Prop := a ≠ b
def independentSelf (_ : Bool) (_ : Unit) : Prop := False

theorem ordinaryOtherPossible : ordinaryOther false true () := Bool.noConfusion

theorem noIndependentSelf : ¬ independentSelf false () := fun h => h

theorem missingBridge : ¬ Bridges ordinaryOther independentSelf :=
  fun bridge => noIndependentSelf (bridge false true () ordinaryOtherPossible)

#print axioms blockedForRole
#print axioms ordinaryOtherPossible
#print axioms noIndependentSelf
#print axioms missingBridge

end Ch12V7
