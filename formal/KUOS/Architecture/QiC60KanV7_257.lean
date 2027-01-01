import KUOS.Architecture.QiC60KanV7_256

/-! Relative descent, degreewise mixed cohomology, and finite chart geometry.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7257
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

section Geometric
open Atom251
def Geo257 := DirectSum ℕ Block248
instance : AddCommGroup Geo257 := inferInstanceAs (AddCommGroup (DirectSum ℕ Block248))
def place257 (k : ℕ) : Block248 k →+ Geo257 := DirectSum.of Block248 k
def at257 (k : ℕ) (x : Geo257) : Block248 k := (show DirectSum ℕ Block248 from x) k

def pack257 (k : ℕ) : Block248 k →+ Form248 where
  toFun := block251 k
  map_zero' := by simp [block251]
  map_add' := by
    intro x y
    simp only [block251,Prod.fst_add,Prod.snd_add,map_add]
    abel
def norm257 : Geo257 →+ Form248 := DirectSum.toAddMonoid pack257

theorem selectedV7257Place (k : ℕ) (x : Block248 k) :
    norm257 (place257 k x) = block251 k x :=
  DirectSum.toAddMonoid_of pack257 k x

theorem selectedV7257Recover (x : Geo257) (j : ℕ) :
    (blocks250 (norm257 x)).val j = at257 j x := by
  refine DirectSum.induction_on (motive := fun y : DirectSum ℕ Block248 =>
    (blocks250 (norm257 y)).val j = at257 j y) x ?_ ?_ ?_
  · change (blocks250 (norm257 0)).val j = at257 j 0
    rw [map_zero,map_zero]; rfl
  · intro k u
    change (blocks250 (norm257 (place257 k u))).val j = DirectSum.of Block248 k u j
    rw [selectedV7257Place]
    by_cases e : j = k
    · subst j
      rw [DirectSum.of_eq_same]
      exact (selectedV7251Block k u).1
    rw [DirectSum.of_eq_of_ne _ _ _ e]
    exact (selectedV7251Block k u).2 j e
  intro a b ha hb
  have add (u v : Geo257) : (blocks250 (norm257 (u + v))).val j =
      (blocks250 (norm257 u)).val j + (blocks250 (norm257 v)).val j := by
    rw [map_add,map_add]; rfl
  exact (add a b).trans (congrArg₂ (· + ·) ha hb)

theorem selectedV7257Faithful : Function.Injective norm257 := by
  intro x y h
  apply DFinsupp.ext
  intro j
  change at257 j x = at257 j y
  rw [← selectedV7257Recover,← selectedV7257Recover,h]

theorem selectedV7257Ord (n : ℕ) (u : H245 n) : ∃ x, norm257 x = ord251 n u := by
  have cases4 : (∃ k, n = 4*k) ∨ (∃ k, n = 4*k+2) ∨ (∃ k, n = 2*k+1) := by
    by_cases a : n%4 = 0
    · exact .inl ⟨n/4,by omega⟩
    by_cases b : n%4 = 2
    · exact .inr (.inl ⟨n/4,by omega⟩)
    exact .inr (.inr ⟨n/2,by omega⟩)
  rcases cases4 with ⟨k,rfl⟩|⟨k,rfl⟩|⟨k,rfl⟩
  · exact ⟨place257 k ((u,0),0,0),by rw [selectedV7257Place]; simp [block251]⟩
  · exact ⟨place257 k ((0,u),0,0),by rw [selectedV7257Place]; simp [block251]⟩
  exact ⟨0,by rw [selectedV7245Odd k u,map_zero,map_zero]⟩

theorem selectedV7257Twist (n : ℕ) (u : Twist247 n) : ∃ x, norm257 x = tw251 n u := by
  have cases4 : (∃ k, n = 4*k) ∨ (∃ k, n = 4*k+1) ∨ (∃ k, n = 4*k+2) ∨ (∃ k, n = 4*k+3) := by
    by_cases a : n%4 = 0
    · exact .inl ⟨n/4,by omega⟩
    by_cases b : n%4 = 1
    · exact .inr (.inl ⟨n/4,by omega⟩)
    by_cases c : n%4 = 2
    · exact .inr (.inr (.inl ⟨n/4,by omega⟩))
    exact .inr (.inr (.inr ⟨n/4,by omega⟩))
  rcases cases4 with ⟨k,rfl⟩|⟨k,rfl⟩|⟨k,rfl⟩|⟨k,rfl⟩
  · exact ⟨place257 k ((0,0),u,0),by rw [selectedV7257Place]; simp [block251]⟩
  · exact ⟨place257 k ((0,0),0,u),by rw [selectedV7257Place]; simp [block251]⟩
  · exact ⟨0,by rw [(selectedV7247Groups k).2.2.1.elim u 0,map_zero,map_zero]⟩
  exact ⟨0,by rw [(selectedV7247Groups k).2.2.2.elim u 0,map_zero,map_zero]⟩

theorem selectedV7257Realize (z : Atom251) : ∃ x, norm257 x = code251 z := by
  cases z with
  | base F => exact selectedV7257Ord _ (class245 _ F)
  | @twist m W =>
    cases m with
    | zero => exact ⟨0,map_zero _⟩
    | succ n => exact selectedV7257Twist n (cls247 n W)

def read257 (z : Atom251) := (selectedV7257Realize z).choose
theorem selectedV7257Read (z : Atom251) : norm257 (read257 z) = code251 z :=
  (selectedV7257Realize z).choose_spec

def value257 (l : List Atom251) : Geo257 := (l.map read257).sum

theorem selectedV7257Sum (l : List Atom251) : norm257 (value257 l) = sum251 l := by
  induction l with
  | nil => exact map_zero _
  | cons a l ih =>
    change norm257 (read257 a + value257 l) = code251 a + sum251 l
    rw [map_add,selectedV7257Read,ih]

theorem selectedV7257Block (k : ℕ) (x : Block248 k) :
    ∃ a b c d : Atom251, value257 [a,b,c,d] = place257 k x := by
  obtain ⟨p,r⟩ := QuotientAddGroup.mk'_surjective (cobound245 (4*k)) x.1.1
  obtain ⟨q,s⟩ := QuotientAddGroup.mk'_surjective (cobound245 (4*k+2)) x.1.2
  obtain ⟨u,t⟩ := QuotientAddGroup.mk'_surjective (bd247 (4*k)) x.2.1
  obtain ⟨v,w⟩ := QuotientAddGroup.mk'_surjective (bd247 (4*k+1)) x.2.2
  refine ⟨base p,base q,twist u,twist v,selectedV7257Faithful ?_⟩
  rw [selectedV7257Sum,selectedV7257Place,block251,← r,← s,← t,← w]
  change ord251 _ (class245 _ p) + (ord251 _ (class245 _ q) +
    (tw251 _ (cls247 _ u) + (tw251 _ (cls247 _ v) + 0))) =
    ord251 _ (class245 _ p) + ord251 _ (class245 _ q) +
      tw251 _ (cls247 _ u) + tw251 _ (cls247 _ v)
  abel

