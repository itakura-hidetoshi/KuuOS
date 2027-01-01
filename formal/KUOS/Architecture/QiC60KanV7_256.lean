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

section Global
local notation "M" => _root_.stdSimplex.map
local notation "V" => _root_.stdSimplex.vertex (S := ℝ)
def relabel256 (f : Fin (m+1) → Fin (q+1)) : Chain254 (D m) →+ Chain254 (D q) :=
  FreeAbelianGroup.lift (fun l => gen254 (l.map (M f)))

theorem selectedV7256Label (f : Fin (m+1) → Fin (q+1)) (l : List (D m)) :
    relabel256 f (gen254 l) = gen254 (l.map (M f)) := by simp [relabel256,gen254]

theorem selectedV7256LabelCone (f : Fin (m+1) → Fin (q+1)) (v : D m) (x : Chain254 (D m)) :
    relabel256 f (cone254 v x) = cone254 (M f v) (relabel256 f x) := by
  refine selectedV7254Basis ((relabel256 f).comp (cone254 v))
    ((cone254 (M f v)).comp (relabel256 f)) ?_ x
  intro l
  simp only [AddMonoidHom.comp_apply,selectedV7256Cone,selectedV7256Label,List.map_cons]

theorem selectedV7256LabelD (f : Fin (m+1) → Fin (q+1)) (x : Chain254 (D m)) :
    relabel256 f (d254 x) = d254 (relabel256 f x) := by
  refine selectedV7254Basis ((relabel256 f).comp d254) (d254.comp (relabel256 f)) ?_ x
  intro l
  simp only [AddMonoidHom.comp_apply,selectedV7256Label,selectedV7254Faces]
  induction l with
  | nil => simp [faces254]
  | cons v l ih =>
    rw [List.map_cons,faces254,faces254,map_sub,selectedV7256Label,selectedV7256LabelCone,ih]

theorem selectedV7256Mix (f : Fin (m+1) → Fin (q+1)) (v w : D m) (t : Set.Icc (0:ℝ) 1) :
    M f (mix252 t v w) = mix252 t (M f v) (M f w) := by
  let L := FunOnFinite.linearMap ℝ ℝ f
  apply Subtype.ext
  change L ((1-t.val) • v.val + t.val • w.val) =
    (1-t.val) • L v.val + t.val • L w.val
  rw [map_add,map_smul,map_smul]

theorem selectedV7256Center (f : Fin (m+1) → Fin (q+1)) (v : D m) (l : List (D m)) :
    M f (center254 (v::l)) = center254 ((v::l).map (M f)) := by
  induction l generalizing v with
  | nil => rfl
  | cons w l ih =>
    simp only [List.map_cons,center254,selectedV7256Mix,List.length_map]
    rw [ih w]
    rfl

theorem selectedV7256OnSpan {A : Type} [AddCommGroup A] (n : ℕ)
    (f g : Chain254 (D m) →+ A)
    (h : ∀ l : List (D m), l.length = n → f (gen254 l) = g (gen254 l))
    (x : Chain254 (D m)) (hx : x ∈ span254 Set.univ n) : f x = g x := by
  have e : span254 (Set.univ : Set (D m)) n ≤ (f-g).ker := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨l,t,_,rfl⟩
    exact AddMonoidHom.mem_ker.mpr (sub_eq_zero.mpr (h l t))
  exact sub_eq_zero.mp (AddMonoidHom.mem_ker.mp (e hx))

theorem selectedV7256LabelSd (f : Fin (m+1) → Fin (q+1)) (n : ℕ)
    (x : Chain254 (D m)) (hx : x ∈ span254 Set.univ n) :
    relabel256 f (sd254 center254 n x) = sd254 center254 n (relabel256 f x) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    refine selectedV7256OnSpan (n+1) ((relabel256 f).comp (sd254 center254 (n+1)))
      ((sd254 center254 (n+1)).comp (relabel256 f)) ?_ x hx
    rintro (⟨⟩|⟨v,l⟩) hl
    · simp at hl
    simp only [List.length_cons,Nat.succ.injEq] at hl
    subst n
    have h : d254 (gen254 (v::l)) ∈ span254 Set.univ l.length := by
      rw [selectedV7254Faces]
      exact selectedV7254BoundarySupport _ _ (fun _ _ => Set.mem_univ _)
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,selectedV7254Step,
      selectedV7256LabelCone,selectedV7256Center,ih _ h,selectedV7256LabelD,
      selectedV7256Label,selectedV7254Step]

