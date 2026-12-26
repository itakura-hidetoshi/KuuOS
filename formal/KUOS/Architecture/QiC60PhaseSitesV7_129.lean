import KUOS.Architecture.QiC60PhaseStorageV7_128

/-! Antipodal frames, predictive memory and history-site descent.
Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7129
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



local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6






local notation "M₈" => Option P₅


-- The two orientations and six choices of origin.
def SelectedV7129Act (o : H₆) (r : Bool) (i : H₆) :=
  if r then o-i else o+i

theorem selectedV7129Frame : ∀ o p : H₆, ∀ r s : Bool,
    (SelectedV7129Act o r 0 = SelectedV7129Act p s 0 ∧
      SelectedV7129Act o r 1 = SelectedV7129Act p s 1) ↔ o = p ∧ r = s := by decide

theorem selectedV7129Antipodes : ∀ o : H₆, ∀ r : Bool, ∀ i : H₆,
    SelectedV7129Act o r (i+3) = SelectedV7129Act o r i + 3 := by decide

theorem selectedV7129Stabilizer : ∀ o : H₆, ∀ r : Bool,
    ((SelectedV7129Act o r 0 = 0 ∧ SelectedV7129Act o r 3 = 3) ↔ o = 0) ∧
    ((SelectedV7129Act o r 0 = 3 ∧ SelectedV7129Act o r 3 = 0) ↔ o = 3) := by decide

theorem selectedV7129Orbit : ∀ i j k l : H₆, j = i+3 → l = k+3 →
    ∀ r : Bool, ∃! o : H₆, SelectedV7129Act o r i = k ∧ SelectedV7129Act o r j = l := by
  intro i j k l h g r
  subst j
  subst l
  have e : ∀ a b : H₆, ∀ s : Bool, ∃ c : H₆, SelectedV7129Act c s a = b := by decide
  obtain ⟨o,t⟩ := e i k r
  refine ⟨o,⟨t,by rw [selectedV7129Antipodes,t]⟩,?_⟩
  intro p hp
  have u := hp.1.trans t.symm
  cases r
  · exact add_right_cancel (show p+i = o+i from u)
  · simpa using congrArg (fun z : H₆ => z+i) (show p-i = o-i from u)

theorem selectedV7129Physical (t : Triangle) (o : H₆) (r : Bool) :
    selectedV7123Hex t (SelectedV7129Act o r 3) ≠
      selectedV7123Hex t (SelectedV7129Act o r 0) := by
  have h := selectedV7129Antipodes o r 0
  rw [zero_add] at h
  rw [h]
  exact (selectedV7126Opposite t _).1

section Memory
variable {B : Type} (out : List Bool → B)

def SelectedV7129Future (w z : List Bool) := out (w ++ z)
abbrev SelectedV7129Memory := Set.range (SelectedV7129Future out)
def SelectedV7129Save (w : List Bool) : SelectedV7129Memory out :=
  ⟨SelectedV7129Future out w,w,rfl⟩

def SelectedV7129Advance (x : SelectedV7129Memory out) (b : Bool) :
    SelectedV7129Memory out := by
  refine ⟨fun z => x.val (b :: z),?_⟩
  obtain ⟨w,hw⟩ := x.property
  refine ⟨w ++ [b],?_⟩
  funext z
  rw [← hw]
  simp only [SelectedV7129Future,List.append_assoc,List.cons_append,List.nil_append]

theorem selectedV7129Run (w : List Bool) (b : Bool) :
    (SelectedV7129Save out w).val [] = out w ∧
      SelectedV7129Advance out (SelectedV7129Save out w) b =
        SelectedV7129Save out (w ++ [b]) := by
  constructor
  · exact congrArg out (List.append_nil w)
  · apply Subtype.ext
    funext z
    change out (w ++ (b :: z)) = out ((w ++ [b]) ++ z)
    rw [List.append_assoc]
    rfl

theorem selectedV7129Separate (x y : List Bool) :
    SelectedV7129Save out x ≠ SelectedV7129Save out y ↔
      ∃ z, out (x ++ z) ≠ out (y ++ z) := by
  constructor
  · intro h
    by_contra bad
    apply h
    apply Subtype.ext
    funext z
    exact Classical.byContradiction (fun k => bad ⟨z,k⟩)
  · rintro ⟨z,h⟩ e
    exact h (congrArg (fun m : SelectedV7129Memory out => m.val z) e)

