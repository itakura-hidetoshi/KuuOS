import R85BX
namespace R85BY
abbrev V := Nat → Nat
def scale (n : Nat) (x : V) : V := fun i => n * x i
def ray : Setoid V where
  r x y := ∃ a b : Nat, 0 < a ∧ 0 < b ∧ scale a x = scale b y
  iseqv := by
    constructor
    · intro x
      exact ⟨1,1,by decide,by decide,rfl⟩
    · rintro x y ⟨a,b,h,k,e⟩
      exact ⟨b,a,k,h,e.symm⟩
    · rintro x y z ⟨a,b,h,k,e⟩ ⟨c,d,i,j,f⟩
      refine ⟨c*a,b*d,Nat.mul_pos i h,Nat.mul_pos k j,?_⟩
      funext t
      have u : a*x t = b*y t := congrFun e t
      have v : c*y t = d*z t := congrFun f t
      change c*a*x t = b*d*z t
      rw [Nat.mul_assoc, u, Nat.mul_left_comm c b, v, Nat.mul_assoc]

def evolve (l x : V) : V := fun i =>
  28 * (l i * x i) + (l 0 * x 0 + l 1 * x 1 + l 2 * x 2 + l 3 * x 3)

theorem linear (n : Nat) (l x : V) : evolve l (scale n x) = scale n (evolve l x) := by
  funext i
  simp only [evolve, scale, Nat.mul_add]
  congr 1
  · ac_rfl
  · ac_rfl

theorem descend :
    ∃ U : V → Quotient ray → Quotient ray, ∀ l x,
      U l (Quotient.mk ray x) = Quotient.mk ray (evolve l x) := by
  apply (R85BF.descentIff evolve ray).mpr
  rintro l x y ⟨a,b,h,k,e⟩
  exact ⟨a,b,h,k,by rw [← linear, ← linear, e]⟩

def mass (x : V) := x 0 + x 1 + x 2 + x 3
def dot (l x : V) := l 0 * x 0 + l 1 * x 1 + l 2 * x 2 + l 3 * x 3

theorem ratio (l x y : V) (h : ray.r x y) :
    dot l x * mass y = dot l y * mass x := by
  obtain ⟨a,b,ha,hb,e⟩ := h
  have m : a * mass x = b * mass y := by
    simpa only [mass, scale, Nat.mul_add] using congrArg mass e
  have d : a * dot l x = b * dot l y := by
    have s (n : Nat) (z : V) : dot l (scale n z) = n * dot l z := by
      simp only [dot, scale, Nat.mul_add]
      ac_rfl
    rw [← s, e, s]
  apply Nat.eq_of_mul_eq_mul_left ha
  rw [← Nat.mul_assoc, d, Nat.mul_assoc, Nat.mul_left_comm b, ← m, Nat.mul_left_comm]

theorem threshold (x y : V) (i : Nat) (h : ray.r x y) :
    mass x ≤ 2*x i ↔ mass y ≤ 2*y i := by
  obtain ⟨a,b,ha,hb,e⟩ := h
  have m : a * mass x = b * mass y := by
    simpa only [mass, scale, Nat.mul_add] using congrArg mass e
  have d : a*x i = b*y i := congrFun e i
  have f : a*(2*x i) = b*(2*y i) := by
    rw [Nat.mul_left_comm, d, Nat.mul_left_comm]
  constructor
  · intro q
    refine Nat.le_of_mul_le_mul_left ?_ hb
    rw [← m, ← f]
    exact Nat.mul_le_mul_left a q
  · intro q
    refine Nat.le_of_mul_le_mul_left ?_ ha
    rw [m, f]
    exact Nat.mul_le_mul_left b q

abbrev Pair := Nat × Nat
def step (z : Pair) : Pair := (463*z.1+z.2, 480*z.1+32*z.2)
def orbit : Nat → Pair
  | 0 => (497,1568)
  | n+1 => step (orbit n)
def lt (x y : Pair) := x.1*y.2 < y.1*x.2

theorem increasing (x y : Pair) (h : lt x y) : lt (step x) (step y) := by
  have expand (a b c d : Nat) :
      (463*a+b)*(480*c+32*d) =
      222240*(a*c)+14816*(a*d)+480*(b*c)+32*(b*d) := by
    rw [Nat.add_mul, Nat.mul_add, Nat.mul_add, ← Nat.add_assoc]
    have t (i j u v : Nat) : i*u*(j*v) = (i*j)*(u*v) := by ac_rfl
    rw [t 463 480 a c, t 463 32 a d, Nat.mul_left_comm b 480, Nat.mul_left_comm b 32]
  unfold lt at *
  simp only [step, expand]
  rw [Nat.mul_comm y.1 x.1, Nat.mul_comm y.2 x.2, Nat.mul_comm x.2 y.1, Nat.mul_comm y.2 x.1]
  omega

theorem above (n : Nat) : lt (orbit 0) (orbit (n+1)) := by
  induction n with
  | zero => unfold lt; decide
  | succ n ih =>
    simp only [lt, orbit, step] at ih ⊢
    omega

theorem strict (i j : Nat) (h : i < j) : lt (orbit i) (orbit j) := by
  induction i generalizing j with
  | zero =>
    cases j with
    | zero => omega
    | succ n => exact above n
  | succ i ih =>
    cases j with
    | zero => omega
    | succ j => exact increasing _ _ (ih j (by omega))

def obs (x : Pair) : Pair := (15*x.1+x.2,144*x.2)
theorem distinguish (i j : Nat) (h : i < j) : lt (obs (orbit i)) (obs (orbit j)) := by
  have k := strict i j h
  have expand (a b d : Nat) : (15*a+b)*(144*d) = 2160*(a*d)+144*(b*d) := by
    rw [Nat.add_mul, Nat.mul_left_comm b 144]
    have e : 15*a*(144*d) = (15*144)*(a*d) := by ac_rfl
    rw [e]
  unfold lt at *
  simp only [obs, expand]
  rw [Nat.mul_comm (orbit j).2 (orbit i).2]
  omega

theorem noFinite {M : Type} (s : List M) (code : Nat → M)
    (cover : ∀ i, code i ∈ s)
    (exactRead : ∀ i j, code i = code j →
      (obs (orbit i)).1 * (obs (orbit j)).2 = (obs (orbit j)).1 * (obs (orbit i)).2) :
    False := by
  have aux (n : Nat) (xs : List M) (len : xs.length = n)
      (start : Nat) (ok : ∀ i, start ≤ i → code i ∈ xs) : False := by
    induction n generalizing xs start with
    | zero =>
      have e := ok start (Nat.le_refl _)
      cases xs with
      | nil => simp at e
      | cons a rest => simp at len
    | succ n ih =>
      obtain ⟨ys, size, keep⟩ := R85BU.spend _ xs (ok start (Nat.le_refl _))
      refine ih ys (by omega) (start+1) ?_
      intro i hi
      apply keep _ (ok i (by omega))
      intro eq
      exact (Nat.ne_of_lt (distinguish start i hi)) (exactRead start i eq.symm)
  exact aux s.length s rfl 0 (fun i _ => cover i)
#print axioms linear
#print axioms descend
#print axioms ratio
#print axioms threshold
#print axioms increasing
#print axioms above
#print axioms strict
#print axioms distinguish
#print axioms noFinite
end R85BY
