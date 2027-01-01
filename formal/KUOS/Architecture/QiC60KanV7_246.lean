import KUOS.Architecture.QiC60KanV7_245

/-! Filtered comparison and twisted products.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7246
open KUOS.Architecture.QiC60KanV7245
open KUOS.Architecture.QiC60KanV7244
open KUOS.Architecture.QiC60KanV7243
open KUOS.Architecture.QiC60KanV7242
open KUOS.Architecture.QiC60KanV7241
open KUOS.Architecture.QiC60KanV7240
open KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section
variable {X Y : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}


open CategoryTheory.Limits AlgebraicTopology HomologicalComplex

local notation "U" => target231
local notation "O" => base230
local notation "B" => basis231 (X := U)
local instance : SimplyConnectedSpace target231 := selectedV7230Simply



variable {p q : ℕ}
local notation "τ" => swap233
local notation "dn" => (fun i : ℕ => push236 (X := U) (Y := X₀) down230 i)
local notation "d" => boundary236 U
local notation "D₀" => boundary236 X₀


local notation "B₀" => basis231 (X := X₀)
local notation "M₀" => _root_.stdSimplex.map
local notation "δ₀" => SimplexCategory.δ


section Comparison
variable {M N : Type} [AddCommGroup M] [AddCommGroup N]
variable {S : Tower245 M} {T : Tower245 N}
variable (F : FilterMap245 S T) (r : ℕ)

theorem selectedV7246Lift (sur : ∀ i, Function.Surjective (pageMap245 F r i))
    (i : ℤ) (y : N) (a : y ∈ T.level i) (b : T.delta y ∈ T.level (i+r+1)) :
    ∃ x, x ∈ S.level i ∧ S.delta x ∈ S.level (i+r+1) ∧
      ∃ z, z ∈ T.level (i-r) ∧ y - F.f x - T.delta z ∈ T.level (i+1) := by
  let v : cycle245 T r i := ⟨y,a,b⟩
  obtain ⟨w,e⟩ := sur i (pageClass245 T r i v)
  obtain ⟨u,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 S r i) w
  refine ⟨u.val,u.property.1,u.property.2,?_⟩
  apply (selectedV7245Boundary T r i (v - onCycle245 F r i u)).mp
  rw [map_sub,sub_eq_zero]
  exact e.symm

theorem selectedV7246Reflect (inj : ∀ i, Function.Injective (pageMap245 F r i))
    (i : ℤ) (x : M) (a : x ∈ S.level i) (b : S.delta x ∈ S.level (i+r+1))
    (z : N) (k : z ∈ T.level (i-r)) (h : F.f x - T.delta z ∈ T.level (i+1)) :
    ∃ w, w ∈ S.level (i-r) ∧ x - S.delta w ∈ S.level (i+1) := by
  let v : cycle245 S r i := ⟨x,a,b⟩
  apply (selectedV7245Boundary S r i v).mp
  apply inj i
  rw [map_zero]
  exact (selectedV7245Boundary T r i (onCycle245 F r i v)).mpr ⟨z,k,h⟩

