import KUOS.Architecture.QiC60KanV7_123
import Mathlib.AlgebraicTopology.Quasicategory.Nerve
import Mathlib.AlgebraicTopology.SimplicialSet.KanComplex.MulStruct

/-! Based simplices, signed dual graph normal forms and a directed product.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60SharedEdgeV7122

open KUOS.Architecture.QiC60SharedEdgeV7120
open KUOS.Architecture.QiC60SharedEdgeV7119
open KUOS.Architecture.QiC60SharedEdgeV7107
open KUOS.Architecture.QiC60SharedEdgeV7118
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

open KUOS.Architecture.QiC60SharedEdgeV7121
open Simplicial SSet Opposite CategoryTheory.Limits
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 16000000
noncomputable section

section Dual
local notation "root₄" => Polygon.pentagon Vertex.north
local notation "δ₄" => selectedV7123Cob
local notation "E₄" => (Edge → ℤ)

def selectedV7124Slot (i : ZMod 5) : Slot :=
  match i.val with
  | 0 => .s0
  | 1 => .s1
  | 2 => .s2
  | 3 => .s3
  | _ => .s4

/-- One distinguished edge per polygon. At the root this closes the odd cycle. -/
def selectedV7124Pivot (p : Polygon) : Edge :=
  match p with
  | .pentagon .north => .cross (.northSpoke 0)
  | .hexagon (.top i) => .around ⟨.north,selectedV7124Slot i⟩
  | .pentagon (.upper i) => .around ⟨.upper i,.s0⟩
  | .hexagon (.beltUpper i) => .around ⟨.upper i,.s1⟩
  | .hexagon (.beltLower i) => .cross (.crossShifted i)
  | .hexagon (.bottom i) => .cross (.lowerRing i)
  | .pentagon (.lower i) => .around ⟨.lower i,.s0⟩
  | .pentagon .south => .around ⟨.south,.s0⟩

def selectedV7124Up (p : Polygon) : Polygon :=
  match p with
  | .pentagon .north => root₄
  | .hexagon (.top _) => root₄
  | .pentagon (.upper i) => .hexagon (.top i)
  | .hexagon (.beltUpper i) => .pentagon (.upper i)
  | .hexagon (.beltLower i) => .hexagon (.beltUpper i)
  | .hexagon (.bottom i) => .hexagon (.beltLower i)
  | .pentagon (.lower i) => .hexagon (.bottom i)
  | .pentagon .south => .hexagon (.bottom 0)

def selectedV7124Depth (p : Polygon) : ℕ :=
  match p with
  | .pentagon .north => 0
  | .hexagon (.top _) => 1
  | .pentagon (.upper _) => 2
  | .hexagon (.beltUpper _) => 3
  | .hexagon (.beltLower _) => 4
  | .hexagon (.bottom _) => 5
  | .pentagon (.lower _) => 6
  | .pentagon .south => 6

local notation "pv₄" => selectedV7124Pivot
local notation "up₄" => selectedV7124Up
local notation "dp₄" => selectedV7124Depth
local notation "t₀" => Polygon.hexagon (Triangle.top 0)
local notation "t₄" => Polygon.hexagon (Triangle.top 4)

theorem selectedV7124Tree :
    ∀ p : Polygon, p ≠ root₄ → dp₄ (up₄ p) < dp₄ p ∧
      ((faceAt (pv₄ p) false = p ∧ faceAt (pv₄ p) true = up₄ p) ∨
       (faceAt (pv₄ p) true = p ∧ faceAt (pv₄ p) false = up₄ p)) := by decide

theorem selectedV7124Step (a : Polygon → ℤ) (p : Polygon) (h : p ≠ root₄) :
    δ₄ a (pv₄ p) = a p + a (up₄ p) := by
  unfold selectedV7123Cob
  rcases (selectedV7124Tree p h).2 with ⟨u,v⟩|⟨u,v⟩
  · rw [u,v]
  · rw [u,v,add_comm]

