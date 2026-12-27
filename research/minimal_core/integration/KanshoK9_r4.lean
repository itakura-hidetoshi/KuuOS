import KanshoK8
open KanshoK8
namespace KanshoK9
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 12000000

section Rules
variable {X Y : Type} (v : X → Y) (e : X → X → Prop)
def compress (n : Nat) (w : List Y) :=
  ∃ f : Y → Prop, ∀ x, enabled e x → (f (v x) ↔ future v e n x w)
def sameAnswers (n : Nat) (x y : X) :=
  ∀ w, ¬ compress v e n w → (future v e n x w ↔ future v e n y w)

theorem triggered (n : Nat) (w : List Y) :
    ¬ compress v e n w ↔ motive v e n w := by
  constructor
  · intro fail
    by_contra no
    apply fail
    refine ⟨fun a => ∃ x, enabled e x ∧ v x = a ∧ future v e n x w,?_⟩
    intro y hy
    constructor
    · rintro ⟨x,hx,eq,h⟩
      by_contra off
      exact no ⟨x,y,hx,hy,eq,h,off⟩
    · exact fun h => ⟨y,hy,rfl,h⟩
  · rintro ⟨x,y,hx,hy,eq,h,off⟩ ⟨f,hf⟩
    have a := (hf x hx).mpr h
    rw [eq] at a
    exact off ((hf y hy).mp a)

theorem faithful (n : Nat) (x y : X) (a : enabled e x) (b : enabled e y) (eq : v x = v y) :
    sameAnswers v e n x y ↔ ∀ w, future v e n x w ↔ future v e n y w := by
  constructor
  · intro h
    exact (enough v e n x y a b eq).mp (fun g => h _ ((triggered v e n _).mpr g.property))
  · exact fun h w _ => h w

theorem leastRefinement (n : Nat) {Z : Type} (z : X → Z)
    (adequate : ∀ x y, enabled e x → enabled e y → z x = z y →
      v x = v y ∧ ∀ w, future v e n x w ↔ future v e n y w)
    (x y : X) (hx : enabled e x) (hy : enabled e y) (h : z x = z y) :
    v x = v y ∧ sameAnswers v e n x y := by
  obtain ⟨a,b⟩ := adequate x y hx hy h
  exact ⟨a,(faithful v e n x y hx hy a).mpr b⟩

theorem obstruction (n : Nat) (w : List Y) (h : ¬ compress v e n w)
    {Z : Type} (post : Y → Z) :
    ¬ ∃ d : Z → Prop, ∀ x, d (post (v x)) = future v e n x w :=
  noPost v e n ⟨w,(triggered v e n w).mp h⟩ post

def cohort (n : Nat) (i : X × X) := awake v e n i.1 i.2

theorem generation (n : Nat) (i : X × X) (h : cohort v e n i) :
    (∃ w, ¬ compress v e (n+1) w) ∧ ∀ m, n < m → ¬ cohort v e m i := by
  obtain ⟨g⟩ := emits v e n i.1 i.2 h
  exact ⟨⟨g.val,(triggered v e _ _).mpr g.property⟩,fun m t => retire v e n m _ _ h t⟩

theorem localLimit (xs : List (X × X)) :
    ∃ N, ∀ n, N ≤ n → ∀ i ∈ xs, ¬ cohort v e n i := by
  induction xs with
  | nil => exact ⟨0,by intro n _ i h; cases h⟩
  | cons i xs ih =>
    obtain ⟨N,k⟩ := ih
    have one : ∃ M, ∀ n, M ≤ n → ¬ cohort v e n i := by
      by_cases h : ∃ j, cohort v e j i
      · obtain ⟨j,hj⟩ := h
        exact ⟨j+1,(generation v e j i hj).2⟩
      · exact ⟨0,fun n _ hn => h ⟨n,hn⟩⟩
    obtain ⟨M,u⟩ := one
    refine ⟨N+M,?_⟩
    intro n hn j hj
    rcases List.mem_cons.mp hj with rfl|hj
    · exact u n (by omega)
    · exact k n (by omega) j hj

theorem openDevelopment (xs : List (Nat × Nat)) :
    ∃ N, ∀ n, N ≤ n → (∀ i ∈ xs, ¬ cohort blank down n i) ∧
      cohort blank down n (n+1,n) ∧ (n+1,n) ∉ xs ∧
      (∃ w, ¬ compress blank down (n+1) w) := by
  obtain ⟨N,k⟩ := localLimit blank down xs
  refine ⟨N,?_⟩
  intro n hn
  have h : cohort blank down n (n+1,n) := newEveryDepth n
  exact ⟨k n hn,h,fun b => k n hn _ b h,(generation blank down n _ h).1⟩