theorem selectedV7246Onto (eqv : ∀ i, Function.Bijective (pageMap245 F r i))
    (i : ℤ) : Function.Surjective (pageMap245 F (r+1) i) := by
  intro c
  obtain ⟨y,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 T (r+1) i) c
  have b : T.delta y.val ∈ T.level (i+↑(r+1 : ℕ)+1) := y.property.2
  obtain ⟨x,h,k,z,l,t⟩ := selectedV7246Lift F r (fun j => (eqv j).2) i y.val y.property.1
    (T.lower (by omega : i+r+1 ≤ i+↑(r+1 : ℕ)+1) b)
  have m : F.f (S.delta x) - T.delta (-(y.val - F.f x - T.delta z)) ∈ T.level (i+r+1+1) := by
    rw [F.chain,map_neg,map_sub,map_sub,T.square]
    rw [show T.delta (F.f x) - -(T.delta y.val - T.delta (F.f x) - 0) = T.delta y.val by abel]
    exact T.lower (by omega : i+r+1+1 ≤ i+↑(r+1 : ℕ)+1) b
  obtain ⟨w,a,e⟩ := selectedV7246Reflect F r (fun j => (eqv j).1) (i+r+1) (S.delta x) k
    (by rw [S.square]; exact AddSubgroup.zero_mem _) _
    (by rw [show i+r+1-r=i+1 by omega]; exact AddSubgroup.neg_mem _ t) m
  rw [show i+r+1-r=i+1 by omega] at a
  let u : cycle245 S (r+1) i := ⟨x-w,AddSubgroup.sub_mem _ h (S.lower (by omega : i ≤ i+1) a),
    by
      change S.delta (x-w) ∈ S.level (i+↑(r+1 : ℕ)+1)
      rw [map_sub,show i+↑(r+1 : ℕ)+1=i+r+1+1 by omega]; exact e⟩
  refine ⟨pageClass245 S _ _ u,?_⟩
  change pageClass245 T _ _ (onCycle245 F (r+1) i u) = pageClass245 T _ _ y
  symm
  rw [← sub_eq_zero,← map_sub,selectedV7245Boundary]
  refine ⟨z,T.lower (by omega : i-↑(r+1 : ℕ) ≤ i-r) l,?_⟩
  change y.val - F.f (x-w) - T.delta z ∈ _
  rw [map_sub,show y.val - (F.f x - F.f w) - T.delta z =
    y.val - F.f x - T.delta z + F.f w by abel]
  exact AddSubgroup.add_mem _ t (F.levels _ _ a)

theorem selectedV7246Mono (eqv : ∀ i, Function.Bijective (pageMap245 F r i))
    (i : ℤ) : Function.Injective (pageMap245 F (r+1) i) := by
  apply (injective_iff_map_eq_zero _).mpr
  intro c h
  obtain ⟨x,rfl⟩ := QuotientAddGroup.mk'_surjective (denom245 S (r+1) i) c
  obtain ⟨y,a,b⟩ := (selectedV7245Boundary T (r+1) i (onCycle245 F (r+1) i x)).mp h
  change F.f x.val - T.delta y ∈ T.level (i+1) at b
  let j : ℤ := i-↑(r+1 : ℕ)
  have e : T.delta y ∈ T.level (j+r+1) := by
    rw [show j+r+1=i by unfold j; omega,← sub_sub_cancel (F.f x.val) (T.delta y)]
    exact AddSubgroup.sub_mem _ (F.levels _ _ x.property.1) (T.lower (by omega : i ≤ i+1) b)
  obtain ⟨u,l,k,z,_,t⟩ := selectedV7246Lift F r (fun p => (eqv p).2) j y a e
  rw [show j+r+1=i by unfold j; omega] at k
  rw [show j+1=i-r by unfold j; omega] at t
  have f : S.delta (x.val-S.delta u) ∈ S.level (i+r+1) := by
    rw [map_sub,S.square,sub_zero]
    exact S.lower (by omega : i+r+1 ≤ i+↑(r+1 : ℕ)+1) x.property.2
  obtain ⟨w,s,g⟩ := selectedV7246Reflect F r (fun p => (eqv p).1) i (x.val-S.delta u)
    (AddSubgroup.sub_mem _ x.property.1 k) f _ t (by
      rw [map_sub,F.chain,map_sub,map_sub,T.square,sub_zero,sub_sub_sub_cancel_right]; exact b)
  apply (selectedV7245Boundary S (r+1) i x).mpr
  refine ⟨u+w,AddSubgroup.add_mem _ l (S.lower (by unfold j; omega : j ≤ i-r) s),?_⟩
  rw [map_add,← sub_sub]; exact g

theorem selectedV7246Comparison (eqv : ∀ i, Function.Bijective (pageMap245 F r i))
    (s : ℕ) (h : r ≤ s) :
    ∃ e : ∀ i, Page245 S s i ≃+ Page245 T s i,
      (∀ i x, e i x = pageMap245 F s i x) ∧
      ∀ i x, pageD245 T s i (e i x) = e (i+s+1) (pageD245 S s i x) := by
  have b : ∀ i, Function.Bijective (pageMap245 F s i) := by
    induction s, h using Nat.le_induction with
    | base => exact eqv
    | succ n _ ih => exact fun i => ⟨selectedV7246Mono F n ih i,selectedV7246Onto F n ih i⟩
  exact ⟨fun i => AddEquiv.ofBijective _ (b i),fun _ _ => rfl,selectedV7245PageNatural F s⟩
end Comparison

