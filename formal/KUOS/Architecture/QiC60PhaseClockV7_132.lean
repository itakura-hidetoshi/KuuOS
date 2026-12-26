import KUOS.Architecture.QiC60PhaseDescentV7_131

/-! Joint observers, incidence clocks and stack extension. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7132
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

local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

local notation "M₈" => Option P₅



section Joint
variable {I : Type} {C : Type} [Category.{0} C] {X : C}
    (u v : I → (X ⟶ X)) (test : I → List Bool → List Bool)

def SelectedV7132Joint (w : List Bool) (i : I) :=
  SelectedV7131Out (u i) (v i) (test i w)

theorem selectedV7132Universal (bad : ∀ i, SelectedV7125Apart (u i) (v i))
    {T : Type} (q : List Bool → T) (onto : Function.Surjective q) :
    (∃! f : T → SelectedV7129Memory (SelectedV7132Joint u v test),
      ∀ w, f (q w) = SelectedV7129Save (SelectedV7132Joint u v test) w) ↔
    ∀ x y, q x = q y → ∀ z i, (test i (x ++ z)).head? = (test i (y ++ z)).head? := by
  rw [selectedV7126Factor q onto]
  constructor
  · intro h x y e z i
    have t := congrArg (fun m : SelectedV7129Memory (SelectedV7132Joint u v test) =>
      m.val z i) (h x y e)
    change SelectedV7131Out (u i) (v i) (test i (x ++ z)) =
      SelectedV7131Out (u i) (v i) (test i (y ++ z)) at t
    rwa [selectedV7131Detect _ _ (bad i),selectedV7131Detect _ _ (bad i)] at t
  · intro h x y e
    apply Subtype.ext
    funext z i
    change SelectedV7131Out (u i) (v i) (test i (x ++ z)) =
      SelectedV7131Out (u i) (v i) (test i (y ++ z))
    rw [selectedV7131Detect _ _ (bad i),selectedV7131Detect _ _ (bad i),h x y e z i]
end Joint

abbrev SelectedV7132State := Option (Bool × M₈)

def SelectedV7132Six (w : List Bool) := w.foldl SelectedV7127Split (some 0)

def SelectedV7132Code (w : List Bool) : SelectedV7132State :=
  w.head?.map (fun b => (b,SelectedV7132Six w))

def SelectedV7132Tail (b : Bool) (x : M₈) : List Bool :=
  let j := if b then 2 else 1
  match x with
  | none => List.replicate ((6-j)%5) false ++ [true]
  | some p => List.replicate (1 + ((p.val + 9 - j)%5)) false

theorem selectedV7132Reach : ∀ b x, SelectedV7132Six (b :: SelectedV7132Tail b x) = x := by
  decide

theorem selectedV7132Onto : Function.Surjective SelectedV7132Code := by
  rintro (_|⟨b,x⟩)
  · exact ⟨[],rfl⟩
  · refine ⟨b :: SelectedV7132Tail b x,?_⟩
    unfold SelectedV7132Code
    rw [selectedV7132Reach]
    rfl

theorem selectedV7132Kernel (w z : List Bool) :
    SelectedV7132Code w = SelectedV7132Code z ↔
      w.head? = z.head? ∧ SelectedV7132Six w = SelectedV7132Six z := by
  cases w <;> cases z <;> simp [SelectedV7132Code]

theorem selectedV7132Right (w z : List Bool) (e : SelectedV7132Code w = SelectedV7132Code z)
    (r : List Bool) : SelectedV7132Code (w ++ r) = SelectedV7132Code (z ++ r) := by
  obtain ⟨a,b⟩ := (selectedV7132Kernel w z).mp e
  apply (selectedV7132Kernel _ _).mpr
  constructor
  · cases w <;> cases z <;> simp_all only [List.head?_nil,List.head?_cons,
      List.nil_append,List.cons_append,reduceCtorEq,Option.some.injEq]
  · unfold SelectedV7132Six at b ⊢
    rw [List.foldl_append,List.foldl_append,b]

