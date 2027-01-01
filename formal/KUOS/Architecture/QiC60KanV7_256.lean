import KUOS.Architecture.QiC60KanV7_255

/-! Realization of oriented vertex words as singular chains.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7256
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
variable {X Y : TopCat.{0}} {m n q : ℕ}
local notation "D" => Delta254
local notation "δ₀" => SimplexCategory.δ

section Faces
theorem selectedV7256Weights (f : Fin (n+1) → Fin (q+1)) (t : D n)
    (a : Fin (q+1) → ℝ) :
    ∑ i, (_root_.stdSimplex.map f t).val i * a i = ∑ j, t.val j * a (f j) := by
  let L := FunOnFinite.linearMap ℝ ℝ f
  have e : t.val = ∑ j, t.val j • (_root_.stdSimplex.vertex (S := ℝ) j).val := by
    funext i
    simp [Finset.sum_apply,Pi.single_apply]
  have k (j : Fin (n+1)) :
      L (_root_.stdSimplex.vertex (S := ℝ) j).val =
        (_root_.stdSimplex.vertex (S := ℝ) (f j)).val :=
    congrArg Subtype.val (_root_.stdSimplex.map_vertex (S := ℝ) f j)
  change ∑ i, L t.val i * a i = _
  conv_lhs => rw [e,map_sum]
  simp only [map_smul,k,Finset.sum_apply,Pi.smul_apply,smul_eq_mul,Finset.sum_mul]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  simp [Pi.single_apply]

theorem selectedV7256Face (s : Sim231 X m) (u : Fin (n+2) → D m) (i : Fin (n+2)) :
    face231 (X := X) (n := n) (s.comp (affine255 u)) i =
      s.comp (affine255 (u ∘ i.succAbove)) := by
  ext t
  apply congrArg s
  apply Subtype.ext
  funext j
  exact selectedV7256Weights i.succAbove t (fun k => (u k).val j)

theorem selectedV7256Cone {V : Type} (x : V) (l : List V) :
    cone254 x (gen254 l) = gen254 (x::l) := by simp [cone254,gen254]

theorem selectedV7256Alternating {V : Type} (u : Fin (n+1) → V) :
    faces254 (List.ofFn u) =
      ∑ i : Fin (n+1), (-1:ℤ)^i.val • gen254 (List.ofFn (u ∘ i.succAbove)) := by
  induction n with
  | zero =>
    simp [List.ofFn_succ,faces254]
  | succ n ih =>
    have top : u ∘ (0 : Fin (n+2)).succAbove = u ∘ Fin.succ := by
      funext j
      simp
    have next (i : Fin (n+1)) :
        List.ofFn (u ∘ i.succ.succAbove) =
          u 0 :: List.ofFn ((u ∘ Fin.succ) ∘ i.succAbove) := by
      rw [List.ofFn_succ]
      simp [Function.comp_def]
    rw [Fin.sum_univ_succ,top,List.ofFn_succ,faces254,ih,map_sum]
    simp only [next,map_zsmul,selectedV7256Cone,Fin.val_zero,pow_zero,one_smul,
      Fin.val_succ,pow_succ,mul_neg_one,neg_smul,Finset.sum_neg_distrib,sub_eq_add_neg]
    rfl
end Faces

section Realize
def atom256 (s : Sim231 X m) (n : ℕ) (l : List (D m)) : Ch231 X n :=
  if h : l.length = n+1 then
    basis231 (X := X) (s.comp (affine255 (fun i : Fin (n+1) => l.get (i.cast h.symm))))
  else 0

def real256 (s : Sim231 X m) (n : ℕ) : Chain254 (D m) →+ Ch231 X n :=
  FreeAbelianGroup.lift (atom256 s n)

theorem selectedV7256Real (s : Sim231 X m) (u : Fin (n+1) → D m) :
    real256 s n (gen254 (List.ofFn u)) = basis231 (X := X) (s.comp (affine255 u)) := by
  simp [real256,atom256,gen254,-List.ofFn_succ]

theorem selectedV7256Word {V : Type} (l : List V) (h : l.length = n) :
    ∃ u : Fin n → V, l = List.ofFn u := by
  subst n
  exact ⟨l.get,List.ofFn_get l |>.symm⟩

