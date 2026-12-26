import R85CO
import R85CNSite
open R85CI R85CL R85CM R85CN
namespace R85CO
variable {X A Y I : Type} {R S T : X → A → Y}
variable (p : Stage R I) (q : Stage S I) (r : Stage T I)
variable (H : Sections p → Type) (K : Sections q → Type) (L : Sections r → Type)

abbrev Rep (v : Sections p) := Fill p (boundary p H) v
def transport (f : Sections p → Sections q) (a : ∀ x, H x → K (f x))
    (x : Sections p) (z : Rep p H x) : Rep q K (f x) :=
  representation q K (f x) (a x ((representation p H x).symm z))

theorem natural (f : Sections p → Sections q) (a : ∀ x, H x → K (f x))
    (x : Sections p) (z : H x) :
    transport p q H K f a x (representation p H x z) = representation q K (f x) (a x z) := by
  unfold transport
  rw [Equiv.symm_apply_apply]

theorem identity (x : Sections p) (z : Rep p H x) :
    transport p p H H id (fun _ v => v) x z = z :=
  (representation p H x).apply_symm_apply z

theorem horizontal (f : Sections p → Sections q) (g : Sections q → Sections r)
    (a : ∀ x, H x → K (f x)) (b : ∀ y, K y → L (g y)) (x : Sections p) (z : Rep p H x) :
    transport q r K L g b (f x) (transport p q H K f a x z) =
    transport p r H L (g ∘ f) (fun u v => b (f u) (a u v)) x z := by
  simp only [transport,Function.comp_apply,Equiv.symm_apply_apply]
  rfl

theorem descent (h : Link p q) (k : Link q r)
    (a : ∀ x, H x → K (ship p q h x)) (b : ∀ y, K y → L (ship q r k y))
    (x : Sections p) (z : Rep p H x) :
    HEq (transport q r K L (ship q r k) b _ (transport p q H K (ship p q h) a x z))
      (representation r L (ship p r (fun u v e => k u v (h u v e)) x)
        (Eq.mp (congrArg L (congrFun (dynamicComp p q r h k) x))
          (b _ (a x ((representation p H x).symm z))))) := by
  rw [horizontal]
  have aux (u v : Sections r) (e : u = v) (d : L u) :
      HEq (representation r L u d) (representation r L v (Eq.mp (congrArg L e) d)) := by
    cases e
    rfl
  exact aux _ _ (congrFun (dynamicComp p q r h k) x) _

theorem routeIff {f g : Sections p → Sections q} (u : Route p q f) (v : Route p q g)
    (a : ∀ x, H x → K (f x)) (b : ∀ x, H x → K (g x)) :
    liftH (H := Rep p H) (K := Rep q K) f (transport p q H K f a) =
      liftH (H := Rep p H) (K := Rep q K) g (transport p q H K g b) ↔
    liftH (H := H) (K := K) f a = liftH (H := H) (K := K) g b := by
  have e := independent p q u v
  subst g
  rw [historyIff (H := Rep p H) (K := Rep q K),historyIff (H := H) (K := K)]
  constructor
  · intro h x z
    have d := h x (representation p H x z)
    rw [natural,natural] at d
    exact (representation q K (f x)).injective d
  · intro h x z
    unfold transport
    rw [h x]

section Tests
variable (step : X → A → X) (out : X → Bool)

def Agree (n : Nat) (x y : X) :=
  ∀ w : List A, w.length ≤ n → R85CL.trace step out x w = R85CL.trace step out y w

theorem stabilizes (n : Nat)
    (closed : ∀ x y, Agree step out n x y → Agree step out (n+1) x y)
    (x y : X) (h : Agree step out n x y) : state step out x = state step out y := by
  apply (stateIff step out x y).mpr
  intro w
  induction w generalizing x y with
  | nil => exact h [] (Nat.zero_le _)
  | cons a w ih =>
    apply ih (step x a) (step y a)
    intro l le
    exact closed x y h (a::l) (Nat.succ_le_succ le)

private theorem listBound (l : List (List A)) :
    ∃ n : Nat, ∀ w ∈ l, w.length ≤ n := by
  induction l with
  | nil => exact ⟨0,by simp⟩
  | cons x xs ih =>
    obtain ⟨n,h⟩ := ih
    refine ⟨max x.length n,?_⟩
    intro w e
    rcases List.mem_cons.mp e with eq|d
    · subst w
      exact Nat.le_max_left _ _
    · exact Nat.le_trans (h w d) (Nat.le_max_right _ _)

theorem uniformDepth (fin : Finite (States step out)) :
    ∃ n, ∀ x y, Agree step out n x y → Agree step out (n+1) x y := by
  classical
  obtain ⟨J,f,w,inj⟩ := (finiteIff step out).mp fin
  letI : Finite J := f
  letI : Fintype J := Fintype.ofFinite _
  obtain ⟨n,b⟩ := listBound ((Finset.univ : Finset J).toList.map w)
  refine ⟨n,?_⟩
  intro x y e
  have same : state step out x = state step out y := by
    apply inj
    funext j
    exact e (w j) (b _ (List.mem_map.mpr ⟨j,by simp,rfl⟩))
  exact fun l _ => (stateIff step out x y).mp same l

theorem infiniteBySplits
    (split : ∀ n, ∃ x y, Agree step out n x y ∧ ¬ Agree step out (n+1) x y) :
    ¬ Finite (States step out) := by
  intro fin
  obtain ⟨n,h⟩ := uniformDepth step out fin
  obtain ⟨x,y,e,d⟩ := split n
  exact d (h x y e)

def profileAt (A : Type) : Nat → Type
  | 0 => Bool
  | n+1 => Bool × (A → profileAt A n)

def tree : (n : Nat) → X → profileAt A n
  | 0, x => out x
  | n+1, x => (out x,fun a => tree n (step x a))

theorem depthIff [Finite A] :
    Finite (States step out) ↔
    ∃ n, ∀ x y, Agree step out n x y → Agree step out (n+1) x y := by
  classical
  refine ⟨uniformDepth step out,?_⟩
  rintro ⟨n,c⟩
  letI : Fintype A := Fintype.ofFinite _
  have fin (m : Nat) : Finite (profileAt A m) := by
    induction m with
    | zero => change Finite Bool; infer_instance
    | succ m ih =>
      letI : Finite (profileAt A m) := ih
      letI : Fintype (profileAt A m) := Fintype.ofFinite _
      change Finite (Bool × (A → profileAt A m))
      infer_instance
  have key (m : Nat) (x y : X) (e : tree step out m x = tree step out m y) :
      Agree step out m x y := by
    induction m generalizing x y with
    | zero =>
      intro l h
      cases l with
      | nil => exact e
      | cons a l => exact False.elim (Nat.not_succ_le_zero _ h)
    | succ m ih =>
      rw [tree,tree] at e
      intro l h
      cases l with
      | nil => exact congrArg Prod.fst e
      | cons a l =>
        exact ih (step x a) (step y a) (congrFun (congrArg Prod.snd e) a) l (Nat.le_of_succ_le_succ h)
  apply (boundedIff step out).mpr
  obtain ⟨dec,h⟩ := (controllerIff step out (tree step out n) false).mpr
    (fun x y e => (stateIff step out x y).mp (stabilizes step out n c x y (key n x y e)))
  exact ⟨profileAt A n,fin n,tree step out n,dec,h⟩
end Tests
#print axioms natural
#print axioms identity
#print axioms horizontal
#print axioms descent
#print axioms routeIff
#print axioms stabilizes
#print axioms uniformDepth
#print axioms infiniteBySplits
#print axioms depthIff
end R85CO
