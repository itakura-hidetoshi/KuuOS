import KUOS.Architecture.QiC60KanV7_269

/-! Relative prisms, filtered neighborhoods and lifted cochain comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7270
open KUOS.Architecture.QiC60KanV7269
open KUOS.Architecture.QiC60KanV7268
open KUOS.Architecture.QiC60KanV7267
open KUOS.Architecture.QiC60KanV7266
open KUOS.Architecture.QiC60KanV7265
open KUOS.Architecture.QiC60KanV7264
open KUOS.Architecture.QiC60KanV7263
open KUOS.Architecture.QiC60KanV7262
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

open KUOS.Architecture.QiC60KanV7239 KUOS.Architecture.QiC60KanV7223
open Homeomorph
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "M₀" => _root_.stdSimplex.map

section Prism
variable {X Y : TopCat.{0}}

theorem selectedV7270Zero (H : C(Cylinder231 0,X)) (s t : Sim231 X 0)
    (a : ∀ z, H (0,z) = s z) (b : ∀ z, H (1,z) = t z) :
    boundary236 X 0 (prism239 H) = basis231 t - basis231 s := by
  have top : slab239 H 0 = t := by
    have e : (cut239 0 : Fin (1) →o Fin 2) = OrderHom.const _ 1 := by
      apply OrderHom.ext; funext i; simp [cut239]
    unfold slab239
    rw [Fin.val_zero,e]
    apply ContinuousMap.ext; intro z
    change H (J (M₀ (OrderHom.const (Fin (1)) (1:Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one,b]
  have bot : slab239 H (Fin.last _) = s := by
    have e : (cut239 1 : Fin (1) →o Fin 2) = OrderHom.const _ 0 := by
      apply OrderHom.ext; funext i; simp [cut239]
    unfold slab239
    rw [Fin.val_last,e]
    apply ContinuousMap.ext; intro z
    change H (J (M₀ (OrderHom.const (Fin (1)) (0:Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero,a]
  have l : face231 (tile239 H 0) 0 = t := (selectedV7239Middle H 0).1.trans top
  have r : face231 (tile239 H 0) 1 = s := (selectedV7239Middle H 0).2.trans bot
  simp [prism239,boundary236,selectedV7231Basis,Fin.sum_univ_two,l,r,sub_eq_add_neg]

theorem selectedV7270Push (f : C(X,Y)) (x : Ch231 X (n+1)) :
    boundary236 Y n (push236 f (n+1) x) = push236 f n (boundary236 X n x) := by
  have a : (boundary236 Y n).comp (push236 f (n+1)) =
      (push236 f n).comp (boundary236 X n) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,push236,boundary236,selectedV7231Basis,map_sum,map_zsmul]
    rfl
  exact DFunLike.congr_fun a x

theorem selectedV7270Support (f : C(X,Y)) {A : Set X} {B : Set Y} (e : Set.MapsTo f A B) :
    support256 X A n ≤ (support256 Y B n).comap (push236 f n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  change push236 f n (basis231 s) ∈ support256 Y B n
  rw [push236,selectedV7231Basis]
  apply AddSubgroup.subset_closure
  refine ⟨f.comp s,?_,rfl⟩
  rintro _ ⟨z,rfl⟩
  exact e (h ⟨z,rfl⟩)

def track270 (H : C(X × I,X)) (s : Sim231 X n) : C(Cylinder231 n,X) :=
  ⟨fun z => H (s z.2,z.1),H.continuous.comp ((s.continuous.comp continuous_snd).prodMk continuous_fst)⟩

def sweep270 (H : C(X × I,X)) (n : ℕ) : Ch231 X n →+ Ch231 X (n+1) :=
  extend231 fun s => prism239 (track270 H s)

theorem selectedV7270Stay (H : C(X × I,X)) (A : Set X)
    (e : ∀ x ∈ A, ∀ t, H (x,t) ∈ A) :
    support256 X A n ≤ (support256 X A (n+1)).comap (sweep270 H n) := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ ⟨s,h,rfl⟩
  change sweep270 H n (basis231 s) ∈ support256 X A (n+1)
  rw [sweep270,selectedV7231Basis,prism239]
  apply AddSubgroup.sum_mem
  intro i _
  apply AddSubgroup.zsmul_mem
  apply AddSubgroup.subset_closure
  refine ⟨tile239 (track270 H s) i,?_,rfl⟩
  rintro _ ⟨z,rfl⟩
  exact e _ (h ⟨M₀ (drop239 i) z,rfl⟩) (J (M₀ (cut239 (i.val+1)) z))

variable (H : C(X × I,X)) (f : C(X,X)) (a : ∀ x, H (x,0) = x) (b : ∀ x, H (x,1) = f x)
include a b

theorem selectedV7270Start (x : Ch231 X 0) :
    boundary236 X 0 (sweep270 H 0 x) = push236 f 0 x - x := by
  have e : (boundary236 X 0).comp (sweep270 H 0) = push236 f 0 - AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,sweep270,push236,selectedV7231Basis,
      AddMonoidHom.sub_apply,AddMonoidHom.id_apply]
    exact selectedV7270Zero (track270 H s) s (f.comp s) (fun z => a _) (fun z => b _)
  exact DFunLike.congr_fun e x

theorem selectedV7270Prism (x : Ch231 X (n+1)) :
    boundary236 X (n+1) (sweep270 H (n+1) x) =
      push236 f (n+1) x - x - sweep270 H n (boundary236 X n x) := by
  have e : (boundary236 X (n+1)).comp (sweep270 H (n+1)) =
      push236 f (n+1) - AddMonoidHom.id _ - (sweep270 H n).comp (boundary236 X n) := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,sweep270,push236,selectedV7231Basis,
      AddMonoidHom.sub_apply,AddMonoidHom.id_apply]
    rw [selectedV7239Prism (track270 H s) s (f.comp s) (fun z => a _) (fun z => b _)]
    simp only [boundary236,selectedV7231Basis,map_sum,map_zsmul]
    rfl
  exact DFunLike.congr_fun e x

theorem selectedV7270Relative (A : Set X) (stay : ∀ x ∈ A, ∀ t, H (x,t) ∈ A)
    (stop : ∀ x, f x ∈ A) (x : Ch231 X (n+1))
    (h : boundary236 X n x ∈ support256 X A n) :
    ∃ y : Ch231 X (n+2), x - boundary236 X (n+1) y ∈ support256 X A (n+1) := by
  have t : push236 f (n+1) x ∈ support256 X A (n+1) := by
    have m : support256 X Set.univ (n+1) = ⊤ := by
      apply top_unique
      intro z _
      have r : (QuotientAddGroup.mk' (support256 X Set.univ (n+1))) = 0 := by
        apply selectedV7231Ext
        intro s
        exact QuotientAddGroup.eq_zero_iff _ |>.mpr
          (AddSubgroup.subset_closure ⟨s,Set.subset_univ _,rfl⟩)
      exact (QuotientAddGroup.eq_zero_iff _).mp (DFunLike.congr_fun r z)
    exact selectedV7270Support f (A := Set.univ) (B := A) (fun z _ => stop z)
      (show x ∈ support256 X Set.univ (n+1) by rw [m]; trivial)
  refine ⟨-sweep270 H (n+1) x,?_⟩
  rw [map_neg,selectedV7270Prism H f a b]
  convert (support256 X A (n+1)).sub_mem t
    (show sweep270 H n (boundary236 X n x) ∈ support256 X A (n+1) from selectedV7270Stay H A stay h) using 1
  abel
end Prism

section Filtered
variable {X Y : TopCat.{0}} {A : ℤ → Set X} {B : ℤ → Set Y}

def pull270 (ha : Monotone A) (hb : Monotone B) (f : C(X,Y))
    (e : ∀ i, Set.MapsTo f (A i) (B i)) :
    FilterMap245 (tower257 B hb) (tower257 A ha) where
  f := {
    toFun := fun F n => (F n).comp (push236 f n)
    map_zero' := rfl
    map_add' := fun _ _ => rfl }
  levels := fun i _ h n _ hx => h n (selectedV7270Support f (e i) hx)
  chain := by
    intro F
    funext n
    cases n with
    | zero => rfl
    | succ n =>
      apply AddMonoidHom.ext
      intro x
      exact congrArg (F n) (selectedV7270Push f x)

def hom270 (H : C(X × I,X)) (F : All257 X) : All257 X :=
  fun n => (F (n+1)).comp (sweep270 H n)

theorem selectedV7270Compose (e : C(Y,X)) (r : C(X,Y)) (x : Ch231 X n) :
    push236 e n (push236 r n x) = push236 (e.comp r) n x := by
  have u : (push236 e n).comp (push236 r n) = push236 (e.comp r) n := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,push236,selectedV7231Basis]
    rfl
  exact DFunLike.congr_fun u x

structure Pair270 (A : ℤ → Set X) (B : ℤ → Set Y) where
  ha : Monotone A
  hb : Monotone B
  inc : C(Y,X)
  ret : C(X,Y)
  up : ∀ i, Set.MapsTo inc (B i) (A i)
  down : ∀ i, Set.MapsTo ret (A i) (B i)
  sectionEq : ∀ y, ret (inc y) = y
  H : C(X × I,X)
  start : ∀ x, H (x,0) = x
  stop : ∀ x, H (x,1) = inc (ret x)
  stay : ∀ i x, x ∈ A i → ∀ t, H (x,t) ∈ A i
  fixed : ∀ y t, H (inc y,t) = inc y

variable (P : Pair270 A B)

def restrict270 := pull270 P.hb P.ha P.inc P.up
def extend270 := pull270 P.ha P.hb P.ret P.down

theorem selectedV7270Reverse (F : All257 Y) :
    (restrict270 P).f ((extend270 P).f F) = F := by
  funext n
  apply selectedV7231Ext
  intro s
  change F n (push236 P.ret n (push236 P.inc n (basis231 s))) = _
  rw [selectedV7270Compose,push236,selectedV7231Basis]
  have e : (P.ret.comp P.inc).comp s = s := ContinuousMap.ext fun z => P.sectionEq (s z)
  rw [e]

theorem selectedV7270Keep (i : ℤ) (F : All257 X) (h : F ∈ van257 (A i)) :
    hom270 P.H F ∈ van257 (A i) :=
  fun n _ hx => h (n+1) (selectedV7270Stay P.H (A i) (P.stay i) hx)

theorem selectedV7270Hom (F : All257 X) :
    (extend270 P).f ((restrict270 P).f F) - F =
      diff257 X (hom270 P.H F) + hom270 P.H (diff257 X F) := by
  funext n
  apply AddMonoidHom.ext
  intro x
  cases n with
  | zero =>
    change F 0 (push236 P.inc 0 (push236 P.ret 0 x)) - F 0 x =
      0 + F 0 (boundary236 X 0 (sweep270 P.H 0 x))
    rw [selectedV7270Compose,selectedV7270Start P.H (P.inc.comp P.ret) P.start P.stop,map_sub,zero_add]
  | succ n =>
    change F (n+1) (push236 P.inc (n+1) (push236 P.ret (n+1) x)) - F (n+1) x =
      F (n+1) (sweep270 P.H n (boundary236 X n x)) +
      F (n+1) (boundary236 X (n+1) (sweep270 P.H (n+1) x))
    rw [selectedV7270Compose,selectedV7270Prism P.H (P.inc.comp P.ret) P.start P.stop,map_sub,map_sub]
    abel

theorem selectedV7270Layer (i : ℤ) : layer249 (restrict270 P) (extend270 P) i := by
  refine ⟨hom270 P.H,selectedV7270Keep P i,selectedV7270Keep P (i+1),?_⟩
  intro F _
  change (extend270 P).f ((restrict270 P).f F) - F - diff257 X (hom270 P.H F) -
    hom270 P.H (diff257 X F) ∈ van257 (A (i+1))
  rw [selectedV7270Hom,add_sub_cancel_left,sub_self]
  exact AddSubgroup.zero_mem _

theorem selectedV7270Other (i : ℤ) : layer249 (extend270 P) (restrict270 P) i := by
  refine ⟨fun _ => 0,fun _ _ => AddSubgroup.zero_mem _,fun _ _ => AddSubgroup.zero_mem _,?_⟩
  intro F _
  rw [selectedV7270Reverse,sub_self,map_zero,sub_zero,sub_zero]
  exact AddSubgroup.zero_mem _

theorem selectedV7270Fill (i : ℤ) : fill253 (restrict270 P) i :=
  selectedV7254Fill (restrict270 P) (extend270 P) i
    (fun y _ => by rw [selectedV7270Reverse,sub_self]; exact AddSubgroup.zero_mem _)
    (selectedV7270Layer P i)

theorem selectedV7270Pages (r : ℕ) :
    ∃ e : ∀ i, Page245 (tower257 A P.ha) r i ≃+ Page245 (tower257 B P.hb) r i,
      (∀ i x, e i x = pageMap245 (restrict270 P) r i x) ∧
      ∀ i x, pageD245 _ r i (e i x) = e (i+r+1) (pageD245 _ r i x) :=
  selectedV7249Pages (restrict270 P) (extend270 P)
    (selectedV7270Layer P) (selectedV7270Other P) r

theorem selectedV7270Kernel (F : All257 X) (z : diff257 X F = 0)
    (k : (restrict270 P).f F = 0) :
    ∃ G : All257 X, (restrict270 P).f G = 0 ∧ diff257 X G = F ∧
      ∀ i, F ∈ van257 (A i) → G ∈ van257 (A i) := by
  let L := -hom270 P.H F
  have t := selectedV7270Hom P F
  have a : hom270 P.H 0 = 0 := rfl
  rw [k,map_zero,zero_sub,z,a,add_zero] at t
  have d : diff257 X L = F := by unfold L; rw [map_neg,← t,neg_neg]
  refine ⟨L - (extend270 P).f ((restrict270 P).f L),?_,?_,?_⟩
  · rw [map_sub,selectedV7270Reverse,sub_self]
  · change (tower257 A P.ha).delta _ = F
    rw [map_sub,← (extend270 P).chain,← (restrict270 P).chain]
    change diff257 X L - (extend270 P).f ((restrict270 P).f (diff257 X L)) = F
    rw [d,k,map_zero,sub_zero]
  intro i h
  have l : L ∈ van257 (A i) := (van257 _).neg_mem (selectedV7270Keep P i F h)
  exact (van257 _).sub_mem l ((extend270 P).levels i _ ((restrict270 P).levels i _ l))
end Filtered

section Neighborhood
abbrev Prod270 (E : TopCat.{0}) (S : Set Real252) := TopCat.of (E × ↥S)

def flag270 (E : TopCat.{0}) (S : Set Real252) (p : ℕ) (i : ℤ) : Set (Prod270 E S) :=
  {x | (p : ℤ) < i ∨ (0 < i ∧ x.2.val ∈ layer252 (i-1).toNat)}

theorem selectedV7270Mono (E : TopCat.{0}) (S : Set Real252) (p : ℕ) :
    Monotone (flag270 E S p) := by
  intro i j h x a
  rcases a with a|⟨a,d⟩
  · exact Or.inl (lt_of_lt_of_le a h)
  exact Or.inr ⟨lt_of_lt_of_le a h,selectedV7261Mono (by omega : (i-1).toNat ≤ (j-1).toNat) d⟩

theorem selectedV7270Skeletal (E : TopCat.{0}) (p : ℕ) :
    flag270 E (layer252 p) p =
      skeletal257 (X := Prod270 E (layer252 p)) (fun x => x.2.val) := by
  funext i
  ext x
  constructor
  · rintro (h|h)
    · exact ⟨by omega,selectedV7261Mono (by omega : p ≤ (i-1).toNat) x.2.property⟩
    exact h
  exact fun h => Or.inr h

def neighborhood270 (E : TopCat.{0}) (p : ℕ) :
    Pair270 (flag270 E (hood269 p) p) (flag270 E (layer252 p) p) := by
  let a := (selectedV7269Hood p).2
  let T := selectedV7268Global (selectedV7269Hood p).1 a (attach269 p)
  let K := T.choose
  have e := T.choose_spec.1
  have d := T.choose_spec.2
  let inc : C(Prod270 E (layer252 p),Prod270 E (hood269 p)) :=
    ⟨fun x => (x.1,⟨x.2.val,a x.2.property⟩),
     continuous_fst.prodMk ((continuous_subtype_val.comp continuous_snd).subtype_mk _)⟩
  let ret : C(Prod270 E (hood269 p),Prod270 E (layer252 p)) :=
    ⟨fun x => (x.1,⟨(K (x.2,1)).val,(e x.2).2⟩),
     continuous_fst.prodMk ((continuous_subtype_val.comp
       (K.continuous.comp (continuous_snd.prodMk continuous_const))).subtype_mk _)⟩
  let H : C(Prod270 E (hood269 p) × I,Prod270 E (hood269 p)) :=
    ⟨fun z => (z.1.1,K (z.1.2,z.2)),(continuous_fst.comp continuous_fst).prodMk
      (K.continuous.comp ((continuous_snd.comp continuous_fst).prodMk continuous_snd))⟩
  refine { ha := selectedV7270Mono _ _ _
           hb := selectedV7270Mono _ _ _
           inc := inc
           ret := ret
           up := fun _ _ h => h
           down := ?_
           sectionEq := ?_
           H := H
           start := fun x => Prod.ext rfl (e x.2).1
           stop := fun x => rfl
           stay := ?_
           fixed := fun y t => Prod.ext rfl (d (inc y).2 y.2.property t) }
  · intro i x h
    by_cases u : (p : ℤ) < i
    · exact Or.inl u
    obtain ⟨l,r⟩ := h.resolve_left u
    have v := d x.2 (selectedV7261Mono (by omega : (i-1).toNat ≤ p) r) 1
    exact Or.inr ⟨l,show (K (x.2,1)).val ∈ layer252 (i-1).toNat by rw [v]; exact r⟩
  · intro y
    exact Prod.ext rfl (Subtype.ext (congrArg (fun z : ↥(hood269 p) => z.val) (d (inc y).2 y.2.property 1)))
  · intro i x h t
    by_cases u : (p : ℤ) < i
    · exact Or.inl u
    obtain ⟨l,r⟩ := h.resolve_left u
    have v := d x.2 (selectedV7261Mono (by omega : (i-1).toNat ≤ p) r) t
    exact Or.inr ⟨l,show (K (x.2,t)).val ∈ layer252 (i-1).toNat by rw [v]; exact r⟩

theorem selectedV7270Pair (E : TopCat.{0}) (p : ℕ)
    (x : Ch231 (Prod270 E (hood269 p)) (n+1))
    (h : boundary236 _ n x ∈ support256 _ (Set.range (neighborhood270 E p).inc) n) :
    ∃ y : Ch231 (Prod270 E (hood269 p)) (n+2),
      x - boundary236 _ (n+1) y ∈ support256 _ (Set.range (neighborhood270 E p).inc) (n+1) := by
  let P := neighborhood270 E p
  refine selectedV7270Relative P.H (P.inc.comp P.ret) P.start P.stop (Set.range P.inc) ?_
    (fun z => ⟨P.ret z,rfl⟩) x h
  rintro _ ⟨z,rfl⟩ t
  exact ⟨z,(P.fixed z t).symm⟩

theorem selectedV7270Lifted (p r : ℕ) :
    let P := neighborhood270 U p
    ∃ e : ∀ i, Page245 (tower257 _ P.ha) r i ≃+ Page245 (tower257 _ P.hb) r i,
      (∀ i x, e i x = pageMap245 (restrict270 P) r i x) ∧
      ∀ i x, pageD245 _ r i (e i x) = e (i+r+1) (pageD245 _ r i x) :=
  selectedV7270Pages (neighborhood270 U p) r
end Neighborhood

section Periods
abbrev Mark270 (j : ℕ) := Sim231 U j × C(D j,Real252) × Labels252
abbrev Words270 := FreeAbelianGroup (Mark270 1)
def edge270 (a : Mark270 1) : Words270 := FreeAbelianGroup.of a
def side270 (i : ℕ) (a : Mark270 (n+1)) : Mark270 n :=
  (pack242 a.1 (fun j : Index249 n => ix242 (n+1) (skip242 i j.val)),
    a.2.1.comp (face262 n i),a.2.2 ∘ skip242 i)

def cost270 (K : Mark262) : Words270 →+ ℤ :=
  FreeAbelianGroup.lift fun a : Mark270 1 => K 1 a.1 a.2.1 a.2.2

theorem selectedV7270Cost (K : Mark262) (a : Mark270 1) :
    cost270 K (edge270 a) = K 1 a.1 a.2.1 a.2.2 := by
  simp [cost270,edge270]

inductive Walk270 : Mark270 0 → Mark270 0 → Words270 → Prop where
  | nil (x) : Walk270 x x 0
  | edge (a : Mark270 1) : Walk270 (side270 1 a) (side270 0 a) (edge270 a)
  | rev {x y w} : Walk270 x y w → Walk270 y x (-w)
  | join {x y z w v} : Walk270 x y w → Walk270 y z v → Walk270 x z (w+v)

def component270 : Setoid (Mark270 0) where
  r x y := ∃ w, Walk270 x y w
  iseqv := {
    refl := fun x => ⟨0,.nil x⟩
    symm := by rintro _ _ ⟨w,h⟩; exact ⟨-w,.rev h⟩
    trans := by rintro _ _ _ ⟨w,h⟩ ⟨v,g⟩; exact ⟨w+v,.join h g⟩ }

def periods270 (K : Mark262) := ∀ x w, Walk270 x x w → cost270 K w = 0

theorem selectedV7270Potential (K : Mark262) :
    (∃ A, exactOne269 A K) ↔ periods270 K := by
  have d (A : Mark262) (a : Mark270 1) :
      diff262 A a.1 a.2.1 a.2.2 =
        A 0 (side270 0 a).1 (side270 0 a).2.1 (side270 0 a).2.2 -
        A 0 (side270 1 a).1 (side270 1 a).2.1 (side270 1 a).2.2 := by
    unfold diff262
    rw [selectedV7242Next,selectedV7242Next]
    have z (f : ℕ → ℤ) : alt242 0 f = 0 := by simp [alt242]
    rw [z,sub_zero]
    rfl
  constructor
  · rintro ⟨A,h⟩
    let f := fun x : Mark270 0 => A 0 x.1 x.2.1 x.2.2
    have p {x y w} (a : Walk270 x y w) : cost270 K w = f y - f x := by
      induction a with
      | nil => rw [map_zero,sub_self]
      | edge a => exact (selectedV7270Cost K a).trans ((h _ _ _).symm.trans (d A a))
      | rev _ ih => rw [map_neg,ih,neg_sub]
      | join _ _ l r => rw [map_add,l,r]; abel
    intro x w a
    rw [p a,sub_self]
  intro h
  let root (x : Mark270 0) := (Quotient.mk component270 x).out
  have reach (x : Mark270 0) : ∃ w, Walk270 (root x) x w :=
    Quotient.exact (Quotient.out_eq (Quotient.mk component270 x))
  choose W e using reach
  let A : Mark262 := fun j => match j with
    | 0 => fun s g b => cost270 K (W (s,g,b))
    | _+1 => fun _ _ _ => 0
  refine ⟨A,?_⟩
  intro s g b
  let a : Mark270 1 := (s,g,b)
  have r : root (side270 1 a) = root (side270 0 a) := by
    apply congrArg (fun z : Quotient component270 => z.out)
    exact Quotient.sound (show component270.r _ _ from ⟨_,Walk270.edge a⟩)
  have q := e (side270 1 a)
  rw [r] at q
  have t := h _ _ (Walk270.join (Walk270.join q (.edge a)) (.rev (e (side270 0 a))))
  rw [map_add,map_add,map_neg,selectedV7270Cost] at t
  change diff262 A a.1 a.2.1 a.2.2 = _
  rw [d]
  change cost270 K (W (side270 0 a)) - cost270 K (W (side270 1 a)) = K 1 a.1 a.2.1 a.2.2
  omega

def triangle270 (t : Mark270 2) :=
  edge270 (side270 0 t) - edge270 (side270 1 t) + edge270 (side270 2 t)

def null270 : AddSubgroup Words270 := AddSubgroup.closure
  (Set.range triangle270 ∪ edge270 '' {a : Mark270 1 | tight266 a.2.1 a.2.2})

theorem selectedV7270Null (K : Mark262) (h : invisible268 K)
    (d : ∀ (s : Sim231 U 2) g b, diff262 K s g b = 0) : null270 ≤ (cost270 K).ker := by
  apply (AddSubgroup.closure_le _).mpr
  rintro _ (⟨t,rfl⟩|⟨a,u,rfl⟩)
  · apply AddMonoidHom.mem_ker.mpr
    rw [triangle270,map_add,map_sub,selectedV7270Cost,selectedV7270Cost,selectedV7270Cost]
    have e := d t.1 t.2.1 t.2.2
    unfold diff262 at e
    rw [selectedV7264Alt] at e
    exact e
  exact AddMonoidHom.mem_ker.mpr ((selectedV7270Cost K a).trans (h _ _ _ _ u))

theorem selectedV7270HOne (K : Mark262) (h : invisible268 K)
    (d : ∀ (s : Sim231 U 2) g b, diff262 K s g b = 0)
    (torsion : ∀ x w, Walk270 x x w → ∃ r : ℤ, r ≠ 0 ∧ r • w ∈ null270) :
    ∃ A, invisible268 A ∧ exactOne269 A K := by
  apply (selectedV7269HOne K h).mp
  apply (selectedV7270Potential K).mpr
  intro x w a
  obtain ⟨r,e,t⟩ := torsion x w a
  have u : cost270 K (r • w) = 0 := selectedV7270Null K h d t
  rw [map_zsmul,zsmul_eq_mul] at u
  exact (mul_eq_zero.mp u).resolve_left e
end Periods

section Trees
variable {Z : Type} [TopologicalSpace Z]

def canon270 (h : 2 ≤ m) (u : Tree254 (Rim248 m) n) :=
  eval254 (extendTree264 h (flat255 u))

theorem selectedV7270Canonical (h : 2 ≤ m) {u v : Tree254 (Rim248 m) n}
    (e : eval254 u = eval254 v) : canon270 h u = canon270 h v := by
  have d : flat255 u = flat255 v := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun e)
  unfold canon270
  rw [d]

theorem selectedV7270Join (h : 2 ≤ m) {u v w : Tree254 (Rim248 m) n}
    (e : Relation.ReflTransGen Sub262 u v) (d : Relation.ReflTransGen Sub262 u w) :
    canon270 h v = canon270 h w :=
  selectedV7270Canonical h ((selectedV7262Sub e).symm.trans (selectedV7262Sub d))

theorem selectedV7270Straighten (h : 2 ≤ m) :
    ∃ H : Tree254 (Rim248 m) n → C(Metric248 m × I,Metric248 n),
      (∀ u z, H u (z,0) = eval254 (extendTree264 h u) z ∧ H u (z,1) = canon270 h u z) ∧
      (∀ u (x : Rim248 m) t, H u (x.val,t) = eval254 u x) ∧
      ∀ u v x y, eval254 (extendTree264 h u) x = eval254 (extendTree264 h v) y →
        canon270 h u x = canon270 h v y → ∀ t, H u (x,t) = H v (y,t) := by
  refine selectedV7268Trees h (fun u : Tree254 (Rim248 m) n => u) (fun u => flat255 u) ?_
  intro u
  have a := selectedV7255Normal u
  change Relation.ReflTransGen Sub262 u (flat255 u)
  generalize flat255 u = v at a ⊢
  induction a with
  | refl => exact .refl
  | tail _ d ih => exact .tail ih (.reduce d)

theorem selectedV7270Higher {ι : Type} (S : Set Z) (f g : ι → C(Z × I,Metric248 n))
    (ends : ∀ i z, f i (z,0) = g i (z,0) ∧ f i (z,1) = g i (z,1))
    (rim : ∀ i z, z ∈ S → ∀ t, f i (z,t) = g i (z,t)) :
    ∃ H : ι → C((Z × I) × I,Metric248 n),
      (∀ i x, H i (x,0) = f i x ∧ H i (x,1) = g i x) ∧
      (∀ i z t, H i ((z,0),t) = f i (z,0) ∧ H i ((z,1),t) = f i (z,1)) ∧
      (∀ i z, z ∈ S → ∀ s t, H i ((z,s),t) = f i (z,s)) ∧
      ∀ i j x y, f i x = f j y → g i x = g j y → ∀ t, H i (x,t) = H j (y,t) := by
  obtain ⟨H,e,k,w⟩ := selectedV7268Family f g
  exact ⟨H,e,fun i z t => ⟨k i _ (ends i z).1 t,k i _ (ends i z).2 t⟩,
    fun i z a s => k i _ (rim i z a s),w⟩
end Trees


section Graded
open scoped DirectSum
variable {b c : Bool}

def zero270 (b : Bool) (n : ℕ) : ZR264 b n :=
  ⟨⟨fun _ => 0,fun _ => by cases b <;> simp [act263]⟩,fun _ => by simp [dr264,alt242]⟩

theorem selectedV7270Add (F G : ZR264 b n) :
    localSum267 (cls268 F) (cls268 G) = cls268 (addZ265 F G) := by
  unfold cls268 localSum267
  rw [Equiv.symm_apply_apply,Equiv.symm_apply_apply]
  rfl

theorem selectedV7270Neg (x : L266 b n) :
    ∃ y, localSum267 y x = cls268 (zero270 b n) := by
  obtain ⟨F,rfl⟩ := selectedV7268Rep x
  let G : ZR264 b n := ⟨scale265 (-1) F.val,fun u => by
    rw [selectedV7265Scale,F.property,mul_zero]⟩
  refine ⟨cls268 G,?_⟩
  rw [selectedV7270Add]
  apply congrArg cls268
  apply Subtype.ext
  apply Subtype.ext
  funext u
  change -1 * F.val.val u + F.val.val u = 0
  ring

local instance instZero270 (b : Bool) (n : ℕ) : Zero (L266 b n) := ⟨cls268 (zero270 b n)⟩
local instance instAdd270 (b : Bool) (n : ℕ) : Add (L266 b n) := ⟨localSum267⟩
local instance instNeg270 (b : Bool) (n : ℕ) : Neg (L266 b n) := ⟨fun x => (selectedV7270Neg x).choose⟩
local instance group270 (b : Bool) (n : ℕ) : AddCommGroup (L266 b n) where
  add := localSum267
  zero := cls268 (zero270 b n)
  neg x := (selectedV7270Neg x).choose
  neg_add_cancel x := (selectedV7270Neg x).choose_spec
  nsmul := nsmulRec
  zsmul := zsmulRec
  add_assoc x y z := by
    obtain ⟨F,rfl⟩ := selectedV7268Rep x
    obtain ⟨G,rfl⟩ := selectedV7268Rep y
    obtain ⟨H,rfl⟩ := selectedV7268Rep z
    change localSum267 (localSum267 (cls268 F) (cls268 G)) (cls268 H) =
      localSum267 (cls268 F) (localSum267 (cls268 G) (cls268 H))
    simp only [selectedV7270Add]
    apply congrArg cls268
    exact Subtype.ext (Subtype.ext (funext fun u => add_assoc (F.val.val u) (G.val.val u) (H.val.val u)))
  add_comm x y := by
    obtain ⟨F,rfl⟩ := selectedV7268Rep x
    obtain ⟨G,rfl⟩ := selectedV7268Rep y
    change localSum267 (cls268 F) (cls268 G) = localSum267 (cls268 G) (cls268 F)
    rw [selectedV7270Add,selectedV7270Add]
    apply congrArg cls268
    exact Subtype.ext (Subtype.ext (funext fun u => add_comm (F.val.val u) (G.val.val u)))
  zero_add x := by
    obtain ⟨F,rfl⟩ := selectedV7268Rep x
    change localSum267 (cls268 (zero270 b n)) (cls268 F) = cls268 F
    rw [selectedV7270Add]
    apply congrArg cls268
    exact Subtype.ext (Subtype.ext (funext fun u => zero_add (F.val.val u)))
  add_zero x := by
    obtain ⟨F,rfl⟩ := selectedV7268Rep x
    change localSum267 (cls268 F) (cls268 (zero270 b n)) = cls268 F
    rw [selectedV7270Add]
    apply congrArg cls268
    exact Subtype.ext (Subtype.ext (funext fun u => add_zero (F.val.val u)))

abbrev Grade270 := Bool × ℕ
abbrev piece270 (i : Grade270) := L266 i.1 i.2
abbrev Total270 := ⨁ i : Grade270, piece270 i
def tag270 (i j : Grade270) : Grade270 := (i.1 ^^ j.1,i.2+j.2)
def put270 (i : Grade270) := DirectSum.of piece270 i

theorem selectedV7270Cast {i j : Grade270} (x : piece270 i) (y : piece270 j)
    (e : i = j) (h : HEq x y) : put270 i x = put270 j y := by
  subst j
  rw [eq_of_heq h]

def bi270 (i j : Grade270) : piece270 i →+ piece270 j →+ Total270 :=
  AddMonoidHom.mk' (fun x => AddMonoidHom.mk'
    (fun y => put270 (tag270 i j) (localTimes266 x y)) (by
      intro y z
      change put270 (tag270 i j) (localTimes266 x (localSum267 y z)) = put270 (tag270 i j) (localTimes266 x y) + put270 (tag270 i j) (localTimes266 x z)
      rw [selectedV7267Right]
      exact map_add _ _ _)) (by
        intro x y
        apply AddMonoidHom.ext
        intro z
        change put270 (tag270 i j) (localTimes266 (localSum267 x y) z) =
          put270 (tag270 i j) (localTimes266 x z) + put270 (tag270 i j) (localTimes266 y z)
        rw [selectedV7267Left]
        exact map_add _ _ _)

def times270 : Total270 →+ Total270 →+ Total270 :=
  DirectSum.toAddMonoid (fun i =>
    (DirectSum.toAddMonoid (fun j => (bi270 i j).flip)).flip)

theorem selectedV7270Product (i j : Grade270) (x : piece270 i) (y : piece270 j) :
    times270 (put270 i x) (put270 j y) = put270 (tag270 i j) (localTimes266 x y) := by
  unfold times270 put270
  rw [DirectSum.toAddMonoid_of,AddMonoidHom.flip_apply,DirectSum.toAddMonoid_of]
  rfl

def unit270 : Total270 := put270 (false,0) (cls268 one265)

theorem selectedV7270Unit (x : Total270) : times270 unit270 x = x ∧ times270 x unit270 = x := by
  induction x using DirectSum.induction_on with
  | zero => simp
  | of i x =>
    change times270 (put270 (false,0) (cls268 one265)) (put270 i x) = put270 i x ∧
      times270 (put270 i x) (put270 (false,0) (cls268 one265)) = put270 i x
    rw [selectedV7270Product,selectedV7270Product]
    exact ⟨selectedV7270Cast _ _ (by simp [tag270]) (selectedV7268Unit x).1,
      selectedV7270Cast _ _ (by simp [tag270]) (selectedV7268Unit x).2⟩
  | add x y hx hy => simp only [map_add,AddMonoidHom.add_apply,hx.1,hx.2,hy.1,hy.2,and_self]

theorem selectedV7270Assoc (x y z : Total270) :
    times270 (times270 x y) z = times270 x (times270 y z) := by
  induction x using DirectSum.induction_on with
  | zero => simp
  | add x y a d => simp only [map_add,AddMonoidHom.add_apply,a,d]
  | of i x =>
    induction y using DirectSum.induction_on with
    | zero => simp
    | add x y a d => simp only [map_add,AddMonoidHom.add_apply,a,d]
    | of j y =>
      induction z using DirectSum.induction_on with
      | zero => simp
      | add x y a d => simp only [map_add,a,d]
      | of l z =>
        change times270 (times270 (put270 i x) (put270 j y)) (put270 l z) =
          times270 (put270 i x) (times270 (put270 j y) (put270 l z))
        simp only [selectedV7270Product]
        apply selectedV7270Cast _ _ _ (selectedV7268Assoc x y z)
        exact Prod.ext (by change ((i.1 ^^ j.1) ^^ l.1) = (i.1 ^^ (j.1 ^^ l.1))
                           cases i.1 <;> cases j.1 <;> cases l.1 <;> rfl)
          (Nat.add_assoc _ _ _)

local instance ring270 : Ring Total270 where
  one := unit270
  mul x y := times270 x y
  mul_assoc := selectedV7270Assoc
  one_mul x := (selectedV7270Unit x).1
  mul_one x := (selectedV7270Unit x).2
  left_distrib x y z := map_add (times270 x) y z
  right_distrib x y z := DFunLike.congr_fun (map_add times270 x y) z
  zero_mul x := DFunLike.congr_fun (map_zero times270) x
  mul_zero x := map_zero (times270 x)
local instance vertexGroup270 (b : Bool) (n : ℕ) : AddCommGroup (HV269 b n) :=
  (iso269 b n).symm.addCommGroup

abbrev vp270 (i : Grade270) := HV269 i.1 i.2
abbrev VTotal270 := ⨁ i : Grade270, vp270 i
def ins270 (i : Grade270) := DirectSum.of vp270 i

def ae270 (i : Grade270) : piece270 i ≃+ vp270 i where
  toEquiv := iso269 _ _
  map_add' x y := by
    change iso269 _ _ (localSum267 x y) = vAdd269 (iso269 _ _ x) (iso269 _ _ y)
    rw [vAdd269,Equiv.symm_apply_apply,Equiv.symm_apply_apply]

def fw270 : Total270 →+ VTotal270 :=
  DirectSum.toAddMonoid fun i => (ins270 i).comp (ae270 i).toAddMonoidHom
def bw270 : VTotal270 →+ Total270 :=
  DirectSum.toAddMonoid fun i => (put270 i).comp (ae270 i).symm.toAddMonoidHom

theorem selectedV7270Forward (i : Grade270) (x : piece270 i) :
    fw270 (put270 i x) = ins270 i (ae270 i x) := by
  unfold fw270 put270
  rw [DirectSum.toAddMonoid_of]
  rfl

theorem selectedV7270Backward (i : Grade270) (x : vp270 i) :
    bw270 (ins270 i x) = put270 i ((ae270 i).symm x) := by
  unfold bw270 ins270
  rw [DirectSum.toAddMonoid_of]
  rfl

def totalIso270 : Total270 ≃+ VTotal270 where
  toFun := fw270
  invFun := bw270
  map_add' := map_add fw270
  left_inv x := by
    induction x using DirectSum.induction_on with
    | zero => simp
    | add x y a d => simp only [map_add,a,d]
    | of i x =>
      change bw270 (fw270 (put270 i x)) = put270 i x
      rw [selectedV7270Forward,selectedV7270Backward,AddEquiv.symm_apply_apply]
  right_inv x := by
    induction x using DirectSum.induction_on with
    | zero => simp
    | add x y a d => simp only [map_add,a,d]
    | of i x =>
      change fw270 (bw270 (ins270 i x)) = ins270 i x
      rw [selectedV7270Backward,selectedV7270Forward,AddEquiv.apply_symm_apply]

def vm270 (x y : VTotal270) :=
  totalIso270 (totalIso270.symm x * totalIso270.symm y)

local instance vertexRing270 : Ring VTotal270 where
  mul := vm270
  one := totalIso270 1
  mul_assoc x y z := by
    change vm270 (vm270 x y) z = vm270 x (vm270 y z)
    simp only [vm270,AddEquiv.symm_apply_apply,mul_assoc]
  one_mul x := by
    change vm270 (totalIso270 1) x = x
    simp [vm270]
  mul_one x := by
    change vm270 x (totalIso270 1) = x
    simp [vm270]
  zero_mul x := by
    change vm270 0 x = 0
    simp [vm270]
  mul_zero x := by
    change vm270 x 0 = 0
    simp [vm270]
  left_distrib x y z := by
    change vm270 x (y+z) = vm270 x y + vm270 x z
    simp [vm270,mul_add]
  right_distrib x y z := by
    change vm270 (x+y) z = vm270 x z + vm270 y z
    simp [vm270,add_mul]

def comparison270 : Total270 ≃+* VTotal270 where
  toAddEquiv := totalIso270
  map_mul' x y := by
    change totalIso270 (x*y) = vm270 (totalIso270 x) (totalIso270 y)
    rw [vm270,AddEquiv.symm_apply_apply,AddEquiv.symm_apply_apply]

theorem selectedV7270VertexCup (i j : Grade270) (x : vp270 i) (y : vp270 j) :
    ins270 i x * ins270 j y = ins270 (tag270 i j) (vTimes269 x y) := by
  change fw270 (times270 (bw270 (ins270 i x)) (bw270 (ins270 j y))) = _
  rw [selectedV7270Backward,selectedV7270Backward,selectedV7270Product,selectedV7270Forward]
  rfl

def pullTotal270 (f : Map259) : Total270 →+ Total270 :=
  DirectSum.toAddMonoid fun i => (put270 i).comp
    (AddMonoidHom.mk' (pull266 f) (selectedV7267Natural f))

def vertexPull270 (f : Map259) : VTotal270 →+ VTotal270 :=
  fw270.comp ((pullTotal270 f).comp bw270)

theorem selectedV7270Pull (f : Map259) (i : Grade270) (x : piece270 i) :
    pullTotal270 f (put270 i x) = put270 i (pull266 f x) := by
  unfold pullTotal270 put270
  rw [DirectSum.toAddMonoid_of]
  rfl

theorem selectedV7270VertexPull (f : Map259) (i : Grade270) (x : vp270 i) :
    vertexPull270 f (ins270 i x) = ins270 i (vPull269 f x) := by
  change fw270 (pullTotal270 f (bw270 (ins270 i x))) = _
  rw [selectedV7270Backward,selectedV7270Pull,selectedV7270Forward]
  apply congrArg (ins270 i)
  change iso269 _ _ (pull266 f ((iso269 i.1 i.2).symm x)) = _
  rw [← selectedV7269Natural,Equiv.apply_symm_apply]

theorem selectedV7270Natural (f : Map259) (x : Total270) :
    vertexPull270 f (comparison270 x) = comparison270 (pullTotal270 f x) := by
  change totalIso270 (pullTotal270 f (totalIso270.symm (totalIso270 x))) = _
  rw [AddEquiv.symm_apply_apply]
  rfl

theorem selectedV7270Multiplicative (f : Map259) (x y : Total270) :
    pullTotal270 f (times270 x y) = times270 (pullTotal270 f x) (pullTotal270 f y) := by
  induction x using DirectSum.induction_on with
  | zero => simp
  | add x y a d => simp only [map_add,AddMonoidHom.add_apply,a,d]
  | of i x =>
    induction y using DirectSum.induction_on with
    | zero => simp
    | add x y a d => simp only [map_add,a,d]
    | of j y =>
      change pullTotal270 f (times270 (put270 i x) (put270 j y)) =
        times270 (pullTotal270 f (put270 i x)) (pullTotal270 f (put270 j y))
      rw [selectedV7270Product,selectedV7270Pull,selectedV7270Pull,selectedV7270Pull,
        selectedV7270Product]
      exact congrArg (put270 (tag270 i j)) (selectedV7266Natural f x y)

def action270 (f : Map259) : Total270 →+* Total270 where
  toFun := pullTotal270 f
  map_add' := map_add _
  map_zero' := map_zero _
  map_mul' := selectedV7270Multiplicative f
  map_one' := by
    change pullTotal270 f (put270 (false,0) (cls268 one265)) = unit270
    rw [selectedV7270Pull,selectedV7268NaturalUnit]
    rfl

def vertexAction270 (f : Map259) : VTotal270 →+* VTotal270 :=
  comparison270.toRingHom.comp ((action270 f).comp comparison270.symm.toRingHom)

theorem selectedV7270Square (f : Map259) :
    (vertexAction270 f).comp comparison270.toRingHom =
      comparison270.toRingHom.comp (action270 f) :=
  RingHom.ext (selectedV7270Natural f)

end Graded


#print axioms selectedV7270Zero
#print axioms selectedV7270Push
#print axioms selectedV7270Support
#print axioms selectedV7270Stay
#print axioms selectedV7270Start
#print axioms selectedV7270Prism
#print axioms selectedV7270Relative
#print axioms selectedV7270Compose
#print axioms selectedV7270Reverse
#print axioms selectedV7270Keep
#print axioms selectedV7270Hom
#print axioms selectedV7270Layer
#print axioms selectedV7270Other
#print axioms selectedV7270Fill
#print axioms selectedV7270Pages
#print axioms selectedV7270Kernel
#print axioms selectedV7270Mono
#print axioms selectedV7270Skeletal
#print axioms selectedV7270Pair
#print axioms selectedV7270Lifted
#print axioms selectedV7270Cost
#print axioms selectedV7270Potential
#print axioms selectedV7270Null
#print axioms selectedV7270HOne
#print axioms selectedV7270Canonical
#print axioms selectedV7270Join
#print axioms selectedV7270Straighten
#print axioms selectedV7270Higher
#print axioms selectedV7270Add
#print axioms selectedV7270Neg
#print axioms selectedV7270Cast
#print axioms selectedV7270Product
#print axioms selectedV7270Unit
#print axioms selectedV7270Assoc
#print axioms selectedV7270Forward
#print axioms selectedV7270Backward
#print axioms selectedV7270VertexCup
#print axioms selectedV7270Pull
#print axioms selectedV7270VertexPull
#print axioms selectedV7270Natural
#print axioms selectedV7270Multiplicative
#print axioms selectedV7270Square
end
end KUOS.Architecture.QiC60KanV7270
