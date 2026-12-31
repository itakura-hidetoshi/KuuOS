import Lean
namespace Madhyamaka.Ch25V13
#eval Lean.versionString

def ConstantOn {A B : Type} (f : A → B) : Prop := ∀ a b, f a = f b
def Varies {A B : Type} (f : A → B) : Prop := ∃ a b, f a ≠ f b
def OnRel {A B : Type} (R : A → A → Prop) (f : A → B) : Prop := ∀ a b, R a b → f a = f b
def PairMap {A B C : Type} (f : A → B) (g : A → C) : A → B × C := fun a => (f a,g a)

theorem const_no_varies {A B : Type} {f : A → B} (h : ConstantOn f) : ¬ Varies f := by
  rintro ⟨a,b,hne⟩
  exact hne (h a b)
theorem const_on_rel {A B : Type} {R : A → A → Prop} {f : A → B}
    (h : ConstantOn f) : OnRel R f := fun a b _ => h a b
theorem restrict_rel {A B : Type} {R S : A → A → Prop} {f : A → B}
    (h : OnRel R f) (sub : ∀ a b, S a b → R a b) : OnRel S f :=
  fun a b e => h a b (sub a b e)
theorem pair_const_left {A B C : Type} {f : A → B} {g : A → C}
    (h : ConstantOn (PairMap f g)) : ConstantOn f :=
  fun a b => congrArg Prod.fst (h a b)
theorem pair_const_right {A B C : Type} {f : A → B} {g : A → C}
    (h : ConstantOn (PairMap f g)) : ConstantOn g :=
  fun a b => congrArg Prod.snd (h a b)
theorem both_const_pair {A B C : Type} {f : A → B} {g : A → C}
    (hf : ConstantOn f) (hg : ConstantOn g) : ConstantOn (PairMap f g) := by
  intro a b
  exact Prod.ext (hf a b) (hg a b)
theorem pair_const_iff {A B C : Type} (f : A → B) (g : A → C) :
    ConstantOn (PairMap f g) ↔ ConstantOn f ∧ ConstantOn g :=
  ⟨fun h => ⟨pair_const_left h,pair_const_right h⟩,fun h => both_const_pair h.1 h.2⟩
theorem pair_varies_left {A B C : Type} {f : A → B} {g : A → C}
    (h : Varies f) : Varies (PairMap f g) := by
  obtain ⟨a,b,hne⟩ := h
  exact ⟨a,b,fun e => hne (congrArg Prod.fst e)⟩
theorem pair_varies_right {A B C : Type} {f : A → B} {g : A → C}
    (h : Varies g) : Varies (PairMap f g) := by
  obtain ⟨a,b,hne⟩ := h
  exact ⟨a,b,fun e => hne (congrArg Prod.snd e)⟩
theorem rel_pair_left {A B C : Type} {R : A → A → Prop} {f : A → B} {g : A → C}
    (h : OnRel R (PairMap f g)) : OnRel R f := fun a b e => congrArg Prod.fst (h a b e)
theorem rel_pair_right {A B C : Type} {R : A → A → Prop} {f : A → B} {g : A → C}
    (h : OnRel R (PairMap f g)) : OnRel R g := fun a b e => congrArg Prod.snd (h a b e)
theorem rel_pair_iff {A B C : Type} (R : A → A → Prop) (f : A → B) (g : A → C) :
    OnRel R (PairMap f g) ↔ OnRel R f ∧ OnRel R g :=
  ⟨fun h => ⟨rel_pair_left h,rel_pair_right h⟩,fun h a b e => Prod.ext (h.1 a b e) (h.2 a b e)⟩
theorem const_comp {A B C : Type} (h : B → C) {f : A → B} (hf : ConstantOn f) :
    ConstantOn (h ∘ f) := fun a b => congrArg h (hf a b)
theorem rel_comp {A B C : Type} {R : A → A → Prop} (h : B → C) {f : A → B}
    (hf : OnRel R f) : OnRel R (h ∘ f) := fun a b e => congrArg h (hf a b e)
theorem const_comp_reflect {A B C : Type} (h : B → C) (inj : ∀ {x y}, h x = h y → x = y)
    {f : A → B} (hf : ConstantOn (h ∘ f)) : ConstantOn f := fun a b => inj (hf a b)
