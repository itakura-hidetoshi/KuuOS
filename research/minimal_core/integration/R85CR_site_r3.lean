import R85CR
import R85CPSite
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
open R85CI R85CL R85CM R85CN R85CO R85CP
namespace R85CR
variable {X A Y I : Type} {R S : X → A → Y}
variable (p : Stage R I) (q : Stage S I) (H : Sections p → Type)

theorem fibre (h : Link p q) (x : Sections p) :
    IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x)) ↔
    ∀ y, ship p q h y = ship p q h x → IsEmpty (H y) := by
  constructor
  · intro e y eq
    refine ⟨fun a => e.false ?_⟩
    exact eq ▸ induced p q h H y a
  · intro all
    refine ⟨?_⟩
    rintro ⟨⟨y,a⟩,e⟩
    let z : Sigma H := ⟨y,a⟩
    have u := (naturalFace p q h (boundary p H) z).trans
      (congrArg (ship p q h) (boundaryLaw p H z))
    exact (all y (u.symm.trans e)).false a

theorem composeSquare (a b c d u v w : ∀ x, H x → H x)
    (left : ∀ x z, v x (a x z) = b x (u x z))
    (right : ∀ x z, w x (c x z) = d x (v x z)) :
    ∀ x z, transport p p H H id w x (transport p p H H id (fun i => c i ∘ a i) x z) =
      transport p p H H id (fun i => d i ∘ b i) x (transport p p H H id u x z) := by
  apply (R85CP.square p p H H H H id (fun i => c i ∘ a i) (fun i => d i ∘ b i) u w).mpr
  intro x z
  exact (right x (a x z)).trans (congrArg (d x) (left x z))

theorem tickets (n : Nat) (f : Fin n → Fin 65536) (e : Function.Injective f) :
    n ≤ 65536 := by simpa only [Fintype.card_fin] using Fintype.card_le_of_injective f e

def tri (n : Nat) := n*(n+1)/2

theorem nextRow (n : Nat) : tri (n+1) = tri n + n + 1 := by
  unfold tri
  rw [show (n+1)*(n+1+1) = n*(n+1)+2*(n+1) by ring]
  omega

theorem monoRow {a b : Nat} (h : a ≤ b) : tri a ≤ tri b := by
  exact Nat.div_le_div_right (Nat.mul_le_mul h (Nat.add_le_add_right h 1))

