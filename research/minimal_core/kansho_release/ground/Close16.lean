import Boundary15
import DILocal
import Residue15

/-! The R85DI margin at every positive integral centre. No global modulus.
Copyright Hidetoshi Itakura. -/
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH DHScale
open Filter Topology
namespace Close16
set_option autoImplicit false
set_option maxHeartbeats 3000000

def num (x : State) := x.a + 2*x.b + 3*x.c
def den (x : State) := 4*mass x
def side (x : State) := x.a + x.c
noncomputable def pr (x : State) : ℝ := (num x : ℝ) / den x
noncomputable def mix (x : State) : ℝ := (side x : ℝ) / mass x
noncomputable def gate (x : State) : Bool :=
  if x.k = 0 then decide (3/5 ≤ Boundary15.score (pr x) (mix x)) else decide (x.k = 3)

def Linear (N : State → ℕ) :=
  ∀ u v x y, below u v x y → u*N x ≤ v*N y

theorem massLin : Linear mass := by
  intro u v x y h
  unfold mass
  simp only [Nat.mul_add]
  unfold below at h
  omega

theorem numLin : Linear num := by
  intro u v x y h
  unfold num
  simp only [Nat.mul_add,Nat.mul_left_comm u 2,Nat.mul_left_comm u 3,
    Nat.mul_left_comm v 2,Nat.mul_left_comm v 3]
  unfold below at h
  omega

theorem denLin : Linear den := by
  intro u v x y h
  unfold den
  rw [Nat.mul_left_comm u, Nat.mul_left_comm v]
  exact Nat.mul_le_mul_left 4 (massLin u v x y h)

theorem sideLin : Linear side := by
  intro u v x y h
  unfold side
  simp only [Nat.mul_add]
  unfold below at h
  omega

theorem swap (i : ℕ) (x y : State) (h : close i x y) : close i y x := by
  obtain ⟨k,s,t,p,q,a,b⟩ := h
  exact ⟨k.symm,t,s,q,p,b,a⟩

theorem positive (N : State → ℕ) (l : Linear N) (i : ℕ) (x y : State)
    (hi : 0 < i) (hx : 0 < N x) (h : close i x y) : 0 < N y := by
  obtain ⟨_,s,t,p,_,a,_⟩ := h
  have k := lt_of_lt_of_le (show 0 < i*s*N x by positivity) (l _ _ _ _ a)
  by_contra e
  rw [show N y = 0 by omega,mul_zero] at k
  omega

theorem cross (N D : State → ℕ) (l : Linear N) (r : Linear D)
    (i : ℕ) (x y : State) (h : close i x y) :
    i^2 * N x * D y ≤ (i+1)^2 * N y * D x := by
  obtain ⟨_,s,t,p,q,a,b⟩ := h
  apply Nat.le_of_mul_le_mul_left _ (show 0 < s*t by positivity)
  calc
    _ = (i*s*N x)*(i*t*D y) := by ring
    _ ≤ ((i+1)*t*N y)*((i+1)*s*D x) := Nat.mul_le_mul (l _ _ _ _ a) (r _ _ _ _ b)
    _ = _ := by ring

theorem direction (N D : State → ℕ) (l : Linear N) (r : Linear D)
    (bound : ∀ z, N z ≤ D z) (i : ℕ) (x y : State)
    (hi : 0 < i) (hx : 0 < D x) (h : close i x y) :
    (N x:ℝ)/D x - (N y:ℝ)/D y ≤ 3/(i:ℝ) := by
  have hy := positive D r i x y hi hx h
  have k : (i:ℝ)^2 * N x * D y ≤ ((i:ℝ)+1)^2 * N y * D x := by
    exact_mod_cast cross N D l r i x y h
  have p : (0:ℝ) < i := by exact_mod_cast hi
  have a : (0:ℝ) < D x := by exact_mod_cast hx
  have b : (0:ℝ) < D y := by exact_mod_cast hy
  have u : (i:ℝ)^2 * ((N x:ℝ)/D x) ≤ ((i:ℝ)+1)^2 * ((N y:ℝ)/D y) := by
    rw [← mul_div_assoc,← mul_div_assoc,div_le_div_iff₀ a b]
    exact k
  have v : (N y:ℝ)/D y ≤ 1 := (div_le_one b).mpr (by exact_mod_cast bound y)
  have j : (1:ℝ) ≤ i := by exact_mod_cast hi
  apply (le_div_iff₀ p).mpr
  apply le_of_mul_le_mul_left _ p
  linarith only [u,j,mul_le_mul_of_nonneg_left v (show 0 ≤ 2*(i:ℝ)+1 by positivity)]