theorem selectedV7256LabelHom (f : Fin (m+1) → Fin (q+1)) (n : ℕ)
    (x : Chain254 (D m)) (hx : x ∈ span254 Set.univ n) :
    relabel256 f (hom254 center254 n x) = hom254 center254 n (relabel256 f x) := by
  induction n generalizing x with
  | zero => exact map_zero (relabel256 f)
  | succ n ih =>
    refine selectedV7256OnSpan (n+1) ((relabel256 f).comp (hom254 center254 (n+1)))
      ((hom254 center254 (n+1)).comp (relabel256 f)) ?_ x hx
    rintro (⟨⟩|⟨v,l⟩) hl
    · simp at hl
    simp only [List.length_cons,Nat.succ.injEq] at hl
    subst n
    have h : d254 (gen254 (v::l)) ∈ span254 Set.univ l.length := by
      rw [selectedV7254Faces]
      exact selectedV7254BoundarySupport _ _ (fun _ _ => Set.mem_univ _)
    have a := selectedV7254Word (P := Set.univ) (v::l) (fun _ _ => Set.mem_univ _)
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,selectedV7254HomStep,
      selectedV7256LabelCone,selectedV7256Center,map_sub (relabel256 f),map_sub (relabel256 f),
      selectedV7256LabelSd f (l.length+1) _ a,ih _ h,selectedV7256LabelD,
      selectedV7256Label,selectedV7254HomStep]

theorem selectedV7256Affine (f : Fin (m+1) → Fin (q+1)) (u : Fin (n+1) → D m) (t : D n) :
    M f (affine255 u t) = affine255 (M f ∘ u) t := by
  let L := FunOnFinite.linearMap ℝ ℝ f
  have a {k : ℕ} (w : Fin (n+1) → D k) :
      (affine255 w t).val = ∑ j, t.val j • (w j).val := by
    funext i
    rw [Finset.sum_apply]
    rfl
  apply Subtype.ext
  change L (affine255 u t).val = _
  rw [a,a,map_sum]
  apply Finset.sum_congr rfl
  intro j _
  rw [map_smul]
  rfl

theorem selectedV7256Change (s : Sim231 X q) (f : Fin (m+1) → Fin (q+1))
    (n : ℕ) (x : Chain254 (D m)) (hx : x ∈ span254 Set.univ (n+1)) :
    real256 s n (relabel256 f x) =
      real256 (X := X) (s.comp ⟨M f,_root_.stdSimplex.continuous_map f⟩) n x := by
  refine selectedV7256OnSpan _ ((real256 s n).comp (relabel256 f))
    (real256 (X := X) (m := m) (s.comp ⟨M f,_root_.stdSimplex.continuous_map f⟩) n) ?_ x hx
  intro l h
  obtain ⟨u,rfl⟩ := selectedV7256Word l h
  rw [AddMonoidHom.comp_apply,selectedV7256Label,List.map_ofFn,selectedV7256Real,selectedV7256Real]
  apply congrArg (basis231 (X := X) (n := n))
  ext t
  exact congrArg s (selectedV7256Affine f u t).symm

def fund256 (n : ℕ) : Chain254 (D n) := gen254 (List.ofFn (V : Fin (n+1) → D n))

theorem selectedV7256Degree (n : ℕ) : fund256 n ∈ span254 Set.univ (n+1) :=
  AddSubgroup.subset_closure ⟨_,List.length_ofFn,fun _ _ => Set.mem_univ _,rfl⟩

theorem selectedV7256Fund (s : Sim231 X n) :
    real256 s n (fund256 n) = basis231 s := by
  rw [fund256,selectedV7256Real]
  apply congrArg (basis231 (X := X) (n := n))
  ext t
  apply congrArg s
  apply Subtype.ext
  funext i
  change (∑ j, t.val j * (V j).val i) = t.val i
  simp [Pi.single_apply]

theorem selectedV7256FundD (n : ℕ) :
    d254 (fund256 (n+1)) =
      ∑ i : Fin (n+2), (-1:ℤ)^i.val • relabel256 i.succAbove (fund256 n) := by
  rw [fund256,selectedV7254Faces,selectedV7256Alternating]
  apply Finset.sum_congr rfl
  intro i _
  rw [fund256,selectedV7256Label,List.map_ofFn]
  simp only [Function.comp_def,_root_.stdSimplex.map_vertex]

def sdSing256 (X : TopCat.{0}) (n : ℕ) : Ch231 X n →+ Ch231 X n :=
  extend231 fun s => real256 s n (sd254 center254 (n+1) (fund256 n))

def homSing256 (X : TopCat.{0}) (n : ℕ) : Ch231 X n →+ Ch231 X (n+1) :=
  extend231 fun s => real256 s (n+1) (hom254 center254 (n+1) (fund256 n))

theorem selectedV7256SdDegree (n : ℕ) :
    sd254 center254 (n+1) (fund256 n) ∈ span254 Set.univ (n+1) :=
  (selectedV7254Carrier center254 Set.univ (fun _ _ _ => Set.mem_univ _) (n+1)).1 _
    (selectedV7256Degree n)