theorem selectedV7256Boundary (s : Sim231 X m) (n : ℕ) (x : Chain254 (D m))
    (hx : x ∈ span254 Set.univ (n+2)) :
    boundary236 X n (real256 s (n+1) x) = real256 s n (d254 x) := by
  let F := (boundary236 X n).comp (real256 s (n+1)) - (real256 s n).comp d254
  have e : span254 (Set.univ : Set (D m)) (n+2) ≤ F.ker := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨l,h,_,rfl⟩
    obtain ⟨u,rfl⟩ := selectedV7256Word l h
    change F (gen254 (List.ofFn u)) = 0
    unfold F
    rw [AddMonoidHom.sub_apply,sub_eq_zero]
    simp only [AddMonoidHom.comp_apply,selectedV7256Real,boundary236,selectedV7231Basis,
      selectedV7254Faces,selectedV7256Alternating,map_sum,map_zsmul,selectedV7256Face]
  exact sub_eq_zero.mp (AddMonoidHom.mem_ker.mp (e hx))

theorem selectedV7256Natural (s : Sim231 X m) (f : C(X,Y)) (n : ℕ) (x : Chain254 (D m)) :
    push236 (X := X) (Y := Y) f n (real256 s n x) =
      real256 (X := Y) (f.comp s) n x := by
  refine selectedV7254Basis ((push236 (X := X) (Y := Y) f n).comp (real256 s n))
    (real256 (X := Y) (f.comp s) n) ?_ x
  intro l
  by_cases h : l.length = n+1
  · obtain ⟨u,rfl⟩ := selectedV7256Word l h
    rw [AddMonoidHom.comp_apply,selectedV7256Real,selectedV7256Real,push236,selectedV7231Basis]
    rfl
  simp [real256,gen254,atom256,h]

theorem selectedV7256PrismDegree (n t : ℕ) (x : Chain254 (D m))
    (hx : x ∈ span254 Set.univ n) :
    prism255 n t x ∈ span254 Set.univ (n+1) := by
  have a := selectedV7254Carrier (center254 (m := m)) Set.univ
    (fun _ _ _ => Set.mem_univ _) n
  have r (k : ℕ) : repeat255 n k x ∈ span254 Set.univ n := by
    induction k with
    | zero => exact hx
    | succ k ih => exact a.1 _ ih
  induction t with
  | zero => exact AddSubgroup.zero_mem _
  | succ t ih => exact (span254 _ _).add_mem ih (a.2 _ (r t))

theorem selectedV7256Homotopy (s : Sim231 X m) (n t : ℕ) (x : Chain254 (D m))
    (hx : x ∈ span254 Set.univ (n+1)) :
    boundary236 X n (real256 s (n+1) (prism255 (n+1) t x)) +
      real256 s n (prism255 n t (d254 x)) =
    real256 s n x - real256 s n (repeat255 (n+1) t x) := by
  rw [selectedV7256Boundary s n _ (selectedV7256PrismDegree _ _ _ hx),
    ← map_add,selectedV7255Prism,map_sub]

def support256 (X : TopCat.{0}) (A : Set X) (n : ℕ) : AddSubgroup (Ch231 X n) :=
  AddSubgroup.closure {x | ∃ s : Sim231 X n, Set.range s ⊆ A ∧ x = basis231 s}

theorem selectedV7256Support (s : Sim231 X m) (n : ℕ) (A : Set X)
    (J : Set (Fin (m+1))) (h : Set.MapsTo s (face254 J) A)
    (x : Chain254 (D m)) (hx : x ∈ span254 (face254 J) (n+1)) :
    real256 s n x ∈ support256 X A n := by
  have e : span254 (face254 J) (n+1) ≤ (support256 X A n).comap (real256 s n) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨l,hl,k,rfl⟩
    obtain ⟨u,rfl⟩ := selectedV7256Word l hl
    change real256 s n _ ∈ support256 X A n
    rw [selectedV7256Real]
    refine AddSubgroup.subset_closure ⟨s.comp (affine255 u),?_,rfl⟩
    rintro _ ⟨t,rfl⟩
    apply h
    intro i hi
    change (∑ j, t.val j * (u j).val i) = 0
    apply Finset.sum_eq_zero
    intro j _
    rw [k (u j) (List.mem_ofFn.mpr ⟨j,rfl⟩) i hi,mul_zero]
  exact e hx

