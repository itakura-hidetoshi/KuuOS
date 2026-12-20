namespace MMK22_09

variable {X Y C : Type}

def RelRole (r : X → Y → C → Prop) (x : X) (c : C) : Prop :=
  ∃ y, r x y c

def Grounded (claim : X → Y → C → Prop) (x : X) (c : C) : Prop :=
  ∃ y, claim x y c

theorem excludeByBridge
    (own : X → C → Prop) (claim : X → Y → C → Prop) (x : X) (c : C)
    (bridge : ∀ y, claim x y c → own x c) (h : ¬ own x c) :
    ¬ Grounded claim x c := fun ⟨y, g⟩ => h (bridge y g)

theorem roleSurvivesExclusion
    (own : X → C → Prop) (claim relation : X → Y → C → Prop)
    (x : X) (y : Y) (c : C) (role : relation x y c)
    (bridge : ∀ z, claim x z c → own x c) (h : ¬ own x c) :
    RelRole relation x c ∧ ¬ Grounded claim x c :=
  ⟨⟨y, role⟩, excludeByBridge own claim x c bridge h⟩

def noOwn : Bool → Bool → Prop := fun _ _ => False

def relation : Bool → Bool → Bool → Prop :=
  fun x y c => x = y ∧ c = true

def emptyClaim : Bool → Bool → Bool → Prop := fun _ _ _ => False

theorem dependentWithoutOwn : RelRole relation true true ∧ ¬ noOwn true true :=
  ⟨⟨true, rfl, rfl⟩, fun h => h⟩

theorem noOwnAloneInsufficient :
    ¬ noOwn true true ∧ Grounded relation true true ∧
    ¬ (∀ y, relation true y true → noOwn true true) :=
  ⟨fun h => h, ⟨true, rfl, rfl⟩, fun h => h true ⟨rfl, rfl⟩⟩

theorem supportNotSubstantialGround :
    RelRole relation true true ∧ ¬ Grounded emptyClaim true true :=
  ⟨dependentWithoutOwn.1, fun ⟨_, h⟩ => h⟩

theorem partnerNotTransferable :
    relation true true true ∧ ¬ relation true false true :=
  ⟨⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩

theorem contextNotTransferable :
    RelRole relation true true ∧ ¬ RelRole relation true false :=
  ⟨dependentWithoutOwn.1, fun ⟨_, h⟩ => Bool.noConfusion h.2⟩

theorem excludeByDonorBridge
    (donorOwn : Y → C → Prop) (valid : X → Y → C → Prop) (x : X) (c : C)
    (bridge : ∀ y, valid x y c → donorOwn y c)
    (absent : ∀ y, ¬ donorOwn y c) :
    ¬ Grounded valid x c := fun ⟨y, h⟩ => absent y (bridge y h)

theorem aClaimCanFailValidation :
    Grounded relation true true ∧ ¬ Grounded emptyClaim true true :=
  ⟨dependentWithoutOwn.1, fun ⟨_, h⟩ => h⟩

#print axioms excludeByDonorBridge
#print axioms aClaimCanFailValidation
#print axioms excludeByBridge
#print axioms roleSurvivesExclusion
#print axioms dependentWithoutOwn
#print axioms noOwnAloneInsufficient
#print axioms supportNotSubstantialGround
#print axioms partnerNotTransferable
#print axioms contextNotTransferable

end MMK22_09