section Signed
def anti246 (W : closed242 n) := turn243 W.val = -W.val
def gen246 : closed242 2 := unit242 2 1 - deck243 (unit242 2 1)

theorem selectedV7246Anti : anti246 gen246 := by
  apply AddMonoidHom.ext; intro c
  change (unit242 2 1).val (τ 2 c) - (unit242 2 1).val (τ 2 (τ 2 c)) =
    -((unit242 2 1).val c - (unit242 2 1).val (τ 2 c))
  rw [selectedV7235Swap]; abel

theorem selectedV7246Double : class242 2 gen246 = cyclic242 1 2 := by
  rw [gen246,map_sub,selectedV7243Tag]
  change cyclic242 1 1 - cyclic242 1 (-1) = _
  rw [← map_sub] <;> rfl

theorem selectedV7246Even (W : closed242 2) (h : anti246 W)
    (m : ℤ) (e : class242 2 W = cyclic242 1 m) : ∃ k : ℤ, m = 2*k := by
  have a : del242 W.val = 0 := AddMonoidHom.ext W.property
  have b : total243 (W.val,0,0) = last243 0 := by
    unfold anti246 at h
    simp [total243,last243,N243,M243,a,h,show del242 (0 : Co242 1) = 0 by rfl,
      show del242 (0 : Co242 0) = 0 by rfl,show turn243 (0 : Co242 1) = 0 by rfl,
      show turn243 (0 : Co242 0) = 0 by rfl]
  have t := (selectedV7243Bar W m e 0).mp ⟨0,0,b⟩
  rw [zero_smul] at t
  have k := (selectedV7240Parity _).mp t.symm
  rw [AddMonoidHom.smul_apply,AddEquiv.coe_toAddMonoidHom,AddEquiv.apply_symm_apply,
    zsmul_eq_mul,Int.cast_id,mul_one] at k
  exact k

theorem selectedV7246Image (m : ℤ) :
    (∃ W : closed242 2, anti246 W ∧ class242 2 W = cyclic242 1 m) ↔ ∃ k : ℤ, m = 2*k := by
  constructor
  · rintro ⟨W,h,e⟩; exact selectedV7246Even W h m e
  rintro ⟨k,rfl⟩
  refine ⟨k • gen246,?_,?_⟩
  · apply AddMonoidHom.ext; intro c
    change k • gen246.val (τ 2 c) = -(k • gen246.val c)
    rw [show gen246.val (τ 2 c) = -gen246.val c from DFunLike.congr_fun selectedV7246Anti c,smul_neg]
  rw [map_zsmul,selectedV7246Double,← map_zsmul,zsmul_eq_mul,Int.cast_id,mul_comm k (2:ℤ)]

theorem selectedV7246Fixed (W : closed242 p) (A : closed242 q)
    (h : anti246 W) (k : anti246 A) :
    turn243 (prod242 W A).val = (prod242 W A).val := by
  change turn243 (aw242 W.val A.val) = _
  unfold anti246 at h k
  rw [selectedV7243AW,h,k]
  apply selectedV7231Ext; intro s
  change aw242 _ _ (B s) = aw242 W.val A.val (B s)
  simp only [aw242,selectedV7231Basis,win242,AddMonoidHom.neg_apply,neg_mul_neg]

def pull246 (W : coc244 n) : closed242 n :=
  ⟨W.val.comp (dn n),fun c => by
    rw [AddMonoidHom.comp_apply,← selectedV7240Push]
    exact W.property _⟩

theorem selectedV7246Pull (W : coc244 4) (m : ℤ)
    (e : class242 4 (pull246 W) = cyclic242 2 m) :
    class245 4 W = m • class245 4 v245 := by
  obtain ⟨L,a⟩ := selectedV7245Lower (n := 0) W
  let l := L.val (dn 0 (B root235))
  have b : class245 4 W = class245 4 (l • v245) := by
    rw [a,selectedV7245Times,selectedV7245Const L,map_zsmul]; rfl
  have c := b
  rw [← sub_eq_zero,← map_sub] at c
  obtain ⟨P,t⟩ := (selectedV7244Exact _).mp ((selectedV7245Succ _).mp c)
  have j : class242 4 (pull246 W - l • F244) = 0 := by
    apply (QuotientAddGroup.eq_zero_iff _).mpr
    refine ⟨P.comp (dn 3),?_⟩
    change del242 (n := 3) _ = (pull246 W - l • F244).val
    apply AddMonoidHom.ext; intro z
    change P (dn 3 (d 3 z)) = W.val (dn 4 z) - l • F244.val z
    rw [← selectedV7240Push,← t,← selectedV7245V]; rfl
  rw [map_sub,e,map_zsmul,selectedV7244Square,← map_zsmul,zsmul_eq_mul,Int.cast_id,
    mul_one,sub_eq_zero] at j
  rw [b,map_zsmul,(selectedV7242Free 2).1 j]

