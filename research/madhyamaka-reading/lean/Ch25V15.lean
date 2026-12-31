import Lean
namespace Madhyamaka.Ch25V15
#eval Lean.versionString

variable {W O V : Type}

/-- A target label, independent of an observation map. -/
def FiberStable (obs : W → O) (P : W → Prop) : Prop :=
  ∀ x y, obs x = obs y → (P x ↔ P y)
def Factors (obs : W → O) (P : W → Prop) : Prop :=
  ∃ C : O → Prop, ∀ x, C (obs x) ↔ P x

def WitnessLabel (obs : W → O) (P : W → Prop) (o : O) : Prop :=
  ∃ w, obs w = o ∧ P w
def Reachable (obs : W → O) (o : O) : Prop := ∃ w, obs w = o
theorem factors_stable {obs : W → O} {P : W → Prop}
    (h : Factors obs P) : FiberStable obs P := by
  obtain ⟨C,hC⟩ := h
  intro x y e
  rw [← hC x,← hC y,e]
theorem stable_witness_exact {obs : W → O} {P : W → Prop}
    (h : FiberStable obs P) (w : W) : WitnessLabel obs P (obs w) ↔ P w := by
  constructor
  · rintro ⟨v,e,hv⟩
    exact (h v w e).mp hv
  · intro hw; exact ⟨w,rfl,hw⟩
theorem stable_factors {obs : W → O} {P : W → Prop}
    (h : FiberStable obs P) : Factors obs P :=
  ⟨WitnessLabel obs P,stable_witness_exact h⟩
theorem factor_iff_stable {obs : W → O} {P : W → Prop} :
    Factors obs P ↔ FiberStable obs P := ⟨factors_stable,stable_factors⟩
theorem classifier_agrees_reachable {obs : W → O} {P : W → Prop} {C D : O → Prop}
    (hC : ∀ w, C (obs w) ↔ P w) (hD : ∀ w, D (obs w) ↔ P w)
    {o : O} (h : Reachable obs o) : C o ↔ D o := by
  obtain ⟨w,rfl⟩ := h
  exact (hC w).trans (hD w).symm
theorem witness_requires_reach {obs : W → O} {P : W → Prop} {o : O}
    (h : WitnessLabel obs P o) : Reachable obs o := by
  obtain ⟨w,e,_⟩ := h; exact ⟨w,e⟩
theorem no_reach_no_witness {obs : W → O} {P : W → Prop} {o : O}
    (h : ¬ Reachable obs o) : ¬ WitnessLabel obs P o := fun hw => h (witness_requires_reach hw)
theorem stable_on_injective {obs : W → O} {P : W → Prop}
    (h : ∀ x y, obs x = obs y → x = y) : FiberStable obs P := by
  intro x y e; rw [h x y e]
theorem alias_no_factor {obs : W → O} {P : W → Prop} {x y : W}
    (e : obs x = obs y) (px : P x) (py : ¬ P y) : ¬ Factors obs P :=
  fun h => py ((factors_stable h x y e).mp px)
theorem stable_neg {obs : W → O} {P : W → Prop} (h : FiberStable obs P) :
    FiberStable obs (fun w => ¬ P w) := by
  intro x y e; exact ⟨fun nx py => nx ((h x y e).mpr py),fun ny px => ny ((h x y e).mp px)⟩
theorem stable_and {obs : W → O} {P Q : W → Prop}
    (p : FiberStable obs P) (q : FiberStable obs Q) :
    FiberStable obs (fun w => P w ∧ Q w) := by
  intro x y e
  exact ⟨fun h => ⟨(p x y e).mp h.1,(q x y e).mp h.2⟩,
         fun h => ⟨(p x y e).mpr h.1,(q x y e).mpr h.2⟩⟩
theorem stable_neither {obs : W → O} {P Q : W → Prop}
    (p : FiberStable obs P) (q : FiberStable obs Q) :
    FiberStable obs (fun w => ¬ P w ∧ ¬ Q w) :=
  stable_and (stable_neg p) (stable_neg q)
