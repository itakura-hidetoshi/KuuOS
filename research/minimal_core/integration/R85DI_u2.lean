import DIMargin
import Mathlib.Topology.UniformSpace.HeineCantor
open DHScale R85DH R85DD R85DG R85DA
namespace R85DI
noncomputable section
set_option maxHeartbeats 3000000
abbrev Box := ℝ × ℝ × ℝ
def box := Set.Icc ((1/24,1/24,1/24) : Box) (1,1,1)
def normAt (x : State) : Box :=
  (((mass x:ℝ)⁻¹)*x.a,((mass x:ℝ)⁻¹)*x.b,((mass x:ℝ)⁻¹)*x.c)
theorem inBox (x : State) (g : good x) : normAt x ∈ box := by
  have h : ∀ a : ℕ, a ≤ mass x → mass x ≤ 24*a →
      1/24 ≤ ((mass x:ℝ)⁻¹)*a ∧ ((mass x:ℝ)⁻¹)*a ≤ 1 := by
    intro a u v
    have p : 0 < (mass x:ℝ) := by exact_mod_cast g.1
    have l : (mass x:ℝ) ≤ 24*a := by exact_mod_cast v
    have r : (a:ℝ) ≤ mass x := by exact_mod_cast u
    rw [inv_mul_eq_div,le_div_iff₀ p,div_le_iff₀ p]
    constructor <;> linarith
  have a := h x.a (by unfold mass; omega) g.2.1
  have b := h x.b (by unfold mass; omega) g.2.2.1
  have c := h x.c (by unfold mass; omega) g.2.2.2.1
  exact ⟨⟨a.1,b.1,c.1⟩,⟨a.2,b.2,c.2⟩⟩

theorem uniformScore : UniformContinuousOn score box := by
  have comp : IsCompact box := isCompact_Icc
  apply comp.uniformContinuousOn_of_continuous
  intro u h
  have a : 0 < u.1 := lt_of_lt_of_le (by norm_num : (0:ℝ)<1/24) h.1.1
  have b : 0 < u.2.1 := lt_of_lt_of_le (by norm_num : (0:ℝ)<1/24) h.1.2.1
  have c : 0 < u.2.2 := lt_of_lt_of_le (by norm_num : (0:ℝ)<1/24) h.1.2.2
  apply ContinuousAt.continuousWithinAt
  unfold score test
  dsimp only
  fun_prop (disch := positivity)

theorem normalizeBound (n a b A B s t : ℕ) (pa : 0 < A) (pb : 0 < B)
    (hs : 0 < s) (ht : 0 < t) (h : n*s*a ≤ (n+1)*t*b)
    (k : n*t*B ≤ (n+1)*s*A) :
    (n:ℝ)^2*((A:ℝ)⁻¹*a) ≤ ((n:ℝ)+1)^2*((B:ℝ)⁻¹*b) := by
  have z : (n^2*a*B)*(s*t) ≤ ((n+1)^2*b*A)*(s*t) := by
    convert Nat.mul_le_mul h k using 1 <;> ring
  have v := Nat.le_of_mul_le_mul_right z (Nat.mul_pos hs ht)
  rw [inv_mul_eq_div,inv_mul_eq_div,← mul_div_assoc,← mul_div_assoc,
    div_le_div_iff₀ (by positivity) (by positivity)]
  exact_mod_cast v

theorem scaleDist (n : ℕ) (d x y : ℝ) (hn : 0 < n) (big : 3 < (n:ℝ)*d)
    (a : x ≤ 1) (b : y ≤ 1) (p : (n:ℝ)^2*x ≤ ((n:ℝ)+1)^2*y)
    (q : (n:ℝ)^2*y ≤ ((n:ℝ)+1)^2*x) : dist x y < d := by
  have h : (1:ℝ) ≤ n := by exact_mod_cast hn
  have m := mul_lt_mul_of_pos_left big (by positivity : 0 < (n:ℝ))
  have r := mul_le_mul_of_nonneg_left a (by positivity : 0 ≤ 2*(n:ℝ)+1)
  have s := mul_le_mul_of_nonneg_left b (by positivity : 0 ≤ 2*(n:ℝ)+1)
  rw [Real.dist_eq,abs_lt]
  constructor <;> apply lt_of_mul_lt_mul_left _ (sq_nonneg (n:ℝ)) <;> linarith

