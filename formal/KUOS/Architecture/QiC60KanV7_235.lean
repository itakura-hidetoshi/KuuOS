import KUOS.Architecture.QiC60KanV7_234

/-! Integral transfer on the orientation cover and conical degree three.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234 KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232 KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230 KUOS.Architecture.QiC60KanV7228
open KUOS.Architecture.QiC60KanV7224 KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7212 KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7128
open CategoryTheory Topology unitInterval Homeomorph
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 1200000
noncomputable section
local notation "V" => _root_.stdSimplex.vertex
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "M" => _root_.stdSimplex.map
local notation "δ" => SimplexCategory.δ
local notation "B" => basis231 (X := target231)
local notation "E" => extend231 (X := target231)
local notation "d" => dTwo231 target231
local instance : SimplyConnectedSpace target231 := selectedV7230Simply

abbrev S235 := Sim231 target231
def bd235 : C233 1 →+ C233 0 := E fun s => B (face231 s 0) - B (face231 s 1)
def aug235 : C233 0 →+ ℤ := E fun _ => 1
def root235 : S235 0 := ContinuousMap.const _ base230

theorem selectedV7235Vertex (s : S235 1) (i : Fin 2) :
    (face231 s i) (V 0) = s (V ((δ i).toOrderHom 0)) := by
  change s (selectedV7128Face i (V 0)) = _
  rw [selectedV7128Vertex]

theorem selectedV7235Point (s t : S235 0) (h : s (V 0) = t (V 0)) : s = t := by
  apply ContinuousMap.ext
  intro y
  rw [Subsingleton.elim y (V 0)]
  exact h

theorem selectedV7235Zero (c : C233 2) : bd235 (d c) = 0 := by
  have a : bd235.comp d = 0 := by
    apply selectedV7231Ext
    intro s
    have k (i j : Fin 2) (h : i ≤ j) :
        face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
      ContinuousMap.ext fun y => congrArg s (selectedV7228Square i j h y)
    have l : face231 (face231 s 1) 0 = face231 (face231 s 0) 0 := k 0 0 le_rfl
    have m : face231 (face231 s 2) 0 = face231 (face231 s 0) 1 := k 0 1 (by decide)
    have r : face231 (face231 s 2) 1 = face231 (face231 s 1) 1 := k 1 1 le_rfl
    simp only [AddMonoidHom.comp_apply,bd235,dTwo231,selectedV7231Basis,map_add,map_sub,
      l,m,r,AddMonoidHom.zero_apply]
    abel
  exact DFunLike.congr_fun a c

def spoke235 (s : S235 0) : S235 1 :=
  ⟨fun y => route231 (X := target231) base230 (s (V 0)) (last231 (J y)),by
    apply Path.continuous.comp
    apply Continuous.subtype_mk
    unfold last231
    fun_prop⟩

def join235 : C233 0 →+ C233 1 := E fun s => B (spoke235 s)

theorem selectedV7235Spoke (s : S235 0) :
    bd235 (B (spoke235 s)) = B root235 - B s := by
  have a : face231 (spoke235 s) 0 = root235 := by
    apply selectedV7235Point
    rw [selectedV7235Vertex]
    change route231 (X := target231) base230 (s (V 0)) (last231 (J (V 1))) = base230
    rw [stdSimplexHomeomorphUnitInterval_one,show last231 1 = 1 by
      apply Subtype.ext; norm_num [last231],Path.target]
  have b : face231 (spoke235 s) 1 = s := by
    apply selectedV7235Point
    rw [selectedV7235Vertex]
    change route231 (X := target231) base230 (s (V 0)) (last231 (J (V 0))) = s (V 0)
    rw [stdSimplexHomeomorphUnitInterval_zero,show last231 0 = 0 by
      apply Subtype.ext; norm_num [last231],Path.source]
  rw [bd235,selectedV7231Basis,a,b]

theorem selectedV7235Join (v : C233 0) :
    bd235 (join235 v) = aug235 v • B root235 - v := by
  let f : ℤ →+ C233 0 := { toFun := fun k => k • B root235, map_zero' := zero_zsmul _, map_add' := fun i j => add_zsmul _ _ _ }
  have h : bd235.comp join235 = f.comp aug235 - AddMonoidHom.id _ := by
    apply selectedV7231Ext
    intro s
    simp only [AddMonoidHom.comp_apply,join235,selectedV7231Basis,selectedV7235Spoke,
      AddMonoidHom.sub_apply,aug235,AddMonoidHom.id_apply]
    change _ = (1:ℤ) • B root235 - B s
    rw [one_zsmul]
  exact DFunLike.congr_fun h v