theorem selectedV7257Span : Function.Surjective value257 := by
  intro x
  refine DirectSum.induction_on (motive := fun y : DirectSum ℕ Block248 =>
    ∃ l, value257 l = y) x ⟨[],rfl⟩ ?_ ?_
  · intro k y
    obtain ⟨a,b,c,d,e⟩ := selectedV7257Block k y
    exact ⟨[a,b,c,d],e⟩
  rintro a b ⟨u,rfl⟩ ⟨v,rfl⟩
  exact ⟨u++v,by simp [value257]; rfl⟩

theorem selectedV7257NoExtra (l : List Atom251) : value257 l = 0 ↔ sum251 l = 0 := by
  rw [← selectedV7257Sum,← map_zero norm257,selectedV7257Faithful.eq_iff]

def reps257 (x : Geo257) := (selectedV7257Span x).choose
def cup257 (x y : Geo257) := value257 (cross251 (reps257 x) (reps257 y))
theorem selectedV7257Product (x y : Geo257) :
    norm257 (cup257 x y) = norm257 x * norm257 y := by
  rw [cup257,selectedV7257Sum,selectedV7251Cross,← selectedV7257Sum,← selectedV7257Sum]
  exact congrArg₂ (fun a b => norm257 a * norm257 b)
    (selectedV7257Span x).choose_spec (selectedV7257Span y).choose_spec

theorem selectedV7257AW (l r : List Atom251) :
    cup257 (value257 l) (value257 r) = value257 (cross251 l r) := by
  apply selectedV7257Faithful
  rw [selectedV7257Product,selectedV7257Sum,selectedV7257Sum,selectedV7257Sum,selectedV7251Cross]

instance : CommRing Geo257 where
  one := read257 u251
  mul := cup257
  one_mul x := by
    change cup257 (read257 u251) x = x
    apply selectedV7257Faithful
    rw [selectedV7257Product,selectedV7257Read,selectedV7251U,one_mul]
  mul_one x := by
    change cup257 x (read257 u251) = x
    apply selectedV7257Faithful
    rw [selectedV7257Product,selectedV7257Read,selectedV7251U,mul_one]
  mul_assoc x y z := by
    change cup257 (cup257 x y) z = cup257 x (cup257 y z)
    apply selectedV7257Faithful
    simp only [selectedV7257Product,mul_assoc]
  mul_comm x y := by
    change cup257 x y = cup257 y x
    apply selectedV7257Faithful
    rw [selectedV7257Product,selectedV7257Product,mul_comm]
  zero_mul x := by
    change cup257 0 x = 0
    apply selectedV7257Faithful
    rw [selectedV7257Product,map_zero,zero_mul]
  mul_zero x := by
    change cup257 x 0 = 0
    apply selectedV7257Faithful
    rw [selectedV7257Product,map_zero,mul_zero]
  left_distrib x y z := by
    change cup257 x (y+z) = cup257 x y + cup257 x z
    apply selectedV7257Faithful
    simp only [selectedV7257Product,map_add,mul_add]
  right_distrib x y z := by
    change cup257 (x+y) z = cup257 x z + cup257 y z
    apply selectedV7257Faithful
    simp only [selectedV7257Product,map_add,add_mul]

def geometric257 : Read256 Geo257 where
  val := read257
  unit := rfl
  respect := fun _ _ e => selectedV7257Faithful (by
    rw [selectedV7257Read,selectedV7257Read,selectedV7251Same e])
  scale := fun m x => selectedV7257Faithful (by
    rw [selectedV7257Read,selectedV7251Z,map_zsmul,selectedV7257Read])
  prod := by
    intro x y
    apply selectedV7257Faithful
    change norm257 (read257 _) = norm257 (cup257 _ _)
    rw [selectedV7257Product,selectedV7257Read,selectedV7257Read,selectedV7257Read]
    exact selectedV7251Product x y

theorem selectedV7257Generated (P : Subring Geo257) (h : ∀ z, geometric257.val z ∈ P)
    (x : Geo257) : x ∈ P := by
  obtain ⟨l,rfl⟩ := selectedV7257Span x
  induction l with
  | nil => exact P.zero_mem
  | cons z l ih => exact P.add_mem (h z) ih

theorem selectedV7257Ring :
    ∃ φ : Geo257 ≃+* Ring252, ∀ z, φ (read257 z) = normal252 (code251 z) :=
  selectedV7256NoExtra geometric257 selectedV7257Generated (fun l => (selectedV7257NoExtra l).mp)

theorem selectedV7257Coordinates (k : ℕ) (F : coc244 (4*k)) (G : coc244 (4*k+2))
    (U : signed247 (4*k+1)) (W : signed247 (4*k+2)) :
    read257 (base F) = place257 k ((class245 _ F,0),0,0) ∧
    read257 (base G) = place257 k ((0,class245 _ G),0,0) ∧
    read257 (twist U) = place257 k ((0,0),cls247 _ U,0) ∧
    read257 (twist W) = place257 k ((0,0),0,cls247 _ W) := by
  refine ⟨?_,?_,?_,?_⟩ <;> apply selectedV7257Faithful <;>
    rw [selectedV7257Read,selectedV7257Place] <;> simp [code251,block251]

theorem selectedV7257Vanishing (k : ℕ) (F : coc244 (2*k+1)) (Z : signed247 0)
    (U : signed247 (4*k+3)) (W : signed247 (4*k+4)) :
    read257 (base F) = 0 ∧ Z = 0 ∧ read257 (twist Z) = 0 ∧
    read257 (twist U) = 0 ∧ read257 (twist W) = 0 := by
  refine ⟨?_,selectedV7247Zero Z,?_,?_,?_⟩ <;> apply selectedV7257Faithful <;>
    rw [selectedV7257Read,map_zero,code251]
  · rw [selectedV7245Odd k (class245 _ F),map_zero]
  · rw [(selectedV7247Groups k).2.2.1.elim (cls247 (4*k+2) U) 0,map_zero]
  · rw [(selectedV7247Groups k).2.2.2.elim (cls247 (4*k+3) W) 0,map_zero]

