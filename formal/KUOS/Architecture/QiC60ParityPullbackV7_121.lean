import KUOS.Architecture.QiC60IncidencePostnikovV7_120

/-! Pullback of the incidence obstruction. Copyright Hidetoshi Itakura / 板倉英俊.
Apache-2.0. No quotient of the directed histories. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7121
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
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

open Simplicial SSet

local notation "P₂" => (ℤ × ℤ)
local notation "E₂" => (Edge → ℤ)
local notation "M₂" => (Edge → P₂)


local notation "par₁" => selectedV7120Parity
local notation "sg₁" => selectedV7120Sign
local notation "cl₃" => selectedV7120Class
local notation "vec₂" => selectedV7120Vector
local notation "act₂" => selectedV7120Act

section Pullback
variable {G : Type} [Group G]

def selectedV7121Diff (p : G → Bool) (b : G → G → ℤ) (g h i : G) : ℤ :=
  sg₁ (p g) (b h i) - b (g*h) i + b g (h*i) - b g h

def SelectedV7121Exact (p : G → Bool) (n : ℤ) : Prop :=
  ∃ b, ∀ g h i, selectedV7121Diff p b g h i = cl₃ n (p g) (p h) (p i)

theorem selectedV7121Parity (a b : ℤ) : par₁ (a+b) = xor (par₁ a) (par₁ b) := by
  by_cases h : a % 2 = 0 <;> by_cases k : b % 2 = 0 <;>
    simp [selectedV7120Parity,h,k] <;> omega

theorem selectedV7121Pentagon (p : G → Bool) (hp : ∀ g h, p (g*h) = xor (p g) (p h))
    (n : ℤ) (g h i j : G) :
    sg₁ (p g) (cl₃ n (p h) (p i) (p j)) + cl₃ n (p g) (p (h*i)) (p j) +
      cl₃ n (p g) (p h) (p i) =
      cl₃ n (p (g*h)) (p i) (p j) + cl₃ n (p g) (p h) (p (i*j)) := by
  rw [hp,hp,hp]
  exact selectedV7120Pentagon n _ _ _ _

def selectedV7121Primitive (w : G → ℤ) (g h : G) : ℤ :=
  if par₁ (w g) then w h / 2 else 0

theorem selectedV7121Lift (w : G → ℤ) (hw : ∀ g h, w (g*h) = w g + w h)
    (g h i : G) :
    selectedV7121Diff (fun x => par₁ (w x)) (selectedV7121Primitive w) g h i =
      cl₃ 1 (par₁ (w g)) (par₁ (w h)) (par₁ (w i)) := by
  unfold selectedV7121Diff selectedV7121Primitive
  rw [hw,hw,selectedV7121Parity]
  by_cases a : w g % 2 = 0 <;> by_cases b : w h % 2 = 0 <;>
    by_cases c : w i % 2 = 0 <;>
    simp [selectedV7120Class,selectedV7120Sign,selectedV7120Parity,a,b,c] <;> omega

theorem selectedV7121All (w : G → ℤ) (hw : ∀ g h, w (g*h) = w g + w h)
    (n : ℤ) : SelectedV7121Exact (fun x => par₁ (w x)) n := by
  refine ⟨fun g h => n * selectedV7121Primitive w g h,?_⟩
  intro g h i
  have t := congrArg (fun z : ℤ => n * z) (selectedV7121Lift w hw g h i)
  cases a : par₁ (w g) <;> cases b : par₁ (w h) <;> cases c : par₁ (w i) <;>
    simp [selectedV7121Diff,selectedV7120Sign,selectedV7120Class,a,b,c,
      mul_sub,mul_add] at t ⊢ <;> exact t

theorem selectedV7121Split (p : G → Bool) (hp : ∀ g h, p (g*h) = xor (p g) (p h))
    (s : Bool → G) (hs : ∀ x y, s (xor x y) = s x * s y)
    (hr : ∀ x, p (s x) = x) (n : ℤ) : SelectedV7121Exact p n ↔ n % 2 = 0 := by
  rw [← selectedV7120Exact]
  constructor
  · rintro ⟨b,h⟩
    refine ⟨fun x y => b (s x) (s y),?_⟩
    funext x y z
    simpa only [selectedV7120Diff,selectedV7121Diff,hs,hr] using h (s x) (s y) (s z)
  · rintro ⟨b,h⟩
    refine ⟨fun g i => b (p g) (p i),?_⟩
    intro g i j
    rw [← h]
    simp only [selectedV7121Diff,selectedV7120Diff,hp]

