import KUOS.Architecture.QiC60KanV7_131

/-! Open patches, continuous local families of paths and endpoint-fixed descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

section Atlas
variable {Z A : Type} [TopologicalSpace Z] {z : Z}

theorem selectedV7132Slide (γ : Path z z) (u v : I)
    (b : ∀ t : I, Path z (γ t))
    (h : Continuous (fun x : I × I => b (Set.Icc.convexCombo u v x.1) x.2)) :
    ((b u).trans (γ.subpath u v)).Homotopic (b v) := by
  let f := Set.Icc.convexCombo u v
  have c : Continuous f := by unfold f; fun_prop
  have e : ((b u).trans (γ.subpath u v)).Homotopic ((b v).trans (Path.refl _)) := by
    refine ⟨{
      toFun := fun x => ((b (f x.1)).trans (γ.subpath (f x.1) v)) x.2
      continuous_toFun := ?_
      map_zero_left := ?_
      map_one_left := ?_
      prop' := ?_ }⟩
    · refine Path.trans_continuous_family (fun t => b (f t)) ?_
        (fun t => γ.subpath (f t) v) ?_
      · exact h
      · exact γ.subpath_continuous_family.comp
          ((c.comp continuous_fst).prodMk (continuous_const.prodMk continuous_snd))
    · intro t
      dsimp only [f]
      rw [Set.Icc.convexCombo_zero,Path.coe_toContinuousMap]
    · intro t
      dsimp only [f]
      rw [Set.Icc.convexCombo_one,Path.subpath_self,Path.coe_toContinuousMap]
    · intro t s hs
      rcases hs with rfl | rfl <;> simp
  exact e.trans (Path.Homotopic.trans_refl _)


local notation "R₂" => {y : Z // Nonempty (Path z y)}

def SelectedV7132Atlas (g : A → Path z z) : Prop :=
  ∃ a : ∀ y : R₂, Path z y.val, a (⟨z,⟨Path.refl z⟩⟩ : R₂) = Path.refl z ∧
    ∀ x : R₂, ∃ (U : Set R₂)
      (b : ∀ y : R₂, Path z y.val),
      IsOpen U ∧ x ∈ U ∧ Continuous (fun p : U × I => b p.1.val p.2) ∧
      ∀ y ∈ U, (∃ i, (a y).Homotopic ((g i).trans (b y))) ∧
        (∃ j, (b y).Homotopic ((g j).trans (a y)))

theorem selectedV7132Join (g : A → Path z z)
    (mul : ∀ i j, ∃ k, ((g i).trans (g j)).Homotopic (g k))
    {x y : Z} (p : Path x y) (a b : Path z x) (c d : Path z y)
    (i j : A) (l : a.Homotopic ((g i).trans b))
    (m : (b.trans p).Homotopic c) (r : c.Homotopic ((g j).trans d)) :
    ∃ k, (a.trans p).Homotopic ((g k).trans d) := by
  obtain ⟨k,h⟩ := mul i j
  refine ⟨k,?_⟩
  exact (l.hcomp (.refl p)).trans ((Path.Homotopic.trans_assoc _ _ _).trans
    (((Path.Homotopic.refl (g i)).hcomp (m.trans r)).trans
      ((Path.Homotopic.trans_assoc _ _ _).symm.trans (h.hcomp (.refl d)))))

theorem selectedV7132Local (g : A → Path z z)
    (mul : ∀ i j, ∃ k, ((g i).trans (g j)).Homotopic (g k))
    (atlas : SelectedV7132Atlas g) (γ : Path z z) : SelectedV7130Local g γ := by
  obtain ⟨a,ha,H⟩ := atlas
  choose U b o e c r using H
  let δ : I → R₂ := fun t => ⟨γ t,⟨selectedV7130Prefix γ t⟩⟩
  have cd : Continuous δ := γ.continuous.subtype_mk (fun t => ⟨selectedV7130Prefix γ t⟩)
  have e0 : δ 0 = (⟨z,⟨Path.refl z⟩⟩ : R₂) := Subtype.ext γ.source
  have e1 : δ 1 = (⟨z,⟨Path.refl z⟩⟩ : R₂) := Subtype.ext γ.target
  refine ⟨fun t => a (δ t),fun t => δ ⁻¹' U (δ t),?_,?_,
    fun t => (o _).preimage cd,fun t => e _,?_⟩
  · exact Path.ext (funext fun s => by change a (δ 0) s = z; rw [e0,ha] <;> rfl)
  · exact Path.ext (funext fun s => by change a (δ 1) s = z; rw [e1,ha] <;> rfl)
  intro t u v uv sub
  let f := Set.Icc.convexCombo u v
  have cf : Continuous f := by unfold f; fun_prop
  have mem (s : I) : δ (f s) ∈ U (δ t) := by
    apply sub
    rw [← Set.uIcc_of_le uv,← Path.range_subpathAux]
    exact ⟨s,rfl⟩
  let q : I → U (δ t) := fun s => ⟨δ (f s),mem s⟩
  have cq : Continuous q := (cd.comp cf).subtype_mk mem
  have slide : ((b (δ t) (δ u)).trans (γ.subpath u v)).Homotopic (b (δ t) (δ v)) := by
    have hh : Continuous (fun x : I × I => b (δ t) (δ (f x.1)) x.2) :=
      (c (δ t)).comp ((cq.comp continuous_fst).prodMk continuous_snd)
    exact selectedV7132Slide γ u v (fun s => b (δ t) (δ s)) hh
  obtain ⟨i,hi⟩ := (r (δ t) (δ u) (sub ⟨le_rfl,uv⟩)).1
  obtain ⟨j,hj⟩ := (r (δ t) (δ v) (sub ⟨uv,le_rfl⟩)).2
  exact selectedV7132Join g mul _ _ _ _ _ i j hi slide hj

end Atlas

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "p₀" => selectedV7128Parity
local notation "e₀" => HomotopyGroup.pi1MulEquivFundamentalGroup
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "s₀" => selectedV7128Shift (X := X₀) o₀
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere


local notation "N₂" => selectedV7120Nerve
local notation "D₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))

theorem selectedV7132Simplex {n : ℕ} {x y : D₂ n}
    (a : C(D₂ n,X₀)) (p q : Path x y) :
    (p.map a.continuous).Homotopic (q.map a.continuous) := by
  letI : ContractibleSpace (D₂ n) :=
    (convex_stdSimplex ℝ (Fin (n+1))).contractibleSpace ⟨x.val,x.property⟩
  exact (SimplyConnectedSpace.paths_homotopic p q).map a

theorem selectedV7132Replace {n : ℕ} {x y : D₂ n}
    (a : C(D₂ n,X₀)) (p q : Path x y) (γ : Path o₀ o₀)
    (f : SSet.PtSimplex N₂ 1 (show N₂ _⦋0⦌ from selectedV7124Base 0))
    (hp : ∀ t, a (p t) = γ t)
    (hq : ∀ t, a (q t) = selectedV7128Path (selectedV7124Unit f) t) :
    γ.Homotopic (g₀ (selectedV7120Parity (selectedV7124Edge f))) := by
  have hx : o₀ = a x := by
    have h := (hp 0).trans γ.source
    rw [Path.source] at h
    exact h.symm
  have hy : o₀ = a y := by
    have h := (hp 1).trans γ.target
    rw [Path.target] at h
    exact h.symm
  have h := (selectedV7132Simplex a p q).pathCast hx hy
  have l : (p.map a.continuous).cast hx hy = γ := Path.ext (funext hp)
  have r : (q.map a.continuous).cast hx hy = selectedV7128Path (selectedV7124Unit f) :=
    Path.ext (funext hq)
  rw [l,r] at h
  refine h.trans ?_
  rw [← selectedV7130Eq,← selectedV7130Edge,selectedV7128Reduce]
  exact ((e₀).apply_symm_apply _).symm

def selectedV7132Patch (i : ℝ) : Set X₀ :=
  selectedV7131Real ⁻¹' selectedV7129Patch i

theorem selectedV7132Open (i : ℝ) : IsOpen (selectedV7132Patch i) := by
  have h : IsOpen (selectedV7129Patch i) := isOpen_lt continuous_const
    ((continuous_apply i).comp ((continuous_apply i).comp continuous_subtype_val))
  exact h.preimage selectedV7131Real.continuous

theorem selectedV7132Cover (x : X₀) : ∃ i, x ∈ selectedV7132Patch i := by
  change ∃ i, selectedV7131Real x ∈ selectedV7129Patch i
  generalize selectedV7131Real x = a
  obtain ⟨_,v,rfl⟩ := a
  obtain ⟨i,hi⟩ := v.property
  exact ⟨i,mul_self_pos.mpr hi⟩

theorem selectedV7132Partition (γ : Path o₀ o₀) :
    ∃ t : ℕ → I, t 0 = 0 ∧ Monotone t ∧ (∃ n, ∀ m ≥ n, t m = 1) ∧
      ∀ k, ∃ i, Set.Icc (t k) (t (k+1)) ⊆ γ ⁻¹' selectedV7132Patch i :=
  exists_monotone_Icc_subset_open_cover_unitInterval
    (fun i => (selectedV7132Open i).preimage γ.continuous)
    (fun t _ => Set.mem_iUnion.mpr (selectedV7132Cover (γ t)))

theorem selectedV7132Edges (atlas : SelectedV7132Atlas g₀) (γ : Path o₀ o₀) :
    SelectedV7130Local g₀ γ := by
  refine selectedV7132Local g₀ ?_ atlas γ
  intro i j
  refine ⟨xor i j,?_⟩
  rw [← selectedV7130Eq,selectedV7130Product,← selectedV7130Edge,← selectedV7130Edge,
    ← selectedV7130Edge,selectedV7128Xor,map_mul]

theorem selectedV7132PiOne (atlas : SelectedV7132Atlas g₀) :
    Function.Bijective p₀ ∧ SelectedV7131Null selectedV7131Origin.val := by
  have s := selectedV7130Span (selectedV7132Edges atlas)
  exact ⟨⟨selectedV7129Injective,s⟩,selectedV7131Criterion.mp s⟩

theorem selectedV7132Spheres (atlas : SelectedV7132Atlas w₀) (γ : Path z₀ z₀) :
    SelectedV7130Local w₀ γ :=
  selectedV7132Local w₀ (fun i j => ⟨i+j,selectedV7130Glue i j⟩) atlas γ

theorem selectedV7132Onto (atlas : SelectedV7132Atlas w₀) :
    Function.Surjective a₀ :=
  selectedV7130SphereSpan (selectedV7132Spheres atlas)

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

theorem selectedV7132NoLift (F : C(L₀,A₁)) (h : F z₀ = 0)
    (b : C(I,ℝ)) (k : ℤ) (s : b 0 = 0) (t : b 1 = (k : ℝ))
    (l : ∀ u, π₃ (b u) = F (w₀ 1 u))
    (B : C(L₀,ℝ)) (lift : ∀ y, π₃ (B y) = F y) : k = 0 := by
  let c : C(I,ℝ) := ⟨fun u => B (w₀ 1 u) - B z₀,
    (B.continuous.comp (w₀ 1).continuous).sub continuous_const⟩
  have c0 : c 0 = 0 := by change B (w₀ 1 0) - B z₀ = 0; rw [Path.source,sub_self]
  have c1 : c 1 = ((0 : ℤ) : ℝ) := by
    change B (w₀ 1 1) - B z₀ = _
    rw [Path.target,sub_self,Int.cast_zero]
  have cl (u : I) : π₃ (c u) = F (w₀ 1 u) := by
    change π₃ (B (w₀ 1 u) - B z₀) = _
    rw [AddCircle.coe_sub,lift,lift,h,sub_zero]
  have e := (selectedV7131Shift F h (w₀ 1) b k s t l 0).symm.trans
    (selectedV7131Shift F h (w₀ 1) c 0 c0 c1 cl 0)
  exact add_left_cancel ((selectedV7131Labels F h).injective e)

theorem selectedV7132PiTwo (atlas : SelectedV7132Atlas w₀)
    (F : C(L₀,A₁)) (h : F z₀ = 0) (b : C(I,ℝ)) (k : ℤ)
    (s : b 0 = 0) (t : b 1 = (k : ℝ))
    (l : ∀ u, π₃ (b u) = F (w₀ 1 u)) (hk : k ≠ 0) :
    Function.Bijective a₀ :=
  ⟨selectedV7130Kernel.mpr (selectedV7131Infinite F h b s t l hk),selectedV7132Onto atlas⟩

section Degree
variable (F : C(L₀,A₁)) (h : F z₀ = 0) (b : C(I,ℝ)) {k : ℤ}
  (s : b 0 = 0) (t : b 1 = (k : ℝ))
  (l : ∀ u, π₃ (b u) = F (w₀ 1 u))
local notation "C₂" => (selectedV7131IntegerCover F)
local notation "E₂" => (selectedV7131Labels F h)
local notation "M₂" => Path.Homotopic.Quotient.mk

theorem selectedV7132Represent (onto : Function.Surjective a₀) (γ : Path z₀ z₀) :
    ∃ n, γ.Homotopic (w₀ n) := by
  obtain ⟨n,hn⟩ := onto (Additive.ofMul ((s₀).symm (selectedV7128Class γ)))
  refine ⟨n,?_⟩
  rw [← selectedV7130Eq,← selectedV7130Read,hn]
  exact ((s₀).apply_symm_apply _).symm

include s t l in
theorem selectedV7132Transport (n : ℤ) :
    (C₂).monodromy (M₂ (w₀ n)) (E₂ 0) = E₂ (n*k) := by
  rw [← selectedV7131Travel,selectedV7131Power F h b s t l,zero_add]

include s t l in
theorem selectedV7132Criterion (hk : k ≠ 0) :
    Function.Surjective a₀ ↔
      SelectedV7131Null (E₂ 0).val ∧
      ∀ γ : Path z₀ z₀, k ∣ (E₂).symm ((C₂).monodromy (M₂ γ) (E₂ 0)) := by
  constructor
  · intro onto
    constructor
    · refine selectedV7131Return C₂ (E₂ 0) ?_
      intro γ δ e
      obtain ⟨n,hn⟩ := selectedV7132Represent onto γ
      obtain ⟨m,hm⟩ := selectedV7132Represent onto δ
      rw [Path.Homotopic.Quotient.eq.mpr hn,Path.Homotopic.Quotient.eq.mpr hm,
        selectedV7132Transport F h b s t l,selectedV7132Transport F h b s t l] at e
      have eq := mul_right_cancel₀ hk ((E₂).injective e)
      subst m
      exact hn.trans hm.symm
    · intro γ
      obtain ⟨n,hn⟩ := selectedV7132Represent onto γ
      rw [Path.Homotopic.Quotient.eq.mpr hn,selectedV7132Transport F h b s t l,
        Equiv.symm_apply_apply]
      exact ⟨n,mul_comm _ _⟩
  · rintro ⟨null,div⟩
    have rep (γ : Path z₀ z₀) : ∃ n, γ.Homotopic (w₀ n) := by
      obtain ⟨n,hn⟩ := div γ
      refine ⟨n,selectedV7131Compare C₂ (E₂ 0) null γ (w₀ n) ?_⟩
      rw [selectedV7132Transport F h b s t l,mul_comm n k,← hn,Equiv.apply_symm_apply]
    exact selectedV7130SphereSpan (fun γ => selectedV7131Local w₀ (rep _) γ (rep γ))

end Degree

#print axioms selectedV7132Slide
#print axioms SelectedV7132Atlas
#print axioms selectedV7132Join
#print axioms selectedV7132Local
#print axioms selectedV7132Simplex
#print axioms selectedV7132Replace
#print axioms selectedV7132Patch
#print axioms selectedV7132Open
#print axioms selectedV7132Cover
#print axioms selectedV7132Partition
#print axioms selectedV7132Edges
#print axioms selectedV7132PiOne
#print axioms selectedV7132Spheres
#print axioms selectedV7132Onto
#print axioms selectedV7132NoLift
#print axioms selectedV7132PiTwo
#print axioms selectedV7132Represent
#print axioms selectedV7132Transport
#print axioms selectedV7132Criterion
end
end KUOS.Architecture.QiC60KanV7132