theorem stable_refine {obs : W → O} {extra : W → V} {P : W → Prop}
    (h : FiberStable obs P) : FiberStable (fun x => (obs x,extra x)) P :=
  fun x y e => h x y (congrArg Prod.fst e)
theorem refinement_not_enough {obs : W → O} {extra : W → V} {P : W → Prop}
    {x y : W} (e : obs x = obs y) (f : extra x = extra y)
    (px : P x) (py : ¬ P y) : ¬ Factors (fun x => (obs x,extra x)) P :=
  alias_no_factor (show (obs x,extra x) = (obs y,extra y) from Prod.ext e f) px py

/-- Non-executable Boolean decoder: construction uses classical proposition
    decidability, not a discovered sensor or computational learning algorithm. -/
noncomputable def ClassicalDecoder (obs : W → O) (P : W → Prop) (o : O) : Bool := by
  classical
  exact if WitnessLabel obs P o then true else false
theorem decoder_true_iff (obs : W → O) (P : W → Prop) (o : O) :
    ClassicalDecoder obs P o = true ↔ WitnessLabel obs P o := by
  classical
  simp [ClassicalDecoder]
theorem stable_decoder_exact {obs : W → O} {P : W → Prop}
    (h : FiberStable obs P) (w : W) : ClassicalDecoder obs P (obs w) = true ↔ P w :=
  (decoder_true_iff obs P _).trans (stable_witness_exact h w)

abbrev World := Bool × Bool
def Neither (w : World) : Bool := !w.1 && !w.2
def NeitherP (w : World) : Prop := Neither w = true
def First (w : World) : Bool := w.1
def Second (w : World) : Bool := w.2
def Constant (_ : World) : Unit := ()
theorem neither00 : Neither (false,false) = true := rfl
theorem neither01 : Neither (false,true) = false := rfl
theorem neither10 : Neither (true,false) = false := rfl
theorem neither11 : Neither (true,true) = false := rfl
theorem neither_iff (w : World) : NeitherP w ↔ w.1 = false ∧ w.2 = false := by
  rcases w with ⟨p,q⟩
  cases p <;> cases q <;> simp [NeitherP,Neither]
theorem constant_neither_no_factor : ¬ Factors Constant NeitherP := by
  apply alias_no_factor (x := (false,false)) (y := (true,false)) rfl
  · exact neither00
  · intro h; cases h
theorem first_neither_no_factor : ¬ Factors First NeitherP := by
  apply alias_no_factor (x := (false,false)) (y := (false,true)) rfl
  · exact neither00
  · intro h; cases h
theorem second_neither_no_factor : ¬ Factors Second NeitherP := by
  apply alias_no_factor (x := (false,false)) (y := (true,false)) rfl
  · exact neither00
  · intro h; cases h
theorem both_neither_factor : Factors (fun w : World => (First w,Second w)) NeitherP := by
  exact ⟨NeitherP,fun ⟨_,_⟩ => Iff.rfl⟩
theorem redundant_observation_no_factor : ¬ Factors (fun w : World => (First w,First w)) NeitherP := by
  apply alias_no_factor (x := (false,false)) (y := (false,true)) rfl
  · exact neither00
  · intro h; cases h
theorem constant_observer_exists : Nonempty (World → Unit) := ⟨Constant⟩
theorem observer_not_separating : Nonempty (World → Unit) ∧ ¬ Factors Constant NeitherP :=
  ⟨constant_observer_exists,constant_neither_no_factor⟩
theorem classifier_neither_not_first : ∃ x y : World, Neither x = Neither y ∧ First x ≠ First y :=
  ⟨(false,true),(true,false),rfl,by decide⟩

/-- Missing input is not a negative value. Compatibility means that every
    actually observed value is correct; a missing value adds no constraint. -/
def Fits (o : Option Bool) (b : Bool) : Prop := o = none ∨ o = some b
def Compatible (o : Option Bool × Option Bool) (w : World) : Prop :=
  Fits o.1 w.1 ∧ Fits o.2 w.2