end Rules

section Search
variable {X : Type} (r : X) (edge : X → X → Prop)
  (seen : Nat → X → Prop) (confirmed : Nat → X → Prop)
def done (n : Nat) := seen n r ∧ ∀ x, seen n x → confirmed n x

theorem stopSound (sound : ∀ n x, seen n x → Reached edge r x)
    (complete : ∀ n x, confirmed n x → ∀ y, edge x y → seen n y)
    (n : Nat) (h : done r seen confirmed n) :
    ∀ x, Reached edge r x ↔ seen n x := by
  have k := (closedIff edge r _ (sound n)).mpr ⟨h.1,fun x y a => complete n x (h.2 x a) y⟩
  exact fun x => ⟨k x,sound n x⟩

theorem discover (start : seen 0 r)
    (fair : ∀ n x, seen n x → ∀ y, edge x y → ∃ m, seen m y)
    (x : X) (h : Reached edge r x) : ∃ n, seen n x := by
  induction h with
  | here => exact ⟨0,start⟩
  | more _ e ih =>
    obtain ⟨n,k⟩ := ih
    exact fair n _ k _ e

theorem uniform (xs : List X) (inc : ∀ n m, n ≤ m → ∀ x, confirmed n x → confirmed m x)
    (each : ∀ x ∈ xs, ∃ n, confirmed n x) :
    ∃ n, ∀ x ∈ xs, confirmed n x := by
  induction xs with
  | nil => exact ⟨0,by intro x h; cases h⟩
  | cons a xs ih =>
    obtain ⟨n,k⟩ := each a (List.mem_cons_self ..)
    obtain ⟨m,u⟩ := ih (fun x h => each x (List.mem_cons_of_mem _ h))
    refine ⟨n+m,?_⟩
    intro x hx
    rcases List.mem_cons.mp hx with rfl|h
    · exact inc n _ (by omega) _ k
    · exact inc m _ (by omega) _ (u x h)

theorem finiteStop (start : ∀ n, seen n r)
    (sound : ∀ n x, seen n x → Reached edge r x)
    (inc : ∀ n m, n ≤ m → ∀ x, confirmed n x → confirmed m x)
    (fair : ∀ n x, seen n x → ∀ y, edge x y → ∃ m, seen m y)
    (finish : ∀ n x, seen n x → ∃ m, confirmed m x)
    (finite : ∃ xs : List X, ∀ x, x ∈ xs ↔ Reached edge r x) :
    ∃ n, done r seen confirmed n := by
  obtain ⟨xs,h⟩ := finite
  have each : ∀ x ∈ xs, ∃ n, confirmed n x := by
    intro x hx
    obtain ⟨n,a⟩ := discover r edge seen (start 0) fair x ((h x).mp hx)
    exact finish n x a
  obtain ⟨n,k⟩ := uniform confirmed xs inc each
  exact ⟨n,start n,fun x a => k x ((h x).mpr (sound n x a))⟩

def chain (x y : Nat) := y = x+1
theorem infiniteReach (n : Nat) : Reached chain 0 n := by
  induction n with
  | zero => exact .here
  | succ n h => exact .more h rfl
theorem escapes (xs : List Nat) : ∃ n, Reached chain 0 n ∧ n ∉ xs := by
  have b : ∃ k, ∀ i ∈ xs, i < k := by
    induction xs with
    | nil => exact ⟨0,by intro i h; cases h⟩
    | cons a xs ih =>
      obtain ⟨k,h⟩ := ih
      refine ⟨a+k+1,?_⟩
      intro i hi
      rcases List.mem_cons.mp hi with rfl|t
      · omega
      · have := h i t
        omega
  obtain ⟨k,h⟩ := b
  exact ⟨k,infiniteReach k,fun t => Nat.lt_irrefl k (h k t)⟩
end Search

section Infinite
variable {S R P : Type} (cap : Nat) (size : S → Nat) (offer : S → R → Prop)
  (legal : S → R → P → Prop) (move : S → R → P → S → Prop)
  (cost : S → R → P → S → Bill)
local notation "W" => wins cap size offer legal move cost
local notation "F" => obeys cap size offer legal move cost
variable (scale gain : Nat) (bias : S → Nat) (act : S → R → P)
def upper := ∀ s, size s ≤ cap → ∀ r, offer s r →
  legal s r (act s r) ∧ (∃ t, move s r (act s r) t) ∧
  ∀ t, move s r (act s r) t → size t ≤ cap ∧
    scale * price (cost s r (act s r) t) + bias t ≤ gain + bias s