theorem selectedV7132Autonomous {B : Type} (q : List Bool → B)
    (sur : Function.Surjective q)
    (right : ∀ x y, q x = q y → ∀ z, q (x ++ z) = q (y ++ z)) :
    ∃! e : B ≃ SelectedV7129Memory q, ∀ w, e (q w) = SelectedV7129Save q w := by
  apply selectedV7126Equiv q sur
  · rintro ⟨_,w,rfl⟩
    exact ⟨w,rfl⟩
  · intro x y
    constructor
    · intro h
      apply Subtype.ext
      funext z
      exact right x y h z
    · intro h
      exact (selectedV7129Run q x false).1.symm.trans
        ((congrArg (fun m : SelectedV7129Memory q => m.val []) h).trans
          (selectedV7129Run q y false).1)

theorem selectedV7132OnlySix :
    ∃! e : M₈ ≃ SelectedV7129Memory SelectedV7132Six,
      ∀ w, e (SelectedV7132Six w) = SelectedV7129Save SelectedV7132Six w := by
  apply selectedV7132Autonomous
  · intro x
    exact ⟨_,selectedV7132Reach false x⟩
  · intro x y h z
    unfold SelectedV7132Six at h ⊢
    rw [List.foldl_append,List.foldl_append,h]

abbrev SelectedV7132Small := Option (Bool × P₅)

def SelectedV7132Eleven (w : List Bool) : SelectedV7132Small :=
  w.head?.map (fun b => (b,SelectedV7127Phase (SelectedV7132Six w)))

theorem selectedV7132SmallKernel (w z : List Bool) :
    SelectedV7132Eleven w = SelectedV7132Eleven z ↔
      w.head? = z.head? ∧ SelectedV7127Phase (SelectedV7132Six w) =
        SelectedV7127Phase (SelectedV7132Six z) := by
  cases w <;> cases z <;> simp [SelectedV7132Eleven]

theorem selectedV7132Eleven :
    Fintype.card SelectedV7132Small = 11 ∧
    ∃! e : SelectedV7132Small ≃ SelectedV7129Memory SelectedV7132Eleven,
      ∀ w, e (SelectedV7132Eleven w) = SelectedV7129Save SelectedV7132Eleven w := by
  refine ⟨by decide,selectedV7132Autonomous _ ?_ ?_⟩
  · rintro (_|⟨b,x⟩)
    · exact ⟨[],rfl⟩
    · refine ⟨b :: SelectedV7132Tail b (some x),?_⟩
      unfold SelectedV7132Eleven
      rw [selectedV7132Reach]
      rfl
  · intro w z e r
    obtain ⟨a,b⟩ := (selectedV7132SmallKernel w z).mp e
    apply (selectedV7132SmallKernel _ _).mpr
    constructor
    · cases w <;> cases z <;> simp_all only [List.head?_nil,List.head?_cons,
        List.nil_append,List.cons_append,reduceCtorEq,Option.some.injEq]
    · have aux (l : List Bool) (x y : M₈) (h : SelectedV7127Phase x = SelectedV7127Phase y) :
          SelectedV7127Phase (l.foldl SelectedV7127Split x) =
          SelectedV7127Phase (l.foldl SelectedV7127Split y) := by
        induction l generalizing x y with
        | nil => exact h
        | cons i l ih =>
          rw [List.foldl_cons,List.foldl_cons]
          apply ih
          rw [selectedV7127Sharp.2.2.2.1,selectedV7127Sharp.2.2.2.1,h]
      unfold SelectedV7132Six
      rw [List.foldl_append,List.foldl_append]
      exact aux r _ _ b

section Memory
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
    (F : C ⥤ SingleObj (Multiplicative P₅))

def SelectedV7132Output (w : List Bool) :=
  (SelectedV7131Out u v w,selectedV7126Read u v F w,SelectedV7132Six w)

variable (hu : F.map u = Multiplicative.ofAdd (1 : P₅))
    (hv : F.map v = Multiplicative.ofAdd (2 : P₅))
include hu hv

theorem selectedV7132Phase (w : List Bool) :
    SelectedV7127Phase (SelectedV7132Six w) = selectedV7126Read u v F w := by
  have h (l : List Bool) (x : M₈) :
      SelectedV7127Phase (l.foldl SelectedV7127Split x) =
      selectedV7126Read u v F l + SelectedV7127Phase x := by
    induction l generalizing x with
    | nil =>
      have z : selectedV7126Read u v F [] = 0 := by
        unfold selectedV7126Read
        rw [selectedV7114History,F.map_id]
        rfl
      rw [z,zero_add]
      rfl
    | cons i l ih =>
      rw [List.foldl_cons,ih,selectedV7127Sharp.2.2.2.1,selectedV7126Cons u v F 1 2 hu hv]
      ac_rfl
  unfold SelectedV7132Six
  rw [h,selectedV7127Sharp.2.2.1,add_zero]

