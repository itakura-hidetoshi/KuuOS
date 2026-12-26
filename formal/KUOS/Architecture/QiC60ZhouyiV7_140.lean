import KUOS.Architecture.QiC60PhaseRecoveryV7_139

/-! Local four-image descent and six-line actions. The seam, orientation and
cyclic numbering are parameters of observation. No equality of histories is imposed.
Copyright Hidetoshi Itakura / 板倉英俊. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7140
open KUOS.Architecture.QiC60SharedEdgeV7139
open KUOS.Architecture.DependentOriginationEtaV155
open KUOS.Architecture.C60StrictPolarReal
open KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7137
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section


local notation "T₃" => Bool × Bool × Bool
local notation "Y₆" => (Bool × Bool × Bool) × (Bool × Bool × Bool)
local notation "P₄" => C60FourImage × C60FourImage

-- The defect bit keeps the entire incompatible fibre as well.
def SelectedV7140Sew (d : Bool) (x : T₃) : P₄ :=
  SelectedV7139Flags (x.1,x.2.1,(if d then !x.2.1 else x.2.1),x.2.2)

def SelectedV7140Gap (p : P₄) : Bool :=
  let b := SelectedV7139Flags.symm p
  b.2.1 != b.2.2.1

def SelectedV7140Read (p : P₄) : T₃ :=
  let b := SelectedV7139Flags.symm p
  (b.1,b.2.1,b.2.2.2)

local notation "S₁" => SelectedV7140Sew
local notation "G₁" => SelectedV7140Gap
local notation "R₁" => SelectedV7140Read

theorem selectedV7140Read (d : Bool) (x : T₃) :
    G₁ (S₁ d x) = d ∧ R₁ (S₁ d x) = x := by
  simp only [SelectedV7140Gap,SelectedV7140Read,SelectedV7140Sew,Equiv.symm_apply_apply]
  obtain ⟨a,b,c⟩ := x
  cases d <;> cases b <;> exact ⟨rfl,True.intro⟩

theorem selectedV7140Recover (p : P₄) : S₁ (G₁ p) (R₁ p) = p := by
  obtain ⟨⟨a,b,c,d⟩,rfl⟩ := SelectedV7139Flags.surjective p
  simp only [SelectedV7140Gap,SelectedV7140Read,SelectedV7140Sew,Equiv.symm_apply_apply]
  cases b <;> cases c <;> rfl