def selectedV7124Free := {e : Edge // ¬ ∃ p, pv₄ p = e}
local notation "L₄" => selectedV7124Free

theorem selectedV7124Count : Fintype.card {e : Edge // ¬ ∃ p, pv₄ p = e} = 58 := by
  have inj : Function.Injective pv₄ := by
    have t : ∀ x y, pv₄ x = pv₄ y → x = y := by decide
    exact fun {x y} => t x y
  have e : Polygon ≃ {e : Edge // ∃ p, pv₄ p = e} :=
    Equiv.ofInjective pv₄ inj
  rw [Fintype.card_subtype_compl,← Fintype.card_congr e,edge_card,face_card]

def selectedV7124Index (w : E₄) : ℤ := w (pv₄ t₀) + w (pv₄ t₄) - w (pv₄ root₄)
local notation "ix₄" => selectedV7124Index

theorem selectedV7124Root (a : Polygon → ℤ) : ix₄ (δ₄ a) = 2 * a root₄ := by
  change a root₄ + a t₀ + (a root₄ + a t₄) - (a t₀ + a t₄) = _
  omega

def selectedV7124Potential (w : E₄) (p : Polygon) : ℤ :=
  if h : p = root₄ then ix₄ w / 2
  else w (pv₄ p) - selectedV7124Potential w (up₄ p)
termination_by dp₄ p
decreasing_by exact (selectedV7124Tree p h).1

local notation "pot₄" => selectedV7124Potential

theorem selectedV7124Fit (w : E₄) (h : ix₄ w % 2 = 0) (p : Polygon) :
    δ₄ (pot₄ w) (pv₄ p) = w (pv₄ p) := by
  have recEq (x : Polygon) : pot₄ w x =
      (if x = root₄ then ix₄ w / 2 else w (pv₄ x) - pot₄ w (up₄ x)) := by
    conv_lhs => unfold selectedV7124Potential
    split <;> rfl
  have k (x : Polygon) (t : x ≠ root₄) : δ₄ (pot₄ w) (pv₄ x) = w (pv₄ x) := by
    rw [selectedV7124Step _ x t,recEq x,if_neg t,sub_add_cancel]
  by_cases u : p = root₄
  · subst p
    have a := selectedV7124Root (pot₄ w)
    unfold selectedV7124Index at a
    rw [k t₀ (by decide),k t₄ (by decide),recEq root₄,if_pos rfl] at a
    unfold selectedV7124Index at *
    omega
  exact k p u

theorem selectedV7124Rigid (a : Polygon → ℤ) (z : ℤ)
    (h : ∀ p, δ₄ a (pv₄ p) = z) : ∀ p, 2 * a p = z := by
  suffices t : ∀ n : ℕ, ∀ p, dp₄ p < n → 2 * a p = z from fun p => t _ p (Nat.lt_succ_self _)
  intro n
  induction n with
  | zero => intros; omega
  | succ n ih =>
    intro p k
    by_cases u : p = root₄
    · subst p
      have r := selectedV7124Root a
      unfold selectedV7124Index at r
      rw [h,h,h] at r
      omega
    have b := h p
    rw [selectedV7124Step a p u] at b
    have d := (selectedV7124Tree p u).1
    have r := ih (up₄ p) (by omega)
    omega

def selectedV7124Rep (f : L₄ → ℤ) (z : ℤ) (e : Edge) : ℤ :=
  if h : ¬ ∃ p, pv₄ p = e then f ⟨e,h⟩ + z else z

local notation "rep₄" => selectedV7124Rep

theorem selectedV7124PivotValue (f : L₄ → ℤ) (z : ℤ) (p : Polygon) :
    rep₄ f z (pv₄ p) = z :=
  by rw [selectedV7124Rep,dif_neg (by intro h; exact h ⟨p,rfl⟩)]

theorem selectedV7124Normal (w : E₄) :
    ∃ (a : Polygon → ℤ) (f : L₄ → ℤ), w = δ₄ a + rep₄ f (ix₄ w % 2) := by
  let z := ix₄ w % 2
  let v : E₄ := fun e => w e - z
  have h : ix₄ v % 2 = 0 := by
    dsimp only [v,z,selectedV7124Index]
    omega
  refine ⟨pot₄ v,fun e => v e.val - δ₄ (pot₄ v) e.val,?_⟩
  funext e
  rw [Pi.add_apply,selectedV7124Rep]
  split
  · change w e = δ₄ (pot₄ v) e + (w e - z - δ₄ (pot₄ v) e + z)
    omega
  · rename_i k
    obtain ⟨p,rfl⟩ := not_not.mp k
    rw [selectedV7124Fit v h p]
    exact (sub_add_cancel (w (pv₄ p)) z).symm

theorem selectedV7124Classify (f g : L₄ → ℤ) (z t : ℤ) :
    (∃ a, δ₄ a = rep₄ f z - rep₄ g t) ↔ f = g ∧ z % 2 = t % 2 := by
  constructor
  · rintro ⟨a,h⟩
    have u (p : Polygon) : δ₄ a (pv₄ p) = z-t := by
      rw [h,Pi.sub_apply,selectedV7124PivotValue f z p,selectedV7124PivotValue g t p]
    have v := selectedV7124Rigid a (z-t) u
    have r := v root₄
    refine ⟨?_,by omega⟩
    funext e
    have b := congrFun h e.val
    rw [Pi.sub_apply,selectedV7124Rep,selectedV7124Rep,dif_pos e.property,dif_pos e.property] at b
    change a (faceAt e.val false) + a (faceAt e.val true) = f e + z - (g e + t) at b
    have i := v (faceAt e.val false)
    have j := v (faceAt e.val true)
    omega
  · rintro ⟨rfl,k⟩
    obtain ⟨a,h⟩ := (selectedV7123Torsion (z-t)).mpr (by omega)
    refine ⟨a,?_⟩
    rw [h]
    funext e
    rw [Pi.sub_apply,selectedV7124Rep,selectedV7124Rep]
    split <;> omega

theorem selectedV7124Sum (f g : L₄ → ℤ) (z t : ℤ) :
    rep₄ f z + rep₄ g t = rep₄ (f+g) (z+t) := by
  funext e
  simp only [Pi.add_apply,selectedV7124Rep]
  split <;> omega
end Dual

local notation "N₄" => selectedV7120Nerve
local notation "D₄" => SelectedV7120Data
local notation "V₄" => selectedV7120Vector
local notation "P₄" => (ℤ × ℤ)
local notation "tr₄" => SelectedV7120Triangle
local notation "tet₄" => SelectedV7120Tetra

section Spheres

def selectedV7124Base (n : ℕ) : D₄ (Fin (n+1)) :=
  ⟨(fun _ _ => 0,fun _ _ _ => 0),fun _ _ _ => rfl,fun _ _ _ _ => rfl,
    fun _ _ _ _ _ => (selectedV7120Spheres _).mpr ⟨0,rfl,fun _ e => congrArg Prod.snd e⟩,
    fun _ _ _ _ _ _ _ => (selectedV7120Based 0 0).mpr rfl⟩

local notation "B₄" => selectedV7124Base

def SelectedV7124Based {n : ℕ} (q : D₄ (Fin (n+2))) : Prop :=
  ∀ i : Fin (n+2), selectedV7120Nerve.δ i q = B₄ n

theorem selectedV7124BaseFaces (n : ℕ) : SelectedV7124Based (B₄ (n+1)) := fun _ => rfl

theorem selectedV7124FaceZero {n : ℕ} (q : D₄ (Fin (n+2))) (h : SelectedV7124Based q)
    (i j k r : Fin (n+2)) (a : i ≠ r) (b : j ≠ r) (c : k ≠ r) :
    q.val.1 i j = 0 ∧ q.val.2 i j k = 0 := by
  obtain ⟨x,rfl⟩ := Fin.exists_succAbove_eq a
  obtain ⟨y,rfl⟩ := Fin.exists_succAbove_eq b
  obtain ⟨z,rfl⟩ := Fin.exists_succAbove_eq c
  exact ⟨congrArg (fun f : D₄ (Fin (n+1)) => f.val.1 x y) (h r),
    congrArg (fun f : D₄ (Fin (n+1)) => f.val.2 x y z) (h r)⟩

theorem selectedV7124Omit {n : ℕ} (hn : 2 ≤ n) (i j k : Fin (n+2)) :
    ∃ r, i ≠ r ∧ j ≠ r ∧ k ≠ r := by
  by_contra h
  have t : ({i,j,k} : Finset (Fin (n+2))) = Finset.univ := by
    ext r
    simp only [Finset.mem_univ,iff_true,Finset.mem_insert,Finset.mem_singleton]
    by_contra u
    exact h ⟨r,fun e => u (.inl e.symm),fun e => u (.inr (.inl e.symm)),
      fun e => u (.inr (.inr e.symm))⟩
  have l : ({i,j,k} : Finset (Fin (n+2))).card ≤ 3 := by
    exact le_trans (Finset.card_insert_le _ _) (Nat.succ_le_succ
      (le_trans (Finset.card_insert_le _ _) (by simp)))
  rw [t,Finset.card_univ,Fintype.card_fin] at l
  omega

theorem selectedV7124Higher {n : ℕ} (hn : 2 ≤ n) (q : D₄ (Fin (n+2))) :
    SelectedV7124Based q ↔ q = B₄ (n+1) := by
  constructor
  · intro h
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      obtain ⟨r,u,v,w⟩ := selectedV7124Omit hn i j j
      exact (selectedV7124FaceZero q h i j j r u v w).1
    · funext i j k
      obtain ⟨r,u,v,w⟩ := selectedV7124Omit hn i j k
      exact (selectedV7124FaceZero q h i j k r u v w).2
  · rintro rfl
    exact selectedV7124BaseFaces n

theorem selectedV7124SphereFaces (z : ℤ) : SelectedV7124Based (selectedV7120Sphere z) := by
  intro i
  apply Subtype.ext
  apply Prod.ext
  · rfl
  · funext a b c
    have t : b ≤ a ∨ c ≤ b := (show ∀ a b c : Fin 2, b ≤ a ∨ c ≤ b from by decide) a b c
    exact (show D₄ (Fin 2) from selectedV7120Nerve.δ i (selectedV7120Sphere z)).property.2.1 a b c t

theorem selectedV7124Two (q : D₄ (Fin 3)) :
    SelectedV7124Based q ↔ ∃! z, selectedV7120Sphere z = q := by
  constructor
  · intro h
    have e (i j : Fin 3) : q.val.1 i j = 0 := by
      obtain ⟨r,u,v⟩ := (show ∀ i j : Fin 3, ∃ r, i ≠ r ∧ j ≠ r from by decide) i j
      exact (selectedV7124FaceZero q h i j j r u v v).1
    have t := q.property.2.2.1 0 1 2 (by decide) (by decide)
    rw [e,e,e] at t
    obtain ⟨z,k,_⟩ := (selectedV7120Spheres _).mp t
    have u : selectedV7120Sphere z = q := by
      apply Subtype.ext
      apply Prod.ext
      · funext i j
        exact (e i j).symm
      · funext i j l
        by_cases v : i < j ∧ j < l
        · obtain ⟨rfl,rfl,rfl⟩ := (show ∀ i j l : Fin 3, i < j ∧ j < l →
            i = 0 ∧ j = 1 ∧ l = 2 from by decide) i j l v
          exact k
        have w : j ≤ i ∨ l ≤ j := by omega
        exact ((selectedV7120Sphere z).property.2.1 i j l w).trans (q.property.2.1 i j l w).symm
    exact ⟨z,u,fun _ v => selectedV7120SphereInj (v.trans u.symm)⟩
  · rintro ⟨z,rfl,_⟩
    exact selectedV7124SphereFaces z

def selectedV7124PiTwo : ℤ ≃ {q : D₄ (Fin 3) // SelectedV7124Based q} :=
  Equiv.ofBijective (fun z => ⟨selectedV7120Sphere z,selectedV7124SphereFaces z⟩)
    ⟨fun _ _ e => selectedV7120SphereInj (congrArg Subtype.val e),by
      intro q
      obtain ⟨z,k,_⟩ := (selectedV7124Two q.val).mp q.property
      exact ⟨z,Subtype.ext k⟩⟩

theorem selectedV7124Loop (q : D₄ (Fin 2)) :
    SelectedV7124Based q ∧ ∃! b : Bool, ∃ a, tr₄ (q.val.1 0 1) 0 (selectedV7120Section b) a := by
  constructor
  · intro i
    let d : D₄ (Fin 1) := selectedV7120Nerve.δ i q
    apply Subtype.ext
    apply Prod.ext
    · funext x y
      exact d.property.1 x y (by omega)
    · funext x y z
      exact d.property.2.1 x y z (by left; omega)
  · refine ⟨selectedV7120Parity (q.val.1 0 1),?_,?_⟩
    · apply (selectedV7120Paths _ _).mpr
      exact (selectedV7120SectionLaw _ false).1.symm
    · intro b h
      exact (selectedV7120SectionLaw b false).1.symm.trans ((selectedV7120Paths _ _).mp h).symm

theorem selectedV7124Triangle (g h k : ℤ) :
    (∃ q : D₄ (Fin 3), q.val.1 0 1 = g ∧ q.val.1 1 2 = h ∧ q.val.1 0 2 = k) ↔
    selectedV7120Parity k = xor (selectedV7120Parity g) (selectedV7120Parity h) := by
  constructor
  · rintro ⟨q,rfl,rfl,rfl⟩
    exact selectedV7123LoopProduct _ _ _ _ (q.property.2.2.1 0 1 2 (by decide) (by decide))
  · intro e
    rw [← selectedV7121Parity] at e
    obtain ⟨a,u⟩ := (selectedV7120Paths (g+h) k).mpr e.symm
    let b := fun i j : Fin 3 => if i = 1 then h else if j = 1 then g else k
    have t : tr₄ g h k a := by
      unfold SelectedV7120Triangle at *
      omega
    obtain ⟨q,r,_⟩ := selectedV7123Normalize (n := 2) b (fun _ _ _ => a) (by
      intro i j l v w
      obtain ⟨rfl,rfl,rfl⟩ := (show ∀ i j l : Fin 3, i < j → j < l →
        i = 0 ∧ j = 1 ∧ l = 2 from by decide) i j l v w
      exact t) (by intros; omega)
    exact ⟨q,r 0 1 (by decide),r 1 2 (by decide),r 0 2 (by decide)⟩

theorem selectedV7124Tetra (x y z : ℤ) :
    (∃ q : D₄ (Fin 4), (∀ i j, i < j → q.val.1 i j = 0) ∧
      q.val.2 0 1 2 = V₄ x ∧ q.val.2 0 2 3 = V₄ y ∧
      q.val.2 1 2 3 = V₄ z ∧ q.val.2 0 1 3 = 0) ↔ x+y = z := by
  constructor
  · rintro ⟨q,e,u,v,w,d⟩
    have t := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
    rw [e 0 1 (by decide),u,v,w,d] at t
    exact (selectedV7123SphereProduct x y z).mp t
  · intro h
    let a := fun i j k : Fin 4 => V₄ (if i = 1 then z else if j = 2 then y else if k = 2 then x else 0)
    obtain ⟨q,b,c⟩ := selectedV7123Normalize (n := 3) (fun _ _ => 0) a (by
      intro i j k _ _
      exact (selectedV7120Spheres _).mpr ⟨(a i j k).2,rfl,fun _ e => congrArg Prod.snd e⟩) (by
      intro i j k l u v w
      obtain ⟨rfl,rfl,rfl,rfl⟩ := (show ∀ i j k l : Fin 4, i < j → j < k → k < l →
        i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3 from by decide) i j k l u v w
      exact (selectedV7123SphereProduct x y z).mpr h)
    exact ⟨q,b,c 0 1 2 (by decide) (by decide),c 0 2 3 (by decide) (by decide),
      c 1 2 3 (by decide) (by decide),c 0 1 3 (by decide) (by decide)⟩

theorem selectedV7124Type :
    SSet.KanComplex N₄ ∧ (∀ n : ℕ, 2 ≤ n → ∀ q : D₄ (Fin (n+2)),
      SelectedV7124Based q → q = B₄ (n+1)) ∧
      ∃ q : D₄ (Fin 3), SelectedV7124Based q ∧ q ≠ B₄ 2 := by
  refine ⟨selectedV7123Kan,fun _ h q => (selectedV7124Higher h q).mp,selectedV7120Sphere 1,
    selectedV7124SphereFaces 1,?_⟩
  intro e
  have t : (1 : ℤ) = 0 := congrArg (fun q : D₄ (Fin 3) => (q.val.2 0 1 2).2) e
  omega
end Spheres
local notation "B₄" => selectedV7124Base

section Pointed

local notation "x₄" => (show N₄ _⦋0⦌ from B₄ 0)
local notation "Pt₄" => SSet.PtSimplex N₄

def selectedV7124Read {n : ℕ} (f : Δ[n] ⟶ N₄) : D₄ (Fin (n+1)) :=
  SSet.yonedaEquiv f

def selectedV7124Write {n : ℕ} (q : D₄ (Fin (n+1))) : Δ[n] ⟶ N₄ :=
  (SSet.yonedaEquiv (X := N₄) (n := ⦋n⦌)).symm q

local notation "read₄" => selectedV7124Read
local notation "write₄" => selectedV7124Write

theorem selectedV7124Face {n : ℕ} (f : Δ[n+1] ⟶ N₄) (i : Fin (n+2)) :
    selectedV7120Nerve.δ i (read₄ f) = read₄ (stdSimplex.δ i ≫ f) := by
  obtain ⟨q,rfl⟩ := (SSet.yonedaEquiv (X := N₄) (n := ⦋n+1⦌)).symm.surjective f
  unfold selectedV7124Read
  rw [Equiv.apply_symm_apply]
  rfl

theorem selectedV7124ReadBased {n : ℕ} (f : Pt₄ (n+1) x₄) : SelectedV7124Based (read₄ f.map) := by
  intro i
  change selectedV7120Nerve.δ i (read₄ f.map) = B₄ n
  rw [selectedV7124Face,SSet.PtSimplex.δ_map]
  rfl

def selectedV7124Pointed {n : ℕ} (q : D₄ (Fin (n+2))) (h : SelectedV7124Based q) :
    Pt₄ (n+1) x₄ where
  map := write₄ q
  comm := by
    apply NatTrans.ext
    funext X
    obtain ⟨⟨d⟩⟩ := X
    apply ConcreteCategory.hom_ext
    intro x
    let f := stdSimplex.asOrderHom x.val
    have t : ¬ Function.Surjective f := x.property
    unfold Function.Surjective at t
    obtain ⟨r,k⟩ := not_forall.mp t
    have e (i : Fin (d+1)) : f i ≠ r := fun z => k ⟨i,z⟩
    change selectedV7120Pull f q = B₄ d
    apply Subtype.ext
    apply Prod.ext
    · funext i j
      exact (selectedV7124FaceZero q h _ _ _ r (e i) (e j) (e j)).1
    · funext i j l
      exact (selectedV7124FaceZero q h _ _ _ r (e i) (e j) (e l)).2

theorem selectedV7124PtExt {n : ℕ} {f g : Pt₄ n x₄} (e : read₄ f.map = read₄ g.map) :
    f = g := by
  apply SSet.RelativeMorphism.ext
  exact (SSet.yonedaEquiv (X := N₄) (n := ⦋n⦌)).injective e

theorem selectedV7124Vanish (n : ℕ) (h : 3 ≤ n) : Subsingleton (Pt₄ n x₄) := by
  obtain _|n := n
  · omega
  constructor
  intro f g
  apply selectedV7124PtExt
  exact ((selectedV7124Higher (by omega : 2 ≤ n) _).mp (selectedV7124ReadBased f)).trans
    ((selectedV7124Higher (by omega : 2 ≤ n) _).mp (selectedV7124ReadBased g)).symm

def selectedV7124Sphere (z : ℤ) : Pt₄ 2 x₄ :=
  selectedV7124Pointed (selectedV7120Sphere z) (selectedV7124SphereFaces z)

theorem selectedV7124ReadSphere (z : ℤ) :
    read₄ (selectedV7124Sphere z).map = selectedV7120Sphere z :=
  (SSet.yonedaEquiv (X := N₄) (n := ⦋2⦌)).apply_symm_apply _

theorem selectedV7124Bijection : Function.Bijective selectedV7124Sphere := by
  constructor
  · intro x y e
    apply selectedV7120SphereInj
    rw [← selectedV7124ReadSphere,← selectedV7124ReadSphere,e]
  · intro f
    obtain ⟨z,k,_⟩ := (selectedV7124Two _).mp (selectedV7124ReadBased f)
    exact ⟨z,selectedV7124PtExt ((selectedV7124ReadSphere z).trans k)⟩

theorem selectedV7124Rel (x y : ℤ) :
    Nonempty (SSet.PtSimplex.RelStruct (selectedV7124Sphere x) (selectedV7124Sphere y) 2) ↔
    x = y := by
  constructor
  · rintro ⟨r⟩
    let q := read₄ r.map
    have d0 : selectedV7120Nerve.δ 0 q = B₄ 2 := by
      rw [show q = read₄ r.map from rfl,selectedV7124Face,r.δ_map_of_lt 0 (by decide)]
      rfl
    have d1 : selectedV7120Nerve.δ 1 q = B₄ 2 := by
      rw [show q = read₄ r.map from rfl,selectedV7124Face,r.δ_map_of_lt 1 (by decide)]
      rfl
    have d2 : selectedV7120Nerve.δ 2 q = selectedV7120Sphere x := by
      change selectedV7120Nerve.δ (2 : Fin 3).castSucc (read₄ r.map) = _
      rw [selectedV7124Face,r.δ_castSucc_map,selectedV7124ReadSphere]
    have d3 : selectedV7120Nerve.δ 3 q = selectedV7120Sphere y := by
      change selectedV7120Nerve.δ (2 : Fin 3).succ (read₄ r.map) = _
      rw [selectedV7124Face,r.δ_succ_map,selectedV7124ReadSphere]
    let T := fun p : D₄ (Fin 3) => p.val.2 0 1 2
    have a : q.val.2 0 1 2 = V₄ y := congrArg T d3
    have b : q.val.2 0 2 3 = 0 := congrArg T d1
    have c : q.val.2 1 2 3 = 0 := congrArg T d0
    have d : q.val.2 0 1 3 = V₄ x := congrArg T d2
    have e : q.val.1 0 1 = 0 := congrArg (fun p : D₄ (Fin 3) => p.val.1 0 1) d3
    have t := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
    rw [a,b,c,d,e] at t
    change V₄ y + 0 = (0 : P₄) + V₄ x at t
    rw [add_zero,zero_add] at t
    exact congrArg Prod.snd t.symm
  · rintro rfl
    exact ⟨SSet.PtSimplex.RelStruct.refl _ _⟩

def selectedV7124Edge (f : Pt₄ 1 x₄) := (read₄ f.map).val.1 0 1
local notation "ed₄" => selectedV7124Edge

theorem selectedV7124EdgeExt (p q : D₄ (Fin 2)) (h : p.val.1 0 1 = q.val.1 0 1) : p = q := by
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    by_cases t : j ≤ i
    · exact (p.property.1 i j t).trans (q.property.1 i j t).symm
    obtain ⟨rfl,rfl⟩ := (show ∀ i j : Fin 2, ¬ j ≤ i → i = 0 ∧ j = 1 from by decide) i j t
    exact h
  · funext i j k
    have t : j ≤ i ∨ k ≤ j := by omega
    exact (p.property.2.1 i j k t).trans (q.property.2.1 i j k t).symm

theorem selectedV7124EdgeFace (f : Δ[2] ⟶ N₄) (g : Δ[1] ⟶ N₄) (i : Fin 3) :
    stdSimplex.δ i ≫ f = g ↔
      (read₄ f).val.1 (i.succAbove 0) (i.succAbove 1) = (read₄ g).val.1 0 1 := by
  have e := selectedV7124Face f i
  constructor
  · intro h
    rw [h] at e
    exact congrArg (fun q : D₄ (Fin 2) => q.val.1 0 1) e
  · intro h
    apply (SSet.yonedaEquiv (X := N₄) (n := ⦋1⦌)).injective
    exact e.symm.trans (selectedV7124EdgeExt _ _ h)

theorem selectedV7124PiOne (f g : Pt₄ 1 x₄) :
    Nonempty (SSet.PtSimplex.RelStruct f g 1) ↔
      selectedV7120Parity (ed₄ f) = selectedV7120Parity (ed₄ g) := by
  constructor
  · rintro ⟨r⟩
    let q := read₄ r.map
    have a : q.val.1 0 1 = ed₄ g := (selectedV7124EdgeFace _ _ _).mp r.δ_succ_map
    have b : q.val.1 0 2 = ed₄ f := (selectedV7124EdgeFace _ _ _).mp r.δ_castSucc_map
    have c : q.val.1 1 2 = 0 := (selectedV7124EdgeFace _ _ _).mp (r.δ_map_of_lt 0 (by decide))
    exact ((selectedV7120Paths _ _).mp ⟨_,by
      have h := q.property.2.2.1 0 1 2 (by decide) (by decide)
      rw [a,b,c] at h
      exact h⟩).symm
  · intro h
    obtain ⟨q,a,b,c⟩ := (selectedV7124Triangle (ed₄ g) 0 (ed₄ f)).mpr (by
      rw [h]
      cases selectedV7120Parity (ed₄ g) <;> rfl)
    let u := write₄ q
    have t : read₄ u = q := (SSet.yonedaEquiv (X := N₄) (n := ⦋2⦌)).apply_symm_apply _
    refine ⟨⟨u,?_,?_,?_,?_⟩⟩
    · rw [selectedV7124EdgeFace,t]
      exact c
    · rw [selectedV7124EdgeFace,t]
      exact a
    · intro j hj
      obtain rfl := (show ∀ j : Fin 3, j < (1 : Fin 2).castSucc → j = 0 from by decide) j hj
      rw [selectedV7124EdgeFace,t]
      exact b
    · intro j hj
      exact False.elim ((show ∀ j : Fin 3, ¬ (1 : Fin 2).succ < j from by decide) j hj)

theorem selectedV7124MulOne (f g k : Pt₄ 1 x₄) :
    Nonempty (SSet.PtSimplex.MulStruct f g k 0) ↔
      selectedV7120Parity (ed₄ k) = xor (selectedV7120Parity (ed₄ f)) (selectedV7120Parity (ed₄ g)) := by
  rw [← selectedV7124Triangle]
  constructor
  · rintro ⟨r⟩
    exact ⟨read₄ r.map,(selectedV7124EdgeFace _ _ _).mp r.δ_succ_succ_map,
      (selectedV7124EdgeFace _ _ _).mp r.δ_castSucc_castSucc_map,
      (selectedV7124EdgeFace _ _ _).mp r.δ_succ_castSucc_map⟩
  · rintro ⟨q,a,b,c⟩
    have t : read₄ (write₄ q) = q := (SSet.yonedaEquiv (X := N₄) (n := ⦋2⦌)).apply_symm_apply _
    refine ⟨⟨write₄ q,?_,?_,?_,?_,?_⟩⟩
    · rw [selectedV7124EdgeFace,t]
      exact b
    · rw [selectedV7124EdgeFace,t]
      exact c
    · rw [selectedV7124EdgeFace,t]
      exact a
    · intro j hj
      exact False.elim ((show ∀ j : Fin 3, ¬ j < (0 : Fin 1).castSucc.castSucc from by decide) j hj)
    · intro j hj
      exact False.elim ((show ∀ j : Fin 3, ¬ (0 : Fin 1).succ.succ < j from by decide) j hj)

theorem selectedV7124Match (q : D₄ (Fin 3)) (z : ℤ)
    (e : ∀ i j, q.val.1 i j = 0) (k : q.val.2 0 1 2 = V₄ z) :
    q = selectedV7120Sphere z := by
  apply Subtype.ext
  apply Prod.ext
  · funext i j
    exact e i j
  · funext i j l
    by_cases v : i < j ∧ j < l
    · obtain ⟨rfl,rfl,rfl⟩ := (show ∀ i j l : Fin 3, i < j ∧ j < l →
        i = 0 ∧ j = 1 ∧ l = 2 from by decide) i j l v
      exact k
    have w : j ≤ i ∨ l ≤ j := by omega
    exact (q.property.2.1 i j l w).trans ((selectedV7120Sphere z).property.2.1 i j l w).symm

theorem selectedV7124MulTwo (x y z : ℤ) :
    Nonempty (SSet.PtSimplex.MulStruct (selectedV7124Sphere x) (selectedV7124Sphere y)
      (selectedV7124Sphere z) 1) ↔ x+y = z := by
  constructor
  · rintro ⟨r⟩
    let q := read₄ r.map
    have d0 : selectedV7120Nerve.δ 0 q = B₄ 2 := by
      change selectedV7120Nerve.δ 0 (read₄ r.map) = _
      rw [selectedV7124Face,r.δ_map_of_lt 0 (by decide)]
      rfl
    have d1 : selectedV7120Nerve.δ 1 q = selectedV7120Sphere y := by
      change selectedV7120Nerve.δ (1 : Fin 2).castSucc.castSucc (read₄ r.map) = _
      rw [selectedV7124Face,r.δ_castSucc_castSucc_map,selectedV7124ReadSphere]
    have d2 : selectedV7120Nerve.δ 2 q = selectedV7120Sphere z := by
      change selectedV7120Nerve.δ (1 : Fin 2).castSucc.succ (read₄ r.map) = _
      rw [selectedV7124Face,r.δ_succ_castSucc_map,selectedV7124ReadSphere]
    have d3 : selectedV7120Nerve.δ 3 q = selectedV7120Sphere x := by
      change selectedV7120Nerve.δ (1 : Fin 2).succ.succ (read₄ r.map) = _
      rw [selectedV7124Face,r.δ_succ_succ_map,selectedV7124ReadSphere]
    let T := fun p : D₄ (Fin 3) => p.val.2 0 1 2
    have a : q.val.2 0 1 2 = V₄ x := congrArg T d3
    have b : q.val.2 0 2 3 = V₄ y := congrArg T d1
    have c : q.val.2 1 2 3 = 0 := congrArg T d0
    have d : q.val.2 0 1 3 = V₄ z := congrArg T d2
    have e : q.val.1 0 1 = 0 := congrArg (fun p : D₄ (Fin 3) => p.val.1 0 1) d3
    have t := q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
    rw [a,b,c,d,e] at t
    change V₄ x + V₄ y = (0 : P₄) + V₄ z at t
    rw [zero_add] at t
    exact congrArg Prod.snd t
  · intro h
    let a := fun i j k : Fin 4 => V₄ (if i = 1 then 0 else if j = 2 then y else if k = 2 then x else z)
    obtain ⟨q,b,c⟩ := selectedV7123Normalize (n := 3) (fun _ _ => 0) a (by
      intro i j k _ _
      exact (selectedV7120Spheres _).mpr ⟨(a i j k).2,rfl,fun _ e => congrArg Prod.snd e⟩) (by
      intro i j k l u v w
      obtain ⟨rfl,rfl,rfl,rfl⟩ := (show ∀ i j k l : Fin 4, i < j → j < k → k < l →
        i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3 from by decide) i j k l u v w
      change V₄ x + V₄ y = (0 : P₄) + V₄ z
      rw [zero_add,← h]
      change (-x + -y,x+y) = (-(x+y),x+y)
      exact Prod.ext (by dsimp; omega) rfl)
    have e (i j : Fin 4) : q.val.1 i j = 0 :=
      if h : i < j then b i j h else q.property.1 _ _ (le_of_not_gt h)
    have t : read₄ (write₄ q) = q := (SSet.yonedaEquiv (X := N₄) (n := ⦋3⦌)).apply_symm_apply _
    have m (i : Fin 4) (w : ℤ) (k : q.val.2 (i.succAbove 0) (i.succAbove 1) (i.succAbove 2) = V₄ w) :
        stdSimplex.δ i ≫ write₄ q = (selectedV7124Sphere w).map := by
      apply (SSet.yonedaEquiv (X := N₄) (n := ⦋2⦌)).injective
      change read₄ _ = read₄ _
      rw [← selectedV7124Face,t,selectedV7124ReadSphere]
      exact selectedV7124Match _ w (fun j l => e (i.succAbove j) (i.succAbove l)) k
    refine ⟨⟨write₄ q,m _ _ (c 0 2 3 (by decide) (by decide)),
      m _ _ (c 0 1 3 (by decide) (by decide)),m _ _ (c 0 1 2 (by decide) (by decide)),?_,?_⟩⟩
    · intro j hj
      obtain rfl := (show ∀ j : Fin 4, j < (1 : Fin 2).castSucc.castSucc → j = 0 from by decide) j hj
      have d := m 0 0 (c 1 2 3 (by decide) (by decide))
      rw [d]
      apply (SSet.yonedaEquiv (X := N₄) (n := ⦋2⦌)).injective
      change read₄ (selectedV7124Sphere 0).map = B₄ 2
      rw [selectedV7124ReadSphere]
      exact (selectedV7124Match (B₄ 2) 0 (fun _ _ => rfl) rfl).symm
    · intro j hj
      exact False.elim ((show ∀ j : Fin 4, ¬ (1 : Fin 2).succ.succ < j from by decide) j hj)


theorem selectedV7124Surj : Function.Surjective (fun f : Pt₄ 1 x₄ => selectedV7120Parity (ed₄ f)) := by
  intro b
  let z := selectedV7120Section b
  obtain ⟨q,e,_,_⟩ := (selectedV7124Triangle z 0 z).mpr (by
    cases selectedV7120Parity z <;> rfl)
  let t : D₄ (Fin 2) := selectedV7120Nerve.δ 2 q
  let f := selectedV7124Pointed t (selectedV7124Loop t).1
  have k : read₄ f.map = t := (SSet.yonedaEquiv (X := N₄) (n := ⦋1⦌)).apply_symm_apply _
  refine ⟨f,?_⟩
  change selectedV7120Parity ((read₄ f.map).val.1 0 1) = b
  rw [k]
  change selectedV7120Parity (q.val.1 0 1) = b
  rw [e]
  exact (selectedV7120SectionLaw b b).1

/-- The actual comparison into singular pointed simplices, prior to
any assertion of a weak equivalence. -/
def selectedV7124Unit {n : ℕ} (f : Pt₄ n x₄) :
    (TopCat.toSSet.obj (SSet.toTop.obj N₄)).PtSimplex n ((sSetTopAdj.unit.app N₄).app _ x₄) :=
  f.comp (SSet.RelativeMorphism.ofSimplex₀ (sSetTopAdj.unit.app N₄) x₄ _ rfl) (by simp; rfl)

theorem selectedV7124UnitRel {n : ℕ} {i : Fin (n+1)} {f g : Pt₄ n x₄}
    (r : SSet.PtSimplex.RelStruct f g i) :
    Nonempty (SSet.PtSimplex.RelStruct (selectedV7124Unit f) (selectedV7124Unit g) i) := by
  refine ⟨⟨r.map ≫ sSetTopAdj.unit.app N₄,?_,?_,?_,?_⟩⟩
  · rw [← Category.assoc,r.δ_castSucc_map]
    rfl
  · rw [← Category.assoc,r.δ_succ_map]
    rfl
  · intro j h
    rw [← Category.assoc,r.δ_map_of_lt j h,SSet.const_comp]
    rfl
  · intro j h
    rw [← Category.assoc,r.δ_map_of_gt j h,SSet.const_comp]
    rfl

theorem selectedV7124UnitMul {n : ℕ} {i : Fin n} {f g h : Pt₄ n x₄}
    (r : SSet.PtSimplex.MulStruct f g h i) :
    Nonempty (SSet.PtSimplex.MulStruct (selectedV7124Unit f) (selectedV7124Unit g)
      (selectedV7124Unit h) i) := by
  refine ⟨⟨r.map ≫ sSetTopAdj.unit.app N₄,?_,?_,?_,?_,?_⟩⟩
  · rw [← Category.assoc,r.δ_castSucc_castSucc_map]
    rfl
  · rw [← Category.assoc,r.δ_succ_castSucc_map]
    rfl
  · rw [← Category.assoc,r.δ_succ_succ_map]
    rfl
  · intro j v
    rw [← Category.assoc,r.δ_map_of_lt j v,SSet.const_comp]
    rfl
  · intro j v
    rw [← Category.assoc,r.δ_map_of_gt j v,SSet.const_comp]
    rfl

end Pointed


/-- The actual unit into singular simplices sends every based simplex
to a singular simplex with all faces at the chosen base. -/
theorem selectedV7124Realize {n : ℕ} (q : D₄ (Fin (n+2))) (h : SelectedV7124Based q)
    (i : Fin (n+2)) :
    (TopCat.toSSet.obj (SSet.toTop.obj N₄)).δ i
        ((sSetTopAdj.unit.app N₄).app (op ⦋n+1⦌) q) =
      (sSetTopAdj.unit.app N₄).app (op ⦋n⦌) (B₄ n) := by
  rw [← h i]
  exact (ConcreteCategory.congr_hom
    ((sSetTopAdj.unit.app N₄).naturality (SimplexCategory.δ i).op) q).symm

/-- Groupoidal Segal diagram before Reedy replacement. -/
def selectedV7124Space : SimplexCategoryᵒᵖ ⥤ SSet.{0} :=
  (Functor.const _).obj N₄

theorem selectedV7124Rows (i : SimplexCategoryᵒᵖ) :
    SSet.KanComplex (selectedV7124Space.obj i) ∧
    (∀ j (f : i ⟶ j), IsIso (selectedV7124Space.map f)) ∧
    (¬ ∃ b, selectedV7120Diff b = selectedV7120Class 1) := by
  refine ⟨selectedV7123Kan,?_,selectedV7120Odd.2.1⟩
  intro j f
  change IsIso (𝟙 N₄)
  infer_instance

theorem selectedV7124Spine (n : ℕ) (X : SSet.{0})
    (b : Fin (n+1) → (X ⟶ N₄)) (h : ∀ i : Fin n, b i.castSucc = b i.succ) :
    ∃! f : X ⟶ selectedV7124Space.obj (op ⦋n+1⦌), ∀ i, f = b i := by
  have k (i : Fin (n+1)) : b 0 = b i := by
    induction i using Fin.induction with
    | zero => rfl
    | succ i ih => exact ih.trans (h i)
  exact ⟨b 0,k,fun _ t => t 0⟩

section Product
variable (C : Type) [Category.{0} C]

def selectedV7124Mixed : SSet.{0} := CategoryTheory.nerve C ⨯ N₄

theorem selectedV7124Inner : SSet.Quasicategory (selectedV7124Mixed C) := by
  unfold selectedV7124Mixed
  constructor
  intro n i u a b
  obtain ⟨f,h⟩ := SSet.Quasicategory.hornFilling (S := CategoryTheory.nerve C) a b
    (u ≫ prod.fst)
  obtain ⟨g,k⟩ := selectedV7123Fill (m := i) (u ≫ prod.snd)
  refine ⟨prod.lift f g,?_⟩
  apply prod.hom_ext
  · rw [Category.assoc,prod.lift_fst]
    exact h
  · rw [Category.assoc,prod.lift_snd]
    exact k.symm

def selectedV7124Point (X : SSet.{0}) : X ⟶ N₄ where
  app i := TypeCat.ofHom (fun _ => B₄ i.unop.len)
  naturality := by intros; rfl

def selectedV7124Include : CategoryTheory.nerve C ⟶ selectedV7124Mixed C :=
  prod.lift (𝟙 _) (selectedV7124Point _)

theorem selectedV7124Retract :
    selectedV7124Include C ≫ prod.fst = 𝟙 (CategoryTheory.nerve C) :=
  prod.lift_fst _ _

theorem selectedV7124Reflect {A B : SSet.{0}} (u : A ⟶ B)
    (f : A ⟶ CategoryTheory.nerve C) :
    (∃ g : B ⟶ selectedV7124Mixed C, u ≫ g = f ≫ selectedV7124Include C) ↔
      ∃ g : B ⟶ CategoryTheory.nerve C, u ≫ g = f := by
  constructor
  · rintro ⟨g,h⟩
    refine ⟨g ≫ prod.fst,?_⟩
    rw [← Category.assoc,h,Category.assoc,selectedV7124Retract,Category.comp_id]
  · rintro ⟨g,rfl⟩
    exact ⟨g ≫ selectedV7124Include C,(Category.assoc _ _ _).symm⟩
end Product

section Native


variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project



theorem selectedV7124Five {r s : Rte} (f : Tri r s) :
    SSet.Quasicategory (selectedV7124Mixed (S f f)) ∧
    (∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      u ≫ v ≠ v ≫ u) ∧
    ∀ {A B : SSet.{0}} (i : A ⟶ B) (a : A ⟶ CategoryTheory.nerve (S f f)),
      (∃ g : B ⟶ selectedV7124Mixed (S f f), i ≫ g = a ≫ selectedV7124Include (S f f)) ↔
        ∃ g : B ⟶ CategoryTheory.nerve (S f f), i ≫ g = a := by
  obtain ⟨X,u,v,hu,hv,bad,_,_,ne,_⟩ := selectedV7118Conflict f
  exact ⟨selectedV7124Inner _,⟨X,u,v,hu,hv,bad,ne⟩,fun i a => selectedV7124Reflect _ i a⟩
end Native

#print axioms selectedV7124Slot
#print axioms selectedV7124Pivot
#print axioms selectedV7124Up
#print axioms selectedV7124Depth
#print axioms selectedV7124Tree
#print axioms selectedV7124Step
#print axioms selectedV7124Free
#print axioms selectedV7124Count
#print axioms selectedV7124Index
#print axioms selectedV7124Root
#print axioms selectedV7124Potential
#print axioms selectedV7124Fit
#print axioms selectedV7124Rigid
#print axioms selectedV7124Rep
#print axioms selectedV7124PivotValue
#print axioms selectedV7124Normal
#print axioms selectedV7124Classify
#print axioms selectedV7124Sum
#print axioms selectedV7124Base
#print axioms SelectedV7124Based
#print axioms selectedV7124BaseFaces
#print axioms selectedV7124FaceZero
#print axioms selectedV7124Omit
#print axioms selectedV7124Higher
#print axioms selectedV7124SphereFaces
#print axioms selectedV7124Two
#print axioms selectedV7124PiTwo
#print axioms selectedV7124Loop
#print axioms selectedV7124Triangle
#print axioms selectedV7124Tetra
#print axioms selectedV7124Type
#print axioms selectedV7124Read
#print axioms selectedV7124Write
#print axioms selectedV7124Face
#print axioms selectedV7124ReadBased
#print axioms selectedV7124Pointed
#print axioms selectedV7124PtExt
#print axioms selectedV7124Vanish
#print axioms selectedV7124Sphere
#print axioms selectedV7124ReadSphere
#print axioms selectedV7124Bijection
#print axioms selectedV7124Rel
#print axioms selectedV7124Edge
#print axioms selectedV7124EdgeExt
#print axioms selectedV7124EdgeFace
#print axioms selectedV7124PiOne
#print axioms selectedV7124MulOne
#print axioms selectedV7124Match
#print axioms selectedV7124MulTwo
#print axioms selectedV7124Surj
#print axioms selectedV7124Unit
#print axioms selectedV7124UnitRel
#print axioms selectedV7124UnitMul
#print axioms selectedV7124Realize
#print axioms selectedV7124Space
#print axioms selectedV7124Rows
#print axioms selectedV7124Spine
#print axioms selectedV7124Mixed
#print axioms selectedV7124Inner
#print axioms selectedV7124Point
#print axioms selectedV7124Include
#print axioms selectedV7124Retract
#print axioms selectedV7124Reflect
#print axioms selectedV7124Five
end
end KUOS.Architecture.QiC60KanV7124
