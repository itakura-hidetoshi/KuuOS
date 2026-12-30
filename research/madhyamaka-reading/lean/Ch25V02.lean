import Lean
/- MMK 25.2 — scoped invariance, independent factorization and countermodels.
   No formalization of nirvāṇa or svabhāva as a metaphysical object. -/
namespace Madhyamaka.Ch25V02
#eval Lean.versionString
def Invariant (p : S → B) (R : S → S → Prop) : Prop :=
  ∀ x y, R x y → p x = p y
def Constant (p : S → B) : Prop := ∀ x y, p x = p y
def Separates (l : S → I) (p : S → B) : Prop :=
  ∀ x y, l x = l y → p x = p y
def Factors (l : S → I) (p : S → B) : Prop :=
  ∃ q : I → B, ∀ x, p x = q (l x)
theorem constant_invariant (h : Constant p) : Invariant p R := fun x y _ => h x y
theorem factors_separate (h : Factors l p) : Separates l p := by
  obtain ⟨q,k⟩ := h
  intro x y e
  rw [k x,k y,e]
theorem separates_bool_factors {S I : Type} (l : S → I) (p : S → Bool)
    (h : Separates l p) : Factors l p := by
  classical
  let q : I → Bool := fun i => if ∃ x, l x = i ∧ p x = true then true else false
  refine ⟨q,?_⟩
  intro x
  cases e : p x
  · have n : ¬ ∃ y, l y = l x ∧ p y = true := by
      rintro ⟨y,k,j⟩
      have z := h y x k
      rw [j,e] at z
      contradiction
    simp [q,n]
  · have w : ∃ y, l y = l x ∧ p y = true := ⟨x,rfl,e⟩
    simp [q,w]
theorem factor_iff {S I : Type} (l : S → I) (p : S → Bool) :
    Factors l p ↔ Separates l p := ⟨factors_separate,separates_bool_factors l p⟩
theorem label_fixes_property (hl : Invariant l R) (hs : Separates l p) : Invariant p R :=
  fun x y r => hs x y (hl x y r)
theorem factor_invariant (hl : Invariant l R) (hf : Factors l p) : Invariant p R :=
  label_fixes_property hl (factors_separate hf)
theorem invariant_restrict (h : Invariant p T) (r : ∀ x y, R x y → T x y) : Invariant p R :=
  fun x y e => h x y (r x y e)
theorem invariant_union (h : Invariant p R) (k : Invariant p T) :
    Invariant p (fun x y => R x y ∨ T x y) := by
  intro x y e
  rcases e with e | e
  · exact h x y e
  · exact k x y e
theorem invariant_union_left {S B : Type} {p : S → B} {R T : S → S → Prop} (h : Invariant p (fun x y => R x y ∨ T x y)) : Invariant p R :=
  fun x y e => h x y (Or.inl e)
theorem invariant_union_right {S B : Type} {p : S → B} {R T : S → S → Prop} (h : Invariant p (fun x y => R x y ∨ T x y)) : Invariant p T :=
  fun x y e => h x y (Or.inr e)
inductive Reach (R : S → S → Prop) : S → S → Prop where
  | refl (x) : Reach R x x
  | tail : Reach R x y → R y z → Reach R x z
theorem reach_edge (e : R x y) : Reach R x y := .tail (.refl x) e
theorem reach_trans (h : Reach R x y) (k : Reach R y z) : Reach R x z := by
  induction k with
  | refl => exact h
  | tail _ e ih => exact .tail ih e
theorem invariant_reach (h : Invariant p R) (r : Reach R x y) : p x = p y := by
  induction r with
  | refl => rfl
  | tail _ e ih => exact ih.trans (h _ _ e)
theorem invariant_iff_reach : Invariant p R ↔ (∀ x y, Reach R x y → p x = p y) :=
  ⟨fun h _ _ r => invariant_reach h r,fun h x y e => h x y (reach_edge e)⟩
def Sym (R : S → S → Prop) (x y : S) : Prop := R x y ∨ R y x
theorem invariant_sym (h : Invariant p R) : Invariant p (Sym R) := by
  intro x y e
  rcases e with e | e
  · exact h x y e
  · exact (h y x e).symm
theorem invariant_component (h : Invariant p R) (r : Reach (Sym R) x y) : p x = p y :=
  invariant_reach (invariant_sym h) r
theorem component_invariance_iff :
    Invariant p R ↔ ∀ x y, Reach (Sym R) x y → p x = p y :=
  ⟨fun h _ _ r => invariant_component h r,fun h x y e => h x y (reach_edge (Or.inl e))⟩
theorem invariant_connected_constant (h : Invariant p R)
    (c : ∀ x y, Reach (Sym R) x y) : Constant p :=
  fun x y => invariant_component h (c x y)