theorem selectedV7257Generators (P : Subring Geo257)
    (hb : read257 b251 ∈ P) (hc : read257 c251 ∈ P) (hv : read257 v251 ∈ P) (x : Geo257) :
    x ∈ P := selectedV7257Generated P (selectedV7256Generate geometric257 P hb hc hv) x

theorem selectedV7257Relations :
    read257 b251 + read257 b251 = 0 ∧ read257 b251 ^ 3 = 0 ∧
    read257 b251 * read257 c251 = 0 ∧ read257 c251 ^ 2 = 4 * read257 v251 :=
  selectedV7256Relations geometric257

end Geometric

variable {X : TopCat.{0}} {n : ℕ}
section Excision
variable (A B : Set X)
def mask257 (B : Set X) (n : ℕ) : Ch231 X n →+ Ch231 X n := by
  classical
  exact extend231 fun s : Sim231 X n => if Set.range s ⊆ B then basis231 s else 0

theorem selectedV7257Mask (x : Ch231 X n) (h : x ∈ support256 X B n) :
    mask257 B n x = x := by
  have e : support256 X B n ≤ (mask257 B n - AddMonoidHom.id _).ker := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,a,rfl⟩
    change mask257 B n (basis231 s) - basis231 s = 0
    rw [mask257,selectedV7231Basis,if_pos a,sub_self]
  exact sub_eq_zero.mp (AddMonoidHom.mem_ker.mp (e h))

theorem selectedV7257Inside (x : Ch231 X n) (h : x ∈ support256 X A n) :
    mask257 B n x ∈ support256 X (A ∩ B) n := by
  have e : support256 X A n ≤ (support256 X (A ∩ B) n).comap (mask257 B n) := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,a,rfl⟩
    change mask257 B n (basis231 s) ∈ support256 X (A ∩ B) n
    rw [mask257,selectedV7231Basis]
    split
    · rename_i b
      exact AddSubgroup.subset_closure ⟨s,Set.subset_inter a b,rfl⟩
    exact AddSubgroup.zero_mem _
  exact e h

theorem selectedV7257Mono {U W : Set X} (a : U ⊆ W) :
    support256 X U n ≤ support256 X W n := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  exact AddSubgroup.subset_closure ⟨s,h.trans a,rfl⟩

theorem selectedV7257Intersect (n : ℕ) :
    support256 X A n ⊓ support256 X B n = support256 X (A ∩ B) n := by
  apply le_antisymm
  · intro x h
    have e := selectedV7257Inside A B x h.1
    rwa [selectedV7257Mask B x h.2] at e
  exact le_inf (selectedV7257Mono Set.inter_subset_left) (selectedV7257Mono Set.inter_subset_right)

def pair257 (A B : Set X) : Bool → Set X := fun b => if b then B else A

theorem selectedV7257Small (n : ℕ) :
    smallCh256 (pair257 A B) n = support256 X A n ⊔ support256 X B n := by
  apply le_antisymm
  · apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,⟨j,h⟩,rfl⟩
    cases j with
    | false => exact (le_sup_left : support256 X A n ≤ support256 X A n ⊔ support256 X B n) (AddSubgroup.subset_closure ⟨s,h,rfl⟩)
    | true => exact (le_sup_right : support256 X B n ≤ support256 X A n ⊔ support256 X B n) (AddSubgroup.subset_closure ⟨s,h,rfl⟩)
  apply sup_le
  · apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨s,h,rfl⟩
    exact AddSubgroup.subset_closure ⟨s,⟨false,h⟩,rfl⟩
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  exact AddSubgroup.subset_closure ⟨s,⟨true,h⟩,rfl⟩

theorem selectedV7257Split (x : Ch231 X n) (h : x ∈ smallCh256 (pair257 A B) n) :
    x - mask257 B n x ∈ support256 X A n ∧ mask257 B n x ∈ support256 X B n := by
  rw [selectedV7257Small] at h
  obtain ⟨a,ha,b,hb,rfl⟩ := AddSubgroup.mem_sup.mp h
  have e := selectedV7257Inside A B a ha
  rw [map_add,selectedV7257Mask B b hb,add_sub_add_right_eq_sub]
  exact ⟨(support256 X A n).sub_mem ha (selectedV7257Mono Set.inter_subset_left e),
    (support256 X B n).add_mem (selectedV7257Mono Set.inter_subset_right e) hb⟩

abbrev rel257 (T U : AddSubgroup (Ch231 X n)) := T ⧸ U.comap T.subtype
theorem selectedV7257Excision (n : ℕ) :
    Nonempty (rel257 (support256 X B n) (support256 X (A ∩ B) n) ≃+
      rel257 (smallCh256 (pair257 A B) n) (support256 X A n)) := by
  let S := smallCh256 (pair257 A B) n
  let U := support256 X A n
  let W := support256 X B n
  have i : W ≤ S := by unfold S; rw [selectedV7257Small]; exact le_sup_right
  let p := QuotientAddGroup.mk' (U.comap S.subtype)
  let f := p.comp (AddSubgroup.inclusion i)
  have ker : f.ker = (support256 X (A ∩ B) n).comap W.subtype := by
    ext x
    rw [AddMonoidHom.mem_ker]
    change p (AddSubgroup.inclusion i x) = 0 ↔ x.val ∈ support256 X (A ∩ B) n
    rw [← selectedV7257Intersect]
    change QuotientAddGroup.mk (AddSubgroup.inclusion i x) = (0 : rel257 S U) ↔ _
    rw [QuotientAddGroup.eq_zero_iff]
    exact ⟨fun a => ⟨a,x.property⟩,fun a => a.1⟩
  have onto : Function.Surjective f := by
    intro y
    obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (U.comap S.subtype) y
    obtain ⟨a,b⟩ := selectedV7257Split A B x.val x.property
    let z : W := ⟨_,b⟩
    refine ⟨z,?_⟩
    change p (AddSubgroup.inclusion i z) = p x
    symm
    rw [← sub_eq_zero,← map_sub]
    exact (QuotientAddGroup.eq_zero_iff _).mpr a
  change Nonempty ((W ⧸ (support256 X (A ∩ B) n).comap W.subtype) ≃+ rel257 S U)
  rw [← ker]
  exact ⟨QuotientAddGroup.quotientKerEquivOfSurjective f onto⟩

variable (a : IsOpen A) (b : IsOpen B) (c : ∀ x, x ∈ A ∨ x ∈ B)
include a b in
theorem selectedV7257Open (j : Bool) : IsOpen (pair257 A B j) := by
  cases j
  · exact a
  exact b