theorem selectedV7129Minimal {T : Type} (q : List Bool → T) (step : T → Bool → T)
    (read : T → B) (onto : Function.Surjective q)
    (run : ∀ w b, q (w ++ [b]) = step (q w) b) (ok : ∀ w, read (q w) = out w) :
    ∃! f : T → SelectedV7129Memory out, ∀ w, f (q w) = SelectedV7129Save out w := by
  apply (selectedV7126Factor q onto (SelectedV7129Save out)).mpr
  intro x y e
  have aux (z : List Bool) : ∀ i j, q i = q j → q (i ++ z) = q (j ++ z) := by
    induction z with
    | nil => simpa only [List.append_nil] using
        (show ∀ i j, q i = q j → q i = q j from fun _ _ h => h)
    | cons b z ih =>
      intro i j h
      have k := ih (i ++ [b]) (j ++ [b]) (by rw [run,run,h])
      simpa only [List.append_assoc,List.cons_append,List.nil_append] using k
  apply Subtype.ext
  funext z
  exact (ok _).symm.trans ((congrArg read (aux z x y e)).trans (ok _))

theorem selectedV7129Onto {T : Type} (q : List Bool → T)
    (f : T → SelectedV7129Memory out) (h : ∀ w, f (q w) = SelectedV7129Save out w) :
    Function.Surjective f := by
  rintro ⟨p,w,rfl⟩
  exact ⟨q w,h w⟩
end Memory

abbrev SelectedV7129Bank := Triangle → H₆

def SelectedV7129Load (x : SelectedV7129Bank) (t : Triangle) := SelectedV7128Read (x t)
def SelectedV7129Event (x : SelectedV7129Bank) (a : Triangle × Bool) : SelectedV7129Bank :=
  fun t => if t = a.1 then SelectedV7128Write (x t) a.2 else x t

theorem selectedV7129Restore (x : SelectedV7129Bank) (t : Triangle) :
    SelectedV7128Slot (SelectedV7129Load x t) = x t := selectedV7128Chart.2 _

theorem selectedV7129Rebuild {I : Type} (panel : I → Set Triangle)
    (cover : ∀ t, ∃ i, t ∈ panel i) (v : I → Triangle → M₈)
    (agree : ∀ i j t, t ∈ panel i → t ∈ panel j → v i t = v j t) :
    ∃! x : SelectedV7129Bank, ∀ i t, t ∈ panel i → SelectedV7129Load x t = v i t := by
  choose a ha using cover
  let x : SelectedV7129Bank := fun t => SelectedV7128Slot (v (a t) t)
  have k (i t) (h : t ∈ panel i) : SelectedV7129Load x t = v i t :=
    (selectedV7128Chart.1 _).trans (agree _ _ _ (ha t) h)
  refine ⟨x,k,?_⟩
  intro y hy
  funext t
  rw [← selectedV7129Restore y t,hy _ _ (ha t)]

theorem selectedV7129Forget (x y : SelectedV7129Bank) (l : List (Triangle × Bool))
    (same : ∀ t, ∀ b, SelectedV7128Write (x t) b = SelectedV7128Write (y t) b) :
    ∀ t, l.foldl SelectedV7129Event x t = l.foldl SelectedV7129Event y t ↔
      x t = y t ∨ ∃ a ∈ l, t = a.1 := by
  induction l generalizing x y with
  | nil => simp
  | cons a l ih =>
    intro t
    have next (i : Triangle) (b : Bool) :
        SelectedV7128Write (SelectedV7129Event x a i) b =
          SelectedV7128Write (SelectedV7129Event y a i) b := by
      by_cases h : i = a.1
      · simp [SelectedV7129Event,h,same]
      · simpa only [SelectedV7129Event,if_neg h] using same i b
    rw [List.foldl_cons,List.foldl_cons,ih _ _ next]
    by_cases h : t = a.1
    · simp [SelectedV7129Event,h,same]
    · simp [SelectedV7129Event,h]

-- The first half of each pair retains its phase.
theorem selectedV7129Stem (f : P₅ × Bool → P₅ × Bool) :
    f = SelectedV7128Stem ↔
      (∀ x, (f x).2 = !x.2) ∧ (∀ p, (f (p,false)).1 = p) ∧
        (∀ x, (f (f x)).1 = x.1+1) := by
  constructor
  · rintro rfl
    exact ⟨fun _ => rfl,fun _ => rfl,selectedV7128Stems.2.2.2⟩
  · rintro ⟨flip,keep,two⟩
    have k (p : P₅) : f (p,false) = (p,true) := _root_.Prod.ext (keep p) (flip _)
    funext x
    rcases x with ⟨p,b⟩
    cases b
    · exact k p
    · have e := two (p,false)
      rw [k] at e
      exact _root_.Prod.ext e (flip _)