theorem distance (N D : State → ℕ) (l : Linear N) (r : Linear D)
    (bound : ∀ z, N z ≤ D z) (i : ℕ) (x y : State)
    (hi : 0 < i) (hx : 0 < D x) (h : close i x y) :
    dist ((N y:ℝ)/D y) ((N x:ℝ)/D x) ≤ 3/(i:ℝ) := by
  rw [Real.dist_eq,abs_sub_le_iff]
  exact ⟨direction N D l r bound i y x hi (positive D r i x y hi hx h) (swap i x y h),
    direction N D l r bound i x y hi hx h⟩

theorem both (i : ℕ) (x y : State) (hi : 0 < i) (hx : 0 < mass x) (h : close i x y) :
    dist (pr y) (pr x) ≤ 3/(i:ℝ) ∧ dist (mix y) (mix x) ≤ 3/(i:ℝ) :=
  ⟨distance num den numLin denLin (by intro z; unfold num den mass; omega)
    i x y hi (by unfold den; omega) h,
   distance side mass sideLin massLin (by intro z; unfold side mass; omega)
    i x y hi hx h⟩

theorem limit (f : State → ℝ) (i : ℕ → ℕ) (x : State) (y : ℕ → State)
    (late : ∀ n, n+1 ≤ i n) (h : ∀ n, dist (f (y n)) (f x) ≤ 3/(i n:ℝ)) :
    Tendsto (fun n => f (y n)) atTop (𝓝 (f x)) := by
  apply Metric.tendsto_nhds.mpr
  intro ε e
  obtain ⟨m,p⟩ := exists_nat_gt (3/ε)
  filter_upwards [eventually_ge_atTop m] with n k
  have j : m < i n := by have := late n; omega
  have w : (m:ℝ) < i n := by exact_mod_cast j
  have pos : (0:ℝ) < i n := by
    have : 0 < i n := by omega
    exact_mod_cast this
  apply lt_of_le_of_lt (h n)
  exact (div_lt_iff₀ pos).mpr (by linarith [(div_lt_iff₀ e).mp (p.trans w)])

theorem localGate (x : State) (a : 0 < x.a) (c : 0 < x.c) : R85DI.margin gate x := by
  classical
  by_contra no
  have bad (n : ℕ) : ∃ i ≥ n+1, ∃ y, close i x y ∧ gate x ≠ gate y := by
    by_contra z
    exact no ⟨n+1,fun i k y h => Classical.byContradiction (fun d => z ⟨i,k,y,h,d⟩)⟩
  choose i late y h diff using bad
  have d (n : ℕ) := both (i n) x (y n) (by have := late n; omega)
    (by unfold mass; omega) (h n)
  have hp := limit pr i x y late (fun n => (d n).1)
  have hr := limit mix i x y late (fun n => (d n).2)
  have ep : pr x = ((x.a:ℝ)+2*x.b+3*x.c)/(4*(x.a+x.b+x.c)) := by
    simp [pr,num,den,mass]
  have er : mix x = ((x.a:ℝ)+x.c)/(x.a+x.b+x.c) := by simp [mix,side,mass]
  rw [ep] at hp
  rw [er] at hr
  obtain ⟨n,e⟩ := (Boundary15.stableAt x.a x.b x.c a c _ _ hp hr).exists
  apply diff n
  rw [← ep,← er] at e
  have k := (h n).1
  by_cases z : x.k = 0
  · simp only [gate,← k,z,if_true]
    exact decide_eq_decide.mpr e.symm
  simp [gate,← k,z]

theorem positiveOrbit (x : State) (a : 0 < x.a) (c : 0 < x.c) (w : Query) :
    0 < (w.foldl (step gate) x).a ∧ 0 < (w.foldl (step gate) x).c := by
  induction w generalizing x with
  | nil => exact ⟨a,c⟩
  | cons b w ih =>
    apply ih
    all_goals
      unfold step
      cases gate x <;> cases b <;> simp [update] <;> omega