theorem selectedV7132Exact (bad : SelectedV7125Apart u v) :
    ∃! e : SelectedV7132State ≃ SelectedV7129Memory (SelectedV7132Output u v F),
      ∀ w, e (SelectedV7132Code w) = SelectedV7129Save (SelectedV7132Output u v F) w := by
  have ker (x y : List Bool) : SelectedV7132Code x = SelectedV7132Code y ↔
      SelectedV7132Output u v F x = SelectedV7132Output u v F y := by
    rw [selectedV7132Kernel]
    unfold SelectedV7132Output
    rw [selectedV7131Detect u v bad,selectedV7131Detect u v bad,
      ← selectedV7132Phase u v F hu hv,← selectedV7132Phase u v F hu hv]
    simp only [Prod.mk.injEq]
    exact ⟨fun h => ⟨h.1,congrArg SelectedV7127Phase h.2,h.2⟩,fun h => ⟨h.1,h.2.2⟩⟩
  apply selectedV7126Equiv _ selectedV7132Onto
  · rintro ⟨_,w,rfl⟩
    exact ⟨w,rfl⟩
  · intro x y
    constructor
    · intro h
      apply Subtype.ext
      funext z
      exact (ker _ _).mp (selectedV7132Right x y h z)
    · intro h
      apply (ker _ _).mpr
      exact (selectedV7129Run _ x false).1.symm.trans
        ((congrArg (fun m : SelectedV7129Memory (SelectedV7132Output u v F) => m.val []) h).trans
          (selectedV7129Run _ y false).1)
end Memory

theorem selectedV7132Size :
    Fintype.card SelectedV7132State = 13 ∧
    ¬ Nonempty (SelectedV7132State ↪ (Fin 1 → H₆)) ∧
    SelectedV7131Chain 2 ∧ Nonempty (SelectedV7132State ↪ (Fin 2 → H₆)) := by
  rw [selectedV7131Chain,Function.Embedding.nonempty_iff_card_le,
    Function.Embedding.nonempty_iff_card_le]
  decide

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