section Async
abbrev SelectedV7129Gauge := ∀ c : Link, Equiv.Perm (SelectedV7128Face (headFace c))
abbrev SelectedV7129Flags := ∀ c : Link, SelectedV7128Face (headFace c)

def SelectedV7129Local (g : SelectedV7129Gauge) (x : SelectedV7128World) :
    SelectedV7129Flags := fun c => g c (x (headFace c))

def SelectedV7129Change (g h : SelectedV7129Gauge) (x : SelectedV7129Flags) :
    SelectedV7129Flags := fun c => h c ((g c).symm (x c))

theorem selectedV7129Cocycle (g h k : SelectedV7129Gauge) (x : SelectedV7129Flags) :
    SelectedV7129Change h k (SelectedV7129Change g h x) = SelectedV7129Change g k x := by
  funext c
  simp only [SelectedV7129Change,Equiv.symm_apply_apply]

theorem selectedV7129Descent (g : SelectedV7129Gauge) (x : SelectedV7129Flags) :
    (∀ c d : Link, headFace c = headFace d →
      HEq ((g c).symm (x c)) ((g d).symm (x d))) ↔
    ∃! y, SelectedV7129Local g y = x := by
  have k (y : SelectedV7128World) :
      SelectedV7129Local g y = x ↔ ∀ c, y (headFace c) = (g c).symm (x c) := by
    rw [funext_iff]
    exact forall_congr' (fun c => (g c).apply_eq_iff_eq_symm_apply)
  simp only [ExistsUnique,k]
  exact selectedV7128Faces (fun c => (g c).symm (x c))

def SelectedV7129Pulse (x : SelectedV7128World) (c : Link) : SelectedV7128World :=
  fun f => if f = tailFace c ∨ f = headFace c then SelectedV7128Update x c.2 f else x f

theorem selectedV7129Edge (x : SelectedV7128World) (c : Link) :
    SelectedV7128Restrict (SelectedV7129Pulse x c) c.1 =
      SelectedV7127Move c.1 c.2 (SelectedV7128Restrict x c.1) := by
  rw [← (selectedV7128All x c.2).2]
  rcases c with ⟨e,b⟩
  cases e <;> cases b <;>
    simp [SelectedV7128Restrict,SelectedV7129Pulse,tailFace,headFace]

theorem selectedV7129Commute (x : SelectedV7128World) (c d : Link) :
    SelectedV7129Pulse (SelectedV7129Pulse x c) d =
      SelectedV7129Pulse (SelectedV7129Pulse x d) c := by
  funext f
  cases f with
  | pentagon v =>
    simp only [SelectedV7129Pulse,SelectedV7128Update]
    split_ifs <;> first
      | rfl
      | exact (show ∀ z : P₅, z+1-1 = z-1+1 by decide) (x (.pentagon v))
      | exact (show ∀ z : P₅, z-1+1 = z+1-1 by decide) (x (.pentagon v))
  | hexagon t =>
    simp only [SelectedV7129Pulse,SelectedV7128Update]
    split_ifs <;> rfl

theorem selectedV7129Schedule (x : SelectedV7128World) (l r : List Link)
    (h : l.Perm r) : l.foldl SelectedV7129Pulse x = r.foldl SelectedV7129Pulse x := by
  induction h generalizing x with
  | nil => rfl
  | cons _ _ ih => exact ih _
  | swap i j _ =>
    simp only [List.foldl_cons]
    rw [selectedV7129Commute x j i]
  | trans _ _ ih jh => exact (ih x).trans (jh x)

theorem selectedV7129Async (x : SelectedV7128World) (l : List Link) (g h : SelectedV7129Gauge) :
    Fintype.card Edge = 90 ∧ ∃! y, SelectedV7129Local h y =
      SelectedV7129Change g h (SelectedV7129Local g (l.foldl SelectedV7129Pulse x)) := by
  refine ⟨allEdgesCount.1,?_⟩
  have e (z : SelectedV7128World) :
      SelectedV7129Change g h (SelectedV7129Local g z) = SelectedV7129Local h z := by
    funext c
    simp only [SelectedV7129Change,SelectedV7129Local,Equiv.symm_apply_apply]
  rw [e,← selectedV7129Descent]
  intro c d a
  simp only [SelectedV7129Local,Equiv.symm_apply_apply]
  exact (selectedV7128Faces (fun j => l.foldl SelectedV7129Pulse x (headFace j))).mpr
    ⟨_,fun _ => rfl,fun y hy => by
      funext f
      rw [← selectedV7128RootLaw f,hy]⟩ c d a