theorem selectedV7246Mixed (W A : closed242 2) (h : anti246 W) (k : anti246 A)
    (x y : ℤ) (a : class242 2 W = cyclic242 1 x) (b : class242 2 A = cyclic242 1 y) :
    ∃ P : coc244 4, pull246 P = prod242 W A ∧ class245 4 P = (x*y) • class245 4 v245 := by
  obtain ⟨P,c,t⟩ := selectedV7243Descend _ (selectedV7246Fixed W A h k)
  have e : pull246 (n := 4) ⟨P,c⟩ = prod242 W A := Subtype.ext t
  refine ⟨⟨P,c⟩,e,selectedV7246Pull _ _ ?_⟩
  rw [e,selectedV7242Cycle]
  exact selectedV7242Product 1 1 W A x y a b

theorem selectedV7246Square :
    ∃ P : coc244 4, pull246 P = prod242 gen246 gen246 ∧
      class245 4 P = (4:ℤ) • class245 4 v245 :=
  selectedV7246Mixed _ _ selectedV7246Anti selectedV7246Anti 2 2
    selectedV7246Double selectedV7246Double
end Signed

section Diagonal
def side246 (C : Sheet244) (i : Bool) : Co242 1 := if i then shuffle244 C else 0
def tip246 (C : Sheet244) (i j : Bool) : Co242 0 := if i && j then corner244 C else 0

theorem selectedV7246Bar (C : Sheet244) (r : ℤ) (h : diagonal244 C r)
    (W : closed242 2) (a : C false false = W.val) :
    normBar243 (side246 C) (tip246 C) ∧
      filtered243 W.val (side246 C) (tip246 C) (r • aug235) := by
  have e : normBar243 (side246 C) (tip246 C) := by
    simp [normBar243,side246,tip246]
  refine ⟨e,(selectedV7243Normalize _ _ _ e _).mpr ?_⟩
  have b := selectedV7244Back C r h W a
  rw [last243,neg_smul] at b
  exact b

/- The correcting one-cochain is zero on the fibre, and uses only
the (false,true) sheet on mixed edges. Its coboundary therefore
preserves the filtration, including the second step. -/
def prism246 (C : Sheet244) (i : Bool) : Co242 1 :=
  if i then extend231 (X := U) fun s => atTwo244 (C false true) s 0 1 1 else 0

theorem selectedV7246Prism (C : Sheet244) (s : Sim231 U n) (a b : Fin (n+1)) :
    atOne244 (prism246 C true) s a b = atTwo244 (C false true) s a b b := by
  simp only [prism246,if_true,atOne244,selectedV7231Basis,atTwo244]
  rw [selectedV7244Pack _ _ _ ![a,b,b] (by funext u; fin_cases u <;> rfl)]

theorem selectedV7246PrismAct (C : Sheet244) (s : Sim231 U n) (a b : Fin (n+1)) :
    atOne244 (act243 true (prism246 C true)) s a b =
      atTwo244 (act243 true (C false true)) s a b b := by
  have h := selectedV7246Prism C (deck233.hom.comp s) a b
  simp only [act243,if_true,atTwo244,atOne244,AddMonoidHom.neg_apply,turn243,
    AddMonoidHom.comp_apply,swap233,selectedV7231Basis]
  exact congrArg Neg.neg h

theorem selectedV7246Filtration (C : Sheet244) :
    prism246 C false = 0 ∧ (C false true = 0 → ∀ i, prism246 C i = 0) := by
  refine ⟨rfl,fun h i => ?_⟩
  cases i
  · rfl
  apply selectedV7231Ext; intro s
  simp [prism246,selectedV7231Basis,atTwo244,h]