theorem selectedV7132Native {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (F : S f f ⥤ SingleObj (Multiplicative P₅)),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧ SelectedV7125Apart u v ∧
      Nonempty (SelectedV7132State ≃ SelectedV7129Memory (SelectedV7132Output u v F)) := by
  obtain ⟨X,u,v,hu,hv,bad,_,F,hi,hj,_⟩ := selectedV7130Native f
  obtain ⟨e,_,_⟩ := selectedV7132Exact u v F hi hj bad
  exact ⟨X,u,v,F,hu,hv,bad,⟨e⟩⟩
end Native

-- The cycle's own symmetries need not extend to automorphisms of the cage.
def SelectedV7132Frame (o : Fin 20) (rev : Bool) (i : Fin 20) :=
  SelectedV7131Tour (if rev then o - i else o + i)

theorem selectedV7132Frames :
    (∀ a b r s, SelectedV7132Frame a r 0 = SelectedV7132Frame b s 0 →
      SelectedV7132Frame a r 1 = SelectedV7132Frame b s 1 → a = b ∧ r = s) ∧
    (∀ a r i, SelectedV7132Frame a r i ≠ SelectedV7132Frame (a+1) r i) := by
  decide

theorem selectedV7132Edges (o : Fin 20) (r : Bool) (i : Fin 20) :
    ∃ c : Link, tailFace c = .hexagon (SelectedV7132Frame o r i) ∧
      headFace c = .hexagon (SelectedV7132Frame o r (i+1)) := by
  cases r
  · refine ⟨SelectedV7131Bridge (o+i),(selectedV7131Circuit.2 _).1,?_⟩
    change _ = Polygon.hexagon (SelectedV7131Tour (o+(i+1)))
    rw [← add_assoc]
    exact (selectedV7131Circuit.2 _).2
  · let j := o-(i+1)
    have k : j+1 = o-i := by
      unfold j
      rw [← sub_sub,sub_add_cancel]
    obtain ⟨a,b⟩ := selectedV7131Circuit.2 j
    rw [k] at b
    refine ⟨oppositeLink (SelectedV7131Bridge j),b,?_⟩
    simpa only [headFace,tailFace,oppositeLink,Bool.not_not] using a

theorem selectedV7132NoRoot :
    ¬ ∃ i : Fin 20, SelectedV7131Tour (i+1) = SelectedV7131Tour i := by decide

-- Read the role of the current endpoint from the oriented boundary.
def SelectedV7132Flag (p : Vertex) (x y : P₅ × Bool) : Prop :=
  let a := edgeEndpoints (.around ⟨p,ringSlot x.1⟩)
  let b := edgeEndpoints (.around ⟨p,ringSlot y.1⟩)
  SelectedV7130End p y = a.2 ∧
    (a = b ↔ SelectedV7130End p x = a.1)

theorem selectedV7132Alternate : ∀ p x y, SelectedV7132Flag p x y ↔
    y = SelectedV7128Stem x := by
  intro p x y
  rw [← selectedV7130StemLocal p x y,← selectedV7131Geometry p x y]
  revert p x y
  unfold SelectedV7132Flag SelectedV7131Incidence
  decide

def SelectedV7132Branch (i : Fin 12) : Vertex :=
  match i.val with
  | 0 => .north
  | 1 => .upper 0
  | 2 => .lower 0
  | 3 => .lower 1
  | 4 => .lower 2
  | 5 => .lower 3
  | 6 => .south
  | 7 => .lower 4
  | 8 => .upper 4
  | 9 => .upper 3
  | 10 => .upper 2
  | _ => .upper 1

def SelectedV7132Spine (i : Fin 12) : OrigEdge :=
  match i.val with
  | 0 => .northSpoke 0
  | 1 => .crossAligned 0
  | 2 => .lowerRing 0
  | 3 => .lowerRing 1
  | 4 => .lowerRing 2
  | 5 => .southSpoke 3
  | 6 => .southSpoke 4
  | 7 => .crossAligned 4
  | 8 => .upperRing 3
  | 9 => .upperRing 2
  | 10 => .upperRing 1
  | _ => .northSpoke 1

theorem selectedV7132Twelve :
    (∀ v, ∃ i, SelectedV7132Branch i = v) ∧
    (∀ i j, SelectedV7132Branch i = SelectedV7132Branch j → i = j) ∧
    ∀ i, let e := edgeEndpoints (.cross (SelectedV7132Spine i))
         let a := SelectedV7132Branch i
         let b := SelectedV7132Branch (i+1)
         (e.1.endpoint = a ∧ e.2.endpoint = b) ∨ (e.1.endpoint = b ∧ e.2.endpoint = a) := by
  decide

def SelectedV7132Ten (n : Fin 60) : P₅ × Bool :=
  (↑(n.val / 2),decide (n.val % 2 = 1))

def SelectedV7132BranchIndex (n : Fin 60) : Fin 12 := ⟨n.val % 12, Nat.mod_lt _ (by decide)⟩

def SelectedV7132Dart (n : Fin 60) :=
  selectedV7123Pent (SelectedV7132Branch (SelectedV7132BranchIndex n)) (SelectedV7132Ten n).1

theorem selectedV7132Tick :
    ∀ n, SelectedV7132Ten (n+1) = SelectedV7128Stem (SelectedV7132Ten n) ∧
      SelectedV7132BranchIndex (n+1) = SelectedV7132BranchIndex n + 1 := by decide

theorem selectedV7132Parity : ∀ (t : P₅ × Bool) (i : Fin 12),
    (∃ n, SelectedV7132Ten n = t ∧ SelectedV7132BranchIndex n = i) ↔
      t.2 = decide (i.val % 2 = 1) := by decide

theorem selectedV7132Sixty : Function.Bijective SelectedV7132Dart := by
  have h : ∀ i j, SelectedV7132Dart i = SelectedV7132Dart j → i = j := by decide
  exact (Fintype.bijective_iff_injective_and_card _).mpr ⟨fun i j => h i j,by decide⟩

section Repair
def SelectedV7132Port (t : Triangle) (i : Fin 3) : Link :=
  let e := (triangleEdges t)[i.val]?.getD (.northSpoke 0)
  (.cross e,decide ((incidentFaces e).1 ≠ t))

def SelectedV7132Peer (t : Triangle) (i : Fin 3) : Triangle :=
  match headFace (SelectedV7132Port t i) with
  | .hexagon s => s
  | _ => t

theorem selectedV7132Ports :
    (∀ t i, tailFace (SelectedV7132Port t i) = .hexagon t ∧
      headFace (SelectedV7132Port t i) = .hexagon (SelectedV7132Peer t i) ∧
      SelectedV7132Peer t i ≠ t) ∧
    ∀ t i j, SelectedV7132Peer t i = SelectedV7132Peer t j → i = j := by decide

def SelectedV7132Replica (read : Triangle → Triangle → H₆) (i : Fin 3) (t : Triangle) :=
  read t (SelectedV7132Peer t i)

theorem selectedV7132Quorum (read : Triangle → Triangle → H₆)
    (t : Triangle) (d : H₆) (bad : Triangle)
    (ok : ∀ i, SelectedV7132Peer t i ≠ bad → SelectedV7132Replica read i t = d) :
    SelectedV7130Good (SelectedV7132Replica read 0 t) (SelectedV7132Replica read 1 t)
      (SelectedV7132Replica read 2 t) d := by
  have diff (i j : Fin 3) (h : i ≠ j) (e : SelectedV7132Peer t i = bad) :
      SelectedV7132Peer t j ≠ bad :=
    fun k => h (selectedV7132Ports.2 _ _ _ (e.trans k.symm))
  by_cases a : SelectedV7132Peer t 0 = bad
  · exact Or.inr (Or.inr ⟨ok 1 (diff 0 1 (by decide) a),ok 2 (diff 0 2 (by decide) a)⟩)
  by_cases b : SelectedV7132Peer t 1 = bad
  · exact Or.inr (Or.inl ⟨ok 0 a,ok 2 (diff 1 2 (by decide) b)⟩)
  exact Or.inl ⟨ok 0 a,ok 1 b⟩

def SelectedV7132Grant (n : ℕ) (t : Triangle) : ℕ :=
  if SelectedV7131Tour ⟨n % 20,Nat.mod_lt _ (by decide)⟩ = t then 0 else 1

theorem selectedV7132Fair (N : ℕ) (t : Triangle) :
    ∃ n ≥ N, n < N + 20 ∧ SelectedV7132Grant n t = 0 := by
  have onto : ∀ s, ∃ i, SelectedV7131Tour i = s := by decide
  obtain ⟨i,rfl⟩ := onto t
  let n := N + (i.val + 20 - N % 20) % 20
  have k : (⟨n % 20,Nat.mod_lt _ (by decide)⟩ : Fin 20) = i := by
    apply Fin.ext
    change n % 20 = i.val
    unfold n
    omega
  refine ⟨n,by unfold n; omega,by unfold n; omega,?_⟩
  unfold SelectedV7132Grant
  rw [k,if_pos rfl]

theorem selectedV7132Repair (s : ℕ → SelectedV7129Bank) (target : SelectedV7129Bank)
    (read : ℕ → Triangle → Triangle → H₆) (N : ℕ)
    (run : ∀ n, s (n+1) = SelectedV7130Commit SelectedV7132Grant (fun _ _ => 0)
      (fun m => SelectedV7132Replica (read m) 0) (fun m => SelectedV7132Replica (read m) 1)
      (fun m => SelectedV7132Replica (read m) 2) n (s n))
    (fault : ∀ n ≥ N, ∀ t, SelectedV7132Grant n t = 0 →
      ∃ bad, ∀ i, SelectedV7132Peer t i ≠ bad → SelectedV7132Replica (read n) i t = target t) :
    ∃ M, ∀ n ≥ M, s n = target ∧ SelectedV7129Load (s n) = SelectedV7129Load target := by
  refine selectedV7130Converge SelectedV7132Grant (fun _ _ => 0)
    (fun m => SelectedV7132Replica (read m) 0) (fun m => SelectedV7132Replica (read m) 1)
    (fun m => SelectedV7132Replica (read m) 2) s target N run ?_ ?_
  · intro n h t e
    obtain ⟨bad,ok⟩ := fault n h t e
    exact selectedV7132Quorum _ _ _ bad ok
  · intro t
    obtain ⟨n,h,_,e⟩ := selectedV7132Fair N t
    exact ⟨n,h,e⟩
end Repair

section Stack
open CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV49 (NativeCocont)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (stackGen stackDReverse directedObject)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed arbitrarySite)
set_option backward.isDefEq.respectTransparency false
universe w
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
local notation "Tr₀" => SelectedV7129Trace u v
local notation "J₀" => SelectedV7129Site Tr₀
variable (E : Type w) [Bicategory.{0,0} E]