end Async

section Site
open Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV125 (universalHom)
open KUOS.Architecture.DependentOriginationEtaV126 (observe)

def SelectedV7129Site (A : Type) : GrothendieckTopology (Set A) where
  sieves U := {S | ∀ (w : A) (f : ({w} : Set A) ⟶ U), S f}
  top_mem' _ := fun _ _ => trivial
  pullback_stable' := by
    intro U V S f h w g
    exact h w (g ≫ f)
  transitive' := by
    intro U S h R k w f
    have t : R (𝟙 _ ≫ f) := k (h w f) w (𝟙 _)
    rw [Category.id_comp] at t
    exact t

def SelectedV7129Sections (A : Type) : (Set A)ᵒᵖ ⥤ Type where
  obj U := U.unop → A
  map f := TypeCat.ofHom fun p x => p ⟨x.val,leOfHom f.unop x.property⟩
  map_id _ := by rfl
  map_comp _ _ := by rfl

def SelectedV7129System (A : Type) :=
  ((SelectedV7129Sections A) ⋙ typeToCat).toPseudofunctor'

variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
abbrev SelectedV7129Trace := Set.range (selectedV7114History u v)

def SelectedV7129Point (w : List Bool) : SelectedV7129Trace u v :=
  ⟨selectedV7114History u v w,w,rfl⟩

theorem selectedV7129Nonconstant (inj : Function.Injective (selectedV7114History u v)) :
    ∃ a b : SelectedV7129Trace u v → SelectedV7129Trace u v,
      a ≠ b ∧ ∀ x : (∅ : Set (SelectedV7129Trace u v)), a x.val = b x.val := by
  let z := SelectedV7129Point u v []
  let t := SelectedV7129Point u v [true]
  refine ⟨fun _ => z,fun _ => t,?_,fun x => False.elim x.property⟩
  intro e
  have h : z = t := congrFun e z
  have k : ([] : List Bool) = [true] := inj (congrArg Subtype.val h)
  cases k

def SelectedV7129Eta (U : Set (SelectedV7129Trace u v)) :=
  observe (SelectedV7129Site (SelectedV7129Trace u v))
    (SelectedV7129System (SelectedV7129Trace u v)) U

def SelectedV7129Universal (Z : StackObjects (SelectedV7129Site (SelectedV7129Trace u v))) :=
  universalHom (SelectedV7129Site (SelectedV7129Trace u v))
    (SelectedV7129System (SelectedV7129Trace u v)) Z
theorem selectedV7129Restriction (U V : Set (SelectedV7129Trace u v)) (h : V ⊆ U)
    (s : U → SelectedV7129Trace u v) (x : V) :
    (SelectedV7129Sections (SelectedV7129Trace u v)).map (homOfLE h).op s x =
      s ⟨x.val,h x.property⟩ := rfl
end Site

#print axioms SelectedV7129Act
#print axioms selectedV7129Frame
#print axioms selectedV7129Antipodes
#print axioms selectedV7129Stabilizer
#print axioms selectedV7129Orbit
#print axioms selectedV7129Physical
#print axioms SelectedV7129Future
#print axioms SelectedV7129Memory
#print axioms SelectedV7129Save
#print axioms SelectedV7129Advance
#print axioms selectedV7129Run
#print axioms selectedV7129Separate
#print axioms selectedV7129Minimal
#print axioms selectedV7129Onto
#print axioms SelectedV7129Bank
#print axioms SelectedV7129Load
#print axioms SelectedV7129Event
#print axioms selectedV7129Restore
#print axioms selectedV7129Rebuild
#print axioms selectedV7129Forget
#print axioms selectedV7129Stem
#print axioms SelectedV7129Gauge
#print axioms SelectedV7129Flags
#print axioms SelectedV7129Local
#print axioms SelectedV7129Change
#print axioms selectedV7129Cocycle
#print axioms selectedV7129Descent
#print axioms SelectedV7129Pulse
#print axioms selectedV7129Edge
#print axioms selectedV7129Commute
#print axioms selectedV7129Schedule
#print axioms selectedV7129Async
#print axioms SelectedV7129Site
#print axioms SelectedV7129Sections
#print axioms SelectedV7129System
#print axioms SelectedV7129Trace
#print axioms SelectedV7129Point
#print axioms selectedV7129Nonconstant
#print axioms SelectedV7129Eta
#print axioms SelectedV7129Universal
#print axioms selectedV7129Restriction

end
end KUOS.Architecture.QiC60SharedEdgeV7129