def DecideNeither (o : Option Bool × Option Bool) : Option Bool :=
  match o with
  | (some true, _) => some false
  | (_, some true) => some false
  | (some false, some false) => some true
  | _ => none
theorem fits_none (b : Bool) : Fits none b := Or.inl rfl
theorem fits_some_iff (b c : Bool) : Fits (some b) c ↔ b = c := by
  simp [Fits]
theorem no_data_compatible (w : World) : Compatible (none,none) w := ⟨fits_none _,fits_none _⟩
theorem fully_observed_compatible (w : World) : Compatible (some w.1,some w.2) w :=
  ⟨Or.inr rfl,Or.inr rfl⟩
theorem fully_observed_exact {w v : World} (h : Compatible (some w.1,some w.2) v) : w = v := by
  exact Prod.ext ((fits_some_iff _ _).mp h.1) ((fits_some_iff _ _).mp h.2)
theorem sound_decision (o : Option Bool × Option Bool) (w : World) (b : Bool)
    (h : Compatible o w) (d : DecideNeither o = some b) : Neither w = b := by
  rcases o with ⟨p,q⟩
  rcases w with ⟨x,y⟩
  rcases p with (_ | p) <;> rcases q with (_ | q)
  all_goals try cases p
  all_goals try cases q
  all_goals cases x <;> cases y <;> simp [Compatible,Fits,DecideNeither,Neither] at h d ⊢ <;> simp_all
theorem neither_missing : DecideNeither (none,none) = none := rfl
theorem neither_left_false_unknown : DecideNeither (some false,none) = none := rfl
theorem neither_right_false_unknown : DecideNeither (none,some false) = none := rfl
theorem neither_left_true_reject : DecideNeither (some true,none) = some false := rfl
theorem neither_right_true_reject : DecideNeither (none,some true) = some false := rfl
theorem neither_both_false_certified : DecideNeither (some false,some false) = some true := rfl
theorem full_decision (w : World) : DecideNeither (some w.1,some w.2) = some (Neither w) := by
  rcases w with ⟨p,q⟩; cases p <;> cases q <;> rfl
theorem unknown_ambiguous (o : Option Bool × Option Bool)
    (h : DecideNeither o = none) :
    ∃ x y : World, Compatible o x ∧ Compatible o y ∧ Neither x = true ∧ Neither y = false := by
  rcases o with ⟨p,q⟩
  cases p with
  | none =>
    cases q with
    | none => exact ⟨(false,false),(true,false),no_data_compatible _,no_data_compatible _,rfl,rfl⟩
    | some q =>
      cases q
      · exact ⟨(false,false),(true,false),⟨Or.inl rfl,Or.inr rfl⟩,⟨Or.inl rfl,Or.inr rfl⟩,rfl,rfl⟩
      · cases h
  | some p =>
    cases p
    · cases q
      · exact ⟨(false,false),(false,true),⟨Or.inr rfl,Or.inl rfl⟩,⟨Or.inr rfl,Or.inl rfl⟩,rfl,rfl⟩
      · rename_i q; cases q <;> cases h
    · cases h
theorem unknown_no_uniform_value (o : Option Bool × Option Bool)
    (h : DecideNeither o = none) :
    ¬ ∃ b, ∀ w, Compatible o w → Neither w = b := by
  rintro ⟨b,uniform⟩
  obtain ⟨x,y,hx,hy,xt,yf⟩ := unknown_ambiguous o h
  have e : true = false := xt.symm.trans ((uniform x hx).trans ((uniform y hy).symm.trans yf))
  cases e
theorem sound_uniform_complete (o : Option Bool × Option Bool) (b : Bool)
    (h : ∀ w, Compatible o w → Neither w = b) : DecideNeither o = some b := by
  cases e : DecideNeither o with
  | none => exact False.elim (unknown_no_uniform_value o e ⟨b,h⟩)
  | some c =>
    let w : World := (o.1.getD false,o.2.getD false)
    have hw : Compatible o w := by
      rcases o with ⟨p,q⟩
      cases p <;> cases q <;> simp [Compatible,Fits,w]
    exact congrArg some ((sound_decision o w c hw e).symm.trans (h w hw))