theorem selectedV7246Diagonal (C : Sheet244) (r : ℤ) (h : diagonal244 C r)
    (s : Sim231 U n) (a b c : Fin (n+1)) (i j : Bool) :
    atTwo244 (assemble244 (C false false) (side246 C) (tip246 C) i j) s a b c =
    atTwo244 (C i j) s a b c + (atOne244 (act243 i (prism246 C j)) s b c -
      atOne244 (prism246 C (xor i j)) s a c + atOne244 (prism246 C i) s a b) := by
  have e := h n s a b c c false false true
  have f := h n s a b b c false true false
  have g := h n s a b b c false true true
  have k := h n s b b c c true false true
  have l := h n s b c c c false true true
  have m := h n s b c c c false false false
  have z (P : Co242 2) : act243 false P = P := rfl
  have z' (P : Co242 1) : act243 false P = P := rfl
  have u (x y : Fin (n+1)) : atOne244 (0 : Co242 1) s x y = 0 := rfl
  have v : atZero244 (0 : Co242 0) s c = 0 := rfl
  have t : act243 true (0 : Co242 1) = 0 := by simp [act243,show turn243 (0 : Co242 1) = 0 by rfl]
  simp [z] at e f g k l m
  rw [selectedV7244Assemble]
  cases i <;> cases j <;>
    simp [side246,tip246,selectedV7244Shuffle,selectedV7244Corner,z',(selectedV7246Filtration C).1,t,u,v,
      selectedV7246Prism,selectedV7246PrismAct] <;> linarith only [e,f,g,k,l,m]
end Diagonal

section Reverse
def vertex246 (W : Co242 2) : Co242 0 :=
  extend231 (X := U) fun s => atTwo244 W s 0 0 0

theorem selectedV7246Vertex (W : Co242 2) (s : Sim231 U n) (i : Fin (n+1)) :
    atZero244 (vertex246 W) s i = atTwo244 W s i i i := by
  simp only [atZero244,vertex246,selectedV7231Basis,atTwo244]
  rw [selectedV7244Pack _ _ _ ![i,i,i] (by funext u; fin_cases u <;> rfl)]

theorem selectedV7246Reverse (W : closed242 2) (L : Bool → Co242 1)
    (A : Bool → Bool → Co242 0) (r : ℤ) (h : normBar243 L A)
    (t : filtered243 W.val L A (r • aug235)) :
    shuffle244 (assemble244 W.val L A) = L true - del242 (vertex246 W.val) ∧
    corner244 (assemble244 W.val L A) = A true true + M243 (vertex246 W.val) := by
  obtain ⟨a,b⟩ := selectedV7244AW W L A r h t
  constructor
  · apply selectedV7231Ext; intro s
    have e := b 1 s 0 0 0 1 false false false
    have f := b 1 s 0 1 1 1 false false false
    simp [act243,a] at e f
    have k := selectedV7244Shuffle (assemble244 W.val L A) s 0 1
    rw [selectedV7244Assemble,selectedV7244Assemble,h.1,h.2.1,h.2.2] at k
    have j := selectedV7244DZero (vertex246 W.val) s 0 1
    rw [selectedV7246Vertex,selectedV7246Vertex] at j
    have z : pack242 s ![0,1] = s := selectedV7244Identity s _ (by funext u; fin_cases u <;> rfl)
    simp only [atOne244,atZero244,AddMonoidHom.zero_apply,z] at k j
    rw [AddMonoidHom.sub_apply,k,j]; linarith
  apply selectedV7231Ext; intro s
  have z : pack242 s ![0] = s := selectedV7244Identity s _ (by funext u; fin_cases u <;> rfl)
  have k := selectedV7244Corner (assemble244 W.val L A) s 0
  rw [selectedV7244Assemble,a] at k
  have f := selectedV7244DOne (L true) s 0 0 0
  rw [← sub_eq_zero.mp (t.2.1 true),barOne243] at f
  simp only [atZero244,z] at k
  rw [k,M243,AddMonoidHom.add_apply,AddMonoidHom.sub_apply]
  simp only [act243,if_true,atTwo244,turn243,AddMonoidHom.comp_apply,swap233,
    selectedV7231Basis,AddMonoidHom.sub_apply,AddMonoidHom.neg_apply,vertex246,
    ← selectedV7244DeckPack] at f ⊢
  linarith only [f]
end Reverse