theorem edge_difference_not_invariant (e : R x y) (d : p x ≠ p y) : ¬ Invariant p R :=
  fun h => d (h x y e)
theorem reachable_difference_not_invariant (r : Reach R x y) (d : p x ≠ p y) :
    ¬ Invariant p R := fun h => d (invariant_reach h r)
theorem difference_blocks_component (h : Invariant p R) (d : p x ≠ p y) :
    ¬ Reach (Sym R) x y := fun r => d (invariant_component h r)
theorem difference_blocks_both_directions (h : Invariant p R) (d : p x ≠ p y) :
    ¬ Reach R x y ∧ ¬ Reach R y x :=
  ⟨fun r => d (invariant_reach h r),fun r => d (invariant_reach h r).symm⟩
def Sound (p : S → Bool) (o : S → Option Bool) : Prop :=
  ∀ x b, o x = some b → p x = b
theorem sound_difference (h : Sound p o) (a : o x = some true) (b : o y = some false) :
    p x ≠ p y := by
  intro e
  have t := h x true a
  have f := h y false b
  rw [t,f] at e
  contradiction
theorem observed_change_refutes_invariance (h : Sound p o) (a : o x = some true)
    (b : o y = some false) (e : R x y) : ¬ Invariant p R :=
  edge_difference_not_invariant e (sound_difference h a b)
theorem observed_change_refutes_factor (h : Sound p o) (a : o x = some true)
    (b : o y = some false) (e : l x = l y) : ¬ Factors l p :=
  fun k => sound_difference h a b (factors_separate k x y e)
theorem observed_change_refutes_three (a : o x = some true) (b : o y = some false) (e : R x y) :
    ¬ (Sound p o ∧ Invariant l R ∧ Factors l p) := by
  rintro ⟨hs,hl,hf⟩
  exact observed_change_refutes_invariance hs a b e (factor_invariant hl hf)
theorem observed_change_alternatives (a : o x = some true) (b : o y = some false) (e : R x y) :
    ¬ Sound p o ∨ ¬ Invariant l R ∨ ¬ Factors l p := by
  classical
  by_cases hs : Sound p o
  · by_cases hl : Invariant l R
    · exact Or.inr (Or.inr (fun hf => observed_change_refutes_three a b e ⟨hs,hl,hf⟩))
    · exact Or.inr (Or.inl hl)
  · exact Or.inl hs
def idSignal (b : Bool) : Bool := b
def label (_ : Bool) : Unit := ()
def oldEdge (x y : Bool) : Prop := x = y
def newEdge (_ _ : Bool) : Prop := True
def onlyDrop (x y : Bool) : Prop := x = true ∧ y = false
theorem old_invariant : Invariant idSignal oldEdge := fun _ _ h => h
theorem label_invariant : Invariant label newEdge := fun _ _ _ => rfl
theorem signal_not_constant : ¬ Constant idSignal := by
  intro h
  exact Bool.noConfusion (h true false)
theorem label_not_separating : ¬ Separates label idSignal := by
  intro h
  exact Bool.noConfusion (h true false rfl)
theorem label_no_factor : ¬ Factors label idSignal := fun h => label_not_separating (factors_separate h)
theorem signal_not_new_invariant : ¬ Invariant idSignal newEdge :=
  edge_difference_not_invariant (x:=true) (y:=false) (p:=idSignal) trivial (fun h => Bool.noConfusion h)
theorem old_included : ∀ x y, oldEdge x y → newEdge x y := fun _ _ _ => trivial
theorem expansion_refutes_old_invariance : Invariant idSignal oldEdge ∧ ¬ Invariant idSignal newEdge :=
  ⟨old_invariant,signal_not_new_invariant⟩
theorem constant_label_not_enough : Invariant label newEdge ∧ ¬ Invariant idSignal newEdge :=
  ⟨label_invariant,signal_not_new_invariant⟩
theorem drop_no_reverse : ¬ Reach onlyDrop false true := by
  intro r
  have h : ∀ y, Reach onlyDrop false y → y = false := by
    intro y k
    induction k with
    | refl => rfl
    | tail _ e ih =>
      have z := e.1
      rw [ih] at z
      contradiction
  exact Bool.noConfusion (h true r)
theorem drop_connected : Reach (Sym onlyDrop) false true := reach_edge (Or.inr ⟨rfl,rfl⟩)
theorem component_not_operational_reverse :
    Reach (Sym onlyDrop) false true ∧ ¬ Reach onlyDrop false true := ⟨drop_connected,drop_no_reverse⟩