theorem selectedV7132Extension :
    LocalAndEssential (stackGen J₀ (constructed J₀) E) ∧
    LocalAndEssential (stackDReverse J₀ (constructed J₀) E) :=
  arbitrarySite J₀ E

theorem selectedV7132Evaluate
    (R : Pseudofunctor (StackObjects J₀) E) (h : NativeCocont R) :
    (directedObject J₀ (constructed J₀) E ⟨R,h⟩).val.obj (SelectedV7130System Tr₀) =
      R.obj (SelectedV7130Stack Tr₀) := by rfl

end Stack

section Locality
set_option backward.isDefEq.respectTransparency false

theorem selectedV7132Local {A I B : Type} {U : Set A}
    (V : I → Set A) (sub : ∀ i, V i ⊆ U)
    (cover : ∀ x : U, ∃ i, x.val ∈ V i)
    (H : ((SelectedV7130Eta U).obj (SelectedV7130Star U) ⟶
      (SelectedV7130Eta U).obj (SelectedV7130Star U)) → B)
    (inj : Function.Injective H) (l r : U → List Bool) :
    H ((SelectedV7130Eta U).map (SelectedV7131Family l)) =
      H ((SelectedV7130Eta U).map (SelectedV7131Family r)) ↔
    ∀ i, (SelectedV7130Eta (V i)).map
      (SelectedV7131Family (U := V i) (fun x : V i => l ⟨x.val,sub i x.property⟩)) =
      (SelectedV7130Eta (V i)).map
      (SelectedV7131Family (U := V i) (fun x : V i => r ⟨x.val,sub i x.property⟩)) :=
  by
    rw [inj.eq_iff]
    exact selectedV7131Descent V sub cover l r