section Operations
local notation "Z" => (SSet.toTop.obj K208)
variable {A : Type} [TopologicalSpace A]

def slots246 (p : List C(A,I)) (i : ℕ) (q : List C(A,I)) :=
  p.take i ++ q ++ p.drop i
def read246 (p : List C(A,I)) (x : A) := p.map (fun f => f x)

theorem selectedV7246Slot (p q : List C(A,I)) (i : ℕ) (x : A) :
    read246 (slots246 p i q) x = plug245 (read246 p x) i (read246 q x) := by
  simp [read246,slots246,plug245,List.map_take,List.map_drop]

theorem selectedV7246Family (p : List C(A,I)) :
    Continuous (fun x : A × Z => eval244 (read246 p x.1) x.2) := by
  let g : A × Z → (Fin p.length → I) × Z := fun x => (fun i => p.get i x.1,x.2)
  have a : Continuous g := (continuous_pi fun i => (p.get i).continuous.comp continuous_fst).prodMk
    continuous_snd
  have h := (selectedV7244Continuous p.length).comp a
  have b (x : A) : List.ofFn (fun i => p.get i x) = read246 p x := by
    change List.ofFn ((fun f : C(A,I) => f x) ∘ p.get) = _
    rw [← List.map_ofFn,List.ofFn_get]; rfl
  simpa only [Function.comp_def,g,b] using h

def cubeSlot246 (p q i : ℕ) : List C((Fin p → I) × (Fin q → I),I) :=
  slots246 (List.ofFn fun j => ⟨fun x => x.1 j,(continuous_apply j).comp continuous_fst⟩) i
    (List.ofFn fun j => ⟨fun x => x.2 j,(continuous_apply j).comp continuous_snd⟩)

theorem selectedV7246Cube (p q i : ℕ) :
    Continuous (fun x : ((Fin p → I) × (Fin q → I)) × Z =>
      eval244 (plug245 (List.ofFn x.1.1) i (List.ofFn x.1.2)) x.2) := by
  have a := selectedV7246Family (cubeSlot246 p q i)
  simp only [cubeSlot246,selectedV7246Slot,read246,List.map_ofFn] at a
  exact a

theorem selectedV7246Insert (p q i : ℕ) (h : i ≤ p) :
    ∃ f : C((Fin p → I) × (Fin q → I),Fin (p+q) → I),
      ∀ x, List.ofFn (f x) = plug245 (List.ofFn x.1) i (List.ofFn x.2) := by
  let l := cubeSlot246 p q i
  have e : l.length = p+q := by
    simp [l,cubeSlot246,slots246,Nat.min_eq_left h]; omega
  have t : ∃ g : C((Fin p → I) × (Fin q → I),Fin l.length → I),
      ∀ x, List.ofFn (g x) = read246 l x := by
    refine ⟨⟨fun x j => l.get j x,continuous_pi fun j => (l.get j).continuous⟩,fun x => ?_⟩
    change List.ofFn ((fun f : C(_,I) => f x) ∘ l.get) = _
    rw [← List.map_ofFn,List.ofFn_get]; rfl
  rw [e] at t
  obtain ⟨g,b⟩ := t
  refine ⟨g,fun x => ?_⟩
  rw [b]
  simp only [l,cubeSlot246,selectedV7246Slot,read246,List.map_ofFn]
  rfl
end Operations

#print axioms selectedV7246Lift
#print axioms selectedV7246Reflect
#print axioms selectedV7246Onto
#print axioms selectedV7246Mono
#print axioms selectedV7246Comparison
#print axioms selectedV7246Anti
#print axioms selectedV7246Double
#print axioms selectedV7246Even
#print axioms selectedV7246Image
#print axioms selectedV7246Fixed
#print axioms selectedV7246Pull
#print axioms selectedV7246Mixed
#print axioms selectedV7246Square
#print axioms selectedV7246Bar
#print axioms selectedV7246Prism
#print axioms selectedV7246PrismAct
#print axioms selectedV7246Filtration
#print axioms selectedV7246Diagonal
#print axioms selectedV7246Vertex
#print axioms selectedV7246Reverse
#print axioms selectedV7246Slot
#print axioms selectedV7246Family
#print axioms selectedV7246Cube
#print axioms selectedV7246Insert
end
end KUOS.Architecture.QiC60KanV7246