def lower := ∀ s, size s ≤ cap → ∃ r, offer s r ∧
  ∀ p, legal s r p → (∃ t, move s r p t) → ∃ t, move s r p t ∧
    gain + bias s ≤ scale * price (cost s r p t) + bias t

theorem allPrefixes (positive : 0 < scale) (h : upper cap size offer legal move cost scale gain bias act)
    (n : Nat) (s : S) (hs : size s ≤ cap) :
    ∃ b, F (fun _ x r => some (act x r)) n s b ∧ scale*b ≤ n*gain + bias s := by
  have aux : ∀ (m : Nat) x, size x ≤ cap → ∀ d, m*gain + bias x < scale*(d+1) →
      F (fun _ y r => some (act y r)) m x d := by
    intro m
    induction m with
    | zero => exact fun _ k _ _ => k
    | succ m ih =>
      intro x k d hd
      refine ⟨k,?_⟩
      intro r o
      obtain ⟨a,b,c⟩ := h x k r o
      refine ⟨_,rfl,a,b,?_⟩
      intro y u
      obtain ⟨i,j⟩ := c y u
      let fee := price (cost x r (act x r) y)
      rw [Nat.succ_mul,Nat.mul_add,Nat.mul_one] at hd
      have le : fee ≤ d := by
        by_contra bad
        have z := Nat.mul_le_mul_left scale (show d+1 ≤ fee by omega)
        unfold fee at z
        rw [Nat.mul_add,Nat.mul_one] at z
        omega
      refine ⟨d-fee,by omega,ih y i _ ?_⟩
      rw [Nat.mul_add,Nat.mul_one,Nat.mul_sub]
      unfold fee
      omega
  have pos := positive
  let d := (n*gain + bias s) / scale
  have hi : n*gain + bias s < (d+1)*scale := (Nat.div_lt_iff_lt_mul pos).mp (Nat.lt_succ_self d)
  rw [Nat.mul_comm (d+1) scale] at hi
  exact ⟨d,aux n s hs d hi,by rw [Nat.mul_comm]; exact Nat.div_mul_le_self _ _⟩


theorem forceBound (h : lower cap size offer legal move cost scale gain bias)
    (B : Nat) (bounded : ∀ x, size x ≤ cap → bias x ≤ B)
    (n : Nat) (s : S) (b : Nat) (w : W n s b) :
    n*gain + bias s ≤ scale*b + B := by
  induction n generalizing s b with
  | zero =>
    have := bounded s w
    rw [Nat.zero_mul]
    omega
  | succ n ih =>
    obtain ⟨r,hr,k⟩ := h s w.1
    obtain ⟨p,a,c,u⟩ := w.2 r hr
    obtain ⟨t,e,j⟩ := k p a c
    obtain ⟨d,q,v⟩ := u t e
    have z := ih t d v
    have y := Nat.mul_le_mul_left scale q
    rw [Nat.mul_add] at y
    rw [Nat.succ_mul]
    omega

def rate (s : S) (g : Nat) := ∃ C, ∀ n, ∃ b, W n s b ∧ scale*b ≤ n*g + C
theorem optimalRate (positive : 0 < scale)
    (hi : upper cap size offer legal move cost scale gain bias act)
    (lo : lower cap size offer legal move cost scale gain bias)
    (B : Nat) (bounded : ∀ x, size x ≤ cap → bias x ≤ B)
    (s : S) (hs : size s ≤ cap) :
    rate cap size offer legal move cost scale s gain ∧
    ∀ g, rate cap size offer legal move cost scale s g → gain ≤ g := by
  constructor
  · refine ⟨bias s,?_⟩
    intro n
    obtain ⟨b,f,k⟩ := allPrefixes cap size offer legal move cost scale gain bias act positive hi n s hs
    exact ⟨b,soundPolicy _ _ _ _ _ _ _ _ _ _ f,k⟩
  · rintro g ⟨C,h⟩
    by_contra bad
    let n := C+B+1
    obtain ⟨b,w,u⟩ := h n
    have z := forceBound cap size offer legal move cost scale gain bias lo B bounded n s b w
    have y := Nat.mul_le_mul_left n (show g+1 ≤ gain by omega)
    rw [Nat.mul_add,Nat.mul_one] at y
    omega
end Infinite