theorem rel_comp_reflect {A B C : Type} {R : A → A → Prop} (h : B → C)
    (inj : ∀ {x y}, h x = h y → x = y) {f : A → B}
    (hf : OnRel R (h ∘ f)) : OnRel R f := fun a b e => inj (hf a b e)
theorem varies_comp_injective {A B C : Type} (h : B → C)
    (inj : ∀ {x y}, h x = h y → x = y) {f : A → B} (hf : Varies f) : Varies (h ∘ f) := by
  obtain ⟨a,b,ne⟩ := hf
  exact ⟨a,b,fun e => ne (inj e)⟩

def Both (b : Bool) : Bool × Bool := (b,b)
def Parity (p : Bool × Bool) : Bool := xor p.1 p.2
def Diagonal (p : Bool × Bool) : Prop := p.1 = p.2
def BothFlip (p : Bool × Bool) : Bool × Bool := (!p.1,!p.2)
def FirstFlip (p : Bool × Bool) : Bool × Bool := (!p.1,p.2)
def SecondFlip (p : Bool × Bool) : Bool × Bool := (p.1,!p.2)
def DiagRel (p q : Bool × Bool) : Prop := q = p ∨ q = BothFlip p
def FullRel (_ _ : Bool × Bool) : Prop := True

theorem both_varies : Varies Both := ⟨false,true,by decide⟩
theorem fst_varies : Varies (fun b : Bool => (Both b).1) := ⟨false,true,by decide⟩
theorem snd_varies : Varies (fun b : Bool => (Both b).2) := ⟨false,true,by decide⟩
theorem both_parity_const : ConstantOn (Parity ∘ Both) := by
  intro a b
  cases a <;> cases b <;> rfl
theorem parity_on_diagonal (p : Bool × Bool) (h : Diagonal p) : Parity p = false := by
  cases p with
  | mk x y =>
    cases x <;> cases y <;> simp_all [Diagonal,Parity]
theorem parity_not_injective : ¬ (∀ x y : Bool × Bool, Parity x = Parity y → x = y) := by
  intro h
  have e : (false,false) = (true,true) := h _ _ rfl
  have q := congrArg Prod.fst e
  cases q
theorem parity_both_flip (p : Bool × Bool) : Parity (BothFlip p) = Parity p := by
  cases p with
  | mk x y => cases x <;> cases y <;> rfl
theorem parity_first_flip (p : Bool × Bool) : Parity (FirstFlip p) = !Parity p := by
  cases p with
  | mk x y => cases x <;> cases y <;> rfl
theorem parity_second_flip (p : Bool × Bool) : Parity (SecondFlip p) = !Parity p := by
  cases p with
  | mk x y => cases x <;> cases y <;> rfl
theorem parity_diagonal_invariant : OnRel DiagRel Parity := by
  intro p q h
  rcases h with e | e
  · rw [e]
  · rw [e,parity_both_flip]
theorem first_diagonal_not_invariant : ¬ OnRel DiagRel (fun p => p.1) := by
  intro h
  have e : false = true := h (false,false) (true,true) (Or.inr rfl)
  cases e
theorem second_diagonal_not_invariant : ¬ OnRel DiagRel (fun p => p.2) := by
  intro h
  have e : false = true := h (false,false) (true,true) (Or.inr rfl)
  cases e
theorem parity_varies : Varies Parity := ⟨(false,false),(true,false),by decide⟩
theorem parity_not_full_invariant : ¬ OnRel FullRel Parity := by
  intro h
  have e : false = true := h (false,false) (true,false) True.intro
  cases e
theorem diagonal_not_full (p q : Bool × Bool) (_h : DiagRel p q) : FullRel p q := True.intro

def Flat (_ : Bool × Bool) : Bool := false
def SameDiagonal (f g : Bool × Bool → Bool) : Prop := ∀ b, f (Both b) = g (Both b)
def EffectFirst (f : Bool × Bool → Bool) : Prop := ∃ b, f (false,b) ≠ f (true,b)
def EffectSecond (f : Bool × Bool → Bool) : Prop := ∃ b, f (b,false) ≠ f (b,true)
def OffDiagAgreement (f g : Bool × Bool → Bool) : Prop :=
    f (false,true) = g (false,true) ∧ f (true,false) = g (true,false)