theorem missing_not_positive : ∃ w, Compatible (none,none) w ∧ Neither w = false :=
  ⟨(true,false),no_data_compatible _,rfl⟩
theorem missing_not_negative : ∃ w, Compatible (none,none) w ∧ Neither w = true :=
  ⟨(false,false),no_data_compatible _,rfl⟩

/-- A label issued without its observer evidence is not a certified result. -/
structure Record where
  evidence : Option Bool × Option Bool
  label : Option Bool
def Certified (r : Record) : Prop :=
  ∃ b, r.label = some b ∧ DecideNeither r.evidence = some b
def SoundRecord : Record := ⟨(some false,some false),some true⟩
def BareRecord : Record := ⟨(none,none),some true⟩
theorem sound_record_certified : Certified SoundRecord := ⟨true,rfl,rfl⟩
theorem bare_not_certified : ¬ Certified BareRecord := by
  rintro ⟨b,_,e⟩; cases e
theorem record_label_alias : SoundRecord.label = BareRecord.label := rfl
theorem label_only_no_certifier : ¬ ∃ f : Option Bool → Prop, ∀ r, f r.label ↔ Certified r := by
  rintro ⟨f,h⟩
  exact bare_not_certified ((h BareRecord).mp ((h SoundRecord).mpr sound_record_certified))
theorem certified_implies_result {r : Record} {w : World}
    (h : Certified r) (hw : Compatible r.evidence w) : r.label = some (Neither w) := by
  obtain ⟨b,l,d⟩ := h
  exact l.trans (congrArg some (sound_decision r.evidence w b hw d).symm)

/-- The exact residual-separation condition for an added observation. -/
theorem refinement_factor_iff {obs : W → O} {extra : W → V} {P : W → Prop} :
    Factors (fun x => (obs x,extra x)) P ↔
      ∀ x y, obs x = obs y → extra x = extra y → (P x ↔ P y) := by
  rw [factor_iff_stable]
  constructor
  · intro h x y e f
    exact h x y (Prod.ext e f)
  · intro h x y e
    exact h x y (congrArg Prod.fst e) (congrArg Prod.snd e)
theorem separates_residual {obs : W → O} {extra : W → V} {P : W → Prop}
    (h : ∀ x y, obs x = obs y → P x → ¬ P y → extra x ≠ extra y) :
    Factors (fun x => (obs x,extra x)) P := by
  apply refinement_factor_iff.mpr
  intro x y e f
  constructor
  · intro px
    exact Classical.byContradiction (fun ny => h x y e px ny f)
  · intro py
    exact Classical.byContradiction (fun nx => h y x e.symm py nx f.symm)
theorem factor_requires_residual_separation {obs : W → O} {extra : W → V} {P : W → Prop}
    (h : Factors (fun x => (obs x,extra x)) P)
    {x y : W} (e : obs x = obs y) (px : P x) (py : ¬ P y) : extra x ≠ extra y :=
  fun f => py ((refinement_factor_iff.mp h x y e f).mp px)
def OnlyFalse (_ : Unit) : Bool := false
def TrueAtTrue (b : Bool) : Prop := b = true
theorem unreachable_true : ¬ Reachable OnlyFalse true := by
  rintro ⟨w,e⟩; cases e
theorem unreachable_label_unconstrained :
    ∃ C D : Bool → Prop, (∀ w : Unit, C (OnlyFalse w) ↔ False) ∧
      (∀ w : Unit, D (OnlyFalse w) ↔ False) ∧ C true ∧ ¬ D true := by
  refine ⟨TrueAtTrue,fun _ => False,?_,?_,rfl,?notd⟩
  · intro w; simp [TrueAtTrue,OnlyFalse]
  · intro w; rfl
  case notd => exact id

end Madhyamaka.Ch25V15

