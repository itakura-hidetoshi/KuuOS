import KUOS.Architecture.QiC60KanV7_261

/-! Radial collars, chart descent, relative restriction and lifted products.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7262
open KUOS.Architecture.QiC60KanV7261
open KUOS.Architecture.QiC60KanV7260
open KUOS.Architecture.QiC60KanV7259
open KUOS.Architecture.QiC60KanV7258
open KUOS.Architecture.QiC60KanV7257
open KUOS.Architecture.QiC60KanV7256
open KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7247
open KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7227
open CategoryTheory
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

open KUOS.Architecture.QiC60KanV7243 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7238 KUOS.Architecture.QiC60KanV7230
local notation "U" => target231
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
variable {n : ℕ}


variable {m p q : ℕ} {k : ℤ}

open unitInterval
section Radial
def low262 (x : D n) : ℝ := Finset.univ.inf' Finset.univ_nonempty x.val
def mass262 (x : D n) : ℝ := ∑ i, (x.val i - low262 x)
abbrev Collar262 (m : ℕ) := {x : D m // 0 < mass262 x}

theorem selectedV7262Low (x : D n) (i : Fin (n+1)) : low262 x ≤ x.val i :=
  Finset.inf'_le _ (Finset.mem_univ i)

theorem selectedV7262Min (x : D n) : ∃ i, low262 x = x.val i := by
  obtain ⟨i,_,e⟩ := Finset.exists_mem_eq_inf' Finset.univ Finset.univ_nonempty x.val
  exact ⟨i,e⟩

theorem selectedV7262Positive (x : D n) :
    0 < mass262 x ↔ ∃ i, low262 x < x.val i := by
  constructor
  · intro h
    by_contra! a
    exact (not_le.mpr h) (Finset.sum_nonpos fun i _ => sub_nonpos.mpr (a i))
  rintro ⟨i,h⟩
  exact Finset.sum_pos' (fun j _ => sub_nonneg.mpr (selectedV7262Low x j))
    ⟨i,Finset.mem_univ i,sub_pos.mpr h⟩

theorem selectedV7262LowCont (m : ℕ) : Continuous (low262 (n := m)) := by
  unfold low262
  exact continuous_finset_inf' _ fun i _ => (continuous_apply i).comp continuous_subtype_val

theorem selectedV7262MassCont (m : ℕ) : Continuous (mass262 (n := m)) := by
  unfold mass262
  exact continuous_finset_sum _ fun i _ =>
    ((continuous_apply i).comp continuous_subtype_val).sub (selectedV7262LowCont m)

theorem selectedV7262Open (m : ℕ) : IsOpen {x : D m | 0 < mass262 x} :=
  isOpen_lt continuous_const (selectedV7262MassCont m)

def radial262 (x : Collar262 n) : D n :=
  ⟨fun i => (x.val.val i - low262 x.val) / mass262 x.val,by
    constructor
    · exact fun i => div_nonneg (sub_nonneg.mpr (selectedV7262Low _ i)) x.property.le
    rw [← Finset.sum_div]
    exact div_self x.property.ne'⟩

theorem selectedV7262Radial (m : ℕ) : Continuous (radial262 (n := m)) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  exact (((continuous_apply i).comp continuous_subtype_val).sub
    (selectedV7262LowCont m) |>.comp continuous_subtype_val).div
      ((selectedV7262MassCont m).comp continuous_subtype_val) (fun x => x.property.ne')

theorem selectedV7262Hit (x : Collar262 n) : ∃ i, (radial262 x).val i = 0 := by
  obtain ⟨i,e⟩ := selectedV7262Min x.val
  exact ⟨i,by simp [radial262,e]⟩

theorem selectedV7262Boundary (x : D n) (h : ∃ i, x.val i = 0) :
    low262 x = 0 ∧ mass262 x = 1 := by
  obtain ⟨i,a⟩ := h
  obtain ⟨j,b⟩ := selectedV7262Min x
  have e := le_antisymm ((selectedV7262Low x i).trans_eq a) ((x.property.1 j).trans_eq b.symm)
  exact ⟨e,by simp only [mass262,e,sub_zero,x.property.2]⟩

def deform262 (z : Collar262 n × I) := mix252 z.2 z.1.val (radial262 z.1)

theorem selectedV7262Deform (m : ℕ) : Continuous (deform262 (n := m)) := by
  have d := (selectedV7262Radial m).comp (continuous_fst (Y := I))
  unfold deform262 mix252
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  exact ((continuous_const.sub (continuous_subtype_val.comp continuous_snd)).mul
    ((continuous_apply i).comp (continuous_subtype_val.comp
      (continuous_subtype_val.comp continuous_fst)))).add
    ((continuous_subtype_val.comp continuous_snd).mul
      ((continuous_apply i).comp (continuous_subtype_val.comp d)))

theorem selectedV7262Fixed (x : Collar262 n) (h : ∃ i, x.val.val i = 0) (t : I) :
    deform262 (x,t) = x.val := by
  obtain ⟨a,b⟩ := selectedV7262Boundary _ h
  have e : radial262 x = x.val := by
    apply Subtype.ext
    funext i
    simp [radial262,a,b]
  exact (congrArg (mix252 t x.val) e).trans (selectedV7252Fixed t x.val)

theorem selectedV7262Ends (x : Collar262 n) :
    deform262 (x,0) = x.val ∧ ∃ i, (deform262 (x,1)).val i = 0 := by
  refine ⟨selectedV7252Start _ _,?_⟩
  change ∃ i, (mix252 1 x.val (radial262 x)).val i = 0
  rw [selectedV7252End]
  exact selectedV7262Hit x

theorem selectedV7262Preserve (x : Collar262 n) (t : I) :
    0 < mass262 (deform262 (x,t)) := by
  obtain ⟨i,h⟩ := (selectedV7262Positive x.val).mp x.property
  obtain ⟨j,e⟩ := selectedV7262Min x.val
  apply (selectedV7262Positive _).mpr
  refine ⟨i,lt_of_le_of_lt (selectedV7262Low _ j) ?_⟩
  have a := div_pos (sub_pos.mpr h) x.property
  change (1-t.val)*x.val.val j + t.val*((x.val.val j-low262 x.val)/mass262 x.val) <
    (1-t.val)*x.val.val i + t.val*((x.val.val i-low262 x.val)/mass262 x.val)
  rw [← e,sub_self,zero_div,mul_zero,add_zero]
  rcases t.property.1.eq_or_lt with u|u
  · rw [← u]; simpa using h
  exact lt_add_of_le_of_pos (mul_le_mul_of_nonneg_left h.le
    (sub_nonneg.mpr t.property.2)) (mul_pos u a)
end Radial

section Descent
variable {S : Set Real252}
abbrev Patch262 (S : Set Real252) (m : ℕ) (b : Labels252) :=
  {x : D m // chart252 m b x ∈ S}
def at262 {b : Labels252} (x : Patch262 S m b) : S :=
  ⟨chart252 m b x.val,x.property⟩

theorem selectedV7262Cover (z : S) : ∃ m b (x : Patch262 S m b), at262 x = z := by
  obtain ⟨m,b,t,e⟩ := selectedV7252Coverage z.val
  exact ⟨m,b,⟨t,e.symm ▸ z.property⟩,Subtype.ext e⟩

theorem selectedV7262Glue (o : IsOpen S)
    (L : ∀ m b, C(Patch262 S m b,C(I,S)))
    (compat : ∀ m b x n c y, at262 x = at262 y → L m b x = L n c y)
    (ends : ∀ m b x, L m b x 0 = at262 x ∧ (L m b x 1).val ∈ layer252 p)
    (fix : ∀ m b x, (at262 x).val ∈ layer252 p → ∀ t, L m b x t = at262 x) :
    ∃ H : C(S × I,S), (∀ z : S, H (z,0) = z ∧ (H (z,1)).val ∈ layer252 p) ∧
      ∀ z : S, z.val ∈ layer252 p → ∀ t, H (z,t) = z := by
  choose j c u e using fun z : S => selectedV7262Cover z
  let F (z : S) := L (j z) (c z) (u z)
  have agree (m b) (x : Patch262 S m b) : F (at262 x) = L m b x :=
    compat _ _ _ _ _ _ (e _)
  have d : Continuous F := by
    apply continuous_def.mpr
    intro T ht
    have a : IsOpen (Subtype.val '' (F ⁻¹' T) : Set Real252) := by
      intro m b
      have v := (o.preimage (selectedV7252Continuous m b)).isOpenMap_subtype_val _
        (ht.preimage (L m b).continuous)
      convert v using 1
      ext x
      change (∃ z : S, F z ∈ T ∧ z.val = chart252 m b x) ↔
        ∃ y : Patch262 S m b, L m b y ∈ T ∧ y.val = x
      constructor
      · rintro ⟨z,h,r⟩
        let y : Patch262 S m b := ⟨x,r ▸ z.property⟩
        have w : z = at262 y := Subtype.ext r
        rw [w,agree] at h
        exact ⟨y,h,rfl⟩
      rintro ⟨y,h,rfl⟩
      exact ⟨at262 y,by rwa [agree],rfl⟩
    simpa only [Set.preimage_image_eq _ Subtype.val_injective] using
      a.preimage (continuous_subtype_val : Continuous (Subtype.val : S → Real252))
  refine ⟨(⟨F,d⟩ : C(S,C(I,S))).uncurry,fun z =>
    ⟨(ends _ _ (u z)).1.trans (e z),(ends _ _ (u z)).2⟩,?_⟩
  intro z h t
  exact (fix _ _ (u z) (by rw [e]; exact h) t).trans (e z)
end Descent

section Relative
abbrev Full262 := ∀ m : ℕ, Sim231 U m → C(D m,Real252) → ℤ
def rel262 (i : ℤ) (A : Full262) : Prop :=
  ∀ m s g (p : ℕ), (p : ℤ) < i → Set.range g ⊆ layer252 p → A m s g = 0
def cell262 (m : ℕ) (b : Labels252) : C(D m,Real252) :=
  ⟨chart252 m b,selectedV7252Continuous m b⟩
def cut262 (A : Full262) : Values251 := fun m s b => A m s (cell262 m b)

theorem selectedV7262Restrict {i : ℤ} {A : Full262} (h : rel262 i A)
    {F : sections251 k} (a : cut262 A = F.val) : F ∈ (tower252 k).level i := by
  intro m s b p e t
  rw [← a]
  exact h m s (cell262 m b) p e t

theorem selectedV7262Pre (g : C(D n,Real252)) (r : C(D m,D n))
    (e : Set.range g ⊆ layer252 p) : Set.range (g.comp r) ⊆ layer252 p := by
  rintro _ ⟨x,rfl⟩
  exact e ⟨r x,rfl⟩

theorem selectedV7262Layer (i : ℤ) (A : Full262) :
    rel262 i A ↔ ∀ m s (p : ℕ), (p : ℤ) < i → ∀ g : C(D m,↥(layer252 p)),
      A m s ⟨fun x => (g x).val,continuous_subtype_val.comp g.continuous⟩ = 0 := by
  constructor
  · intro h m s p e g
    apply h m s _ p e
    rintro _ ⟨x,rfl⟩
    exact (g x).property
  intro h m s g p e a
  exact h m s p e ⟨fun x => ⟨g x,a ⟨x,rfl⟩⟩,
    g.continuous.subtype_mk _⟩
end Relative

section Coeff
def pair262 (s : Sim231 U n) (x : ℕ → Index249 n) (a : Atom251) : ℤ × ℤ :=
  (eval251 s x a,eval251 (deck233.hom.comp s) x a)

theorem selectedV7262Product (s : Sim231 U n) (x : ℕ → Index249 n) (a b : Atom251) :
    pair262 s x (mul251 a b) = pair262 s x a * pair262 s (adv242 (deg251 a) x) b :=
  Prod.ext (selectedV7251AW _ _ _ _) (selectedV7251AW _ _ _ _)

theorem selectedV7262Unit (s : Sim231 U n) (x : ℕ → Index249 n) :
    pair262 s x u251 = 1 := Prod.ext (selectedV7251One _ _) (selectedV7251One _ _)

theorem selectedV7262Pull (f : Map259) (s : Sim231 U n) (x : ℕ → Index249 n) (a : Atom251) :
    pair262 s x (atom259 f a) = pair262 (f.top.comp s) x a := by
  have h : f.top.comp (deck233.hom.comp s) = deck233.hom.comp (f.top.comp s) :=
    ContinuousMap.ext fun t => f.equiv (s t)
  unfold pair262
  rw [selectedV7259EvalPull,selectedV7259EvalPull,h]

theorem selectedV7262AllAW (f : Map259) (s : Sim231 U n) (x : ℕ → Index249 n) (a b : Atom251) :
    pair262 s x (mul251 (atom259 f a) (atom259 f b)) =
      pair262 (f.top.comp s) x a * pair262 (f.top.comp s) (adv242 (deg251 a) x) b := by
  rw [← selectedV7259Multiply,selectedV7262Pull,selectedV7262Product]
end Coeff

section Trees
variable {Z : Type} [TopologicalSpace Z]
inductive Sub262 : {i : ℕ} → Tree254 Z i → Tree254 Z i → Prop where
  | both {i j : ℕ} (a : Fin (j+1)) {x y : Tree254 Z i} {u v : Tree254 Z j}
      (l : eval254 x = eval254 y) (r : eval254 u = eval254 v) :
      Sub262 (.insertAt a x u) (.insertAt a y v)
  | reduce {i : ℕ} {x y : Tree254 Z i} (h : Step255 x y) : Sub262 x y

theorem selectedV7262Sub {x y : Tree254 Z n} (h : Relation.ReflTransGen Sub262 x y) :
    eval254 x = eval254 y := by
  induction h with
  | refl => rfl
  | tail _ a ih =>
    refine ih.trans ?_
    cases a with
    | both _ l r => simp only [eval254,l,r]
    | reduce d => exact selectedV7255Path (.single d)

theorem selectedV7262Family {ι : Type} (t : ι → Tree254 Z n) (u : Tree254 Z n)
    (h : ∀ i, Relation.ReflTransGen Sub262 u (t i)) :
    ∃! w, (Relation.ReflTransGen Step255 u w ∧ ¬ ∃ z, Step255 w z) ∧
      ∀ i, Relation.ReflTransGen Step255 (t i) w :=
  selectedV7261Common t u fun i => (selectedV7262Sub (h i)).symm
end Trees

#print axioms selectedV7262Low
#print axioms selectedV7262Min
#print axioms selectedV7262Positive
#print axioms selectedV7262LowCont
#print axioms selectedV7262MassCont
#print axioms selectedV7262Open
#print axioms selectedV7262Radial
#print axioms selectedV7262Hit
#print axioms selectedV7262Boundary
#print axioms selectedV7262Deform
#print axioms selectedV7262Fixed
#print axioms selectedV7262Ends
#print axioms selectedV7262Preserve
#print axioms selectedV7262Cover
#print axioms selectedV7262Glue
#print axioms selectedV7262Restrict
#print axioms selectedV7262Pre
#print axioms selectedV7262Layer
#print axioms selectedV7262Product
#print axioms selectedV7262Unit
#print axioms selectedV7262Pull
#print axioms selectedV7262AllAW
#print axioms selectedV7262Sub
#print axioms selectedV7262Family
end
end KUOS.Architecture.QiC60KanV7262
