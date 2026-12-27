import KanshoK9
open KanshoK8 KanshoK9
namespace KanshoK10
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 16000000

section Demand
variable {X Y A : Type} (live : X → Prop) (view : X → Y) (ok : X → A → Prop)
def blocked (y : Y) :=
  (∃ x, live x ∧ view x = y) ∧ ¬ ∃ a, ∀ x, live x → view x = y → ok x a
def viable (y : Y) := ∀ x, live x → view x = y → ∃ a, ok x a
def investigate (y : Y) := blocked live view ok y ∧ viable live view ok y

theorem excludes (y : Y) (b : blocked live view ok y) (pick : Y → A) :
    ∃ x, live x ∧ view x = y ∧ ¬ ok x (pick (view x)) := by
  by_contra h
  apply b.2
  refine ⟨pick y,?_⟩
  intro x l e
  by_contra fail
  exact h ⟨x,l,e,by rw [e]; exact fail⟩

theorem mustRefine {Z : Type} (y : Y) (h : investigate live view ok y)
    (read : X → Z) (action : Z → A) (safe : ∀ x, live x → ok x (action (read x))) :
    ∃ x z, live x ∧ live z ∧ view x = y ∧ view z = y ∧ read x ≠ read z := by
  obtain ⟨x,l,e⟩ := h.1.1
  obtain ⟨z,k,d,f⟩ := excludes live view ok y h.1 (fun _ => action (read x))
  exact ⟨x,z,l,k,e,d,fun eq => f (by rw [eq]; exact safe z k)⟩

theorem obstacle (y : Y) (h : blocked live view ok y) :
    investigate live view ok y ∨ ∃ x, live x ∧ view x = y ∧ ¬ ∃ a, ok x a := by
  by_cases all : viable live view ok y
  · exact Or.inl ⟨h,all⟩
  right
  by_contra bad
  apply all
  intro x l e
  by_contra no
  exact bad ⟨x,l,e,no⟩

variable (edge : X → X → Prop)
def exactReply (n : Nat) (w : List Y) (x : X) (a : Prop) :=
  a ↔ future view edge n x w

theorem induced (n : Nat) (w : List Y) :
    (∃ y, investigate (enabled edge) view (exactReply view edge n w) y) ↔
      ¬ compress view edge n w := by
  constructor
  · rintro ⟨y,h⟩ ⟨f,hf⟩
    exact h.1.2 ⟨f y,fun x k e => by rw [← e]; exact hf x k⟩
  · intro fail
    obtain ⟨x,z,l,k,e,t,u⟩ := (triggered view edge n w).mp fail
    refine ⟨view x,⟨⟨x,l,rfl⟩,?_⟩,fun j _ _ => ⟨_,Iff.rfl⟩⟩
    rintro ⟨a,ha⟩
    exact u ((ha z k e.symm).mp ((ha x l rfl).mpr t))

theorem newlyRequired (n : Nat) (i : X × X) (h : cohort view edge n i) :
    ∃ w y, investigate (enabled edge) view (exactReply view edge (n+1) w) y := by
  obtain ⟨w,hw⟩ := (generation view edge n i h).1
  exact ⟨w,(induced view edge _ _).mpr hw⟩
end Demand

section Succession
def seat (n : Nat) : List (Nat × Nat) := [(n+1,n)]
theorem oneSeat (n : Nat) :
    (seat n).length = 1 ∧ ∀ i ∈ seat n, cohort blank down n i ∧
      (∀ m, n < m → i ∉ seat m) ∧
      ∃ w y, investigate (enabled down) blank (exactReply blank down (n+1) w) y := by
  refine ⟨rfl,?_⟩
  intro i hi
  obtain rfl := List.mem_singleton.mp hi
  have h : cohort blank down n (n+1,n) := newEveryDepth n
  refine ⟨h,?_,newlyRequired blank down n _ h⟩
  intro m lt hm
  have e : (n+1,n) = (m+1,m) := List.mem_singleton.mp hm
  exact (Nat.ne_of_lt lt) (congrArg Prod.snd e)

theorem escapesStock (xs : List (Nat × Nat)) :
    ∃ N, ∀ n, N ≤ n → ∀ i ∈ seat n, i ∉ xs := by
  obtain ⟨N,k⟩ := localLimit blank down xs
  exact ⟨N,fun n hn i hi hx => k n hn i hx ((oneSeat n).2 i hi).1⟩

theorem finiteDecoderImpossible {Z : Type} (roster : List Z) (read : Z → Nat × Nat)
    (out : Nat → Z) (finite : ∀ n, out n ∈ roster) :
    ¬ ∀ n, read (out n) ∈ seat n := by
  obtain ⟨N,h⟩ := escapesStock (roster.map read)
  exact fun complete => h N (Nat.le_refl _) _ (complete N) (List.mem_map.mpr ⟨_,finite N,rfl⟩)

theorem recurrentBit (n : Nat) : (if n % 2 = 0 then false else true) ≠
    (if (n+1) % 2 = 0 then false else true) := by
  split <;> split <;> first | decide | omega
end Succession

section Dynamic
variable {X : Type} (root : X) (E : Nat → X → X → Prop)
  (heard : Nat → X → Prop) (checkedAt : Nat → X → Prop)
def closedNow (n : Nat) := done root heard checkedAt n

theorem validate (n : Nat) (h : closedNow root heard checkedAt n)
    (real : ∀ x, heard n x → Reached (E n) root x)
    (fresh : ∀ x, checkedAt n x → ∀ y, E n x y → heard n y) :
    ∀ x, Reached (E n) root x ↔ heard n x := by
  have all := (closedIff (E n) root _ real).mpr ⟨h.1,fun x y a => fresh x (h.2 x a) y⟩
  exact fun x => ⟨all x,real x⟩