theorem normClose (x y : State) (gx : good x) (gy : good y) (n : ℕ) (hn : 0 < n)
    (d : ℝ) (big : 3 < (n:ℝ)*d) (h : close n x y) :
    dist (normAt x) (normAt y) < d := by
  obtain ⟨_,s,t,ps,pt,⟨a,b,c⟩,⟨e,f,g⟩⟩ := h
  have u : n*s*mass x ≤ (n+1)*t*mass y := by
    unfold mass
    simp only [Nat.mul_add]
    omega
  have v : n*t*mass y ≤ (n+1)*s*mass x := by
    unfold mass
    simp only [Nat.mul_add]
    omega
  have l := (inBox x gx).2
  have r := (inBox y gy).2
  rw [Prod.dist_eq,max_lt_iff,Prod.dist_eq,max_lt_iff]
  exact ⟨scaleDist n d _ _ hn big l.1 r.1 (normalizeBound _ _ _ _ _ _ _ gx.1 gy.1 ps pt a v)
    (normalizeBound _ _ _ _ _ _ _ gy.1 gx.1 pt ps e u),
    scaleDist n d _ _ hn big l.2.1 r.2.1 (normalizeBound _ _ _ _ _ _ _ gx.1 gy.1 ps pt b v)
    (normalizeBound _ _ _ _ _ _ _ gy.1 gx.1 pt ps f u),
    scaleDist n d _ _ hn big l.2.2 r.2.2 (normalizeBound _ _ _ _ _ _ _ gx.1 gy.1 ps pt c v)
    (normalizeBound _ _ _ _ _ _ _ gy.1 gx.1 pt ps g u)⟩

theorem gateNorm (x : State) (p : good x) (k : x.k = 0) :
    gate x = decide (0 < score (normAt x)) ∧ score (normAt x) ≠ 0 := by
  have h : 0 < (mass x:ℝ)⁻¹ := inv_pos.mpr (by exact_mod_cast p.1)
  unfold score normAt
  dsimp only
  rw [homogeneous _ _ _ _ h]
  constructor
  · simp [gate,k,mul_pos_iff_of_pos_left h]
  · exact mul_ne_zero h.ne' (strictGate _ _ _ (by unfold good mass at p;omega)
      (by unfold good mass at p;omega) (by unfold good mass at p;omega))

theorem twoSided (liveRoot' : live (step gate) gate root []) (ε : ℝ) (e : 0 < ε) :
    ∃ x y, Here (step gate) root x ∧ Here (step gate) root y ∧ x.k = 0 ∧ y.k = 0 ∧
      -ε < score (normAt x) ∧ score (normAt x) < 0 ∧
      0 < score (normAt y) ∧ score (normAt y) < ε := by
  obtain ⟨d,hd,h⟩ := Metric.uniformContinuousOn_iff.mp uniformScore ε e
  obtain ⟨n,big⟩ := exists_nat_gt (3/d)
  have hn : 0 < n := by exact_mod_cast (lt_trans (by positivity : (0:ℝ)<3/d) big)
  have force : ∀ x : State, x.k = 3 → gate x = true := by intro x k; simp [gate,k]
  obtain ⟨x,y,p,q,c,a,b,u⟩ := nearGate gate force (by intro x k; simp [gate,k]) liveRoot' n
  have l := goodReach gate force x p
  have r := goodReach gate force y q
  have z := h _ (inBox x l) _ (inBox y r) (normClose x y l r n hn d ((div_lt_iff₀ hd).mp big) c)
  rw [Real.dist_eq,abs_lt] at z
  obtain ⟨sx,nx⟩ := gateNorm x l a
  obtain ⟨sy,ny⟩ := gateNorm y r b
  rw [sx,sy] at u
  by_cases hx : 0 < score (normAt x)
  · have hy : ¬ 0 < score (normAt y) := by intro k; simp [hx,k] at u
    have yt := lt_of_le_of_ne (le_of_not_gt hy) ny
    exact ⟨y,x,q,p,b,a,by linarith,yt,hx,by linarith⟩
  · have hy : 0 < score (normAt y) := by by_contra k; simp [hx,k] at u
    have xt := lt_of_le_of_ne (le_of_not_gt hx) nx
    exact ⟨x,y,p,q,a,b,by linarith,xt,hy,by linarith⟩
end
end R85DI

#print axioms R85DI.inBox
#print axioms R85DI.uniformScore
#print axioms R85DI.normalizeBound
#print axioms R85DI.scaleDist
#print axioms R85DI.normClose
#print axioms R85DI.gateNorm
#print axioms R85DI.twoSided
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.inBox, ``R85DI.uniformScore, ``R85DI.normalizeBound, ``R85DI.scaleDist, ``R85DI.normClose, ``R85DI.gateNorm, ``R85DI.twoSided]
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
    IO.FS.writeFile "../da-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"