end Locality

#print axioms SelectedV7132Joint
#print axioms selectedV7132Universal
#print axioms SelectedV7132State
#print axioms SelectedV7132Six
#print axioms SelectedV7132Code
#print axioms SelectedV7132Tail
#print axioms selectedV7132Reach
#print axioms selectedV7132Onto
#print axioms selectedV7132Kernel
#print axioms selectedV7132Right
#print axioms selectedV7132Autonomous
#print axioms selectedV7132OnlySix
#print axioms SelectedV7132Small
#print axioms SelectedV7132Eleven
#print axioms selectedV7132SmallKernel
#print axioms selectedV7132Eleven
#print axioms SelectedV7132Output
#print axioms selectedV7132Phase
#print axioms selectedV7132Exact
#print axioms selectedV7132Size
#print axioms selectedV7132Native
#print axioms SelectedV7132Frame
#print axioms selectedV7132Frames
#print axioms selectedV7132Edges
#print axioms selectedV7132NoRoot
#print axioms SelectedV7132Flag
#print axioms selectedV7132Alternate
#print axioms SelectedV7132Branch
#print axioms SelectedV7132Spine
#print axioms selectedV7132Twelve
#print axioms SelectedV7132Ten
#print axioms SelectedV7132BranchIndex
#print axioms SelectedV7132Dart
#print axioms selectedV7132Tick
#print axioms selectedV7132Parity
#print axioms selectedV7132Sixty
#print axioms SelectedV7132Port
#print axioms SelectedV7132Peer
#print axioms selectedV7132Ports
#print axioms SelectedV7132Replica
#print axioms selectedV7132Quorum
#print axioms SelectedV7132Grant
#print axioms selectedV7132Fair
#print axioms selectedV7132Repair
#print axioms selectedV7132Extension
#print axioms selectedV7132Evaluate
#print axioms selectedV7132Local

end
end KUOS.Architecture.QiC60SharedEdgeV7132