theorem selectedV7121NoSection (w : G → ℤ) (hw : ∀ g h, w (g*h) = w g + w h)
    (s : Bool → G) (hs : ∀ x y, s (xor x y) = s x * s y)
    (hr : ∀ x, par₁ (w (s x)) = x) : False := by
  have hp (g h : G) : par₁ (w (g*h)) = xor (par₁ (w g)) (par₁ (w h)) := by
    rw [hw,selectedV7121Parity]
  have h := (selectedV7121Split (fun x => par₁ (w x)) hp s hs hr 1).mp
    (selectedV7121All w hw 1)
  omega

end Pullback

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


theorem selectedV7121Five {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f u v w) ∧
      Function.Injective (selectedV7119Record u v) ∧
      ∀ w : E₂, ∃ W : SelectedV7119Vertex X → E₂,
        W (selectedV7118Cycle u v) = w ∧
        (∀ g h, W (g*h) = W g + W h) ∧
        (∀ e : Edge, selectedV7120Delta (w e) ≠ 0 ↔ w e % 2 ≠ 0) ∧
        ∀ (e : Edge) (n : ℤ), SelectedV7121Exact (fun g => par₁ (W g e)) n := by
  obtain ⟨X,u,v,hu,hv,bad,inj,h⟩ := selectedV7120Five f
  refine ⟨X,u,v,hu,hv,bad,inj,?_⟩
  intro w
  obtain ⟨F,t,d⟩ := h w
  let L := CategoryTheory.FreeGroupoid.lift F
  let W : SelectedV7119Vertex X → E₂ := fun g =>
    (Multiplicative.toAdd : Multiplicative E₂ → E₂) (L.map g)
  have hw (g i : SelectedV7119Vertex X) : W (g*i) = W g + W i := by
    change (Multiplicative.toAdd : Multiplicative E₂ → E₂) (L.map (g ≫ i)) = _
    rw [L.map_comp,SingleObj.comp_as_mul]
    exact add_comm (W i) (W g)
  refine ⟨W,congrArg ((Multiplicative.toAdd : Multiplicative E₂ → E₂)) t,hw,d,?_⟩
  intro e k
  exact selectedV7121All (fun g => W g e)
    (fun g i => congrFun (hw g i) e) k
end Native

section Incidence

def selectedV7121Flag (m : M₂) (e : Edge) (i : Bool) : ℤ :=
  if i then (m e).2 else (m e).1

theorem selectedV7121Glue (m : M₂) :
    (∃ a, selectedV7120Restrict a = m) ↔
    ∀ e i f j, faceAt e i = faceAt f j →
      selectedV7121Flag m e i = selectedV7121Flag m f j := by
  classical
  constructor
  · rintro ⟨a,rfl⟩ e i f j h
    cases i <;> cases j <;> exact congrArg a h
  · intro h
    let P (x : Polygon) (t : Edge × Bool) := faceAt t.1 t.2 = x
    let a (x : Polygon) := if t : ∃ z, P x z then
      selectedV7121Flag m t.choose.1 t.choose.2 else 0
    have k (e : Edge) (i : Bool) : a (faceAt e i) = selectedV7121Flag m e i := by
      have u : ∃ z, P (faceAt e i) z := ⟨(e,i),rfl⟩
      dsimp only [a]
      rw [dif_pos u]
      exact h _ _ _ _ u.choose_spec
    refine ⟨a,?_⟩
    funext e
    exact Prod.ext (k e false) (k e true)

theorem selectedV7121Transport (w : E₂) (e f : Edge) (i j : Bool) :
    selectedV7121Flag (fun t => vec₂ (w t)) e i =
      selectedV7121Flag (fun t => vec₂ (w t)) f j ↔
      w f = sg₁ (xor i j) (w e) := by
  cases i <;> cases j <;>
    simp [selectedV7121Flag,selectedV7120Vector,selectedV7120Sign] <;> omega

def SelectedV7121Walk (w : E₂) (e f : Edge) (b : Bool) : Prop := Relation.ReflTransGen
      (fun x y : Edge × Bool => ∃ i j, faceAt x.1 i = faceAt y.1 j ∧
        w y.1 = sg₁ (xor i j) (w x.1) ∧ y.2 = xor (xor i j) x.2) (e,false) (f,b)