theorem flat_constant : ConstantOn Flat := fun _ _ => rfl
theorem same_diag_flat_parity : SameDiagonal Flat Parity := by
  intro b
  cases b <;> rfl
theorem flat_parity_distinct : Flat ≠ Parity := by
  intro e
  have q : false = true := congrFun e (false,true)
  cases q
theorem flat_no_effect_first : ¬ EffectFirst Flat := by
  rintro ⟨b,h⟩
  exact h rfl
theorem flat_no_effect_second : ¬ EffectSecond Flat := by
  rintro ⟨b,h⟩
  exact h rfl
theorem parity_effect_first : EffectFirst Parity := ⟨false,by decide⟩
theorem parity_effect_second : EffectSecond Parity := ⟨false,by decide⟩
theorem diagonal_classifier_no_effect : ¬ ∃ c : Bool → Bool → Bool,
    ∀ f : Bool × Bool → Bool, c (f (Both false)) (f (Both true)) = true ↔ EffectFirst f := by
  rintro ⟨c,h⟩
  have e := (h Parity).2 parity_effect_first
  exact flat_no_effect_first ((h Flat).1 e)
theorem full_four_points_identify {f g : Bool × Bool → Bool}
    (h : SameDiagonal f g) (k : OffDiagAgreement f g) : f = g := by
  funext p
  cases p with
  | mk x y =>
    cases x <;> cases y
    · exact h false
    · exact k.1
    · exact k.2
    · exact h true
theorem full_identity_preserves_effect {f g : Bool × Bool → Bool} (h : f = g) :
    EffectFirst f ↔ EffectFirst g := by rw [h]
theorem full_identity_preserves_second {f g : Bool × Bool → Bool} (h : f = g) :
    EffectSecond f ↔ EffectSecond g := by rw [h]

def IgnoredOffDiag (p : Bool × Bool) : Bool := p.1 && !p.2
theorem one_off_diagonal_insufficient :
    SameDiagonal Flat IgnoredOffDiag ∧ Flat (false,true) = IgnoredOffDiag (false,true) ∧
    Flat ≠ IgnoredOffDiag := by
  refine ⟨?_,rfl,?_⟩
  · intro b
    cases b <;> rfl
  · intro h
    have e : false = true := congrFun h (true,false)
    cases e

structure Recorded where
  output : Bool
  constructed : Bool
  deriving DecidableEq
def Model (b : Bool) : Recorded := ⟨Parity (Both b),true⟩
def Given (_ : Bool) : Recorded := ⟨false,false⟩
theorem model_constant_output : ConstantOn (fun b => (Model b).output) := by
  intro a b
  exact both_parity_const a b
theorem model_retains_construction (b : Bool) : (Model b).constructed = true := rfl
theorem given_not_constructed (b : Bool) : (Given b).constructed = false := rfl
theorem same_output_diff_provenance (b : Bool) :
    (Model b).output = (Given b).output ∧ Model b ≠ Given b := by
  constructor
  · cases b <;> rfl
  · intro h
    have e : true = false := congrArg Recorded.constructed h
    cases e
theorem output_classifier_provenance_no_go : ¬ ∃ c : Bool → Bool,
    ∀ r : Recorded, c r.output = r.constructed := by
  rintro ⟨c,h⟩
  have a := h (Model false)
  have b := h (Given false)
  have e : true = false := a.symm.trans b
  cases e

def Hidden (p : Bool × Bool) : Bool := p.2
def SameHidden (p q : Bool × Bool) : Prop := p.2 = q.2
theorem hidden_invariant : OnRel SameHidden Hidden := fun _ _ e => e
theorem hidden_effect_second : EffectSecond Hidden := ⟨false,by decide⟩
theorem hidden_no_effect_first : ¬ EffectFirst Hidden := by
  rintro ⟨b,h⟩
  exact h rfl
theorem hidden_varies : Varies Hidden := ⟨(false,false),(false,true),by decide⟩
theorem hidden_not_full_invariant : ¬ OnRel FullRel Hidden := by
  intro h
  have e : false = true := h (false,false) (false,true) True.intro
  cases e