theorem reopen (n : Nat) (x y : X) (known : heard n x) (step : E n x y)
    (missing : ¬ heard n y) (fresh : ∀ a, checkedAt n a → ∀ b, E n a b → heard n b) :
    ¬ closedNow root heard checkedAt n :=
  fun h => missing (fresh x (h.2 x known) y step)

theorem restart (N : Nat) (stable : ∀ k, E (N+k) = E N)
    (start : ∀ k, heard (N+k) root)
    (real : ∀ k x, heard (N+k) x → Reached (E (N+k)) root x)
    (persist : ∀ j k, j ≤ k → ∀ x, checkedAt (N+j) x → checkedAt (N+k) x)
    (fair : ∀ k x, heard (N+k) x → ∀ y, E (N+k) x y → ∃ m, heard (N+m) y)
    (reply : ∀ k x, heard (N+k) x → ∃ m, checkedAt (N+m) x)
    (fin : ∃ xs : List X, ∀ x, x ∈ xs ↔ Reached (E N) root x) :
    ∃ k, closedNow root heard checkedAt (N+k) := by
  apply finiteStop root (E N) (fun k => heard (N+k)) (fun k => checkedAt (N+k)) start _ persist _ reply fin
  · intro k x h
    rw [← stable k]
    exact real k x h
  · intro k x h y e
    exact fair k x h y (by rw [stable k]; exact e)

theorem silence {Z : Type} (obs : Bool → Z) (same : obs true = obs false) :
    ¬ ∃ decoder : Z → Bool, ∀ world, decoder (obs world) = world := by
  rintro ⟨d,h⟩
  exact (show true ≠ false by decide) ((h true).symm.trans ((congrArg d same).trans (h false)))
end Dynamic

section C60
open Kuu.F112.Physical KanshoK3
theorem routeConflict (env : Env) (p : Polygon) (l : List Step)
    (h : l ∈ k8Branches env p [true]) :
    investigate (fun b : Bool => l ∈ k8Branches env p [b])
      (fun _ => l) (fun b a => a = b) l := by
  have k := sameSupport env [true] [false] rfl l h
  refine ⟨⟨⟨true,h,rfl⟩,?_⟩,fun b _ _ => ⟨b,rfl⟩⟩
  rintro ⟨a,ha⟩
  exact (show true ≠ false by decide) ((ha true h rfl).symm.trans (ha false k rfl))
end C60

section Certificate
def volume (x : Bool) := if x then 1 else 0
def requests (_ _ : Bool) := True
def can (_ _ _ : Bool) := True
def update (_ _ p y : Bool) := y = p
def bill10 (x r p _y : Bool) : Bill :=
  ⟨1,if x && p then (if r then 1 else 10) else 0,
   if x && !p then 1 else 0,if p && !x then (if r then 3 else 10) else 0,
   if r && !x then 4 else 0,1⟩
def gain10 : Nat := 6
def bound10 : Nat := 3
def bias10 (x : Bool) : Nat := if x then 0 else 3
def policy10 (x y : Bool) : Bool :=
  if x then (if y then true else false) else (if y then true else false)
theorem checkHi : upper 1 volume requests can update bill10 1 gain10 bias10 policy10 := by
  intro x _ r _
  refine ⟨trivial,⟨_,rfl⟩,?_⟩
  intro t e
  have same : t = policy10 x r := e
  subst t
  cases x <;> cases r <;> decide
theorem checkLo : lower 1 volume requests can update bill10 1 gain10 bias10 := by
  intro x _
  refine ⟨!x,trivial,?_⟩
  intro p _ _
  refine ⟨p,rfl,?_⟩
  cases x <;> cases p <;> decide
theorem generatedOptimum (x : Bool) :
    rate 1 volume requests can update bill10 1 x 6 ∧
    ∀ g, rate 1 volume requests can update bill10 1 x g → 6 ≤ g :=
  optimalRate 1 volume requests can update bill10 1 gain10 bias10 policy10
    (by decide) checkHi checkLo bound10 (by intro y _; cases y <;> decide) x
    (by cases x <;> decide)
theorem budget (n : Nat) (x : Bool) :
    ∃ b, obeys 1 volume requests can update bill10 (fun _ s r => some (policy10 s r)) n x b ∧
      b ≤ n*6 + bias10 x := by
  obtain ⟨b,h,k⟩ := allPrefixes 1 volume requests can update bill10 1 gain10 bias10 policy10
    (by decide) checkHi n x (by cases x <;> decide)
  rw [Nat.one_mul] at k
  exact ⟨b,h,k⟩
end Certificate
end
end KanshoK10

#print axioms KanshoK10.excludes
#print axioms KanshoK10.mustRefine
#print axioms KanshoK10.obstacle
#print axioms KanshoK10.induced
#print axioms KanshoK10.newlyRequired
#print axioms KanshoK10.oneSeat
#print axioms KanshoK10.escapesStock
#print axioms KanshoK10.finiteDecoderImpossible
#print axioms KanshoK10.recurrentBit
#print axioms KanshoK10.validate
#print axioms KanshoK10.reopen
#print axioms KanshoK10.restart
#print axioms KanshoK10.silence
#print axioms KanshoK10.routeConflict
#print axioms KanshoK10.checkHi
#print axioms KanshoK10.checkLo
#print axioms KanshoK10.generatedOptimum
#print axioms KanshoK10.budget
