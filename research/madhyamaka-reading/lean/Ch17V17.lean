namespace Ch17V17
structure Act where
  realm : Nat
  kind : Nat

def Scope (r : Nat) (a : Act) : Prop := a.realm = r
def Shared (r : Nat) (a b : Act) : Prop := Scope r a ∧ Scope r b

theorem kind_match_not_enough :
    (⟨0, 0⟩ : Act).kind = (⟨1, 0⟩ : Act).kind ∧
      ¬ Shared 0 ⟨0, 0⟩ ⟨1, 0⟩ := by
  refine ⟨rfl, ?_⟩
  intro h
  cases h.2

theorem distinct_kinds_share : Shared 0 ⟨0, 0⟩ ⟨0, 1⟩ ∧
    (⟨0, 0⟩ : Act).kind ≠ (⟨0, 1⟩ : Act).kind := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  cases h

def token (_ : Act) : Unit := ()

theorem token_not_injective : ∃ a b : Act, token a = token b ∧ a ≠ b := by
  refine ⟨⟨0, 0⟩, ⟨0, 1⟩, rfl, ?_⟩
  intro h
  have e := congrArg Act.kind h
  cases e

def supportsLeft (a : Act) : Prop := a = ⟨0, 0⟩
def supportsRight (a : Act) : Prop := a = ⟨0, 1⟩

theorem same_token_cannot_recover_support :
    token ⟨0, 0⟩ = token ⟨0, 1⟩ ∧
      supportsLeft ⟨0, 0⟩ ∧ ¬ supportsRight ⟨0, 0⟩ := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  have e := congrArg Act.kind h
  cases e

structure Event where
  realm : Nat
  stream : Nat
  moment : Nat

def Eligible (e : Event) (a : Act) : Prop := Scope e.realm a

def Carrier (e : Event) : Type := { k : Event // k = e }

structure Traced (e : Event) where
  carrier : Carrier e
  origin : { a : Act // Eligible e a }

def atEvent (e : Event) (a : Act) (h : Eligible e a) : Traced e :=
  ⟨⟨e, rfl⟩, ⟨a, h⟩⟩

theorem carrier_unique (e : Event) (x y : Carrier e) : x = y := by
  apply Subtype.ext
  exact x.property.trans y.property.symm

theorem trace_retains_origin (e : Event) (a : Act) (h : Eligible e a) :
    (atEvent e a h).origin.val = a := rfl

theorem distinct_moments_not_same_event : (⟨0, 0, 0⟩ : Event) ≠ ⟨0, 0, 1⟩ := by
  intro h
  have e := congrArg Event.moment h
  cases e

def event : Event := ⟨0, 0, 0⟩
def first : Traced event := atEvent event ⟨0, 0⟩ rfl
def second : Traced event := atEvent event ⟨0, 1⟩ rfl

structure Packet where
  carrier : Carrier event
  members : List (Traced event)
  fruitOf : Bool → Bool

def pack (f : Bool → Bool) : Packet := ⟨⟨event, rfl⟩, [first, second], f⟩

theorem same_sources_not_same_fruit :
    (pack id).carrier = (pack Bool.not).carrier ∧
    (pack id).members = (pack Bool.not).members ∧
    (pack id).fruitOf false ≠ (pack Bool.not).fruitOf false := by
  refine ⟨rfl, rfl, ?_⟩
  intro h
  cases h

#print axioms same_sources_not_same_fruit
#print axioms carrier_unique
#print axioms trace_retains_origin
#print axioms distinct_moments_not_same_event
#print axioms kind_match_not_enough
#print axioms distinct_kinds_share
#print axioms token_not_injective
#print axioms same_token_cannot_recover_support

end Ch17V17