theorem selectedV7256HomDegree (n : ℕ) :
    hom254 center254 (n+1) (fund256 n) ∈ span254 Set.univ (n+2) :=
  (selectedV7254Carrier center254 Set.univ (fun _ _ _ => Set.mem_univ _) (n+1)).2 _
    (selectedV7256Degree n)

theorem selectedV7256Singular (x : Ch231 X (n+1)) :
    boundary236 X n (sdSing256 X (n+1) x) = sdSing256 X n (boundary236 X n x) := by
  have e : (boundary236 X n).comp (sdSing256 X (n+1)) =
      (sdSing256 X n).comp (boundary236 X n) := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,sdSing256,selectedV7231Basis,
      selectedV7256Boundary s n _ (selectedV7256SdDegree _),selectedV7254Signed,
      selectedV7256FundD,map_sum,map_sum,boundary236,selectedV7231Basis,map_sum]
    apply Finset.sum_congr rfl
    intro i _
    rw [map_zsmul,map_zsmul,map_zsmul,sdSing256,selectedV7231Basis,
      ← selectedV7256LabelSd _ _ _ (selectedV7256Degree n),
      selectedV7256Change _ _ _ _ (selectedV7256SdDegree n)]
    rfl
  exact DFunLike.congr_fun e x

theorem selectedV7256ChainHom (x : Ch231 X (n+1)) :
    boundary236 X (n+1) (homSing256 X (n+1) x) + homSing256 X n (boundary236 X n x) =
      x - sdSing256 X (n+1) x := by
  have e : (boundary236 X (n+1)).comp (homSing256 X (n+1)) +
      (homSing256 X n).comp (boundary236 X n) = AddMonoidHom.id _ - sdSing256 X (n+1) := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.add_apply,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,
      AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,homSing256,selectedV7231Basis,
      selectedV7256Boundary s (n+1) _ (selectedV7256HomDegree _),selectedV7254Hom,
      map_sub,map_sub,selectedV7256Fund,sdSing256,selectedV7231Basis]
    have a : real256 s (n+1) (hom254 center254 (n+1) (d254 (fund256 (n+1)))) =
        homSing256 X n (boundary236 X n (basis231 s)) := by
      rw [selectedV7256FundD,map_sum,map_sum,boundary236,selectedV7231Basis,map_sum]
      apply Finset.sum_congr rfl
      intro i _
      rw [map_zsmul,map_zsmul,map_zsmul,homSing256,selectedV7231Basis,
        ← selectedV7256LabelHom _ _ _ (selectedV7256Degree n),
        selectedV7256Change _ _ _ _ (selectedV7256HomDegree n)]
      rfl
    rw [a,sub_add_cancel]
  exact DFunLike.congr_fun e x

theorem selectedV7256NaturalSd (f : C(X,Y)) (x : Ch231 X n) :
    push236 (X := X) (Y := Y) f n (sdSing256 X n x) =
      sdSing256 Y n (push236 (X := X) (Y := Y) f n x) := by
  have e : (push236 (X := X) (Y := Y) f n).comp (sdSing256 X n) =
      (sdSing256 Y n).comp (push236 (X := X) (Y := Y) f n) := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,AddMonoidHom.comp_apply,sdSing256,selectedV7231Basis,
      selectedV7256Natural,push236,selectedV7231Basis,sdSing256,selectedV7231Basis]
  exact DFunLike.congr_fun e x

theorem selectedV7256Range (s : Sim231 X m) (n : ℕ) (A : Set X)
    (h : Set.range s ⊆ A) (x : Chain254 (D m)) (hx : x ∈ span254 Set.univ (n+1)) :
    real256 s n x ∈ support256 X A n := by
  have e : face254 (m := m) ∅ = Set.univ := by
    ext y
    simp [face254]
  exact selectedV7256Support s n A ∅ (fun y _ => h ⟨y,rfl⟩) x (by rw [e]; exact hx)

theorem selectedV7256Pair (A : Set X) (x : Ch231 X n) (hx : x ∈ support256 X A n) :
    sdSing256 X n x ∈ support256 X A n ∧ homSing256 X n x ∈ support256 X A (n+1) := by
  have a : support256 X A n ≤ (support256 X A n).comap (sdSing256 X n) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,h,rfl⟩
    change sdSing256 X n (basis231 s) ∈ support256 X A n
    rw [sdSing256,selectedV7231Basis]
    exact selectedV7256Range s n A h _ (selectedV7256SdDegree n)
  have b : support256 X A n ≤ (support256 X A (n+1)).comap (homSing256 X n) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,h,rfl⟩
    change homSing256 X n (basis231 s) ∈ support256 X A (n+1)
    rw [homSing256,selectedV7231Basis]
    exact selectedV7256Range s (n+1) A h _ (selectedV7256HomDegree n)
  exact ⟨a hx,b hx⟩