def SelectedV7140Fibre (d : Bool) : (T₃) ≃ {p : P₄ // G₁ p = d} where
  toFun x := ⟨S₁ d x,(selectedV7140Read d x).1⟩
  invFun p := R₁ p.val
  left_inv x := (selectedV7140Read d x).2
  right_inv p := Subtype.ext (by
    change S₁ d (R₁ p.val) = p.val
    exact (congrArg (fun b => S₁ b (R₁ p.val)) p.property.symm).trans (selectedV7140Recover _))

theorem selectedV7140Size (d : Bool) :
    Fintype.card {p : P₄ // G₁ p = d} = 8 := by
  rw [← Fintype.card_congr (SelectedV7140Fibre d)]
  decide

theorem selectedV7140Seam (p : P₄) :
    G₁ p = false ↔ (flagsEquiv.symm p.1).2 = (flagsEquiv.symm p.2).1 := by
  change ((flagsEquiv.symm p.1).2 != (flagsEquiv.symm p.2).1) = false ↔ _
  simp

-- The universal property holds for arbitrary families of local images.
theorem selectedV7140Pullback {A : Type*} (l r : A → C60FourImage) :
    (∀ a, (flagsEquiv.symm (l a)).2 = (flagsEquiv.symm (r a)).1) ↔
    ∃! t : A → T₃, ∀ a, S₁ false (t a) = (l a,r a) := by
  constructor
  · intro h
    refine ⟨fun a => R₁ (l a,r a),fun a => ?_,?_⟩
    · have e := selectedV7140Recover (l a,r a)
      rwa [(selectedV7140Seam _).mpr (h a)] at e
    · intro t ht
      funext a
      exact ((selectedV7140Read false (t a)).2).symm.trans (congrArg R₁ (ht a))
  · rintro ⟨t,u,_⟩ a
    apply (selectedV7140Seam (l a,r a)).mp
    rw [← u a]
    exact (selectedV7140Read _ _).1

-- Exact gluing fixes the admissible relation extensionally.
theorem selectedV7140Exact (P : (P₄) → Prop)
    (h : ∀ p, P p ↔ ∃ x, S₁ false x = p) :
    ∀ p, P p ↔ G₁ p = false := by
  intro p
  rw [h]
  constructor
  · rintro ⟨x,rfl⟩
    exact (selectedV7140Read _ _).1
  · intro u
    exact ⟨R₁ p,by rw [← u]; exact selectedV7140Recover p⟩

theorem selectedV7140Minimal {A : Type} [Fintype A] (c : (T₃) → A)
    (h : Function.Injective c) : 8 ≤ Fintype.card A := by
  have k := Fintype.card_le_of_injective c h
  simpa using k

theorem selectedV7140Physical (e f : Edge) :
    Function.Injective (fun x : Bool × (T₃) =>
      (c60FourImageActualFlag e (S₁ x.1 x.2).1,c60FourImageActualFlag f (S₁ x.1 x.2).2)) := by
  intro x y h
  have a : S₁ x.1 x.2 = S₁ y.1 y.2 :=
    Prod.ext (c60FourImageActualFlag_injective e (congrArg Prod.fst h))
      (c60FourImageActualFlag_injective f (congrArg Prod.snd h))
  exact Prod.ext (((selectedV7140Read _ _).1).symm.trans
    ((congrArg G₁ a).trans (selectedV7140Read _ _).1))
    (((selectedV7140Read _ _).2).symm.trans ((congrArg R₁ a).trans (selectedV7140Read _ _).2))

def SelectedV7140Double : (Y₆) ≃
    ({p : P₄ // G₁ p = false} × {p : P₄ // G₁ p = false}) :=
  Equiv.prodCongr (SelectedV7140Fibre false) (SelectedV7140Fibre false)

theorem selectedV7140SixtyFour :
    Fintype.card (Y₆) = 64 ∧ Fintype.card (T₃) = 8 := by decide

-- Line order is bottom to top. No named historical order is assumed.
def SelectedV7140Lines : (Y₆) ≃ (Fin 6 → Bool) where
  toFun x := ![x.1.1,x.1.2.1,x.1.2.2,x.2.1,x.2.2.1,x.2.2.2]
  invFun f := ((f 0,f 1,f 2),(f 3,f 4,f 5))
  left_inv _ := rfl
  right_inv f := by funext i; fin_cases i <;> rfl

local notation "L₆" => Fin 6 → Bool
def SelectedV7140Change (i : Fin 6) (x : L₆) : L₆ :=
  fun j => if j = i then !(x j) else x j

def SelectedV7140Opp (x : L₆) : L₆ := fun j => !(x j)
def SelectedV7140Rev (x : L₆) : L₆ := fun j => x (Fin.rev j)
def SelectedV7140Inner (x : L₆) : L₆ := ![x 1,x 2,x 3,x 2,x 3,x 4]
local notation "C₁" => SelectedV7140Change
local notation "O₁" => SelectedV7140Opp
local notation "V₁" => SelectedV7140Rev
local notation "N₁" => SelectedV7140Inner

theorem selectedV7140Change (x : L₆) (i j : Fin 6) :
    C₁ i x i = !(x i) ∧ (j ≠ i → C₁ i x j = x j) ∧
    C₁ i (C₁ i x) = x ∧ C₁ i (C₁ j x) = C₁ j (C₁ i x) := by
  refine ⟨by simp [SelectedV7140Change],fun h => if_neg h,?_,?_⟩
  · funext k
    by_cases h : k = i <;> simp [SelectedV7140Change,h]
  · funext k
    simp only [SelectedV7140Change]
    split_ifs <;> rfl

theorem selectedV7140Actions (x : L₆) (i : Fin 6) :
    O₁ (O₁ x) = x ∧ V₁ (V₁ x) = x ∧ O₁ (V₁ x) = V₁ (O₁ x) ∧
    V₁ (C₁ i x) = C₁ (Fin.rev i) (V₁ x) ∧ O₁ (C₁ i x) = C₁ i (O₁ x) ∧
    N₁ (O₁ x) = O₁ (N₁ x) ∧ N₁ (V₁ x) = V₁ (N₁ x) ∧
    N₁ (N₁ (N₁ x)) = V₁ (N₁ (N₁ x)) := by
  refine ⟨?_,?_,rfl,?_,?_,?_,?_,?_⟩
  · funext j
    simp [SelectedV7140Opp]
  · funext j; fin_cases j <;> rfl
  · funext j
    have h : Fin.rev j = i ↔ j = Fin.rev i :=
      (show ∀ a b : Fin 6, Fin.rev a = b ↔ a = Fin.rev b by decide) j i
    simp only [SelectedV7140Rev,SelectedV7140Change,h]
  · funext j
    by_cases h : j = i <;> simp [SelectedV7140Opp,SelectedV7140Change,h]
  all_goals funext j; fin_cases j <;> rfl

theorem selectedV7140Loss (x y : L₆) :
    N₁ x = N₁ y ↔ x 1 = y 1 ∧ x 2 = y 2 ∧ x 3 = y 3 ∧ x 4 = y 4 := by
  constructor
  · intro e
    exact ⟨congrFun e 0,congrFun e 1,congrFun e 2,congrFun e 5⟩
  · rintro ⟨a,b,c,d⟩
    rw [SelectedV7140Inner,SelectedV7140Inner,a,b,c,d]

-- Ordered pairs of changes are recorded in the two genuine branches.
def SelectedV7140Act (i j : Fin 6) (x : L₆) (b : Bool) :=
  if b then C₁ j x else C₁ i x

section Native




variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical



theorem selectedV7140History {r s : Rte} (f : Tri r s)
    (i j : Fin 6) (ne : i ≠ j) (x : L₆) :
    let a := SelectedV7140Act i j
    a x false ≠ a x true ∧ a (a x false) true = a (a x true) false ∧
    ∃ (X : S f f) (b : SelectedV7133Fork (fun z : X ⟶ X => selectedV763Genuine f f z)),
      b.val.1 ≫ b.val.2 ≠ b.val.2 ≫ b.val.1 ∧ ¬ SelectedV7133Fill b.val.1 b.val.2 ∧
      ∀ (I Z : Type) [Category.{0} I] [Category.{0} Z]
        (O : S f f ⥤ (I ⥤ Z)), SelectedV7135Local O →
          (∃ k, (O.map b.val.1).app k ≫ (O.map b.val.2).app k ≠
            (O.map b.val.2).app k ≫ (O.map b.val.1).app k) ∧
          ¬ SelectedV7133Fill (O.map b.val.1) (O.map b.val.2) := by
  obtain ⟨X,b,h,t,_⟩ := genuineJoint f
  refine ⟨?_,(selectedV7140Change x j i).2.2.2,X,b,h.2.2.2.1,h.1,?_⟩
  · intro e
    have k : C₁ i x i = C₁ j x i := congrFun e i
    rw [(selectedV7140Change x i i).1,(selectedV7140Change x j i).2.1 ne] at k
    cases v : x i <;> simp [v] at k
  · intro I Z _ _ O loc
    exact (t I Z O loc).2.2
end Native


-- Clock parametrization by four starting points and 960 ticks.
def SelectedV7140Orbit (z : Fin 4 × Fin 960) : Fin 60 × Fin 64 :=
  (⟨z.2.val % 60,by omega⟩,⟨(z.2.val + z.1.val) % 64,by omega⟩)

theorem selectedV7140Orbit : Function.Bijective SelectedV7140Orbit := by
  apply (Fintype.bijective_iff_injective_and_card _).mpr
  refine ⟨?_,by simp⟩
  rintro ⟨a,t⟩ ⟨b,u⟩ e
  have h : t.val % 60 = u.val % 60 := congrArg (fun z => z.1.val) e
  have k : (t.val + a.val) % 64 = (u.val + b.val) % 64 := congrArg (fun z => z.2.val) e
  have p : a = b := by
    apply Fin.ext
    have q : (a.val : ℤ) - b.val = 4 *
        (16 * (↑((t.val+a.val)/64) - ↑((u.val+b.val)/64)) -
         15 * (↑(t.val/60) - ↑(u.val/60))) := by omega
    omega
  subst b
  refine Prod.ext rfl ?_
  change t = u
  apply Fin.ext
  have d : (t.val : ℤ) - u.val = 960 *
      ((↑(t.val/60) - ↑(u.val/60)) - (↑((t.val+a.val)/64) - ↑((u.val+a.val)/64))) := by omega
  omega

def SelectedV7140Clock (order : (Y₆) ≃ Fin 64) (x : Fin 60 × (Y₆)) (n : ℕ) :
    Fin 60 × (Y₆) :=
  (⟨(x.1.val+n)%60,by omega⟩,order.symm ⟨((order x.2).val+n)%64,by omega⟩)

theorem selectedV7140Period (order : (Y₆) ≃ Fin 64) (x : Fin 60 × (Y₆)) (n : ℕ) :
    SelectedV7140Clock order x n = x ↔ 960 ∣ n := by
  obtain ⟨a,b⟩ := x
  rw [SelectedV7140Clock,Prod.mk.injEq]
  have k : ∀ u, order.symm u = b ↔ u = order b := fun u => order.symm_apply_eq
  simp only [k,Fin.ext_iff]
  constructor
  · rintro ⟨ha,hb⟩
    have eq : n = 960 * ((a.val+n)/60 - ((order b).val+n)/64) := by omega
    exact ⟨(a.val+n)/60 - ((order b).val+n)/64,eq⟩
  · rintro ⟨m,rfl⟩
    omega

theorem selectedV7140Four (order : (Y₆) ≃ Fin 64) (x : Fin 60 × (Y₆)) :
    ∃! z : Fin 4 × Fin 960,
      SelectedV7140Clock order (0,order.symm ⟨z.1.val,by omega⟩) z.2.val = x := by
  let e := Equiv.prodCongr (Equiv.refl (Fin 60)) order.symm
  have b := e.bijective.comp selectedV7140Orbit
  have t (z : Fin 4 × Fin 960) :
      SelectedV7140Clock order (0,order.symm ⟨z.1.val,by omega⟩) z.2.val =
        e (SelectedV7140Orbit z) := by
    simp [SelectedV7140Clock,e,SelectedV7140Orbit,Nat.add_comm]
  obtain ⟨z,h⟩ := b.2 x
  exact ⟨z,(t z).trans h,fun y u => b.1 ((t y).symm.trans (u.trans h.symm))⟩


section Recovery
local notation "Chart₆" => ({p : P₄ // G₁ p = false} × {p : P₄ // G₁ p = false})

def SelectedV7140Observe : Discrete (Y₆) ⥤ Discrete (Chart₆) :=
  Discrete.functor (fun x => Discrete.mk (SelectedV7140Double x))

def SelectedV7140Restore : Discrete (Chart₆) ⥤ Discrete (Y₆) :=
  Discrete.functor (fun x => Discrete.mk (SelectedV7140Double.symm x))

theorem selectedV7140Descent :
    Nonempty (𝟭 (Discrete (Y₆)) ≅ SelectedV7140Observe ⋙ SelectedV7140Restore) ∧
      SelectedV7135Local SelectedV7140Observe := by
  have e : 𝟭 (Discrete (Y₆)) ≅ SelectedV7140Observe ⋙ SelectedV7140Restore := by
    refine NatIso.ofComponents (fun X => eqToIso ?_) (by intros; exact Subsingleton.elim _ _)
    cases X with
    | mk x => exact congrArg Discrete.mk (SelectedV7140Double.symm_apply_apply x).symm
  exact ⟨⟨e⟩,(selectedV7135Retract _).mpr ⟨SelectedV7140Restore,⟨e⟩⟩⟩

theorem selectedV7140Transport {D : Type} [Category.{0} D] (H : Discrete (Chart₆) ⥤ D)
    (h : SelectedV7135Local H) :
    ∃ L : D ⥤ Discrete (Y₆), Nonempty (𝟭 _ ≅ (SelectedV7140Observe ⋙ H) ⋙ L) :=
  (selectedV7135Retract _).mp (successiveCovers _ H selectedV7140Descent.2 h)

def SelectedV7140Word (x : L₆) := [x 0,x 1,x 2,x 3,x 4,x 5]

theorem selectedV7140Window {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) {I : Type} (live : ℕ → I → Set ℕ) (keep : ℕ → I → Prop)
    (cover : ∀ n < 6, ∃ t j, keep t j ∧ n ∈ live t j) :
    Function.Injective (fun x : Y₆ => SelectedV7139Read i live keep
      (SelectedV7140Word (SelectedV7140Lines x))) := by
  intro x y h
  have u := finiteWindow i (fun a : {z : ℕ × I // keep z.1 z.2} => live a.val.1 a.val.2)
    6 (fun n hn => by
      obtain ⟨t,j,a,b⟩ := cover n hn
      exact ⟨⟨(t,j),a⟩,b⟩)
    (x := SelectedV7140Word (SelectedV7140Lines x))
    (y := SelectedV7140Word (SelectedV7140Lines y)) (by simp [SelectedV7140Word])
    (by simp [SelectedV7140Word]) h
  apply SelectedV7140Lines.injective
  simp only [SelectedV7140Word,List.cons.injEq] at u
  funext j
  obtain ⟨a,b,c,d,e,f,_⟩ := u
  fin_cases j
  · exact a
  · exact b
  · exact c
  · exact d
  · exact e
  · exact f

end Recovery

-- An equality test on a common alphabet works precisely if it separates both bits.
theorem selectedV7140Shared {A : Type} (s : Bool → A) :
    (∀ p : P₄, (s (flagsEquiv.symm p.1).2 = s (flagsEquiv.symm p.2).1 ↔
      ∃ x, S₁ false x = p)) ↔ Function.Injective s := by
  have c (p : P₄) : (∃ x, S₁ false x = p) ↔
      (flagsEquiv.symm p.1).2 = (flagsEquiv.symm p.2).1 :=
    (selectedV7140Exact (fun p => ∃ x, S₁ false x = p) (fun _ => Iff.rfl) p).trans
      (selectedV7140Seam p)
  constructor
  · intro h a b e
    have u := (h (flagsEquiv (false,a),flagsEquiv (b,false))).trans
      (c (flagsEquiv (false,a),flagsEquiv (b,false)))
    simp only [Equiv.symm_apply_apply] at u
    exact u.mp e
  · intro h p
    exact h.eq_iff.trans (c p).symm

theorem selectedV7140OneBit {A : Type} [Fintype A] (s : Bool → A)
    (h : ∀ p : P₄, (s (flagsEquiv.symm p.1).2 = s (flagsEquiv.symm p.2).1 ↔
      ∃ x, S₁ false x = p)) :
    2 ≤ Fintype.card A ∧ (Fintype.card A = 2 → Function.Bijective s) := by
  have inj := (selectedV7140Shared s).mp h
  exact ⟨by simpa using Fintype.card_le_of_injective s inj,
    fun e => (Fintype.bijective_iff_injective_and_card _).mpr ⟨inj,by simp [e]⟩⟩

-- The very same word drives the line action and the genuine history.
section Record
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
def SelectedV7140Run (b : SelectedV7133Fork G) (i j : Fin 6) (x : L₆) (w : List Bool) :=
  (w.foldl (SelectedV7140Act i j) x,selectedV7114History b.val.1 b.val.2 w)

theorem selectedV7140Record (b : SelectedV7133Fork G) (i j : Fin 6) (x : L₆) :
    let a := SelectedV7140Run b i j x [false,true]
    let c := SelectedV7140Run b i j x [true,false]
    a.1 = c.1 ∧ a.2 ≠ c.2 ∧ ¬ SelectedV7133Fill a.2 c.2 := by
  have bad : ¬ SelectedV7133Fill
      (b.val.1 ≫ b.val.2) (b.val.2 ≫ b.val.1) := by
    rintro ⟨Z,u,v,e⟩
    apply b.property.2.2
    exact ⟨Z,(b.val.1 ≫ b.val.2) ≫ u,⟨b.val.2 ≫ u,(Category.assoc _ _ _).symm⟩,
      ⟨b.val.1 ≫ v,(Category.assoc _ _ _).symm.trans e.symm⟩⟩
  refine ⟨(selectedV7140Change x j i).2.2.2,?_⟩
  change (b.val.1 ≫ b.val.2 ≫ 𝟙 X) ≠ (b.val.2 ≫ b.val.1 ≫ 𝟙 X) ∧
    ¬ SelectedV7133Fill (b.val.1 ≫ b.val.2 ≫ 𝟙 X) (b.val.2 ≫ b.val.1 ≫ 𝟙 X)
  rw [Category.comp_id,Category.comp_id]
  exact ⟨fun e => bad ⟨X,𝟙 _,𝟙 _,by rw [e]⟩,bad⟩
end Record

-- Read the second flag in face-first order. The seam then compares actual faces.
def SelectedV7140Swap (y : C60FourImage) : C60FourImage :=
  flagsEquiv (flagsEquiv.symm y).swap

theorem selectedV7140Swap (y : C60FourImage) :
    SelectedV7140Swap (SelectedV7140Swap y) = y := by
  simp [SelectedV7140Swap]

def SelectedV7140Common (e : Edge) (p : P₄) :=
  (c60FourImageActualFlag e p.1).2 = (c60FourImageActualFlag e p.2).2

theorem selectedV7140Common (e : Edge) (x y : C60FourImage) :
    SelectedV7140Common e (x,y) ↔ G₁ (x,SelectedV7140Swap y) = false := by
  rw [selectedV7140Seam]
  simp only [SelectedV7140Swap,Equiv.symm_apply_apply]
  change faceAt e (flagsEquiv.symm x).2 = faceAt e (flagsEquiv.symm y).2 ↔
    (flagsEquiv.symm x).2 = (flagsEquiv.symm y).2
  constructor
  · intro h
    have eq := corner_injective e (false,(flagsEquiv.symm x).2)
      (false,(flagsEquiv.symm y).2) (Prod.ext rfl h)
    have proj := congrArg Prod.snd eq
    exact proj
  · exact congrArg (faceAt e)

def SelectedV7140Edge (e : Edge) : (T₃) ≃ {p : P₄ // SelectedV7140Common e p} where
  toFun x := ⟨((S₁ false x).1,SelectedV7140Swap (S₁ false x).2),
    (selectedV7140Common _ _ _).mpr (by
      rw [selectedV7140Swap]
      exact (selectedV7140Read _ _).1)⟩
  invFun p := R₁ (p.val.1,SelectedV7140Swap p.val.2)
  left_inv x := by
    change R₁ ((S₁ false x).1,SelectedV7140Swap (SelectedV7140Swap (S₁ false x).2)) = x
    rw [selectedV7140Swap]
    exact (selectedV7140Read _ _).2
  right_inv p := by
    obtain ⟨⟨x,y⟩,h⟩ := p
    have a := selectedV7140Recover (x,SelectedV7140Swap y)
    rw [(selectedV7140Common e x y).mp h] at a
    apply Subtype.ext
    change ((S₁ false (R₁ (x,SelectedV7140Swap y))).1,
      SelectedV7140Swap (S₁ false (R₁ (x,SelectedV7140Swap y))).2) = (x,y)
    rw [a]
    exact Prod.ext rfl (selectedV7140Swap y)

def SelectedV7140TwoEdges (e f : Edge) : (Y₆) ≃
    ({p : P₄ // SelectedV7140Common e p} × {p : P₄ // SelectedV7140Common f p}) :=
  Equiv.prodCongr (SelectedV7140Edge e) (SelectedV7140Edge f)

section Eta
set_option backward.isDefEq.respectTransparency false
variable {A I : Type} (V : I → Set A)

def SelectedV7140Eta (U : Set A) (x : A → Bool) :=
  (SelectedV7130Eta U).map (SelectedV7131Family (U := U) (fun k => [x k.val]))

theorem selectedV7140Eta (U : Set A) (x y : A → Bool) :
    SelectedV7140Eta U x = SelectedV7140Eta U y ↔ ∀ a ∈ U, x a = y a := by
  unfold SelectedV7140Eta
  rw [selectedV7131Eta]
  constructor
  · intro h a ha
    exact (List.cons.inj (congrFun h ⟨a,ha⟩)).1
  · intro h
    funext k
    exact congrArg (fun b => [b]) (h k.val k.property)

theorem selectedV7140Cover :
    (∀ x y : A → Bool, (∀ i, SelectedV7140Eta (V i) x = SelectedV7140Eta (V i) y) → x = y) ↔
    ∀ a, ∃ i, a ∈ V i := by
  classical
  constructor
  · intro h a
    by_contra bad
    have t := h (fun _ => false) (fun b => if b = a then true else false) (by
      intro i
      apply (selectedV7140Eta _ _ _).mpr
      intro b hb
      exact (if_neg (show b ≠ a from fun e => bad ⟨i,e ▸ hb⟩)).symm)
    have k := congrFun t a
    simp at k
  · intro h x y e
    funext a
    obtain ⟨i,ha⟩ := h a
    exact (selectedV7140Eta _ _ _).mp (e i) a ha

theorem selectedV7140Glue (h : ∀ a, ∃ i, a ∈ V i) (l : I → A → Bool) :
    (∀ i j a, a ∈ V i → a ∈ V j → l i a = l j a) ↔
      ∃! x : A → Bool, ∀ i, SelectedV7140Eta (V i) x = SelectedV7140Eta (V i) (l i) := by
  constructor
  · intro agree
    choose idx hit using h
    refine ⟨fun a => l (idx a) a,fun i =>
      (selectedV7140Eta _ _ _).mpr (fun a ha => agree _ _ _ (hit a) ha),?_⟩
    intro y e
    funext a
    exact (selectedV7140Eta _ _ _).mp (e (idx a)) a (hit a)
  · rintro ⟨x,e,_⟩ i j a hi hj
    exact ((selectedV7140Eta _ _ _).mp (e i) a hi).symm.trans
      ((selectedV7140Eta _ _ _).mp (e j) a hj)

theorem selectedV7140Hex (U : I → Set (Fin 6)) :
    (∀ x y : Y₆, (∀ i, SelectedV7140Eta (U i) (SelectedV7140Lines x) =
      SelectedV7140Eta (U i) (SelectedV7140Lines y)) → x = y) ↔ ∀ a, ∃ i, a ∈ U i := by
  rw [← selectedV7140Cover U]
  constructor
  · intro h x y e
    apply SelectedV7140Lines.symm.injective
    apply h
    simp only [Equiv.apply_symm_apply]
    exact e
  · intro h x y e
    exact SelectedV7140Lines.injective (h _ _ e)
end Eta

#print axioms SelectedV7140Sew
#print axioms SelectedV7140Gap
#print axioms SelectedV7140Read
#print axioms selectedV7140Read
#print axioms selectedV7140Recover
#print axioms SelectedV7140Fibre
#print axioms selectedV7140Size
#print axioms selectedV7140Seam
#print axioms selectedV7140Pullback
#print axioms selectedV7140Exact
#print axioms selectedV7140Minimal
#print axioms selectedV7140Physical
#print axioms SelectedV7140Double
#print axioms selectedV7140SixtyFour
#print axioms SelectedV7140Lines
#print axioms SelectedV7140Change
#print axioms SelectedV7140Opp
#print axioms SelectedV7140Rev
#print axioms SelectedV7140Inner
#print axioms selectedV7140Change
#print axioms selectedV7140Actions
#print axioms selectedV7140Loss
#print axioms SelectedV7140Act
#print axioms selectedV7140History
#print axioms SelectedV7140Orbit
#print axioms selectedV7140Orbit
#print axioms SelectedV7140Clock
#print axioms selectedV7140Period
#print axioms selectedV7140Four
#print axioms SelectedV7140Observe
#print axioms SelectedV7140Restore
#print axioms selectedV7140Descent
#print axioms selectedV7140Transport
#print axioms SelectedV7140Word
#print axioms selectedV7140Window
#print axioms selectedV7140Shared
#print axioms selectedV7140OneBit
#print axioms SelectedV7140Run
#print axioms selectedV7140Record
#print axioms SelectedV7140Swap
#print axioms selectedV7140Swap
#print axioms SelectedV7140Common
#print axioms selectedV7140Common
#print axioms SelectedV7140Edge
#print axioms SelectedV7140TwoEdges
#print axioms SelectedV7140Eta
#print axioms selectedV7140Eta
#print axioms selectedV7140Cover
#print axioms selectedV7140Glue
#print axioms selectedV7140Hex

end
end KUOS.Architecture.QiC60SharedEdgeV7140