-- row = a+b, col = b. Third residual = N-row.
def Grid (N : Nat) := {s : Nat × Nat // s.2 ≤ s.1 ∧ s.1 ≤ N}

def rank (N : Nat) (s : Grid N) : Fin (tri (N+1)) :=
  ⟨tri s.val.1 + s.val.2,by
    have h := monoRow (Nat.add_le_add_right s.property.2 1)
    rw [nextRow s.val.1] at h
    have := s.property.1
    omega⟩

theorem findRow (N k : Nat) (h : k < tri (N+1)) :
    ∃ r, r ≤ N ∧ tri r ≤ k ∧ k ≤ tri r + r := by
  induction N with
  | zero => exact ⟨0,by unfold tri at *; omega⟩
  | succ n ih =>
    by_cases l : k < tri (n+1)
    · obtain ⟨r,a,b⟩ := ih l
      exact ⟨r,by omega,b⟩
    · rw [nextRow (n+1)] at h
      exact ⟨n+1,by omega⟩

theorem gridBij (N : Nat) : Function.Bijective (rank N) := by
  constructor
  · rintro ⟨⟨r,b⟩,hr⟩ ⟨⟨s,c⟩,hs⟩ eq
    have e : tri r + b = tri s + c := congrArg Fin.val eq
    change b ≤ r ∧ r ≤ N at hr
    change c ≤ s ∧ s ≤ N at hs
    have same : r = s := by
      rcases Nat.lt_trichotomy r s with l|l|l
      · have t := monoRow (show r+1 ≤ s from l)
        rw [nextRow] at t
        omega
      · exact l
      · have t := monoRow (show s+1 ≤ r from l)
        rw [nextRow] at t
        omega
    subst s
    have : b = c := by omega
    subst c
    rfl
  · intro k
    obtain ⟨r,a,b,c⟩ := findRow N k.val k.isLt
    refine ⟨⟨(r,k.val-tri r),by change k.val-tri r ≤ r ∧ r ≤ N; omega⟩,Fin.ext ?_⟩
    change tri r + (k.val-tri r) = k.val
    omega

noncomputable def both : (Grid 28673 ⊕ Grid 57346) ≃ Fin 2055481353 :=
  (Equiv.sumCongr (Equiv.ofBijective _ (gridBij 28673))
    (Equiv.ofBijective _ (gridBij 57346))).trans finSumFinEquiv

theorem minimumBits (b : Nat) (f : Grid 28673 ⊕ Grid 57346 → Fin (2^b))
    (inj : Function.Injective f) : 31 ≤ b := by
  have h := Fintype.card_le_of_injective (f ∘ both.symm) (inj.comp both.symm.injective)
  simp only [Fintype.card_fin] at h
  by_contra bad
  have t : 2^b ≤ (2:Nat)^30 := Nat.pow_le_pow_right (by decide) (by omega)
  omega

theorem fits : 2055481353 < (2:Nat)^31 := by decide

theorem mixing (x y D : ℝ) (hy : y ≤ 1) (hd : 0 ≤ D)
    (diff : x-y ≤ D*y) :
    (21*x+1)-(21*y+1) ≤ (21/22)*D*(21*y+1) := by
  nlinarith [mul_nonneg hd (sub_nonneg.mpr hy)]

theorem logRatio (x y : ℝ) (hx : 0 < x) (hy : 0 < y) :
    Real.log x - Real.log y ≤ x/y - 1 := by
  rw [← Real.log_div hx.ne' hy.ne']
  exact Real.log_le_sub_one_of_pos (div_pos hx hy)

theorem entropyTerm (x y : ℝ) (hx : 0 < x) (hy : 0 < y) :
    -x*Real.log x - -y*Real.log y ≤ -(x-y)*(Real.log y + 1) + (x-y)^2/y := by
  have h := mul_le_mul_of_nonneg_left (logRatio y x hy hx) hx.le
  rw [mul_sub, mul_sub, mul_one, mul_comm x (y/x), div_mul_cancel₀ _ hx.ne'] at h
  linarith only [h, div_nonneg (sq_nonneg (x-y)) hy.le]
-- Reserve freezes the epoch stamp. The 7 put/clear phases and exit
-- occupy disjoint lanes for a single request and version.
def ticket (k : Fin 1024) (v : Fin 8) (j : Fin 8) : Fin 65536 :=
  ⟨64*k.val+8*v.val+j.val,by omega⟩

theorem ticketKey (k l : Fin 1024) (v u a b : Fin 8)
    (h : ticket k v a = ticket l u b) : k = l ∧ v = u ∧ a = b := by
  have e := congrArg Fin.val h
  simp only [ticket] at e
  exact ⟨Fin.ext (by omega),Fin.ext (by omega),Fin.ext (by omega)⟩

theorem retryShock (x y : ℝ) (hx : 0 < x) (hy : 0 < y) (h : x ≤ 3*y) :
    Real.log x - Real.log y ≤ Real.log 3 := by
  rw [← Real.log_div hx.ne' hy.ne']
  exact Real.log_le_log (div_pos hx hy) ((div_le_iff₀ hy).mpr h)

theorem rounding (u : ℝ) (h : 24 < u) :
    Real.log (u+24) - Real.log (u-24) ≤ 48/(u-24) := by
  apply (logRatio (u+24) (u-24) (by linarith) (by linarith)).trans
  have t : 0 < u-24 := by linarith
  rw [sub_le_iff_le_add, ← div_self t.ne', ← add_div]
  exact le_of_eq (congrArg (fun z : ℝ => z/(u-24)) (by ring : u+24 = 48+(u-24)))

theorem supportCriterion (h : Link p q) :
    (∀ x, IsEmpty (H x) →
      IsEmpty (Fill q (pushFace p q h (boundary p H)) (ship p q h x))) ↔
    ∀ x y, ship p q h x = ship p q h y → (IsEmpty (H x) ↔ IsEmpty (H y)) := by
  constructor
  · intro keep x y e
    exact ⟨fun a => (fibre p q H h x).mp (keep x a) y e.symm,
      fun a => (fibre p q H h y).mp (keep y a) x e⟩
  · intro same x a
    exact (fibre p q H h x).mpr (fun y e => (same x y e.symm).mp a)

theorem roundTrip (s : Grid 28673 ⊕ Grid 57346) :
    both.symm (both s) = s := both.symm_apply_apply s

#print axioms fibre
#print axioms composeSquare
#print axioms tickets
#print axioms nextRow
#print axioms monoRow
#print axioms findRow
#print axioms gridBij
#print axioms minimumBits
#print axioms fits
#print axioms mixing
#print axioms logRatio
#print axioms entropyTerm
#print axioms ticketKey
#print axioms retryShock
#print axioms rounding
#print axioms supportCriterion
#print axioms roundTrip
end R85CR