theorem selectedV7121Holonomy (w : E₂) (e f : Edge) (b : Bool)
    (h : SelectedV7121Walk w e f b) : w f = sg₁ b (w e) := by
  let R := fun x y : Edge × Bool => ∃ i j, faceAt x.1 i = faceAt y.1 j ∧
    w y.1 = sg₁ (xor i j) (w x.1) ∧ y.2 = xor (xor i j) x.2
  have aux (z : Edge × Bool) (t : Relation.ReflTransGen R (e,false) z) :
      w z.1 = sg₁ z.2 (w e) := by
    induction t with
    | refl => rfl
    | @tail x y _ r ih =>
      obtain ⟨i,j,_,u,v⟩ := r
      rw [u,v,ih]
      cases xor i j <;> cases x.2 <;> simp [selectedV7120Sign]
  exact aux (f,b) h

theorem selectedV7121OddLoop (w : E₂) (e : Edge)
    (h : SelectedV7121Walk w e e true) : w e = 0 := by
  have t : w e = -w e := selectedV7121Holonomy w e e true h
  omega

theorem selectedV7121Peiffer (m : ℤ) :
    (∀ a b : P₂, act₂ (m * (a.1+a.2)) b = a + b - a) ↔ m % 2 = 0 := by
  constructor
  · intro h
    have t := h (1,0) (1,0)
    by_contra k
    change act₂ (m * (1 + 0)) (1,0) = _ at t
    rw [add_zero,mul_one,selectedV7120Act,if_neg k] at t
    exact (by decide : ((1,0) : P₂).swap ≠ (1,0) + (1,0) - (1,0)) t
  · intro h a b
    have t : (m * (a.1+a.2)) % 2 = 0 := by rw [Int.mul_emod,h]; simp
    rw [selectedV7120Act,if_pos t]
    abel

theorem selectedV7121Unique (m : ℤ) (pos : 0 < m)
    (hp : ∀ a b : P₂, act₂ (m * (a.1+a.2)) b = a + b - a)
    (hit : ∃ a : P₂, m * (a.1+a.2) = 2) : m = 2 := by
  have h := (selectedV7121Peiffer m).mp hp
  obtain ⟨a,k⟩ := hit
  have le : m ≤ 2 := Int.le_of_dvd (by decide) ⟨a.1+a.2,k.symm⟩
  omega

theorem selectedV7121Horns (g h : ℤ) (a : P₂) :
    (∃! i, SelectedV7120Triangle g h i a) ∧
    (∃! i, SelectedV7120Triangle g i h a) ∧
    (∃! i, SelectedV7120Triangle i g h a) := by
  unfold SelectedV7120Triangle
  exact ⟨⟨g+h-selectedV7120D a,by omega,by intros; omega⟩,
    ⟨h+selectedV7120D a-g,by omega,by intros; omega⟩,
    ⟨h+selectedV7120D a-g,by omega,by intros; omega⟩⟩

theorem selectedV7121Fourth (g h k i j l : ℤ) (a b c : P₂)
    (u : SelectedV7120Triangle g h i a) (v : SelectedV7120Triangle i k l b)
    (w : SelectedV7120Triangle h k j c) :
    ∃! d, SelectedV7120Triangle g j l d ∧ SelectedV7120Tetra g a b c d := by
  refine ⟨a+b-act₂ g c,⟨?_,?_⟩,?_⟩
  · unfold SelectedV7120Triangle at *
    rw [map_sub,map_add,(selectedV7120Crossed g c a).1]
    omega
  · unfold SelectedV7120Tetra
    abel
  · intro d hd
    have t := hd.2
    unfold SelectedV7120Tetra at t
    rw [t]
    abel

end Incidence

#print axioms selectedV7121Diff
#print axioms SelectedV7121Exact
#print axioms selectedV7121Parity
#print axioms selectedV7121Pentagon
#print axioms selectedV7121Primitive
#print axioms selectedV7121Lift
#print axioms selectedV7121All
#print axioms selectedV7121Split
#print axioms selectedV7121NoSection
#print axioms selectedV7121Five
#print axioms selectedV7121Flag
#print axioms selectedV7121Glue
#print axioms selectedV7121Transport
#print axioms SelectedV7121Walk
#print axioms selectedV7121Holonomy
#print axioms selectedV7121OddLoop
#print axioms selectedV7121Peiffer
#print axioms selectedV7121Unique
#print axioms selectedV7121Horns
#print axioms selectedV7121Fourth
end
end KUOS.Architecture.QiC60SharedEdgeV7121