section Fidelity
open Kuu.F112.Physical KanshoK3
variable (env : Env) (p : Polygon) (l : List Step) (u : List Bool)
abbrev Plans (v : List Bool) := {w : List Bool // w.length = v.length}

theorem sideIff (h : l ∈ k8Branches env p u) {Z : Type} (code : Plans u → Z) :
    (∃ read : List Step → Z → Plans u, ∀ w : Plans u,
      l ∈ k8Branches env p w.val → read l (code w) = w) ↔ Function.Injective code := by
  constructor
  · rintro ⟨read,ok⟩ a b e
    have k (w : Plans u) := ok w (sameSupport env u w.val w.property.symm l h)
    exact (k a).symm.trans ((congrArg (read l) e).trans (k b))
  · intro inj
    classical
    let dec : Z → Plans u := fun z =>
      if a : ∃ w, code w = z then Classical.choose a else ⟨u,rfl⟩
    refine ⟨fun _ => dec,?_⟩
    intro w _
    have a : ∃ t, code t = code w := ⟨w,rfl⟩
    change dec (code w) = w
    unfold dec
    rw [dif_pos a]
    exact inj (Classical.choose_spec a)
end Fidelity

section Expand
variable {X : Type} (root : X) (out : X → List X)
def wave : Nat → List X
  | 0 => [root]
  | n+1 => wave n ++ (wave n).flatMap out

def arrived (n : Nat) (x : X) := x ∈ wave root out n
def exhausted (n : Nat) (x : X) := ∀ y ∈ out x, arrived root out n y
theorem stays (n m : Nat) (le : n ≤ m) (x : X) (h : arrived root out n x) :
    arrived root out m x := by
  induction le with
  | refl => exact h
  | step _ ih => exact List.mem_append.mpr (Or.inl ih)

theorem authentic (n : Nat) (x : X) (h : arrived root out n x) :
    Reached (fun a b => b ∈ out a) root x := by
  induction n generalizing x with
  | zero =>
    have q : x = root := List.mem_singleton.mp h
    rw [q]
    exact .here
  | succ n ih =>
    rcases List.mem_append.mp h with a|b
    · exact ih _ a
    · obtain ⟨z,hz,e⟩ := List.mem_flatMap.mp b
      exact .more (ih z hz) e

theorem nextWave (n : Nat) (x : X) (a : arrived root out n x) :
    exhausted root out (n+1) x := by
  intro y e
  exact List.mem_append.mpr (Or.inr (List.mem_flatMap.mpr ⟨x,a,e⟩))

theorem coverage (n : Nat) :
    done root (arrived root out) (exhausted root out) n ↔
    ∀ x, Reached (fun a b => b ∈ out a) root x → arrived root out n x :=
  Iff.trans ⟨fun h => ⟨h.1,fun a b k e => h.2 a k b e⟩,
             fun h => ⟨h.1,fun a k b e => h.2 a b k e⟩⟩
    (closedIff (fun a b => b ∈ out a) root _ (authentic root out n)).symm

theorem findAny (x : X) (h : Reached (fun a b => b ∈ out a) root x) :
    ∃ n, arrived root out n x :=
  discover root (fun a b => b ∈ out a) (arrived root out) (List.mem_singleton.mpr rfl)
    (fun n a k b e => ⟨n+1,nextWave root out n a k b e⟩) x h

theorem termination :
    (∃ n, done root (arrived root out) (exhausted root out) n) ↔
    ∃ xs : List X, ∀ x, x ∈ xs ↔ Reached (fun a b => b ∈ out a) root x := by
  constructor
  · rintro ⟨n,h⟩
    exact ⟨wave root out n,fun x => ⟨authentic root out n x,(coverage root out n).mp h x⟩⟩
  · intro finite
    exact finiteStop root (fun a b => b ∈ out a) (arrived root out) (exhausted root out)
      (fun n => stays root out 0 n (Nat.zero_le n) _ (List.mem_singleton.mpr rfl))
      (authentic root out)
      (fun n m le _ h y e => stays root out n m le y (h y e))
      (fun n a k b e => ⟨n+1,nextWave root out n a k b e⟩)
      (fun n a k => ⟨n+1,nextWave root out n a k⟩) finite
end Expand
end
end KanshoK9

#print axioms KanshoK9.triggered
#print axioms KanshoK9.faithful
#print axioms KanshoK9.leastRefinement
#print axioms KanshoK9.obstruction
#print axioms KanshoK9.generation
#print axioms KanshoK9.localLimit
#print axioms KanshoK9.openDevelopment
#print axioms KanshoK9.stopSound
#print axioms KanshoK9.discover
#print axioms KanshoK9.uniform
#print axioms KanshoK9.finiteStop
#print axioms KanshoK9.infiniteReach
#print axioms KanshoK9.escapes
#print axioms KanshoK9.allPrefixes
#print axioms KanshoK9.forceBound
#print axioms KanshoK9.optimalRate
#print axioms KanshoK9.sideIff
#print axioms KanshoK9.stays
#print axioms KanshoK9.authentic
#print axioms KanshoK9.nextWave
#print axioms KanshoK9.coverage
#print axioms KanshoK9.findAny
#print axioms KanshoK9.termination
