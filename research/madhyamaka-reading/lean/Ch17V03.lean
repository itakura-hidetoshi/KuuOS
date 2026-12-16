namespace MMK17V03

inductive IntentionalForm where
  | bodily | verbal

inductive Item where
  | intention (time : Nat)
  | enactment (form : IntentionalForm) (time : Nat)

inductive Door where
  | mind | body | speech

def door : Item → Door
  | .intention _ => .mind
  | .enactment .bodily _ => .body
  | .enactment .verbal _ => .speech

def recordedTime : Item → Nat
  | .intention t => t
  | .enactment _ t => t

def fromIntentionRel (rel : Item → Item → Prop) (t u : Nat)
    (form : IntentionalForm) : Prop :=
  t < u ∧ rel (.intention t) (.enactment form u)

theorem intention_is_mental (t : Nat) : door (.intention t) = .mind := rfl

theorem bodily_is_not_verbal (t u : Nat) :
    door (.enactment .bodily t) ≠ door (.enactment .verbal u) := by
  intro h
  cases h

theorem same_door_not_same_record :
    door (.enactment .bodily 1) = door (.enactment .bodily 2) ∧
      Item.enactment .bodily 1 ≠ Item.enactment .bodily 2 := by
  constructor
  · rfl
  · intro h
    have ht : (1 : Nat) = 2 := congrArg recordedTime h
    exact Nat.noConfusion (Nat.succ.inj ht)

theorem earlier_not_linked :
    ¬ fromIntentionRel (fun _ _ => False) 0 1 .verbal := by
  intro h
  exact h.2

theorem link_not_enough :
    ¬ fromIntentionRel (fun _ _ => True) 1 0 .bodily := by
  intro h
  exact Nat.not_lt_zero 1 h.1

#print axioms intention_is_mental
#print axioms bodily_is_not_verbal
#print axioms same_door_not_same_record
#print axioms earlier_not_linked
#print axioms link_not_enough

end MMK17V03