theorem selectedV7256RelativeSingular (A : Set X) (x : Ch231 X (n+1))
    (hx : boundary236 X n x ∈ support256 X A n) :
    x - sdSing256 X (n+1) x - boundary236 X (n+1) (homSing256 X (n+1) x)
      ∈ support256 X A (n+1) := by
  rw [← selectedV7256ChainHom,add_sub_cancel_left]
  exact (selectedV7256Pair A _ hx).2
end Global

section Adaptive
variable {J : Type} (V : J → Set X)
def smallCh256 (n : ℕ) : AddSubgroup (Ch231 X n) :=
  AddSubgroup.closure {x | ∃ s : Sim231 X n, fits256 V s ∧ x = basis231 s}

theorem selectedV7256LocalImage (s : Sim231 X m) (n : ℕ) :
    small255 s V (n+1) ≤ (smallCh256 V n).comap (real256 s n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨l,h,⟨j,a⟩,rfl⟩
  obtain ⟨u,rfl⟩ := selectedV7256Word l h
  change real256 s n (gen254 (List.ofFn u)) ∈ smallCh256 V n
  rw [selectedV7256Real]
  refine AddSubgroup.subset_closure ⟨s.comp (affine255 u),⟨j,?_⟩,rfl⟩
  rintro _ ⟨t,rfl⟩
  exact a ⟨_,selectedV7255Hull _ u (fun i => List.mem_ofFn.mpr ⟨i,rfl⟩) t,rfl⟩

theorem selectedV7256RepeatDegree (n t : ℕ) (x : Chain254 (D m)) (h : x ∈ span254 Set.univ n) :
    repeat255 n t x ∈ span254 Set.univ n := by
  induction t with
  | zero => exact h
  | succ t ih =>
    exact (selectedV7254Carrier center254 Set.univ (fun _ _ _ => Set.mem_univ _) n).1 _ ih

theorem selectedV7256RepeatLabel (f : Fin (m+1) → Fin (q+1)) (n t : ℕ)
    (x : Chain254 (D m)) (h : x ∈ span254 Set.univ n) :
    relabel256 f (repeat255 n t x) = repeat255 n t (relabel256 f x) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [repeat255,selectedV7256LabelSd f n _ (selectedV7256RepeatDegree n t x h),
      ih,repeat255]

theorem selectedV7256PrismLabel (f : Fin (m+1) → Fin (q+1)) (n t : ℕ)
    (x : Chain254 (D m)) (h : x ∈ span254 Set.univ n) :
    relabel256 f (prism255 n t x) = prism255 n t (relabel256 f x) := by
  induction t with
  | zero => exact map_zero _
  | succ t ih =>
    rw [prism255,map_add,ih,selectedV7256LabelHom f n _ (selectedV7256RepeatDegree n t x h),
      selectedV7256RepeatLabel f n t x h,prism255]

def track256 (s : Sim231 X n) (t : ℕ) :=
  real256 s (n+1) (prism255 (n+1) t (fund256 n))

theorem selectedV7256Track (s : Sim231 X (n+1)) (t : ℕ) :
    boundary236 X (n+1) (track256 s t) +
      (∑ i : Fin (n+2), (-1:ℤ)^i.val • track256 (face231 s i) t) =
    basis231 s - real256 s (n+1) (repeat255 (n+2) t (fund256 (n+1))) := by
  have e := selectedV7256Homotopy s (n+1) t _ (selectedV7256Degree (n+1))
  rw [selectedV7256Fund,selectedV7256FundD,← selectedV7256Prism (n+1) t,map_sum,map_sum] at e
  rw [← e]
  apply congrArg (fun z => boundary236 X (n+1) (track256 s t) + z)
  apply Finset.sum_congr rfl
  intro i _
  rw [map_zsmul,map_zsmul,selectedV7256Prism,
    ← selectedV7256PrismLabel _ _ _ _ (selectedV7256Degree n),
    selectedV7256Change _ _ _ _ (selectedV7256PrismDegree _ _ _ (selectedV7256Degree n))]
  rfl

theorem selectedV7256Tail (n t u : ℕ) (x : Chain254 (D m)) :
    repeat255 n (t+u) x = repeat255 n u (repeat255 n t x) ∧
    prism255 n (t+u) x = prism255 n t x + prism255 n u (repeat255 n t x) := by
  induction u with
  | zero => exact ⟨rfl,(add_zero _).symm⟩
  | succ u ih =>
    rw [Nat.add_succ t u,repeat255,repeat255,prism255,prism255,
      ih.1,ih.2,add_assoc]
    exact ⟨rfl,rfl⟩

variable (h : ∀ j, IsOpen (V j)) (cover : ∀ x, ∃ j, x ∈ V j)
include h cover in
theorem selectedV7256Depth (s : Sim231 X n) :
    ∃ k, ∀ t ≥ k, repeat255 (n+1) t (fund256 n) ∈ small255 s V (n+1) := by
  obtain ⟨k,a⟩ := selectedV7255Small s V n h (fun x => cover (s x))
  exact ⟨k,fun t ht => a t ht _ (selectedV7256Degree n)⟩

def depth256 (s : Sim231 X n) : ℕ := by
  classical
  exact if fits256 V s then 0 else (selectedV7256Depth V h cover s).choose

theorem selectedV7256DepthBound (s : Sim231 X n) (t : ℕ) (ht : depth256 V h cover s ≤ t) :
    repeat255 (n+1) t (fund256 n) ∈ small255 s V (n+1) := by
  unfold depth256 at ht
  split at ht
  · rename_i hs
    obtain ⟨j,a⟩ := hs
    have e : span254 (Set.univ : Set (D n)) (n+1) ≤ small255 s V (n+1) := by
      apply (AddSubgroup.closure_le _).mpr
      rintro _ ⟨l,hl,_,rfl⟩
      refine AddSubgroup.subset_closure ⟨l,hl,⟨j,?_⟩,rfl⟩
      rintro _ ⟨p,_,rfl⟩
      exact a ⟨p,rfl⟩
    exact e (selectedV7256RepeatDegree _ _ _ (selectedV7256Degree n))
  exact (selectedV7256Depth V h cover s).choose_spec t ht

def K256 (n : ℕ) : Ch231 X n →+ Ch231 X (n+1) :=
  extend231 fun s => track256 s (depth256 V h cover s)

theorem selectedV7256Stable (s : Sim231 X n) (t : ℕ) (ht : depth256 V h cover s ≤ t) :
    track256 s t - K256 V h cover n (basis231 s) ∈ smallCh256 V (n+1) := by
  obtain ⟨u,rfl⟩ := Nat.exists_eq_add_of_le ht
  let k := depth256 V h cover s
  have a := selectedV7256DepthBound V h cover s k le_rfl
  have b := selectedV7256SmallPrism s V (n+1) u a
  change prismHom256 n (n+1) u (repeat255 (n+1) k (fund256 n)) ∈ small255 s V (n+2) at b
  rw [selectedV7256Prism] at b
  rw [K256,selectedV7231Basis,track256,track256,(selectedV7256Tail _ _ _ _).2,
    map_add,add_sub_cancel_left]
  exact selectedV7256LocalImage V s (n+1) b

theorem selectedV7256BoundarySupport (A : Set X) :
    support256 X A (n+1) ≤ (support256 X A n).comap (boundary236 X n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  change boundary236 X n (basis231 s) ∈ support256 X A n
  rw [boundary236,selectedV7231Basis]
  apply AddSubgroup.sum_mem
  intro i _
  apply AddSubgroup.zsmul_mem
  refine AddSubgroup.subset_closure ⟨face231 s i,?_,rfl⟩
  rintro _ ⟨t,rfl⟩
  exact a ⟨cut227 (δ₀ i).toOrderHom t,rfl⟩

theorem selectedV7256SmallBoundary :
    smallCh256 V (n+1) ≤ (smallCh256 V n).comap (boundary236 X n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,⟨j,a⟩,rfl⟩
  change boundary236 X n (basis231 s) ∈ smallCh256 V n
  rw [boundary236,selectedV7231Basis]
  apply AddSubgroup.sum_mem
  intro i _
  apply AddSubgroup.zsmul_mem
  refine AddSubgroup.subset_closure ⟨face231 s i,⟨j,?_⟩,rfl⟩
  rintro _ ⟨t,rfl⟩
  exact a ⟨cut227 (δ₀ i).toOrderHom t,rfl⟩

theorem selectedV7256KSupport (A : Set X) :
    support256 X A n ≤ (support256 X A (n+1)).comap (K256 V h cover n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  change K256 V h cover n (basis231 s) ∈ support256 X A (n+1)
  rw [K256,selectedV7231Basis]
  exact selectedV7256Range s (n+1) A a _
    (selectedV7256PrismDegree _ (depth256 V h cover s) _ (selectedV7256Degree n))

theorem selectedV7256KSmall :
    smallCh256 V n ≤ (smallCh256 V (n+1)).comap (K256 V h cover n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,⟨j,a⟩,rfl⟩
  have l : support256 X (V j) (n+1) ≤ smallCh256 V (n+1) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨z,k,rfl⟩
    exact AddSubgroup.subset_closure ⟨z,⟨j,k⟩,rfl⟩
  exact l (selectedV7256KSupport V h cover (V j)
    (show basis231 s ∈ support256 X (V j) n from AddSubgroup.subset_closure ⟨s,a,rfl⟩))

def R256 (n : ℕ) : Ch231 X (n+1) →+ Ch231 X (n+1) :=
  AddMonoidHom.id _ - (boundary236 X (n+1)).comp (K256 V h cover (n+1)) -
    (K256 V h cover n).comp (boundary236 X n)

theorem selectedV7256Adaptive (s : Sim231 X (n+1)) :
    R256 V h cover n (basis231 s) ∈ smallCh256 V (n+1) := by
  let c (i : Fin (n+2)) := depth256 V h cover (face231 s i)
  let t := max (depth256 V h cover s) (Finset.univ.sup c)
  have hs : depth256 V h cover s ≤ t := le_max_left _ _
  have ht (i : Fin (n+2)) : c i ≤ t :=
    (Finset.le_sup (f := c) (Finset.mem_univ i)).trans (le_max_right _ _)
  have b : boundary236 X (n+1) (track256 s t - K256 V h cover (n+1) (basis231 s)) ∈
      smallCh256 V (n+1) := selectedV7256SmallBoundary V (selectedV7256Stable V h cover s t hs)
  have a : real256 s (n+1) (repeat255 (n+2) t (fund256 (n+1))) ∈ smallCh256 V (n+1) :=
    selectedV7256LocalImage V s (n+1) (selectedV7256DepthBound V h cover s t hs)
  have d : (∑ i : Fin (n+2), (-1:ℤ)^i.val •
      (track256 (face231 s i) t - K256 V h cover n (basis231 (face231 s i)))) ∈
      smallCh256 V (n+1) := by
    apply AddSubgroup.sum_mem
    intro i _
    exact AddSubgroup.zsmul_mem _ (selectedV7256Stable V h cover _ t (ht i)) _
  simp only [smul_sub,Finset.sum_sub_distrib] at d
  rw [map_sub] at b
  have q := (smallCh256 V (n+1)).add_mem ((smallCh256 V (n+1)).add_mem a b) d
  have r := selectedV7256Track s t
  change basis231 s - boundary236 X (n+1) (K256 V h cover (n+1) (basis231 s)) -
    K256 V h cover n (boundary236 X n (basis231 s)) ∈ smallCh256 V (n+1)
  have z : K256 V h cover n (boundary236 X n (basis231 s)) =
      ∑ i : Fin (n+2), (-1:ℤ)^i.val • K256 V h cover n (basis231 (face231 s i)) := by
    rw [boundary236,selectedV7231Basis,map_sum]
    simp only [map_zsmul]
  rw [z]
  have u := sub_eq_iff_eq_add.mp r.symm
  convert q using 1
  rw [u]
  abel

theorem selectedV7256SmallMap (x : Ch231 X (n+1)) :
    R256 V h cover n x ∈ smallCh256 V (n+1) := by
  let p := QuotientAddGroup.mk' (smallCh256 V (n+1))
  have e : p.comp (R256 V h cover n) = 0 := by
    apply selectedV7231Ext
    intro s
    exact (QuotientAddGroup.eq_zero_iff _).mpr (selectedV7256Adaptive V h cover s)
  exact (QuotientAddGroup.eq_zero_iff _).mp (DFunLike.congr_fun e x)

theorem selectedV7256Retract (x : Ch231 X (n+2)) :
    boundary236 X (n+1) (R256 V h cover (n+1) x) =
      R256 V h cover n (boundary236 X (n+1) x) := by
  simp only [R256,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,AddMonoidHom.comp_apply,
    map_sub,selectedV7236Complex,map_zero,sub_zero]

include h cover in
theorem selectedV7256GlobalFill (A : Set X) (F : Ch231 X (n+1) →+ ℤ)
    (rel : support256 X A (n+1) ≤ F.ker) (ker : smallCh256 V (n+1) ≤ F.ker)
    (cycle : ∀ x, F (boundary236 X (n+1) x) = 0) :
    ∃ G : Ch231 X n →+ ℤ, support256 X A n ≤ G.ker ∧ smallCh256 V n ≤ G.ker ∧
      ∀ x, F x = G (boundary236 X n x) := by
  refine ⟨F.comp (K256 V h cover n),fun _ hx => rel (selectedV7256KSupport V h cover A hx),
    fun _ hx => ker (selectedV7256KSmall V h cover hx),?_⟩
  intro x
  have e : F (R256 V h cover n x) = 0 :=
    AddMonoidHom.mem_ker.mp (ker (selectedV7256SmallMap V h cover x))
  simp only [R256,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,AddMonoidHom.comp_apply,
    map_sub,cycle,sub_zero] at e
  exact sub_eq_zero.mp e

include cover in
theorem selectedV7256Points (x : Ch231 X 0) : x ∈ smallCh256 V 0 := by
  let p := QuotientAddGroup.mk' (smallCh256 V 0)
  have e : p = 0 := by
    apply selectedV7231Ext
    intro s
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    obtain ⟨j,b⟩ := cover (s (vertex253 0))
    refine AddSubgroup.subset_closure ⟨s,⟨j,?_⟩,rfl⟩
    rintro _ ⟨t,rfl⟩
    rw [show t = vertex253 0 from Subsingleton.elim _ _]
    exact b
  exact (QuotientAddGroup.eq_zero_iff _).mp (DFunLike.congr_fun e x)

theorem selectedV7256FixedK : smallCh256 V n ≤ (K256 V h cover n).ker := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,a,rfl⟩
  change K256 V h cover n (basis231 s) = 0
  rw [K256,selectedV7231Basis,depth256,if_pos a,track256,prism255,map_zero]

def projection256 : (k : ℕ) → Ch231 X k →+ Ch231 X k
  | 0 => AddMonoidHom.id _
  | k+1 => R256 V h cover k

theorem selectedV7256Projection (x : Ch231 X n) :
    projection256 V h cover n x ∈ smallCh256 V n := by
  cases n with
  | zero => exact selectedV7256Points V cover _
  | succ n => exact selectedV7256SmallMap V h cover _

theorem selectedV7256Fixed (x : Ch231 X n) (hx : x ∈ smallCh256 V n) :
    projection256 V h cover n x = x := by
  cases n with
  | zero => rfl
  | succ n =>
    have e : K256 V h cover (n+1) x = 0 :=
      AddMonoidHom.mem_ker.mp (selectedV7256FixedK V h cover hx)
    have g : K256 V h cover n (boundary236 X n x) = 0 :=
      AddMonoidHom.mem_ker.mp (selectedV7256FixedK V h cover (selectedV7256SmallBoundary V hx))
    simp only [projection256,R256,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,
      AddMonoidHom.comp_apply,e,g,map_zero,sub_zero]

theorem selectedV7256ProjectionD (x : Ch231 X (n+1)) :
    boundary236 X n (projection256 V h cover (n+1) x) =
      projection256 V h cover n (boundary236 X n x) := by
  cases n with
  | zero =>
    have e : K256 V h cover 0 (boundary236 X 0 x) = 0 :=
      AddMonoidHom.mem_ker.mp (selectedV7256FixedK V h cover (selectedV7256Points V cover _))
    simp only [projection256,R256,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,
      AddMonoidHom.comp_apply,e,sub_zero,map_sub,selectedV7236Complex]
  | succ n => exact selectedV7256Retract V h cover x

theorem selectedV7256ProjectionPair (A : Set X) (x : Ch231 X n) (hx : x ∈ support256 X A n) :
    projection256 V h cover n x ∈ support256 X A n := by
  cases n with
  | zero => exact hx
  | succ n =>
    have a : boundary236 X n x ∈ support256 X A n := selectedV7256BoundarySupport A hx
    have b : K256 V h cover (n+1) x ∈ support256 X A (n+2) :=
      selectedV7256KSupport V h cover A hx
    exact (support256 X A (n+1)).sub_mem
      ((support256 X A (n+1)).sub_mem hx (selectedV7256BoundarySupport A b))
      (selectedV7256KSupport V h cover A a)

theorem selectedV7256RelativeHom (x : Ch231 X (n+1)) :
    x - projection256 V h cover (n+1) x =
      boundary236 X (n+1) (K256 V h cover (n+1) x) + K256 V h cover n (boundary236 X n x) := by
  simp only [projection256,R256,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,
    AddMonoidHom.comp_apply]
  abel

include cover in
theorem selectedV7256ZeroKernel (F : Ch231 X 0 →+ ℤ) (ker : smallCh256 V 0 ≤ F.ker) : F = 0 := by
  apply AddMonoidHom.ext
  intro x
  exact AddMonoidHom.mem_ker.mp (ker (selectedV7256Points V cover x))

theorem selectedV7256StableValue (F : Ch231 X (n+1) →+ ℤ)
    (ker : smallCh256 V (n+1) ≤ F.ker) (s : Sim231 X n) (t : ℕ)
    (ht : depth256 V h cover s ≤ t) :
    F (track256 s t) = F (K256 V h cover n (basis231 s)) := by
  have e := AddMonoidHom.mem_ker.mp (ker (selectedV7256Stable V h cover s t ht))
  rwa [map_sub,sub_eq_zero] at e

theorem selectedV7256Signed (F : Ch231 X (n+1) →+ ℤ)
    (ker : smallCh256 V (n+1) ≤ F.ker) (f : C(X,X)) (k : ℤ)
    (sign : ∀ x, F (push236 (X := X) (Y := X) f (n+1) x) = k * F x)
    (x : Ch231 X n) :
    F (K256 V h cover n (push236 (X := X) (Y := X) f n x)) =
      k * F (K256 V h cover n x) := by
  let L := F.comp (K256 V h cover n)
  have e : L.comp (push236 (X := X) (Y := X) f n) = k • L := by
    apply selectedV7231Ext
    intro s
    let u : Sim231 X n := f.comp s
    let t := max (depth256 V h cover s) (depth256 V h cover u)
    rw [AddMonoidHom.comp_apply,push236,selectedV7231Basis,AddMonoidHom.smul_apply,
      zsmul_eq_mul,Int.cast_id]
    change F (K256 V h cover n (basis231 u)) = k * F (K256 V h cover n (basis231 s))
    rw [← selectedV7256StableValue V h cover F ker u t (le_max_right _ _),
      ← selectedV7256StableValue V h cover F ker s t (le_max_left _ _),
      ← sign,track256,track256,selectedV7256Natural]
  have a := DFunLike.congr_fun e x
  rw [AddMonoidHom.smul_apply,zsmul_eq_mul,Int.cast_id] at a
  exact a

include h cover in
theorem selectedV7256SignedFill (A : Set X) (F : Ch231 X (n+1) →+ ℤ)
    (rel : support256 X A (n+1) ≤ F.ker) (ker : smallCh256 V (n+1) ≤ F.ker)
    (cycle : ∀ x, F (boundary236 X (n+1) x) = 0) :
    ∃ G : Ch231 X n →+ ℤ, support256 X A n ≤ G.ker ∧ smallCh256 V n ≤ G.ker ∧
      (∀ x, F x = G (boundary236 X n x)) ∧
      ∀ (f : C(X,X)) (k : ℤ),
      (∀ x, F (push236 (X := X) (Y := X) f (n+1) x) = k * F x) →
      ∀ x, G (push236 (X := X) (Y := X) f n x) = k * G x := by
  refine ⟨F.comp (K256 V h cover n),fun _ hx => rel (selectedV7256KSupport V h cover A hx),
    fun _ hx => ker (selectedV7256KSmall V h cover hx),?_,
    fun f k e x => selectedV7256Signed V h cover F ker f k e x⟩
  intro x
  have e : F (R256 V h cover n x) = 0 :=
    AddMonoidHom.mem_ker.mp (ker (selectedV7256SmallMap V h cover x))
  simp only [R256,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,AddMonoidHom.comp_apply,
    map_sub,cycle,sub_zero] at e
  exact sub_eq_zero.mp e
end Adaptive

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
#print axioms selectedV7256Label
#print axioms selectedV7256LabelCone
#print axioms selectedV7256LabelD
#print axioms selectedV7256Mix
#print axioms selectedV7256Center
#print axioms selectedV7256OnSpan
#print axioms selectedV7256LabelSd
#print axioms selectedV7256LabelHom
#print axioms selectedV7256Affine
#print axioms selectedV7256Change
#print axioms selectedV7256Degree
#print axioms selectedV7256Fund
#print axioms selectedV7256FundD
#print axioms selectedV7256SdDegree
#print axioms selectedV7256HomDegree
#print axioms selectedV7256Singular
#print axioms selectedV7256ChainHom
#print axioms selectedV7256NaturalSd
#print axioms selectedV7256Range
#print axioms selectedV7256Pair
#print axioms selectedV7256RelativeSingular
#print axioms selectedV7256LocalImage
#print axioms selectedV7256RepeatDegree
#print axioms selectedV7256RepeatLabel
#print axioms selectedV7256PrismLabel
#print axioms selectedV7256Track
#print axioms selectedV7256Tail
#print axioms selectedV7256Depth
#print axioms selectedV7256DepthBound
#print axioms selectedV7256Stable
#print axioms selectedV7256BoundarySupport
#print axioms selectedV7256SmallBoundary
#print axioms selectedV7256KSupport
#print axioms selectedV7256KSmall
#print axioms selectedV7256Adaptive
#print axioms selectedV7256SmallMap
#print axioms selectedV7256Retract
#print axioms selectedV7256GlobalFill
#print axioms selectedV7256Points
#print axioms selectedV7256FixedK
#print axioms selectedV7256Projection
#print axioms selectedV7256Fixed
#print axioms selectedV7256ProjectionD
#print axioms selectedV7256ProjectionPair
#print axioms selectedV7256RelativeHom
#print axioms selectedV7256ZeroKernel
#print axioms selectedV7256StableValue
#print axioms selectedV7256Signed
#print axioms selectedV7256SignedFill
end
end KUOS.Architecture.QiC60KanV7256