theorem margins (x : State) (a : 0 < x.a) (c : 0 < x.c) :
    ∀ w : Query, R85DI.margin gate (w.foldl (step gate) x) :=
  fun w => localGate _ (positiveOrbit x a c w).1 (positiveOrbit x a c w).2

theorem window (x : State) (a : 0 < x.a) (c : 0 < x.c) (d : ℕ) :
    ∃ n : ℕ, ∀ i ≥ n, ∀ y, close i x y →
      ∀ w : Query, w.length ≤ d → obs (step gate) gate x w = obs (step gate) gate y w :=
  R85DI.localWindow gate d x (margins x a c)

def OneSide (x : State) := ∀ n : ℕ, ∃ i ≥ n, ∃ y, Here (step gate) root y ∧
  close i x y ∧ ∃ w : Query, obs (step gate) gate x w ≠ obs (step gate) gate y w

theorem toAccum (x : State) (a : 0 < x.a) (c : 0 < x.c) (s : OneSide x) :
    R85DI.accum gate x := by
  intro n
  obtain ⟨i,k,y,r,h,w,e⟩ := s n
  obtain ⟨m,p⟩ := R85DI.localWord gate w x (margins x a c)
  obtain ⟨j,l,z,t,b,_⟩ := s (i+m)
  have down (u v : State) (f : close j u v) : close i u v := by
    obtain ⟨e',s',t',q,r',f',g'⟩ := f
    have aux (A B : ℕ) (hk : j*A ≤ (j+1)*B) : i*A ≤ (i+1)*B := by
      by_cases hi : A ≤ B
      · exact Nat.mul_le_mul (by omega) hi
      have w : (j-i)*B ≤ (j-i)*A := Nat.mul_le_mul_left _ (by omega)
      have v : i ≤ j := by omega
      rw [Nat.sub_mul,Nat.sub_mul] at w
      have fB := Nat.mul_le_mul_right B v
      have fA := Nat.mul_le_mul_right A v
      rw [Nat.add_mul,one_mul] at hk ⊢
      omega
    refine ⟨e',s',t',q,r',?_,?_⟩
    · unfold below at f' ⊢
      simp only [Nat.mul_assoc] at f' ⊢
      exact ⟨aux _ _ f'.1,aux _ _ f'.2.1,aux _ _ f'.2.2⟩
    · unfold below at g' ⊢
      simp only [Nat.mul_assoc] at g' ⊢
      exact ⟨aux _ _ g'.1,aux _ _ g'.2.1,aux _ _ g'.2.2⟩
  exact ⟨i,k,y,z,r,t,h,down x z b,w,fun eq => e ((p j (by omega) z b).trans eq.symm)⟩

theorem oneSideIff (x : State) (a : 0 < x.a) (c : 0 < x.c) :
    OneSide x ↔ R85DI.accum gate x := by
  refine ⟨toAccum x a c,?_⟩
  intro s n
  obtain ⟨i,k,y,z,r,t,h,b,w,e⟩ := s n
  by_cases u : obs (step gate) gate x w = obs (step gate) gate y w
  · exact ⟨i,k,z,t,b,w,fun v => e (u.symm.trans v)⟩
  exact ⟨i,k,y,r,h,w,u⟩
end Close16
#print axioms Close16.massLin
#print axioms Close16.numLin
#print axioms Close16.denLin
#print axioms Close16.sideLin
#print axioms Close16.swap
#print axioms Close16.positive
#print axioms Close16.cross
#print axioms Close16.direction
#print axioms Close16.distance
#print axioms Close16.both
#print axioms Close16.limit
#print axioms Close16.localGate
#print axioms Close16.positiveOrbit
#print axioms Close16.margins
#print axioms Close16.window
#print axioms Close16.toAccum
#print axioms Close16.oneSideIff
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Close16.massLin, ``Close16.numLin, ``Close16.denLin, ``Close16.sideLin, ``Close16.swap, ``Close16.positive, ``Close16.cross, ``Close16.direction, ``Close16.distance, ``Close16.both, ``Close16.limit, ``Close16.localGate, ``Close16.positiveOrbit, ``Close16.margins, ``Close16.window, ``Close16.toAccum, ``Close16.oneSideIff]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"