include c in
theorem selectedV7257Cover (x : X) : ∃ j, x ∈ pair257 A B j := by
  rcases c x with h|h
  · exact ⟨false,h⟩
  exact ⟨true,h⟩

def small257 (n : ℕ) := projection256 (pair257 A B) (selectedV7257Open A B a b)
  (selectedV7257Cover A B c) n
def excise257 (n : ℕ) := (mask257 B n).comp (small257 A B a b c n)

theorem selectedV7257Excise (x : Ch231 X n) :
    small257 A B a b c n x - excise257 A B a b c n x ∈ support256 X A n ∧
    excise257 A B a b c n x ∈ support256 X B n :=
  selectedV7257Split A B _ (selectedV7256Projection _ _ _ x)

theorem selectedV7257Chain (x : Ch231 X (n+1)) :
    boundary236 X n (excise257 A B a b c (n+1) x) -
      excise257 A B a b c n (boundary236 X n x) ∈ support256 X (A ∩ B) n := by
  obtain ⟨p,q⟩ := selectedV7257Excise A B a b c x
  obtain ⟨u,v⟩ := selectedV7257Excise A B a b c (boundary236 X n x)
  have d : boundary236 X n (small257 A B a b c (n+1) x -
      excise257 A B a b c (n+1) x) ∈ support256 X A n :=
    selectedV7256BoundarySupport A p
  have e : boundary236 X n (small257 A B a b c (n+1) x) =
      small257 A B a b c n (boundary236 X n x) := selectedV7256ProjectionD _ _ _ _
  rw [map_sub,e] at d
  rw [← selectedV7257Intersect]
  refine ⟨?_,(support256 X B n).sub_mem (selectedV7256BoundarySupport B q) v⟩
  have r := (support256 X A n).sub_mem u d
  rwa [sub_sub_sub_cancel_left] at r

