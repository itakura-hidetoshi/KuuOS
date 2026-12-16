import KUOS.Architecture.QiC60PathIndexedIncidenceV7_06

/-! Physical site connectivity, unique path shape and strict object descent.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV707
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

theorem selectedV707Cover (s : Site) : ∃ e : Edge, star e s := by
  cases s with
  | edge e => exact ⟨e, Or.inl (le_refl _)⟩
  | vertex d =>
    cases d with
    | first o => exact ⟨.cross o, Or.inl (Or.inl rfl)⟩
    | second o => exact ⟨.cross o, Or.inl (Or.inr rfl)⟩
  | face f =>
    cases f with
    | pentagon v => exact ⟨.around ⟨v,.s0⟩, Or.inr rfl⟩
    | hexagon t =>
      cases t with
      | top i => exact ⟨.cross (.northSpoke i), Or.inr (List.Mem.head _)⟩
      | bottom i => exact ⟨.cross (.southSpoke i), Or.inr (List.Mem.head _)⟩
      | beltUpper i => exact ⟨.cross (.upperRing i), Or.inr (List.Mem.head _)⟩
      | beltLower i => exact ⟨.cross (.crossShifted i), Or.inr (List.Mem.head _)⟩

section
variable {K : Type} (L : Site → K) (h : ∀ s t : Site, s ≤ t → L s = L t)
include h

theorem selectedV707Star {e : Edge} {s : Site} (w : star e s) : L s = L (.edge e) :=
  w.elim (h s _) (fun k => (h _ s k).symm)

theorem selectedV707Edges (e f : Edge) : L (.edge e) = L (.edge f) := by
  obtain ⟨p⟩ := selectedV656NAllEdgesConnected e f
  induction p with
  | nil => rfl
  | cons p w ih =>
    exact ih.trans ((selectedV707Star L h w.first).symm.trans (selectedV707Star L h w.second))

theorem selectedV707Constant (s t : Site) : L s = L t := by
  obtain ⟨e,he⟩ := selectedV707Cover s
  obtain ⟨f,hf⟩ := selectedV707Cover t
  exact (selectedV707Star L h he).trans
    ((selectedV707Edges L h e f).trans (selectedV707Star L h hf).symm)

theorem selectedV707Unique : ∃! k : K, ∀ s, L s = k := by
  let r := Site.face (.pentagon .north)
  exact ⟨L r, fun s => selectedV707Constant L h s r, fun _ hk => (hk r).symm⟩
end

variable (A B : SelectedV688Vertex a b)

def selectedV707Family := ∀ s : Site, SelectedV688Space (selectedV700Site s) A B

def selectedV707Compatible (X : selectedV707Family A B) : Prop :=
  ∀ (s t : Site) (h : s ≤ t), (selectedV706Restrict A B h).obj (X s) = X t

theorem selectedV707Comparison (X : selectedV707Family A B)
    (h : ∀ (s t : Site) (k : s ≤ t),
      Nonempty ((selectedV706Restrict A B k).obj (X s) ⟶ X t) ∨
      Nonempty (X t ⟶ (selectedV706Restrict A B k).obj (X s))) :
    ∃! p : Quiver.Path A B, ∀ s, (X s).1 = p := by
  apply selectedV707Unique (fun s => (X s).1)
  intro s t k
  rcases h s t k with hf | hg
  · obtain ⟨f⟩ := hf
    exact selectedV688ShapeHom (selectedV700Site t) f
  · obtain ⟨g⟩ := hg
    exact (selectedV688ShapeHom (selectedV700Site t) g).symm

theorem selectedV707Shape (X : selectedV707Family A B) (h : selectedV707Compatible A B X) :
    ∃! p : Quiver.Path A B, ∀ s, (X s).1 = p :=
  selectedV707Unique (fun s => (X s).1)
    (fun s t k => congrArg (fun Y : SelectedV688Space (selectedV700Site t) A B => Y.1) (h s t k))

theorem selectedV707Cone (T : Cone (selectedV706Diagram A B)) (x : T.pt) :
    ∃! p : Quiver.Path A B, ∀ s : Site, ((T.π.app s).toFunctor.obj x).1 = p := by
  apply selectedV707Shape A B (fun s => (T.π.app s).toFunctor.obj x)
  intro s t k
  exact congrArg (fun m : T.pt ⟶ (selectedV706Diagram A B).obj t => m.toFunctor.obj x)
    (T.w (homOfLE k))

theorem selectedV707Split (X : selectedV707Family A B) (p : Quiver.Path A B)
    (h : ∀ s, (X s).1 = p) : ∃ l : selectedV702Family p, ∀ s, X s = ⟨p,l s⟩ := by
  have aux (s : Site) (Y : SelectedV688Space (selectedV700Site s) A B) (e : Y.1 = p) :
      ∃ y : selectedV688Fibre (selectedV700Site s) p, Y = ⟨p,y⟩ := by
    rcases Y with ⟨q,y⟩
    change q = p at e
    subst q
    exact ⟨y,rfl⟩
  choose l hl using fun s => aux s (X s) (h s)
  exact ⟨l,hl⟩

theorem selectedV707Descent (X : selectedV707Family A B) :
    selectedV707Compatible A B X ↔ ∃! Y : SelectedV688Space selectedV688GlobalH A B,
      ∀ s, (selectedV706Project A B s).obj Y = X s := by
  constructor
  · intro h
    obtain ⟨p,hp,_⟩ := selectedV707Shape A B X h
    obtain ⟨l,hl⟩ := selectedV707Split A B X p hp
    have hc : selectedV702Compatible p l := by
      intro s t k
      have e := h s t k
      rw [hl s, hl t] at e
      change (⟨p,(selectedV700Restrict k p).obj (l s)⟩ :
        SelectedV688Space (selectedV700Site t) A B) = ⟨p,l t⟩ at e
      exact eq_of_heq (Sigma.mk.inj e).2
    obtain ⟨y,hy,hu⟩ := (selectedV702Unique p l).mp hc
    refine ⟨⟨p,y⟩, fun s => ?_, ?_⟩
    · exact (congrArg (fun u : selectedV688Fibre (selectedV700Site s) p =>
        (⟨p,u⟩ : SelectedV688Space (selectedV700Site s) A B)) (hy s)).trans (hl s).symm
    · rintro ⟨q,z⟩ hz
      let r := Site.face (.pentagon .north)
      have heq (s : Site) : (⟨q,(selectedV700Project s q).obj z⟩ :
          SelectedV688Space (selectedV700Site s) A B) = ⟨p,l s⟩ := (hz s).trans (hl s)
      have e : q = p := (Sigma.mk.inj (heq r)).1
      subst q
      have he : z = y := hu z (fun s => eq_of_heq (Sigma.mk.inj (heq s)).2)
      subst z
      rfl
  · rintro ⟨Y,hY,_⟩ s t k
    rw [← hY s, ← hY t]
    exact congrArg (fun F : SelectedV688Space selectedV688GlobalH A B ⥤
      SelectedV688Space (selectedV700Site t) A B => F.obj Y) (selectedV706Natural A B k)

#print axioms selectedV707Cover
#print axioms selectedV707Star
#print axioms selectedV707Edges
#print axioms selectedV707Constant
#print axioms selectedV707Unique
#print axioms selectedV707Family
#print axioms selectedV707Compatible
#print axioms selectedV707Comparison
#print axioms selectedV707Shape
#print axioms selectedV707Cone
#print axioms selectedV707Split
#print axioms selectedV707Descent
end
end KUOS.Architecture.QiC60SharedEdgeV707