theorem selectedV7256Relative (s : Sim231 X m) (n t : ℕ) (A : Set X)
    (J : Set (Fin (m+1))) (h : Set.MapsTo s (face254 J) A)
    (x : Chain254 (D m)) (hx : x ∈ span254 Set.univ (n+1))
    (hy : d254 x ∈ span254 (face254 J) n) :
    ∃ w : Ch231 X (n+1), real256 s n x - real256 s n (repeat255 (n+1) t x) -
      boundary236 X n w ∈ support256 X A n := by
  refine ⟨real256 s (n+1) (prism255 (n+1) t x),?_⟩
  rw [selectedV7256Boundary s n _ (selectedV7256PrismDegree _ _ _ hx),← map_sub,← map_sub]
  exact selectedV7256Support s n A J h _ (selectedV7255Relative J n t x hy)
end Realize

section Local
variable {J : Type}
def fits256 (V : J → Set X) (s : Sim231 X m) := ∃ j, Set.range s ⊆ V j

def extend256 (V : J → Set X) (n : ℕ)
    (u : {z : Sim231 X n // fits256 V z} → ℤ) : Ch231 X n →+ ℤ := by
  classical
  exact extend231 (fun z : Sim231 X n => if h : fits256 V z then u ⟨z,h⟩ else 0)

theorem selectedV7256Lift (V : J → Set X) (n : ℕ) (A : Set X)
    (u : {z : Sim231 X n // fits256 V z} → ℤ)
    (hu : ∀ z, Set.range z.val ⊆ A → u z = 0) :
    (∀ z : {z : Sim231 X n // fits256 V z}, extend256 V n u (basis231 z.val) = u z) ∧
    support256 X A n ≤ (extend256 V n u).ker := by
  constructor
  · intro z
    rw [extend256,selectedV7231Basis,dif_pos z.property]
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  change extend256 V n u (basis231 s) = 0
  rw [extend256,selectedV7231Basis]
  split
  · exact hu _ h
  rfl

theorem selectedV7256Closed (l : List (D m)) : closed255 (hull255 l) := by
  intro v t h
  induction t generalizing v with
  | nil => rw [center254]; exact h _ (by simp)
  | cons w t ih =>
    rw [center254]
    exact selectedV7255Convex l _ _ (h v (by simp))
      (ih w (fun z hz => h z (List.mem_cons_of_mem _ hz))) _

theorem selectedV7256LocalZero (s : Sim231 X m) (V : J → Set X) (n : ℕ)
    (F : Ch231 X n →+ ℤ) (zero : ∀ z : Sim231 X n, fits256 V z → F (basis231 z) = 0) :
    small255 s V (n+1) ≤ (F.comp (real256 s n)).ker := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨l,h,⟨j,a⟩,rfl⟩
  obtain ⟨u,rfl⟩ := selectedV7256Word l h
  change F (real256 s n (gen254 (List.ofFn u))) = 0
  rw [selectedV7256Real]
  apply zero
  refine ⟨j,?_⟩
  rintro _ ⟨t,rfl⟩
  exact a ⟨_,selectedV7255Hull _ u (fun i => List.mem_ofFn.mpr ⟨i,rfl⟩) t,rfl⟩

theorem selectedV7256PrismCarrier (P : Set (D m)) (hp : closed255 P)
    (n t : ℕ) (x : Chain254 (D m)) (hx : x ∈ span254 P n) :
    prism255 n t x ∈ span254 P (n+1) := by
  have a := selectedV7254Carrier center254 P hp n
  have r (k : ℕ) : repeat255 n k x ∈ span254 P n := by
    induction k with
    | zero => exact hx
    | succ k ih => exact a.1 _ ih
  induction t with
  | zero => exact AddSubgroup.zero_mem _
  | succ t ih => exact (span254 _ _).add_mem ih (a.2 _ (r t))

def repeatHom256 (m n : ℕ) : ℕ → (Chain254 (D m) →+ Chain254 (D m))
  | 0 => AddMonoidHom.id _
  | t+1 => (sd254 center254 n).comp (repeatHom256 m n t)
def prismHom256 (m n : ℕ) : ℕ → (Chain254 (D m) →+ Chain254 (D m))
  | 0 => 0
  | t+1 => prismHom256 m n t + (hom254 center254 n).comp (repeatHom256 m n t)

theorem selectedV7256Iterate (n t : ℕ) (x : Chain254 (D m)) :
    repeatHom256 m n t x = repeat255 n t x := by
  induction t with
  | zero => rfl
  | succ t ih => rw [repeatHom256,AddMonoidHom.comp_apply,ih,repeat255]

theorem selectedV7256Prism (n t : ℕ) (x : Chain254 (D m)) :
    prismHom256 m n t x = prism255 n t x := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [prismHom256,AddMonoidHom.add_apply,ih,AddMonoidHom.comp_apply,
      selectedV7256Iterate,prism255]

theorem selectedV7256SmallPrism (s : Sim231 X m) (V : J → Set X) (n t : ℕ) :
    small255 s V n ≤ (small255 s V (n+1)).comap (prismHom256 m n t) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨l,hl,⟨j,h⟩,rfl⟩
  have a : gen254 l ∈ span254 (hull255 l) n := by
    rw [← hl]
    exact selectedV7254Word _ (fun v hv _ _ _ e => e v hv)
  have sub : span254 (hull255 l) (n+1) ≤ small255 s V (n+1) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨w,k,f,rfl⟩
    refine AddSubgroup.subset_closure ⟨w,k,⟨j,?_⟩,rfl⟩
    rintro _ ⟨p,hp,rfl⟩
    exact h ⟨p,fun i a b e => hp i a b (fun z hz => f z hz i a b e),rfl⟩
  change prismHom256 m n t (gen254 l) ∈ small255 s V (n+1)
  rw [selectedV7256Prism]
  exact sub (selectedV7256PrismCarrier _ (selectedV7256Closed l) n t _ a)

theorem selectedV7256Fill (s : Sim231 X m) (V : J → Set X) (n : ℕ)
    (h : ∀ j, IsOpen (V j)) (cover : ∀ x, ∃ j, s x ∈ V j)
    (F : Ch231 X (n+1) →+ ℤ)
    (zero : ∀ z : Sim231 X (n+1), fits256 V z → F (basis231 z) = 0)
    (closed : ∀ w, F (boundary236 X (n+1) w) = 0) :
    ∃ G : Chain254 (D m) →+ ℤ, small255 s V (n+1) ≤ G.ker ∧
      ∀ x ∈ span254 Set.univ (n+2), F (real256 s (n+1) x) = G (d254 x) := by
  obtain ⟨k,hk⟩ := selectedV7255Small s V (n+1) h cover
  have a := selectedV7256LocalZero s V (n+1) F zero
  refine ⟨(F.comp (real256 s (n+1))).comp (prismHom256 m (n+1) k),?_,?_⟩
  · intro x hx
    exact a (selectedV7256SmallPrism s V (n+1) k hx)
  intro x hx
  have z : F (real256 s (n+1) (repeat255 (n+2) k x)) = 0 :=
    AddMonoidHom.mem_ker.mp (a (hk k le_rfl x hx))
  have e := congrArg F (selectedV7256Homotopy s (n+1) k x hx)
  rw [map_add,closed,zero_add,map_sub,z,sub_zero] at e
  rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,selectedV7256Prism]
  exact e.symm
end Local


section Mixed
open Atom251
local infixl:70 " ⋆ " => mul251

theorem selectedV7256Two : same251 (scale251 2 b251) (scale251 0 b251) := by
  apply same251.twistEq (m := 1) (A := (2:ℤ) • b247) (C' := (0:ℤ) • b247)
  change cls247 0 _ = cls247 0 _
  apply be251.injective
  rw [map_zsmul,map_zsmul,map_zsmul,map_zsmul,selectedV7251BOne]
  decide

theorem selectedV7256Cube : same251 (a251 ⋆ b251) (scale251 0 (a251 ⋆ b251)) := by
  let z := left250 (p := 2) (q := 1) (pair250 b247 b247) b247
  apply same251.twistEq (m := 3) (A := z) (C' := (0:ℤ) • z)
  change cls247 2 _ = cls247 2 _
  exact (selectedV7247Third _).trans (selectedV7247Third _).symm

theorem selectedV7256Cross : same251 (b251 ⋆ c251) (scale251 0 (b251 ⋆ c251)) := by
  apply same251.baseEq (m := 3) (F := pair250 b247 c247) (G := (0:ℤ) • pair250 b247 c247)
  exact (selectedV7245Odd 1 _).trans (selectedV7245Odd 1 _).symm

variable {R : Type} [CommRing R]
structure Read256 (R : Type) [CommRing R] where
  val : Atom251 → R
  respect : ∀ x y, same251 x y → val x = val y
  scale : ∀ m x, val (scale251 m x) = m • val x
  unit : val u251 = 1
  prod : ∀ x y, val (x ⋆ y) = val x * val y

theorem selectedV7256Relations (g : Read256 R) :
    g.val b251 + g.val b251 = 0 ∧ g.val b251 ^ 3 = 0 ∧
      g.val b251 * g.val c251 = 0 ∧ g.val c251 ^ 2 = 4 * g.val v251 := by
  have a := g.respect _ _ selectedV7256Two
  have b := g.respect _ _ selectedV7256Cube
  have c := g.respect _ _ selectedV7256Cross
  have d := g.respect _ _ selectedV7251CBase
  rw [g.scale,g.scale,zero_zsmul] at a
  rw [g.scale,zero_zsmul,a251,g.prod,g.prod] at b
  rw [g.scale,zero_zsmul,g.prod] at c
  rw [g.prod,g.scale] at d
  refine ⟨?_,?_,c,?_⟩
  · simpa only [zsmul_eq_mul,Int.cast_ofNat,two_mul] using a
  · rw [pow_succ,pow_two]; exact b
  simpa only [pow_two,zsmul_eq_mul,Int.cast_ofNat] using d

theorem selectedV7256Generate (g : Read256 R) (P : Subring R)
    (hb : g.val b251 ∈ P) (hc : g.val c251 ∈ P) (hv : g.val v251 ∈ P) (x : Atom251) :
    g.val x ∈ P := by
  refine selectedV7251Span (fun z => g.val z ∈ P) ?_ hb hc ?_ ?_ ?_ ?_ ?_ x
  · change g.val u251 ∈ P
    rw [g.unit]; exact P.one_mem
  · change g.val (b251 ⋆ b251) ∈ P
    rw [g.prod]; exact P.mul_mem hb hb
  · intro u v e h
    rw [← g.respect _ _ e]; exact h
  · intro z
    rw [g.scale,zero_zsmul]; exact P.zero_mem
  · intro m z h
    rw [g.scale]
    exact P.toAddSubgroup.zsmul_mem h m
  intro z h
  rw [g.prod]; exact P.mul_mem h hv

theorem selectedV7256Ring (g : Read256 R)
    (span : ∀ P : Subring R, (∀ z, g.val z ∈ P) → ∀ x, x ∈ P)
    (d : R →+ Form248) (h : ∀ z, d (g.val z) = code251 z)
    (test : ∀ z y, d (g.val z * y) = code251 z * d y) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ x = normal252 (d x) := by
  obtain ⟨a,b,c,v⟩ := selectedV7256Relations g
  exact selectedV7255Ring d (by rw [← g.unit,h,selectedV7251U])
    (g.val b251) (g.val c251) (g.val v251)
    (fun P u w t => span P (selectedV7256Generate g P u w t))
    (fun y => by rw [test,h]) (fun y => by rw [test,h]) (fun y => by rw [test,h])
    ((h _).trans selectedV7251B) ((h _).trans selectedV7251C) ((h _).trans selectedV7251V)
    a b c v

theorem selectedV7256Factor (g : Read256 R) :
    ∃! f : Form248 →+* R, ∀ x, f (code251 x) = g.val x := by
  obtain ⟨a,b,c,v⟩ := selectedV7256Relations g
  let E := Polynomial.eval₂RingHom (Int.castRingHom R) (g.val v251)
  have e : E Polynomial.X = g.val v251 := by simp [E]
  obtain ⟨f,⟨i,j,k⟩,_⟩ := selectedV7248Universal E _ _ a b c (by rwa [e])
  rw [e] at k
  have d (x : Atom251) : f (code251 x) = g.val x := by
    refine selectedV7251Span (fun u => f (code251 u) = g.val u) ?_ ?_ ?_ ?_ ?_ ?_ ?_ ?_ x
    · change f (code251 u251) = g.val u251
      rw [selectedV7251U,map_one,g.unit]
    · change f (code251 b251) = g.val b251
      rw [selectedV7251B,i]
    · change f (code251 c251) = g.val c251
      rw [selectedV7251C,j]
    · change f (code251 a251) = g.val a251
      rw [selectedV7251A,map_pow,i,pow_two,a251,g.prod]
    · intro u w h ih
      rw [← selectedV7251Same h,← g.respect _ _ h,ih]
    · intro u
      rw [selectedV7251Z,g.scale,zero_zsmul,zero_zsmul,map_zero]
    · intro r u ih
      rw [selectedV7251Z,g.scale,map_zsmul,ih]
    intro u ih
    rw [selectedV7251Shift,map_mul,ih,k,g.prod]
  refine ⟨f,d,?_⟩
  intro q h
  apply selectedV7248Generators
  · rw [← selectedV7251B,h,d]
  · rw [← selectedV7251C,h,d]
  rw [← selectedV7251V,h,d]

theorem selectedV7256Presentation (g : Read256 R)
    (span : ∀ P : Subring R, (∀ z, g.val z ∈ P) → ∀ x, x ∈ P) :
    ∃ f : Form248 →+* R, Function.Surjective f ∧ ∀ x, f (code251 x) = g.val x := by
  obtain ⟨f,h,_⟩ := selectedV7256Factor g
  exact ⟨f,span f.range (fun z => ⟨_,h z⟩),h⟩

theorem selectedV7256NoExtra (g : Read256 R)
    (span : ∀ P : Subring R, (∀ z, g.val z ∈ P) → ∀ x, x ∈ P)
    (sep : ∀ l : List Atom251, (l.map g.val).sum = 0 → sum251 l = 0) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ (g.val x) = normal252 (code251 x) := by
  obtain ⟨f,h,d⟩ := selectedV7256Presentation g span
  have e (l : List Atom251) : f (sum251 l) = (l.map g.val).sum := by
    induction l with
    | nil => simp [sum251]
    | cons x l ih => simp only [sum251,map_add,d,ih,List.map_cons,List.sum_cons]
  have mono : Function.Injective f := by
    apply (injective_iff_map_eq_zero _).mpr
    intro z hz
    obtain ⟨l,r⟩ := selectedV7251Represent (equivalence251.symm z)
    have k : sum251 l = z :=
      (selectedV7251Realize l).symm.trans ((congrArg equivalence251 r).trans
        (equivalence251.apply_symm_apply z))
    rw [← k] at hz ⊢
    exact sep l ((e l).symm.trans hz)
  let p := RingEquiv.ofBijective f ⟨mono,h⟩
  refine ⟨p.symm.trans normal252,?_⟩
  intro x
  rw [← d x]
  exact congrArg normal252 (p.symm_apply_apply (code251 x))
end Mixed

section Trees
variable {Z : Type} [TopologicalSpace Z]
theorem selectedV7256Complete (x y : Tree254 Z n) :
    Relation.EqvGen Step255 x y ↔ eval254 x = eval254 y := by
  constructor
  · intro h
    induction h with
    | rel _ _ e => exact selectedV7255Eval e
    | refl => rfl
    | symm _ _ _ ih => exact ih.symm
    | trans _ _ _ _ _ ih jh => exact ih.trans jh
  intro h
  have path (u : Tree254 Z n) : Relation.EqvGen Step255 u (flat255 u) := by
    have aux {v : Tree254 Z n} (e : Relation.ReflTransGen Step255 u v) :
        Relation.EqvGen Step255 u v := by
      induction e with
      | refl => exact .refl _
      | tail _ k ih => exact .trans _ _ _ ih (.rel _ _ k)
    exact aux (selectedV7255Normal u)
  have e : flat255 x = flat255 y := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun h)
  have a := path x
  rw [e] at a
  exact .trans _ _ _ a (.symm _ _ (path y))
end Trees

section FiniteBar
abbrev Cell256 := Σ k : ℕ, Σ _e : Fin k → Bool, D k
def pad256 (u : Fin n → Bool) : Labels252 := fun i => if h : i < n then u ⟨i,h⟩ else false
def chart256 (u : Fin n → Bool) := chart252 n (path252 (pad256 u))
def word256 (x : Cell256) := word253 ⟨x.1,pad256 x.2.1,x.2.2⟩
def rel256 (x y : Cell256) :=
  reduce253 (word256 x) = reduce253 (word256 y) ∨
  reduce253 (word256 x) = turn253 (reduce253 (word256 y))
def bar256 := Quot rel256
def cell256 (u : Fin n → Bool) (t : D n) : bar256 := Quot.mk rel256 ⟨n,u,t⟩
def read256 (x : Cell256) := chart256 x.2.1 x.2.2

theorem selectedV7256Identify (x y : Cell256) : read256 x = read256 y ↔ rel256 x y :=
  selectedV7253CellEq ⟨x.1,pad256 x.2.1,x.2.2⟩ ⟨y.1,pad256 y.2.1,y.2.2⟩

def forget256 : bar256 → Real252 :=
  Quot.lift read256 (fun x y h => (selectedV7256Identify x y).mpr h)

theorem selectedV7256Pad (k : ℕ) (e : Labels252) :
    chart256 (fun i : Fin k => e i.val) = chart252 k (path252 e) :=
  selectedV7254Finite _ _ _ (fun i hi => by simp [pad256,hi])

theorem selectedV7256Bijective : Function.Bijective forget256 := by
  constructor
  · intro x y
    refine Quot.inductionOn x ?_
    intro u
    refine Quot.inductionOn y ?_
    intro v h
    exact Quot.sound ((selectedV7256Identify u v).mp h)
  intro z
  obtain ⟨k,e,t,rfl⟩ := selectedV7252Coverage z
  exact ⟨cell256 (fun i : Fin k => e i.val) t,congrFun (selectedV7256Pad k e) t⟩

instance : TopologicalSpace bar256 where
  IsOpen s := ∀ k (u : Fin k → Bool), IsOpen (cell256 u ⁻¹' s)
  isOpen_univ := by intro k u; simp
  isOpen_inter := by intro s t h g k u; exact (h k u).inter (g k u)
  isOpen_sUnion := by
    intro S h k u
    rw [Set.preimage_sUnion]
    exact isOpen_biUnion (fun s a => h s a k u)

def equiv256 : bar256 ≃ Real252 := Equiv.ofBijective forget256 selectedV7256Bijective

theorem selectedV7256Inverse (k : ℕ) (e : Labels252) :
    equiv256.symm ∘ chart252 k (path252 e) = cell256 (fun i : Fin k => e i.val) := by
  funext t
  apply equiv256.injective
  rw [Function.comp_apply,Equiv.apply_symm_apply]
  exact (congrFun (selectedV7256Pad k e) t).symm

def homeo256 : bar256 ≃ₜ Real252 where
  toEquiv := equiv256
  continuous_toFun := by
    apply continuous_def.mpr
    intro s h k u
    exact (selectedV7252Continuous k (path252 (pad256 u))).isOpen_preimage s h
  continuous_invFun := by
    apply (selectedV7255Final equiv256.symm).mpr
    intro k e
    rw [selectedV7256Inverse]
    exact continuous_def.mpr (fun _ h => h k _)

theorem selectedV7256Chart (u : Fin n → Bool) (t : D n) :
    homeo256 (cell256 u t) = chart256 u t := rfl
end FiniteBar

#print axioms selectedV7256Weights
#print axioms selectedV7256Face
#print axioms selectedV7256Cone
#print axioms selectedV7256Alternating
#print axioms selectedV7256Real
#print axioms selectedV7256Word
#print axioms selectedV7256Boundary
#print axioms selectedV7256Natural
#print axioms selectedV7256PrismDegree
#print axioms selectedV7256Homotopy
#print axioms selectedV7256Support
#print axioms selectedV7256Relative
#print axioms selectedV7256Lift
#print axioms selectedV7256Closed
#print axioms selectedV7256LocalZero
#print axioms selectedV7256PrismCarrier
#print axioms selectedV7256Iterate
#print axioms selectedV7256Prism
#print axioms selectedV7256SmallPrism
#print axioms selectedV7256Fill
#print axioms selectedV7256Two
#print axioms selectedV7256Cube
#print axioms selectedV7256Cross
#print axioms selectedV7256Relations
#print axioms selectedV7256Generate
#print axioms selectedV7256Ring
#print axioms selectedV7256Factor
#print axioms selectedV7256Presentation
#print axioms selectedV7256NoExtra
#print axioms selectedV7256Complete
#print axioms selectedV7256Identify
#print axioms selectedV7256Pad
#print axioms selectedV7256Bijective
#print axioms selectedV7256Inverse
#print axioms selectedV7256Chart
end
end KUOS.Architecture.QiC60KanV7256