theorem selectedV7257Glue (F G : Ch231 X n →+ ℤ)
    (same : ∀ x ∈ support256 X (A ∩ B) n, F x = G x) :
    ∃ L : Ch231 X n →+ ℤ, (∀ x ∈ support256 X A n, L x = F x) ∧
      (∀ x ∈ support256 X B n, L x = G x) ∧
      ∀ L' : Ch231 X n →+ ℤ, (∀ x ∈ support256 X A n, L' x = F x) →
      (∀ x ∈ support256 X B n, L' x = G x) →
      ∀ x ∈ smallCh256 (pair257 A B) n, L' x = L x := by
  let L := F + (G-F).comp (mask257 B n)
  have u (x) (hx : x ∈ support256 X A n) : L x = F x := by
    simp only [L,AddMonoidHom.add_apply,AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,
      same _ (selectedV7257Inside A B x hx),sub_self,add_zero]
  have v (x) (hx : x ∈ support256 X B n) : L x = G x := by
    simp only [L,AddMonoidHom.add_apply,AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,
      selectedV7257Mask B x hx]
    abel
  refine ⟨L,u,v,?_⟩
  intro L' i j x hx
  rw [selectedV7257Small] at hx
  obtain ⟨y,hy,z,hz,rfl⟩ := AddSubgroup.mem_sup.mp hx
  rw [map_add,map_add,i _ hy,j _ hz,u _ hy,v _ hz]

theorem selectedV7257Pair (x : Ch231 X n) (h : x ∈ support256 X A n) :
    excise257 A B a b c n x ∈ support256 X (A ∩ B) n :=
  selectedV7257Inside A B _ (selectedV7256ProjectionPair _ _ _ A x h)

theorem selectedV7257Retract (x : Ch231 X n) (h : x ∈ support256 X B n) :
    excise257 A B a b c n x = x := by
  have e : x ∈ smallCh256 (pair257 A B) n := by
    rw [selectedV7257Small]
    exact (le_sup_right : support256 X B n ≤ support256 X A n ⊔ support256 X B n) h
  unfold excise257 small257
  rw [AddMonoidHom.comp_apply,selectedV7256Fixed _ _ _ _ e,selectedV7257Mask B x h]

theorem selectedV7257Onto (x : Ch231 X (n+1)) (h : boundary236 X n x ∈ support256 X A n) :
    boundary236 X n (excise257 A B a b c (n+1) x) ∈ support256 X (A ∩ B) n ∧
    ∃ w : Ch231 X (n+2), x - excise257 A B a b c (n+1) x - boundary236 X (n+1) w ∈
      support256 X A (n+1) := by
  have e := (support256 X (A ∩ B) n).add_mem (selectedV7257Chain A B a b c x)
    (selectedV7257Pair A B a b c _ h)
  rw [sub_add_cancel] at e
  let V := pair257 A B
  let o := selectedV7257Open A B a b
  let d := selectedV7257Cover A B c
  refine ⟨e,K256 V o d (n+1) x,?_⟩
  have t := selectedV7256RelativeHom V o d x
  have k := selectedV7256KSupport V o d A h
  have u := (selectedV7257Excise A B a b c x).1
  change x - small257 A B a b c (n+1) x = _ at t
  rw [show x - excise257 A B a b c (n+1) x - boundary236 X (n+1) (K256 V o d (n+1) x) =
    (x - small257 A B a b c (n+1) x - boundary236 X (n+1) (K256 V o d (n+1) x)) +
    (small257 A B a b c (n+1) x - excise257 A B a b c (n+1) x) by abel,t,add_sub_cancel_left]
  exact (support256 X A (n+1)).add_mem k u

include a b c in
theorem selectedV7257Reflect (x : Ch231 X n) (hx : x ∈ support256 X B n)
    (w : Ch231 X (n+1)) (h : x - boundary236 X n w ∈ support256 X A n) :
    ∃ z ∈ support256 X B (n+1), x - boundary236 X n z ∈ support256 X (A ∩ B) n := by
  refine ⟨_,(selectedV7257Excise A B a b c w).2,?_⟩
  have e := selectedV7257Pair A B a b c _ h
  rw [map_sub,selectedV7257Retract A B a b c x hx] at e
  have u := (support256 X (A ∩ B) n).sub_mem e (selectedV7257Chain A B a b c w)
  rwa [sub_sub_sub_cancel_right] at u


include a b c in
theorem selectedV7257RelativeGlue (D : Set X) (F G : Ch231 X n →+ ℤ)
    (same : ∀ x ∈ support256 X (A ∩ B) n, F x = G x)
    (f : support256 X (D ∩ A) n ≤ F.ker) (g : support256 X (D ∩ B) n ≤ G.ker)
    (df : support256 X A (n+1) ≤ (F.comp (boundary236 X n)).ker)
    (dg : support256 X B (n+1) ≤ (G.comp (boundary236 X n)).ker) :
    ∃ L : Ch231 X n →+ ℤ, (∀ x ∈ support256 X A n, L x = F x) ∧
      (∀ x ∈ support256 X B n, L x = G x) ∧ support256 X D n ≤ L.ker ∧
      ∀ z, L (boundary236 X n z) = 0 := by
  obtain ⟨T,u,v,_⟩ := selectedV7257Glue A B F G same
  let V := pair257 A B
  let o := selectedV7257Open A B a b
  let d := selectedV7257Cover A B c
  refine ⟨T.comp (projection256 V o d n),?_,?_,?_,?_⟩
  · intro x hx
    have e : x ∈ smallCh256 V n := by
      unfold V
      rw [selectedV7257Small]
      exact (le_sup_left : support256 X A n ≤ support256 X A n ⊔ support256 X B n) hx
    rw [AddMonoidHom.comp_apply,selectedV7256Fixed _ _ _ _ e,u x hx]
  · intro x hx
    have e : x ∈ smallCh256 V n := by
      unfold V
      rw [selectedV7257Small]
      exact (le_sup_right : support256 X B n ≤ support256 X A n ⊔ support256 X B n) hx
    rw [AddMonoidHom.comp_apply,selectedV7256Fixed _ _ _ _ e,v x hx]
  · intro x hx
    let y := projection256 V o d n x
    have hy : y ∈ support256 X D n := selectedV7256ProjectionPair V o d D x hx
    obtain ⟨i,j⟩ := selectedV7257Split A B y (selectedV7256Projection V o d x)
    have k := selectedV7257Inside D B y hy
    have m : y - mask257 B n y ∈ support256 X (D ∩ A) n := by
      rw [← selectedV7257Intersect]
      exact ⟨(support256 X D n).sub_mem hy (selectedV7257Mono Set.inter_subset_left k),i⟩
    have t := u _ i
    rw [map_sub,v _ j,AddMonoidHom.mem_ker.mp (g k),sub_zero,AddMonoidHom.mem_ker.mp (f m)] at t
    exact t
  intro z
  rw [AddMonoidHom.comp_apply,← selectedV7256ProjectionD]
  have h := selectedV7256Projection V o d z
  change projection256 (pair257 A B) o d (n+1) z ∈ smallCh256 (pair257 A B) (n+1) at h
  change T (boundary236 X n (projection256 (pair257 A B) o d (n+1) z)) = 0
  rw [selectedV7257Small] at h
  obtain ⟨x,hx,y,hy,e⟩ := AddSubgroup.mem_sup.mp h
  rw [← e,map_add,map_add,u _ (selectedV7256BoundarySupport A hx),
    v _ (selectedV7256BoundarySupport B hy)]
  exact (congrArg₂ (· + ·) (AddMonoidHom.mem_ker.mp (df hx))
    (AddMonoidHom.mem_ker.mp (dg hy))).trans (zero_add _)

end Excision

section Tower
abbrev All257 (X : TopCat.{0}) := ∀ n, Ch231 X n →+ ℤ
def diff257 (X : TopCat.{0}) : All257 X →+ All257 X where
  toFun F := fun n => match n with
    | 0 => 0
    | k+1 => (F k).comp (boundary236 X k)
  map_zero' := by funext n; cases n <;> rfl
  map_add' := by intro F G; funext n; cases n <;> rfl

def van257 (A : Set X) : AddSubgroup (All257 X) where
  carrier := {F | ∀ n, support256 X A n ≤ (F n).ker}
  zero_mem' := fun _ _ _ => rfl
  add_mem' := by
    intro F G f g n x hx
    change F n x + G n x = 0
    rw [AddMonoidHom.mem_ker.mp (f n hx),AddMonoidHom.mem_ker.mp (g n hx),add_zero]
  neg_mem' := by
    intro F f n x hx
    change -(F n x) = 0
    rw [AddMonoidHom.mem_ker.mp (f n hx),neg_zero]

variable (A : ℤ → Set X) (ha : Monotone A)
def tower257 : Tower245 (All257 X) where
  level i := van257 (A i)
  lower := fun _ _ e _ h n _ hx => h n (selectedV7257Mono (ha e) hx)
  delta := diff257 X
  square := by
    intro F
    funext n
    match n with
    | 0 => rfl
    | 1 => rfl
    | k+2 =>
      apply AddMonoidHom.ext
      intro x
      change F k (boundary236 X k (boundary236 X (k+1) x)) = 0
      rw [selectedV7236Complex,map_zero]
  preserves := by
    intro i F h n x hx
    cases n with
    | zero => rfl
    | succ n => exact h n (selectedV7256BoundarySupport (A i) hx)

variable {J : Type} (V : J → Set X) (a : ∀ j, IsOpen (V j)) (c : ∀ x, ∃ j, x ∈ V j)
def project257 : FilterMap245 (tower257 A ha) (tower257 A ha) where
  f := {
    toFun := fun F n => (F n).comp (projection256 V a c n)
    map_zero' := rfl
    map_add' := fun _ _ => rfl }
  levels := fun i _ h n _ hx => h n (selectedV7256ProjectionPair V a c (A i) _ hx)
  chain := by
    intro F
    funext n
    cases n with
    | zero => rfl
    | succ n =>
      apply AddMonoidHom.ext
      intro x
      exact congrArg (F n) (selectedV7256ProjectionD V a c x)

def H257 : All257 X →+ All257 X where
  toFun F n := -((F (n+1)).comp (K256 V a c n))
  map_zero' := by funext n; apply AddMonoidHom.ext; intro x; exact neg_zero
  map_add' := by
    intro F G
    funext n
    apply AddMonoidHom.ext
    intro x
    exact neg_add _ _

theorem selectedV7257Idem (F : All257 X) :
    (project257 A ha V a c).f ((project257 A ha V a c).f F) =
      (project257 A ha V a c).f F := by
  funext n
  apply AddMonoidHom.ext
  intro x
  exact congrArg (F n) (selectedV7256Fixed V a c _ (selectedV7256Projection V a c x))

theorem selectedV7257Hom (F : All257 X) :
    (project257 A ha V a c).f F - F =
      diff257 X (H257 V a c F) + H257 V a c (diff257 X F) := by
  funext n
  apply AddMonoidHom.ext
  intro x
  cases n with
  | zero =>
    change F 0 (projection256 V a c 0 x) - F 0 x =
      0 + -(F 0 (boundary236 X 0 (K256 V a c 0 x)))
    have k : K256 V a c 0 x = 0 := AddMonoidHom.mem_ker.mp
      (selectedV7256FixedK V a c (selectedV7256Points V c x))
    rw [selectedV7256Fixed V a c _ (selectedV7256Points V c x),k,map_zero,map_zero]
    abel
  | succ n =>
    change F (n+1) (projection256 V a c (n+1) x) - F (n+1) x =
      -(F (n+1) (K256 V a c n (boundary236 X n x))) +
      -(F (n+1) (boundary236 X (n+1) (K256 V a c (n+1) x)))
    have e := congrArg (F (n+1)) (selectedV7256RelativeHom V a c x)
    rw [map_sub,map_add] at e
    omega

theorem selectedV7257Keep (i : ℤ) (F : All257 X) (h : F ∈ van257 (A i)) :
    H257 V a c F ∈ van257 (A i) := by
  intro n x hx
  change -(F (n+1) (K256 V a c n x)) = 0
  rw [AddMonoidHom.mem_ker.mp (h (n+1) (selectedV7256KSupport V a c (A i) hx)),neg_zero]

theorem selectedV7257SplitMap (x : (project257 A ha V a c).f.range) :
    (project250 (project257 A ha V a c)).f ((include250 (project257 A ha V a c)).f x) = x := by
  obtain ⟨y,h⟩ := x.property
  apply Subtype.ext
  change (project257 A ha V a c).f x.val = x.val
  rw [← h]
  exact selectedV7257Idem A ha V a c y

theorem selectedV7257Layer (i : ℤ) :
    layer249 (project250 (project257 A ha V a c)) (include250 (project257 A ha V a c)) i := by
  refine ⟨H257 V a c,selectedV7257Keep A V a c i,selectedV7257Keep A V a c (i+1),?_⟩
  intro F _
  change (project257 A ha V a c).f F - F - diff257 X (H257 V a c F) -
    H257 V a c (diff257 X F) ∈ van257 (A (i+1))
  rw [selectedV7257Hom,add_sub_cancel_left,sub_self]
  exact AddSubgroup.zero_mem _

theorem selectedV7257Fill (i : ℤ) :
    fill253 (project250 (project257 A ha V a c)) i :=
  selectedV7253Kernel _ _ i (selectedV7257SplitMap A ha V a c)
    (selectedV7257Layer A ha V a c i)

theorem selectedV7257Exact (i : ℤ) :
    coneExact253 (project250 (project257 A ha V a c)) i := by
  apply selectedV7253Local
  · intro y h
    refine ⟨_,(include250 (project257 A ha V a c)).levels _ _ h,?_⟩
    rw [selectedV7257SplitMap,sub_self]
    exact AddSubgroup.zero_mem _
  exact selectedV7257Fill A ha V a c i

theorem selectedV7257Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower257 A ha) r i ≃+ Page245 (image250 (project257 A ha V a c)) r i,
      (∀ i x, e i x = pageMap245 (project250 (project257 A ha V a c)) r i x) ∧
      ∀ i x, pageD245 _ r i (e i x) = e (i+r+1) (pageD245 _ r i x) :=
  selectedV7253Pages _ (selectedV7257Exact A ha V a c) r

def skeletal257 (p : X → Real252) (i : ℤ) : Set X :=
  {x | 0 < i ∧ p x ∈ layer252 (i-1).toNat}
theorem selectedV7257Skeletal (p : X → Real252) : Monotone (skeletal257 p) := by
  intro i j e x hx
  refine ⟨lt_of_lt_of_le hx.1 e,?_⟩
  obtain ⟨w,r,t⟩ := (selectedV7251Short (i-1).toNat (show {z : Bar251 // ∃ m b t, baseMap251 m b t = z} from p x).val).mp hx.2
  exact (selectedV7251Short (j-1).toNat (show {z : Bar251 // ∃ m b t, baseMap251 m b t = z} from p x).val).mpr ⟨w,by omega,t⟩
end Tower

section SmallCochains
variable {J : Type} (V : J → Set X)
abbrev Small257 := ∀ n, (smallCh256 V n) →+ ℤ
def bd257 (n : ℕ) : smallCh256 V (n+1) →+ smallCh256 V n :=
  ((boundary236 X n).comp (smallCh256 V (n+1)).subtype).codRestrict _
    (fun x => selectedV7256SmallBoundary V x.property)
def smallDiff257 : Small257 V →+ Small257 V where
  toFun F := fun n => match n with
    | 0 => 0
    | k+1 => (F k).comp (bd257 V k)
  map_zero' := by funext n; cases n <;> rfl
  map_add' := by intro F G; funext n; cases n <;> rfl

def localLevel257 (B : Set X) : AddSubgroup (Small257 V) where
  carrier := {F | ∀ n (x : smallCh256 V n), x.val ∈ support256 X B n → F n x = 0}
  zero_mem' := fun _ _ _ => rfl
  add_mem' := by
    intro F G f g n x hx
    change F n x + G n x = 0
    rw [f n x hx,g n x hx,add_zero]
  neg_mem' := by
    intro F f n x hx
    change -(F n x) = 0
    rw [f n x hx,neg_zero]

variable (A : ℤ → Set X) (ha : Monotone A)
def localTower257 : Tower245 (Small257 V) where
  level i := localLevel257 V (A i)
  lower := fun _ _ e _ h n x hx => h n x (selectedV7257Mono (ha e) hx)
  delta := smallDiff257 V
  square := by
    intro F
    funext n
    match n with
    | 0 => rfl
    | 1 => rfl
    | k+2 =>
      apply AddMonoidHom.ext
      intro x
      change F k (bd257 V k (bd257 V (k+1) x)) = 0
      have e : bd257 V k (bd257 V (k+1) x) = 0 := Subtype.ext (selectedV7236Complex x.val)
      rw [e,map_zero]
  preserves := by
    intro i F h n x hx
    cases n with
    | zero => rfl
    | succ n => exact h n (bd257 V n x) (selectedV7256BoundarySupport (A i) hx)

def restrict257 : FilterMap245 (tower257 A ha) (localTower257 V A ha) where
  f := {
    toFun := fun F n => (F n).comp (smallCh256 V n).subtype
    map_zero' := rfl
    map_add' := fun _ _ => rfl }
  levels := fun _ _ h n _ hx => AddMonoidHom.mem_ker.mp (h n hx)
  chain := by intro F; funext n; cases n <;> rfl

variable (a : ∀ j, IsOpen (V j)) (c : ∀ x, ∃ j, x ∈ V j)
def projSmall257 (n : ℕ) : Ch231 X n →+ smallCh256 V n :=
  (projection256 V a c n).codRestrict _ (selectedV7256Projection V a c)

def extend257 : FilterMap245 (localTower257 V A ha) (tower257 A ha) where
  f := {
    toFun := fun F n => (F n).comp (projSmall257 V a c n)
    map_zero' := rfl
    map_add' := fun _ _ => rfl }
  levels := fun i _ h n x hx => h n (projSmall257 V a c n x)
    (selectedV7256ProjectionPair V a c (A i) x hx)
  chain := by
    intro F
    funext n
    cases n with
    | zero => rfl
    | succ n =>
      apply AddMonoidHom.ext
      intro x
      exact congrArg (F n) (show bd257 V n (projSmall257 V a c (n+1) x) =
        projSmall257 V a c n (boundary236 X n x) from Subtype.ext (selectedV7256ProjectionD V a c x))

theorem selectedV7257Lift (F : Small257 V) :
    (restrict257 V A ha).f ((extend257 V A ha a c).f F) = F := by
  funext n
  apply AddMonoidHom.ext
  intro x
  exact congrArg (F n) (show projSmall257 V a c n x.val = x from
    Subtype.ext (selectedV7256Fixed V a c x.val x.property))

theorem selectedV7257Contraction (i : ℤ) :
    layer249 (restrict257 V A ha) (extend257 V A ha a c) i := by
  refine ⟨H257 V a c,selectedV7257Keep A V a c i,selectedV7257Keep A V a c (i+1),?_⟩
  intro F _
  change (project257 A ha V a c).f F - F - diff257 X (H257 V a c F) -
    H257 V a c (diff257 X F) ∈ van257 (A (i+1))
  rw [selectedV7257Hom,add_sub_cancel_left,sub_self]
  exact AddSubgroup.zero_mem _

include a c in
theorem selectedV7257Kernel (i : ℤ) : fill253 (restrict257 V A ha) i :=
  selectedV7253Kernel _ _ i (selectedV7257Lift V A ha a c)
    (selectedV7257Contraction V A ha a c i)

include a c in
theorem selectedV7257Compare (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower257 A ha) r i ≃+ Page245 (localTower257 V A ha) r i,
      (∀ i x, e i x = pageMap245 (restrict257 V A ha) r i x) ∧
      ∀ i x, pageD245 (localTower257 V A ha) r i (e i x) =
        e (i+r+1) (pageD245 (tower257 A ha) r i x) := by
  apply selectedV7253Pages
  intro i
  apply selectedV7253Local
  · intro y hy
    refine ⟨_,(extend257 V A ha a c).levels _ _ hy,?_⟩
    rw [selectedV7257Lift,sub_self]
    exact AddSubgroup.zero_mem _
  exact selectedV7257Kernel V A ha a c i

include a c in
theorem selectedV7257Serre (p : X → Real252) (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower257 (skeletal257 p) (selectedV7257Skeletal p)) r i ≃+
      Page245 (localTower257 V (skeletal257 p) (selectedV7257Skeletal p)) r i,
      (∀ i x, e i x = pageMap245 (restrict257 V (skeletal257 p) (selectedV7257Skeletal p)) r i x) ∧
      ∀ i x, pageD245 (localTower257 V (skeletal257 p) (selectedV7257Skeletal p)) r i (e i x) =
        e (i+r+1) (pageD245 (tower257 (skeletal257 p) (selectedV7257Skeletal p)) r i x) :=
  selectedV7257Compare V _ _ a c r
end SmallCochains

section Bar
inductive SimMove257 : Word251 → Word251 → Prop where
  | zero (l : Word251) (a : Bool) (t : Word251) :
      SimMove257 (l ++ (a,0)::t) (l ++ t)
  | join (l : Word251) (a : Bool) (x y : ℝ) (hx : 0 < x) (hy : 0 < y) (t : Word251) :
      SimMove257 (l ++ (a,x)::(a,y)::t) (l ++ (a,x+y)::t)
  | flip (w : Word251) : SimMove257 (turn253 w) w

abbrev path257 := Relation.EqvGen SimMove257
def positive257 (w : Word251) := ∀ z ∈ w, 0 < z.2
def strip257 : Word251 → Word251
  | [] => []
  | z::l => if 0 < z.2 then z::strip257 l else strip257 l

theorem selectedV7257Strip (l t : Word251) :
    strip257 (l ++ t) = strip257 l ++ strip257 t := by
  induction l with
  | nil => rfl
  | cons z l ih =>
    by_cases h : 0 < z.2 <;> simp [strip257,h,ih]

theorem selectedV7257Turn (w : Word251) :
    strip257 (turn253 w) = turn253 (strip257 w) := by
  induction w with
  | nil => rfl
  | cons z w ih =>
    change strip257 ((!z.1,z.2)::turn253 w) = _
    rw [strip257,strip257,ih]
    split <;> rfl

theorem selectedV7257Sound {x y : Word251} (h : path257 x y) :
    point251 (strip257 x) = point251 (strip257 y) := by
  induction h with
  | rel _ _ e =>
    cases e with
    | zero l a t => simp [selectedV7257Strip,strip257]
    | join l a u v hu hv t =>
      simp only [selectedV7257Strip,strip257,if_pos hu,if_pos hv,if_pos (add_pos hu hv)]
      exact Quot.sound (Move251.join _ _ _ _ _)
    | flip w =>
      rw [selectedV7257Turn]
      exact Quot.sound (Move251.flip _)
  | refl => rfl
  | symm _ _ _ ih => exact ih.symm
  | trans _ _ _ _ _ ih jh => exact ih.trans jh

theorem selectedV7257Positive (l : List Bool) (w : ℕ → ℝ) :
    positive257 (weighted251 l w) := by
  induction l generalizing w with
  | nil => simp [weighted251,positive257]
  | cons a l ih =>
    rw [weighted251]
    split
    · rename_i h
      intro z hz
      rcases List.mem_cons.mp hz with rfl|e
      · exact h
      exact ih _ _ e
    exact ih _

theorem selectedV7257Clean (w : Word251) (h : positive257 w) :
    strip257 w = w ∧ positive257 (reduce253 w) := by
  induction w with
  | nil => exact ⟨rfl,h⟩
  | cons z w ih =>
    have a := h z (by simp)
    obtain ⟨b,c⟩ := ih (fun _ e => h _ (List.mem_cons_of_mem _ e))
    refine ⟨by rw [strip257,if_pos a,b],?_⟩
    rw [reduce253]
    cases e : reduce253 w with
    | nil => simpa [cons253,positive257] using a
    | cons y t =>
      rw [e] at c
      have d := c y (by simp)
      rw [cons253]
      split
      · intro u hu
        rcases List.mem_cons.mp hu with rfl|k
        · exact add_pos a d
        exact c _ (List.mem_cons_of_mem _ k)
      intro u hu
      rcases List.mem_cons.mp hu with rfl|k
      · exact a
      exact c _ k

theorem selectedV7257Reduce (w l : Word251) (h : positive257 w) :
    path257 (l ++ w) (l ++ reduce253 w) := by
  induction w generalizing l with
  | nil => exact .refl _
  | cons x w ih =>
    obtain ⟨a,b⟩ := x
    have p : 0 < b := h (a,b) (by simp)
    have q : positive257 w := fun _ e => h _ (List.mem_cons_of_mem _ e)
    have r := (selectedV7257Clean w q).2
    have e : path257 (l ++ (a,b)::w) (l ++ (a,b)::reduce253 w) := by
      simpa only [List.append_assoc,List.singleton_append] using ih (l ++ [(a,b)]) q
    refine .trans _ _ _ e ?_
    rw [reduce253]
    cases k : reduce253 w with
    | nil => exact .refl _
    | cons y t =>
      obtain ⟨c,d⟩ := y
      rw [k] at r
      by_cases g : a = c
      · subst c
        simp only [cons253,↓reduceIte]
        exact .rel _ _ (.join l a b d p (r (a,d) (by simp)) t)
      simp only [cons253,if_neg g]
      exact .refl _

theorem selectedV7257Nerve (x y : Cell256) :
    path257 (word256 x) (word256 y) ↔ read256 x = read256 y := by
  have a : positive257 (word256 x) := selectedV7257Positive _ _
  have b : positive257 (word256 y) := selectedV7257Positive _ _
  rw [selectedV7256Identify]
  constructor
  · intro h
    have e := selectedV7257Sound h
    rw [(selectedV7257Clean _ a).1,(selectedV7257Clean _ b).1] at e
    exact (selectedV7253Orbit _ _).mp e
  intro h
  have u : path257 (word256 x) (reduce253 (word256 x)) := selectedV7257Reduce _ [] a
  have v : path257 (word256 y) (reduce253 (word256 y)) := selectedV7257Reduce _ [] b
  refine .trans _ _ _ u (.trans _ _ _ ?_ (.symm _ _ v))
  rcases h with e|e
  · rw [e]; exact .refl _
  rw [e]; exact .rel _ _ (.flip _)
end Bar

section Squares
variable {Z : Type} [TopologicalSpace Z] {p q : ℕ}
structure Square257 (Z : Type) [TopologicalSpace Z] (n : ℕ) where
  source : Tree254 Z n
  left : Tree254 Z n
  right : Tree254 Z n
  target : Tree254 Z n
  first : Step255 source left
  second : Step255 source right
  third : Step255 left target
  fourth : Step255 right target

def swap257 (a : Fin (q+1)) {x u : Tree254 Z p} {y v : Tree254 Z q}
    (h : Step255 x u) (k : Step255 y v) : Square257 Z (p+q) :=
  ⟨.insertAt a x y,.insertAt a u y,.insertAt a x v,.insertAt a u v,
   .left a y h,.right a x k,.right a u k,.left a v h⟩

theorem selectedV7257Square (s : Square257 Z n) :
    eval254 s.source = eval254 s.left ∧ eval254 s.left = eval254 s.target ∧
    eval254 s.source = eval254 s.right ∧ eval254 s.right = eval254 s.target :=
  ⟨selectedV7255Eval s.first,selectedV7255Eval s.third,selectedV7255Eval s.second,
    selectedV7255Eval s.fourth⟩

theorem selectedV7257Boundary (a : Fin (q+1)) (hp : 0 < p) (hq : 0 < q)
    {x u : Tree254 Z p} {y v : Tree254 Z q} (h : Step255 x u) (k : Step255 y v)
    (z : Z) : seamMark253 a.val p ∈ graph253 (eval254 (swap257 a h k).target z) := by
  change seamMark253 a.val p ∈ graph253 (graft253 a (eval254 u z) (eval254 v z))
  rw [selectedV7253Graft,if_pos hp,if_pos hq]
  exact Set.mem_insert _ _
end Squares

#print axioms selectedV7257Place
#print axioms selectedV7257Recover
#print axioms selectedV7257Faithful
#print axioms selectedV7257Ord
#print axioms selectedV7257Twist
#print axioms selectedV7257Realize
#print axioms selectedV7257Read
#print axioms selectedV7257Sum
#print axioms selectedV7257Block
#print axioms selectedV7257Span
#print axioms selectedV7257NoExtra
#print axioms selectedV7257Product
#print axioms selectedV7257AW
#print axioms selectedV7257Generated
#print axioms selectedV7257Ring
#print axioms selectedV7257Coordinates
#print axioms selectedV7257Vanishing
#print axioms selectedV7257Generators
#print axioms selectedV7257Relations
#print axioms selectedV7257Mask
#print axioms selectedV7257Inside
#print axioms selectedV7257Mono
#print axioms selectedV7257Intersect
#print axioms selectedV7257Small
#print axioms selectedV7257Split
#print axioms selectedV7257Excision
#print axioms selectedV7257Open
#print axioms selectedV7257Cover
#print axioms selectedV7257Excise
#print axioms selectedV7257Chain
#print axioms selectedV7257Glue
#print axioms selectedV7257Pair
#print axioms selectedV7257Retract
#print axioms selectedV7257Onto
#print axioms selectedV7257Reflect
#print axioms selectedV7257RelativeGlue
#print axioms selectedV7257Idem
#print axioms selectedV7257Hom
#print axioms selectedV7257Keep
#print axioms selectedV7257SplitMap
#print axioms selectedV7257Layer
#print axioms selectedV7257Fill
#print axioms selectedV7257Exact
#print axioms selectedV7257Pages
#print axioms selectedV7257Skeletal
#print axioms selectedV7257Lift
#print axioms selectedV7257Contraction
#print axioms selectedV7257Kernel
#print axioms selectedV7257Compare
#print axioms selectedV7257Serre
#print axioms selectedV7257Strip
#print axioms selectedV7257Turn
#print axioms selectedV7257Sound
#print axioms selectedV7257Positive
#print axioms selectedV7257Clean
#print axioms selectedV7257Reduce
#print axioms selectedV7257Nerve
#print axioms selectedV7257Square
#print axioms selectedV7257Boundary
end
end KUOS.Architecture.QiC60KanV7257