theorem selectedV7235Graph (H : C(Cylinder231 1,target231)) (f g : Fin 3 →o Fin 2) (i : Fin 3) :
    face231 (X := target231) (graph231 H f g) i =
      graph231 H (f.comp (δ i).toOrderHom) (g.comp (δ i).toOrderHom) := by
  apply ContinuousMap.ext
  intro z
  change H (J (M g (M (δ i).toOrderHom z)),M f (M (δ i).toOrderHom z)) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

local notation "F" => E231 (X := target231) base230
def flat235 (n : ℕ) : S235 n := ContinuousMap.const _ base230

theorem selectedV7235Panel (s : S235 1) :
    d (panel231 (F s)) = B s - B (flat235 1) + join235 (bd235 (B s)) := by
  let L := OrderHom.id (Fin 2)
  let K := fun i : Fin 2 => OrderHom.const (Fin 2) i
  have a : graph231 (F s) L (K 0) = s := by
    apply ContinuousMap.ext
    intro z
    change F s (J (M (OrderHom.const (Fin 2) (0:Fin 2)) z),M id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero]
    exact (selectedV7231Edge _ s).choose_spec.1.1 _
  have b : graph231 (F s) L (K 1) = flat235 1 := by
    apply ContinuousMap.ext
    intro z
    change F s (J (M (OrderHom.const (Fin 2) (1:Fin 2)) z),M id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one]
    exact (selectedV7231Edge _ s).choose_spec.1.2.1 _
  have k (i : Fin 2) : graph231 (F s) (K ((δ i).toOrderHom 0)) L = spoke235 (face231 s i) := by
    apply ContinuousMap.ext
    intro z
    change F s (J (M id z),M (OrderHom.const (Fin 2) ((δ i).toOrderHom 0)) z) =
      route231 (X := target231) base230 (face231 s i (V 0)) (last231 (J z))
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,selectedV7235Vertex]
    exact (selectedV7231Edge _ s).choose_spec.1.2.2 _ _
  have u : graph231 (F s) (K 1) L = spoke235 (face231 s 0) := k 0
  have v : graph231 (F s) (K 0) L = spoke235 (face231 s 1) := k 1
  simp only [panel231,dTwo231,map_sub,selectedV7231Basis,selectedV7235Graph,
    show p1_011.comp (δ (0:Fin 3)).toOrderHom = K 1 by ext j; fin_cases j <;> rfl,
    show p1_011.comp (δ (1:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_011.comp (δ (2:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_001.comp (δ (0:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_001.comp (δ (1:Fin 3)).toOrderHom = L by ext j; fin_cases j <;> rfl,
    show p1_001.comp (δ (2:Fin 3)).toOrderHom = K 0 by ext j; fin_cases j <;> rfl,
    a,b,u,v,bd235,join235]
  abel

def fill235 : C233 1 →+ C233 2 := E fun s => panel231 (F s) + B (flat235 2)

theorem selectedV7235Fill (c : C233 1) (h : bd235 c = 0) : d (fill235 c) = c := by
  have a : d (B (flat235 2)) = B (flat235 1) := by
    rw [dTwo231,selectedV7231Basis]
    change B (flat235 1) + B (flat235 1) - B (flat235 1) = _
    abel
  have e : (dTwo231 target231).comp fill235 = AddMonoidHom.id _ + join235.comp bd235 := by
    apply selectedV7231Ext
    intro s
    rw [AddMonoidHom.comp_apply,fill235,selectedV7231Basis,map_add,a,selectedV7235Panel,
      AddMonoidHom.add_apply,AddMonoidHom.id_apply,AddMonoidHom.comp_apply]
    abel
  have k := DFunLike.congr_fun e c
  simpa only [AddMonoidHom.comp_apply,AddMonoidHom.add_apply,AddMonoidHom.id_apply,h,map_zero,
    add_zero] using k

#print axioms selectedV7235Vertex
#print axioms selectedV7235Point
#print axioms selectedV7235Zero
#print axioms selectedV7235Spoke
#print axioms selectedV7235Join
#print axioms selectedV7235Graph
#print axioms selectedV7235Panel
#print axioms selectedV7235Fill
end
end KUOS.Architecture.QiC60KanV7235