#print axioms Madhyamaka.Ch25V15.factors_stable
#print axioms Madhyamaka.Ch25V15.stable_witness_exact
#print axioms Madhyamaka.Ch25V15.stable_factors
#print axioms Madhyamaka.Ch25V15.factor_iff_stable
#print axioms Madhyamaka.Ch25V15.classifier_agrees_reachable
#print axioms Madhyamaka.Ch25V15.witness_requires_reach
#print axioms Madhyamaka.Ch25V15.no_reach_no_witness
#print axioms Madhyamaka.Ch25V15.stable_on_injective
#print axioms Madhyamaka.Ch25V15.alias_no_factor
#print axioms Madhyamaka.Ch25V15.stable_neg
#print axioms Madhyamaka.Ch25V15.stable_and
#print axioms Madhyamaka.Ch25V15.stable_neither
#print axioms Madhyamaka.Ch25V15.stable_refine
#print axioms Madhyamaka.Ch25V15.refinement_not_enough
#print axioms Madhyamaka.Ch25V15.decoder_true_iff
#print axioms Madhyamaka.Ch25V15.stable_decoder_exact
#print axioms Madhyamaka.Ch25V15.neither00
#print axioms Madhyamaka.Ch25V15.neither01
#print axioms Madhyamaka.Ch25V15.neither10
#print axioms Madhyamaka.Ch25V15.neither11
#print axioms Madhyamaka.Ch25V15.neither_iff
#print axioms Madhyamaka.Ch25V15.constant_neither_no_factor
#print axioms Madhyamaka.Ch25V15.first_neither_no_factor
#print axioms Madhyamaka.Ch25V15.second_neither_no_factor
#print axioms Madhyamaka.Ch25V15.both_neither_factor
#print axioms Madhyamaka.Ch25V15.redundant_observation_no_factor
#print axioms Madhyamaka.Ch25V15.constant_observer_exists
#print axioms Madhyamaka.Ch25V15.observer_not_separating
#print axioms Madhyamaka.Ch25V15.classifier_neither_not_first
#print axioms Madhyamaka.Ch25V15.fits_none
#print axioms Madhyamaka.Ch25V15.fits_some_iff
#print axioms Madhyamaka.Ch25V15.no_data_compatible
#print axioms Madhyamaka.Ch25V15.fully_observed_compatible
#print axioms Madhyamaka.Ch25V15.fully_observed_exact
#print axioms Madhyamaka.Ch25V15.sound_decision
#print axioms Madhyamaka.Ch25V15.neither_missing
#print axioms Madhyamaka.Ch25V15.neither_left_false_unknown
#print axioms Madhyamaka.Ch25V15.neither_right_false_unknown
#print axioms Madhyamaka.Ch25V15.neither_left_true_reject
#print axioms Madhyamaka.Ch25V15.neither_right_true_reject
#print axioms Madhyamaka.Ch25V15.neither_both_false_certified
#print axioms Madhyamaka.Ch25V15.full_decision
#print axioms Madhyamaka.Ch25V15.unknown_ambiguous
#print axioms Madhyamaka.Ch25V15.unknown_no_uniform_value
#print axioms Madhyamaka.Ch25V15.sound_uniform_complete
#print axioms Madhyamaka.Ch25V15.missing_not_positive
#print axioms Madhyamaka.Ch25V15.missing_not_negative
#print axioms Madhyamaka.Ch25V15.sound_record_certified
#print axioms Madhyamaka.Ch25V15.bare_not_certified
#print axioms Madhyamaka.Ch25V15.record_label_alias
#print axioms Madhyamaka.Ch25V15.label_only_no_certifier
#print axioms Madhyamaka.Ch25V15.certified_implies_result
#print axioms Madhyamaka.Ch25V15.refinement_factor_iff
#print axioms Madhyamaka.Ch25V15.separates_residual
#print axioms Madhyamaka.Ch25V15.factor_requires_residual_separation
#print axioms Madhyamaka.Ch25V15.unreachable_true
#print axioms Madhyamaka.Ch25V15.unreachable_label_unconstrained