def blind (_ : Bool) : Option Bool := none
def zeroSignal (_ : Bool) : Bool := false
theorem blind_sound_signal : Sound idSignal blind := by intro _ _ h; contradiction
theorem blind_sound_zero : Sound zeroSignal blind := by intro _ _ h; contradiction
theorem zero_invariant : Invariant zeroSignal newEdge := fun _ _ _ => rfl
theorem same_observation_different_invariance :
    Sound idSignal blind ∧ Sound zeroSignal blind ∧
      ¬ Invariant idSignal newEdge ∧ Invariant zeroSignal newEdge :=
  ⟨blind_sound_signal,blind_sound_zero,signal_not_new_invariant,zero_invariant⟩
def Verdict (p : Bool → Bool) : Prop := Invariant p newEdge
theorem blind_no_decider : ¬ ∃ classify : (Bool → Option Bool) → Bool,
    ∀ p : Bool → Bool, Sound p blind → (classify blind = true ↔ Verdict p) := by
  rintro ⟨f,k⟩
  exact signal_not_new_invariant ((k idSignal blind_sound_signal).mp
    ((k zeroSignal blind_sound_zero).mpr zero_invariant))
def readout (b : Bool) : Option Bool := some b
theorem readout_sound : Sound idSignal readout := by
  intro x b h
  exact Option.some.inj h
theorem precise_observation_refutes : ¬ Invariant idSignal newEdge :=
  observed_change_refutes_invariance readout_sound rfl rfl trivial
theorem local_no_global_constant : Invariant idSignal oldEdge ∧ ¬ Constant idSignal :=
  ⟨old_invariant,signal_not_constant⟩
theorem identity_factors : Factors idSignal idSignal := ⟨id,fun _ => rfl⟩
theorem constant_factors : Factors label zeroSignal := ⟨fun _ => false,fun _ => rfl⟩
theorem readout_unsound_zero : ¬ Sound zeroSignal readout := by
  intro h
  exact Bool.noConfusion (h true true rfl)
theorem first_alternative_only :
    ¬ Sound zeroSignal readout ∧ Invariant label newEdge ∧ Factors label zeroSignal :=
  ⟨readout_unsound_zero,label_invariant,constant_factors⟩
theorem second_alternative_only :
    Sound idSignal readout ∧ ¬ Invariant idSignal newEdge ∧ Factors idSignal idSignal :=
  ⟨readout_sound,signal_not_new_invariant,identity_factors⟩
theorem third_alternative_only :
    Sound idSignal readout ∧ Invariant label newEdge ∧ ¬ Factors label idSignal :=
  ⟨readout_sound,label_invariant,label_no_factor⟩
theorem comparison_required :
    Sound idSignal readout ∧ Invariant idSignal oldEdge ∧ Factors idSignal idSignal ∧
      ¬ oldEdge true false := by
  exact ⟨readout_sound,old_invariant,identity_factors,fun h => Bool.noConfusion h⟩
#print axioms constant_invariant
#print axioms factors_separate
#print axioms separates_bool_factors
#print axioms factor_iff
#print axioms label_fixes_property
#print axioms factor_invariant
#print axioms invariant_restrict
#print axioms invariant_union
#print axioms invariant_union_left
#print axioms invariant_union_right
#print axioms reach_edge
#print axioms reach_trans
#print axioms invariant_reach
#print axioms invariant_iff_reach
#print axioms invariant_sym
#print axioms invariant_component
#print axioms component_invariance_iff
#print axioms invariant_connected_constant
#print axioms edge_difference_not_invariant
#print axioms reachable_difference_not_invariant
#print axioms difference_blocks_component
#print axioms difference_blocks_both_directions
#print axioms sound_difference
#print axioms observed_change_refutes_invariance
#print axioms observed_change_refutes_factor
#print axioms observed_change_refutes_three
#print axioms observed_change_alternatives
#print axioms old_invariant
#print axioms label_invariant
#print axioms signal_not_constant
#print axioms label_not_separating
#print axioms label_no_factor
#print axioms signal_not_new_invariant
#print axioms old_included
#print axioms expansion_refutes_old_invariance
#print axioms constant_label_not_enough
#print axioms drop_no_reverse
#print axioms drop_connected
#print axioms component_not_operational_reverse
#print axioms blind_sound_signal
#print axioms blind_sound_zero
#print axioms zero_invariant
#print axioms same_observation_different_invariance
#print axioms blind_no_decider
#print axioms readout_sound
#print axioms precise_observation_refutes
#print axioms local_no_global_constant
#print axioms identity_factors
#print axioms constant_factors
#print axioms readout_unsound_zero
#print axioms first_alternative_only
#print axioms second_alternative_only
#print axioms third_alternative_only
#print axioms comparison_required
end Madhyamaka.Ch25V02