theorem constant_summary_masks_change : Varies (fun b : Bool => b) ∧
    ConstantOn ((fun _ : Bool => false) ∘ (fun b : Bool => b)) :=
  ⟨⟨false,true,by decide⟩,fun _ _ => rfl⟩

end Madhyamaka.Ch25V13
#print axioms Madhyamaka.Ch25V13.const_no_varies
#print axioms Madhyamaka.Ch25V13.const_on_rel
#print axioms Madhyamaka.Ch25V13.restrict_rel
#print axioms Madhyamaka.Ch25V13.pair_const_left
#print axioms Madhyamaka.Ch25V13.pair_const_right
#print axioms Madhyamaka.Ch25V13.both_const_pair
#print axioms Madhyamaka.Ch25V13.pair_const_iff
#print axioms Madhyamaka.Ch25V13.pair_varies_left
#print axioms Madhyamaka.Ch25V13.pair_varies_right
#print axioms Madhyamaka.Ch25V13.rel_pair_left
#print axioms Madhyamaka.Ch25V13.rel_pair_right
#print axioms Madhyamaka.Ch25V13.rel_pair_iff
#print axioms Madhyamaka.Ch25V13.const_comp
#print axioms Madhyamaka.Ch25V13.rel_comp
#print axioms Madhyamaka.Ch25V13.const_comp_reflect
#print axioms Madhyamaka.Ch25V13.rel_comp_reflect
#print axioms Madhyamaka.Ch25V13.varies_comp_injective
#print axioms Madhyamaka.Ch25V13.both_varies
#print axioms Madhyamaka.Ch25V13.fst_varies
#print axioms Madhyamaka.Ch25V13.snd_varies
#print axioms Madhyamaka.Ch25V13.both_parity_const
#print axioms Madhyamaka.Ch25V13.parity_on_diagonal
#print axioms Madhyamaka.Ch25V13.parity_not_injective
#print axioms Madhyamaka.Ch25V13.parity_both_flip
#print axioms Madhyamaka.Ch25V13.parity_first_flip
#print axioms Madhyamaka.Ch25V13.parity_second_flip
#print axioms Madhyamaka.Ch25V13.parity_diagonal_invariant
#print axioms Madhyamaka.Ch25V13.first_diagonal_not_invariant
#print axioms Madhyamaka.Ch25V13.second_diagonal_not_invariant
#print axioms Madhyamaka.Ch25V13.parity_varies
#print axioms Madhyamaka.Ch25V13.parity_not_full_invariant
#print axioms Madhyamaka.Ch25V13.diagonal_not_full
#print axioms Madhyamaka.Ch25V13.flat_constant
#print axioms Madhyamaka.Ch25V13.same_diag_flat_parity
#print axioms Madhyamaka.Ch25V13.flat_parity_distinct
#print axioms Madhyamaka.Ch25V13.flat_no_effect_first
#print axioms Madhyamaka.Ch25V13.flat_no_effect_second
#print axioms Madhyamaka.Ch25V13.parity_effect_first
#print axioms Madhyamaka.Ch25V13.parity_effect_second
#print axioms Madhyamaka.Ch25V13.diagonal_classifier_no_effect
#print axioms Madhyamaka.Ch25V13.full_four_points_identify
#print axioms Madhyamaka.Ch25V13.full_identity_preserves_effect
#print axioms Madhyamaka.Ch25V13.full_identity_preserves_second
#print axioms Madhyamaka.Ch25V13.one_off_diagonal_insufficient
#print axioms Madhyamaka.Ch25V13.model_constant_output
#print axioms Madhyamaka.Ch25V13.model_retains_construction
#print axioms Madhyamaka.Ch25V13.given_not_constructed
#print axioms Madhyamaka.Ch25V13.same_output_diff_provenance
#print axioms Madhyamaka.Ch25V13.output_classifier_provenance_no_go
#print axioms Madhyamaka.Ch25V13.hidden_invariant
#print axioms Madhyamaka.Ch25V13.hidden_effect_second
#print axioms Madhyamaka.Ch25V13.hidden_no_effect_first
#print axioms Madhyamaka.Ch25V13.hidden_varies
#print axioms Madhyamaka.Ch25V13.hidden_not_full_invariant
#print axioms Madhyamaka.Ch25V13.constant_summary_masks_change
