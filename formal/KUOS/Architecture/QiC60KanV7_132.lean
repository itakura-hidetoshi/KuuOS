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

def SelectedV7132Atlas (g : A → Path z z) : Prop :=
  ∃ a : ∀ y : Z, Path z y, a z = Path.refl z ∧
    ∀ x : Z, ∃ (U : Set Z)
      (b : ∀ y : Z, Path z y),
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
  refine ⟨fun t => a (γ t),fun t => γ ⁻¹' U (γ t),?_,?_,
    fun t => (o _).preimage γ.continuous,fun t => e _,?_⟩
  · exact Path.ext (funext fun s => by change a (γ 0) s = _; rw [γ.source,ha])
  · exact Path.ext (funext fun s => by change a (γ 1) s = _; rw [γ.target,ha])
  intro t u v uv sub
  let f := Set.Icc.convexCombo u v
  have cf : Continuous f := by unfold f; fun_prop
  have mem (s : I) : γ (f s) ∈ U (γ t) := by
    apply sub
    rw [← Set.uIcc_of_le uv,← Path.range_subpathAux]
    exact ⟨s,rfl⟩
  let q : I → U (γ t) := fun s => ⟨γ (f s),mem s⟩
  have cq : Continuous q := (γ.continuous.comp cf).subtype_mk mem
  have slide : ((b (γ t) (γ u)).trans (γ.subpath u v)).Homotopic (b (γ t) (γ v)) := by
    have hh : Continuous (fun x : I × I => b (γ t) (γ (f x.1)) x.2) :=
      (c (γ t)).comp ((cq.comp continuous_fst).prodMk continuous_snd)
    exact selectedV7132Slide γ u v (fun s => b (γ t) (γ s)) hh
  obtain ⟨i,hi⟩ := (r (γ t) (γ u) (sub ⟨le_rfl,uv⟩)).1
  obtain ⟨j,hj⟩ := (r (γ t) (γ v) (sub ⟨uv,le_rfl⟩)).2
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
    ∃ t : ℕ → I, t 0 = 0 ∧ Monotone t ∧ (∃ n, t n = 1) ∧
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

#print axioms selectedV7132Slide
#print axioms SelectedV7132Atlas
#print axioms selectedV7132Join
#print axioms selectedV7132Local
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
end
end KUOS.Architecture.QiC60KanV7132
