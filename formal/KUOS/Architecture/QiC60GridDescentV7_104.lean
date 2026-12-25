import KUOS.Architecture.QiC60ManyOmegaV7_103

/-! Effective descent, the root obstruction and rectangular nerves.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7104
open KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {n : Nat} {X Y : Type}
variable {a b : Fin 9}



section Descent
variable {L : Site → Type} (p : ∀ s, X → L s)
  (r : ∀ s t : Site, s ≤ t → L s → L t)

theorem selectedV7104Lists
    (glue : ∀ u : ∀ s, L s, (∀ s t h, r s t h (u s) = u t) → ∃ x, ∀ s, p s x = u s)
    (u : ∀ s, List (L s)) (k : ∀ s t h, List.map (r s t h) (u s) = u t) :
    ∃ x, ∀ s, List.map (p s) x = u s := by
  have len : ∃! m, ∀ s, (u s).length = m :=
    selectedV707Unique (fun s => (u s).length) (fun s t h => by
      simpa only [List.length_map] using congrArg List.length (k s t h))
  obtain ⟨m,l⟩ := len.exists
  clear len
  induction m generalizing u with
  | zero => exact ⟨[],fun s => (List.length_eq_zero_iff.mp (l s)).symm⟩
  | succ m ih =>
    have split (s : Site) : ∃ a b, u s = a :: b := by
      have e := l s
      cases k₀ : u s with
      | nil => rw [k₀] at e; contradiction
      | cons a b => exact ⟨a,b,rfl⟩
    choose a b e using split
    have h (s t : Site) (w : s ≤ t) := k s t w
    simp only [e,List.map_cons,List.cons.injEq] at h
    obtain ⟨x,f⟩ := glue a (fun s t w => (h s t w).1)
    obtain ⟨y,g⟩ := ih b (fun s t w => (h s t w).2) (fun s => by
      have q := l s
      rw [e,List.length_cons] at q
      exact Nat.succ.inj q)
    exact ⟨x :: y,fun s => by rw [List.map_cons,f,g,e]⟩
end Descent

section Fibers
variable (A B : SelectedV688Vertex a b)
local notation "G₄" => selectedV7101Global A B
local notation "L₄" => selectedV7101Site A B

theorem selectedV7104Pack {C : Cat.{0,0}} (u : SelectedV7101Arrow C)
    (x y : C) (p : x = u.src) (q : y = u.tgt) :
    ∃ f : x ⟶ y, (⟨x,y,f⟩ : SelectedV7101Arrow C) = u := by
  subst x
  subst y
  exact ⟨u.hom,rfl⟩

theorem selectedV7104Transport {C E : Cat.{0,0}} {F H : C ⥤ E} (e : F = H)
    (x y : C) (f : F.obj x ⟶ F.obj y) (g : H.obj x ⟶ H.obj y)
    (k : (⟨F.obj x,F.obj y,f⟩ : SelectedV7101Arrow E) = ⟨H.obj x,H.obj y,g⟩) :
    selectedV701Transport e x y f = g := by
  subst H
  exact eq_of_heq (SelectedV7101Arrow.mk.inj k).2.2

theorem selectedV7104Arrows (u : ∀ s, SelectedV7101Arrow (L₄ s))
    (k : ∀ s t (h : s ≤ t), selectedV7101Map (C := L₄ s) (E := L₄ t)
      (selectedV706Restrict A B h) (u s) = u t) :
    ∃ z : SelectedV7101Arrow G₄, ∀ s, selectedV7101Map (selectedV7101Project A B s) z = u s := by
  obtain ⟨x,p,_⟩ := (selectedV707Descent A B (fun s => (u s).src)).mp
    (fun s t h => congrArg SelectedV7101Arrow.src (k s t h))
  obtain ⟨y,q,_⟩ := (selectedV707Descent A B (fun s => (u s).tgt)).mp
    (fun s t h => congrArg SelectedV7101Arrow.tgt (k s t h))
  choose f hf using fun s => selectedV7104Pack (u s) _ _ (p s) (q s)
  have w : selectedV708Compatible A B x y f := by
    intro s t h
    apply selectedV7104Transport (C := G₄) (E := L₄ t) (selectedV706Natural A B h) x y
    exact (congrArg (selectedV7101Map (C := L₄ s) (E := L₄ t) (selectedV706Restrict A B h))
      (hf s)).trans ((k s t h).trans (hf t).symm)
  obtain ⟨g,hg,_⟩ := (selectedV708Unique A B x y f).mp w
  refine ⟨⟨x,y,g⟩,fun s => ?_⟩
  exact (congrArg (fun j => (⟨(selectedV706Project A B s).obj x,(selectedV706Project A B s).obj y,j⟩ : SelectedV7101Arrow (L₄ s))) (hg s)).trans (hf s)

def selectedV7104Res (d : Nat) (s t : Site) (h : s ≤ t) :=
  selectedV7101Push (C := L₄ s) (E := L₄ t) (selectedV706Restrict A B h) d

theorem selectedV7104Fiber (d : Nat) (u : ∀ s, SelectedV7101Cell (L₄ s) d)
    (k : ∀ s t h, selectedV7104Res A B d s t h (u s) = u t) :
    ∃ z, ∀ s, selectedV7101Observe A B d s z = u s := by
  induction d with
  | zero => exact selectedV7104Arrows A B u k
  | succ d ih =>
    exact selectedV7104Lists (selectedV7101Observe A B d) (selectedV7104Res A B d) ih u k
end Fibers

abbrev SelectedV7104Letter (s : Site) := Σ r, SelectedV7102Site s r
def selectedV7104Move (s t : Site) (h : s ≤ t) (z : SelectedV7104Letter s) : SelectedV7104Letter t :=
  ⟨z.1,selectedV7104Res z.1.left z.1.right z.1.depth s t h z.2⟩

theorem selectedV7104Letters (u : ∀ s, SelectedV7104Letter s)
    (k : ∀ s t h, selectedV7104Move s t h (u s) = u t) :
    ∃ z, ∀ s, selectedV7103Letter s z = u s := by
  obtain ⟨r,e,_⟩ := selectedV707Unique (fun s => (u s).1)
    (fun s t h => congrArg Sigma.fst (k s t h))
  have split (s : Site) : ∃ z : SelectedV7102Site s r, (⟨r,z⟩ : SelectedV7104Letter s) = u s := by
    have p := e s
    rw [← p]
    exact ⟨(u s).2,rfl⟩
  choose z hz using split
  have t (s t : Site) (h : s ≤ t) :
      selectedV7104Res r.left r.right r.depth s t h (z s) = z t :=
    selectedV7102Inj (Z := SelectedV7102Site t) r
      ((congrArg (selectedV7104Move s t h) (hz s)).trans ((k s t h).trans (hz t).symm))
  obtain ⟨v,w⟩ := selectedV7104Fiber r.left r.right r.depth z t
  exact ⟨⟨r,v⟩,fun s => (congrArg (fun a => (⟨r,a⟩ : SelectedV7104Letter s)) (w s)).trans (hz s)⟩

def selectedV7104Forget (r : SelectedV7102Root) : SelectedV795Letter := ⟨(r.start,r.stop),r.left⟩

def SelectedV7104Compatible (v : ∀ t, SelectedV7103View t) :=
  (∀ s t h, List.map (selectedV7104Move s t h) (v (some s)) = v (some t)) ∧
    ∀ s : Site, selectedV795Chain (v none).1 (v none).2
      (List.map (fun z : SelectedV7104Letter s => selectedV7104Forget z.1) (v (some s)))

theorem selectedV7104Effective (v : ∀ t, SelectedV7103View t) :
    SelectedV7104Compatible v ↔ ∃! x, ∀ t, selectedV7103View t x = v t := by
  constructor
  · rintro ⟨h,l⟩
    obtain ⟨w,p⟩ := selectedV7104Lists selectedV7103Letter selectedV7104Move selectedV7104Letters
      (fun s => v (some s)) h
    have c := l (.face (.pentagon .north))
    rw [← p,List.map_map] at c
    refine ⟨⟨v none,w,c⟩,?_,fun y q => selectedV7103Joint _ _ (fun t => (q t).trans ?_)⟩
    · rintro (_|s)
      · rfl
      · exact p s
    · cases t with
      | none => rfl
      | some s => exact (p s).symm
  · rintro ⟨x,p,_⟩
    rw [← funext p]
    constructor
    · intro s t h
      change List.map _ (List.map (selectedV7103Letter s) x.word) = List.map (selectedV7103Letter t) x.word
      rw [List.map_map]
      apply congrArg (fun f => x.word.map f)
      funext z
      exact congrArg (fun u => (⟨z.1,u⟩ : SelectedV7104Letter t))
        (selectedV7101Restriction z.1.left z.1.right h z.1.depth z.2)
    · intro s
      change selectedV795Chain x.ends.1 x.ends.2 (List.map (fun z : SelectedV7104Letter s =>
        selectedV7104Forget z.1) (List.map (selectedV7103Letter s) x.word))
      rw [List.map_map]
      exact x.chain

-- A blockwise embedding of evidence need not respect the unit of the 2-composition.
theorem selectedV7104UnitBarrier (A : SelectedV688Vertex a b)
    (u : selectedV7101Global A A) :
    selectedV7103Omega.face 1 false (selectedV7103Point A A u).cell ≠
      (selectedV7103Point A A u).cell := by
  intro h
  let r := SelectedV7102Root.mk a b A A 1
  have e := (List.cons.inj (congrArg SelectedV7103Cell.word h)).1
  have k : ([] : List (SelectedV7101Arrow (selectedV7101Global A A))) = [selectedV7101Id _ u] :=
    selectedV7102Inj (Z := SelectedV7102Fiber) r e
  contradiction

theorem selectedV7104NoExtension (A : SelectedV688Vertex a b)
    (F : (selectedV691Global a b).hom A A → SelectedV7103Cell)
    (p : ∀ x, F x = (selectedV7103Point A A x).cell) :
    selectedV7103Omega.face 1 false (F ((selectedV691Global a b).unit A)) ≠
      F ((selectedV691Global a b).unit A) := by
  rw [p]
  exact selectedV7104UnitBarrier A _

theorem selectedV7104RootBarrier (A B C : SelectedV688Vertex a b)
    (x : selectedV7101Global A B) (y : selectedV7101Global A C)
    (e : selectedV7103Omega.face 1 false (selectedV7103Point A B x).cell =
      selectedV7103Omega.face 1 false (selectedV7103Point A C y).cell) : B = C := by
  have h := congrArg (fun z : SelectedV7103Cell => z.word.map Sigma.fst) e
  have k : SelectedV7102Root.mk a b A B 1 = SelectedV7102Root.mk a b A C 1 :=
    (List.cons.inj h).1
  cases k
  rfl

section Grid
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
def SelectedV7104Match (i : Nat) (x y : X) := D.face i true x = D.face i false y

include h in
theorem selectedV7104Boundary (i j : Nat) (e : i ≠ j) (c : Bool) (x y : X)
    (p : SelectedV7104Match D i x y) :
    D.face j c (D.mul i x y) = D.mul i (D.face j c x) (D.face j c y) := by
  rcases lt_or_gt_of_ne e with l | l
  · exact (h.laws (j+1)).boundary ⟨i,Nat.lt_succ_of_lt l⟩ (Fin.last j) l c x y p
  · have a (b : Bool) (z : X) : D.face j c (D.face i b z) = D.face j c z :=
      (h.laws (i+1)).lower ⟨j,Nat.lt_succ_of_lt l⟩ (Fin.last i) l c b z
    have u : D.face i true (D.face j c x) = D.face j c x :=
      (h.laws (i+1)).upper ⟨j,Nat.lt_succ_of_lt l⟩ (Fin.last i) l true c x
    have s : D.face i false (D.mul i x y) = D.face i false x :=
      (h.laws (i+1)).src (Fin.last i) x y p
    have t := (a true x).symm.trans ((congrArg (D.face j c) p).trans (a false y))
    have r : D.mul i (D.face j c x) (D.face i true (D.face j c x)) = D.face j c x :=
      (h.laws (i+1)).right (Fin.last i) _
    rw [u] at r
    rw [← t,r,← a false (D.mul i x y),s,a]

include h in
theorem selectedV7104Exchange (i j : Nat) (e : i ≠ j) (x y z w : X)
    (p : SelectedV7104Match D i x y) (q : SelectedV7104Match D i z w)
    (r : SelectedV7104Match D j x z) (s : SelectedV7104Match D j y w) :
    D.mul j (D.mul i x y) (D.mul i z w) = D.mul i (D.mul j x z) (D.mul j y w) := by
  rcases lt_or_gt_of_ne e with l | l
  · exact (h.laws (j+1)).exchange ⟨i,Nat.lt_succ_of_lt l⟩ (Fin.last j) l x y z w p q r s
  · exact ((h.laws (i+1)).exchange ⟨j,Nat.lt_succ_of_lt l⟩ (Fin.last i) l x z y w r s p q).symm

structure SelectedV7104Span where
  lo : Nat
  hi : Nat
  valid : lo ≤ hi

abbrev SelectedV7104Box (n : Nat) := Fin n → SelectedV7104Span

def selectedV7104Put (b : SelectedV7104Box n) (i : Fin n) (x y : Nat) (p : x ≤ y) :=
  Function.update b i (SelectedV7104Span.mk x y p)

structure SelectedV7104Line (i : Nat) (f : SelectedV7104Span → X) : Prop where
  src : ∀ a b (p : a ≤ b), D.face i false (f ⟨a,b,p⟩) = f ⟨a,a,le_rfl⟩
  tgt : ∀ a b (p : a ≤ b), D.face i true (f ⟨a,b,p⟩) = f ⟨b,b,le_rfl⟩
  comp : ∀ a b c (p : a ≤ b) (q : b ≤ c),
    D.mul i (f ⟨a,b,p⟩) (f ⟨b,c,q⟩) = f ⟨a,c,p.trans q⟩

structure SelectedV7104Grid (n : Nat) where
  lab : SelectedV7104Box n → X
  line : ∀ (b : SelectedV7104Box n) (i : Fin n), SelectedV7104Line D i.val (fun s => lab (Function.update b i s))

theorem selectedV7104Ext {x y : SelectedV7104Grid D n} (e : ∀ b, x.lab b = y.lab b) : x = y := by
  rcases x with ⟨x,_⟩
  rcases y with ⟨y,_⟩
  have p : x = y := funext e
  subst y
  rfl

structure SelectedV7104Order (n : Nat) where
  act : Fin n → Nat → Nat
  mono : ∀ i, Monotone (act i)

def selectedV7104BoxMap (f : SelectedV7104Order n) (b : SelectedV7104Box n) : SelectedV7104Box n :=
  fun i => ⟨f.act i (b i).lo,f.act i (b i).hi,f.mono i (b i).valid⟩

theorem selectedV7104Update (f : SelectedV7104Order n) (b : SelectedV7104Box n)
    (i : Fin n) (s : SelectedV7104Span) :
    selectedV7104BoxMap f (Function.update b i s) =
      Function.update (selectedV7104BoxMap f b) i
        ⟨f.act i s.lo,f.act i s.hi,f.mono i s.valid⟩ := by
  funext j
  by_cases e : j = i
  · subst j; simp [selectedV7104BoxMap]
  · simp [selectedV7104BoxMap,e]

def selectedV7104Restrict (f : SelectedV7104Order n) (x : SelectedV7104Grid D n) :
    SelectedV7104Grid D n where
  lab b := x.lab (selectedV7104BoxMap f b)
  line b i := by
    have l := x.line (selectedV7104BoxMap f b) i
    constructor
    · intro a c p
      simp only [selectedV7104Update]
      exact l.src _ _ (f.mono i p)
    · intro a c p
      simp only [selectedV7104Update]
      exact l.tgt _ _ (f.mono i p)
    · intro a c d p q
      simp only [selectedV7104Update]
      exact l.comp _ _ _ (f.mono i p) (f.mono i q)

theorem selectedV7104Functorial (f g : SelectedV7104Order n) (x : SelectedV7104Grid D n) :
    selectedV7104Restrict D g (selectedV7104Restrict D f x) =
      selectedV7104Restrict D ⟨fun i => f.act i ∘ g.act i,fun i => (f.mono i).comp (g.mono i)⟩ x := rfl

theorem selectedV7104Identity (x : SelectedV7104Grid D n) :
    selectedV7104Restrict D ⟨fun _ => id,fun _ => monotone_id⟩ x = x := rfl

def selectedV7104Clamp (m : Fin n → Nat) : SelectedV7104Order n :=
  ⟨fun i a => min a (m i),fun _ _ _ h => min_le_min h le_rfl⟩

def SelectedV7104Nerve (m : Fin n → Nat) :=
  {x : SelectedV7104Grid D n // selectedV7104Restrict D (selectedV7104Clamp m) x = x}

def selectedV7104Pull {l m : Fin n → Nat} (f : SelectedV7104Order n)
    (p : ∀ i a, min (f.act i (min a (l i))) (m i) = min (f.act i a) (m i))
    (x : SelectedV7104Nerve D m) : SelectedV7104Nerve D l :=
  ⟨selectedV7104Restrict D f x.val,by
    apply selectedV7104Ext
    intro b
    have e (c : SelectedV7104Box n) : x.val.lab (selectedV7104BoxMap (selectedV7104Clamp m) c) =
        x.val.lab c := congrArg (fun z => z.lab c) x.property
    change x.val.lab (selectedV7104BoxMap f (selectedV7104BoxMap (selectedV7104Clamp l) b)) =
      x.val.lab (selectedV7104BoxMap f b)
    rw [← e (selectedV7104BoxMap f (selectedV7104BoxMap (selectedV7104Clamp l) b)),
      ← e (selectedV7104BoxMap f b)]
    apply congrArg x.val.lab
    funext i
    simp only [selectedV7104BoxMap,selectedV7104Clamp,p]⟩

-- The two pieces are extended constantly beyond the common vertex k.
structure SelectedV7104Seam {n : Nat} (i : Fin n) (k : Nat)
    (x y : SelectedV7104Grid D n) : Prop where
  left : ∀ (b : SelectedV7104Box n), (b i).hi ≤ k → y.lab b = D.face i.val true (x.lab b)
  right : ∀ (b : SelectedV7104Box n), k ≤ (b i).lo → x.lab b = D.face i.val false (y.lab b)
  matchAt : ∀ b, SelectedV7104Match D i.val (x.lab b) (y.lab b)

variable {i : Fin n} {k : Nat} {x y : SelectedV7104Grid D n}

include h in
theorem selectedV7104Left (p : SelectedV7104Seam D i k x y)
    (b : SelectedV7104Box n) (e : (b i).hi ≤ k) : D.mul i.val (x.lab b) (y.lab b) = x.lab b := by
  rw [p.left b e]
  exact (h.laws (i.val+1)).right (Fin.last i.val) _

include h in
theorem selectedV7104Right (p : SelectedV7104Seam D i k x y)
    (b : SelectedV7104Box n) (e : k ≤ (b i).lo) : D.mul i.val (x.lab b) (y.lab b) = y.lab b := by
  rw [p.right b e]
  exact (h.laws (i.val+1)).left (Fin.last i.val) _

include h in
theorem selectedV7104Parallel (p : SelectedV7104Seam D i k x y) (b : SelectedV7104Box n) :
    SelectedV7104Line D i.val (fun s => D.mul i.val (x.lab (Function.update b i s))
      (y.lab (Function.update b i s))) := by
  let F := fun s => x.lab (Function.update b i s)
  let G := fun s => y.lab (Function.update b i s)
  have a := x.line b i
  have d := y.line b i
  have H := h.laws (i.val+1)
  have m (s : SelectedV7104Span) : D.face i.val true (F s) = D.face i.val false (G s) :=
    p.matchAt _
  have diag (u : Nat) : F ⟨u,u,le_rfl⟩ = G ⟨u,u,le_rfl⟩ :=
    (a.tgt u u le_rfl).symm.trans ((m _).trans (d.src u u le_rfl))
  have unit (u : Nat) : D.mul i.val (F ⟨u,u,le_rfl⟩) (G ⟨u,u,le_rfl⟩) = F ⟨u,u,le_rfl⟩ := by
    rw [← diag]
    exact (congrArg (D.mul i.val (F ⟨u,u,le_rfl⟩)) (a.tgt u u le_rfl).symm).trans
      (H.right (Fin.last i.val) _)
  constructor
  · intro u v l
    exact (H.src (Fin.last i.val) _ _ (m ⟨u,v,l⟩)).trans ((a.src u v l).trans (unit u).symm)
  · intro u v l
    exact (H.tgt (Fin.last i.val) _ _ (m ⟨u,v,l⟩)).trans
      ((d.tgt u v l).trans ((diag v).symm.trans (unit v).symm))
  · intro u v w l r
    change D.mul i.val (D.mul i.val (F ⟨u,v,l⟩) (G ⟨u,v,l⟩))
      (D.mul i.val (F ⟨v,w,r⟩) (G ⟨v,w,r⟩)) = D.mul i.val (F ⟨u,w,l.trans r⟩) (G ⟨u,w,l.trans r⟩)
    have af : D.mul i.val (F ⟨u,v,l⟩) (F ⟨v,w,r⟩) = F ⟨u,w,l.trans r⟩ := a.comp u v w l r
    have dg : D.mul i.val (G ⟨u,v,l⟩) (G ⟨v,w,r⟩) = G ⟨u,w,l.trans r⟩ := d.comp u v w l r
    rcases le_total v k with e | e
    · have z : G ⟨u,v,l⟩ = D.face i.val true (F ⟨u,v,l⟩) :=
        p.left (Function.update b i ⟨u,v,l⟩) (by simpa using e)
      have j : G ⟨u,v,l⟩ = D.face i.val false (G ⟨v,w,r⟩) :=
        z.trans ((a.tgt u v l).trans ((diag v).trans (d.src v w r).symm))
      have g : G ⟨u,w,l.trans r⟩ = G ⟨v,w,r⟩ := by
        rw [← dg,j]
        exact H.left (Fin.last i.val) _
      rw [g,← af]
      exact (congrArg (fun t => D.mul i.val t (D.mul i.val (F ⟨v,w,r⟩) (G ⟨v,w,r⟩)))
        (selectedV7104Left D h p (Function.update b i ⟨u,v,l⟩) (by simpa using e))).trans
        (H.assoc (Fin.last i.val) _ _ _ ((a.tgt u v l).trans (a.src v w r).symm) (m ⟨v,w,r⟩)).symm
    · have z : F ⟨v,w,r⟩ = D.face i.val false (G ⟨v,w,r⟩) :=
        p.right (Function.update b i ⟨v,w,r⟩) (by simpa using e)
      have j : F ⟨v,w,r⟩ = D.face i.val true (F ⟨u,v,l⟩) :=
        z.trans ((d.src v w r).trans ((diag v).symm.trans (a.tgt u v l).symm))
      have f : F ⟨u,w,l.trans r⟩ = F ⟨u,v,l⟩ := by
        rw [← af,j]
        exact H.right (Fin.last i.val) _
      rw [f,← dg]
      exact (congrArg (D.mul i.val (D.mul i.val (F ⟨u,v,l⟩) (G ⟨u,v,l⟩)))
        (selectedV7104Right D h p (Function.update b i ⟨v,w,r⟩) (by simpa using e))).trans
        (H.assoc (Fin.last i.val) _ _ _ (m ⟨u,v,l⟩) ((d.tgt u v l).trans (d.src v w r).symm))

def selectedV7104Glue (p : SelectedV7104Seam D i k x y) : SelectedV7104Grid D n where
  lab b := D.mul i.val (x.lab b) (y.lab b)
  line b j := by
    by_cases e : i = j
    · subst j
      exact selectedV7104Parallel D h p b
    have ne : i.val ≠ j.val := fun q => e (Fin.ext q)
    have a := x.line b j
    have d := y.line b j
    constructor
    · intro u v l
      exact (selectedV7104Boundary D h _ _ ne false _ _ (p.matchAt _)).trans
        (congrArg₂ (D.mul i.val) (a.src u v l) (d.src u v l))
    · intro u v l
      exact (selectedV7104Boundary D h _ _ ne true _ _ (p.matchAt _)).trans
        (congrArg₂ (D.mul i.val) (a.tgt u v l) (d.tgt u v l))
    · intro u v w l r
      exact (selectedV7104Exchange D h _ _ ne _ _ _ _ (p.matchAt _) (p.matchAt _)
        ((a.tgt u v l).trans (a.src v w r).symm) ((d.tgt u v l).trans (d.src v w r).symm)).trans
        (congrArg₂ (D.mul i.val) (a.comp u v w l r) (d.comp u v w l r))

include h in
theorem selectedV7104Segal (p : SelectedV7104Seam D i k x y) :
    ∃! z : SelectedV7104Grid D n,
      (∀ (b : SelectedV7104Box n), (b i).hi ≤ k → z.lab b = x.lab b) ∧ (∀ (b : SelectedV7104Box n), k ≤ (b i).lo → z.lab b = y.lab b) := by
  refine ⟨selectedV7104Glue D h p,⟨selectedV7104Left D h p,selectedV7104Right D h p⟩,?_⟩
  rintro z ⟨l,r⟩
  apply selectedV7104Ext
  intro b
  by_cases e : (b i).hi ≤ k
  · exact (l b e).trans (selectedV7104Left D h p b e).symm
  by_cases f : k ≤ (b i).lo
  · exact (r b f).trans (selectedV7104Right D h p b f).symm
  have det (t : SelectedV7104Grid D n) :
      D.mul i.val (t.lab (Function.update b i ⟨(b i).lo,k,by omega⟩))
        (t.lab (Function.update b i ⟨k,(b i).hi,by omega⟩)) = t.lab b := by
    have q := (t.line b i).comp (b i).lo k (b i).hi (by omega) (by omega)
    change _ = t.lab (Function.update b i (b i)) at q
    rw [Function.update_eq_self] at q
    exact q
  rw [← det z,← det (selectedV7104Glue D h p)]
  apply congrArg₂ (D.mul i.val)
  · exact (l _ (by simp)).trans (selectedV7104Left D h p _ (by simp)).symm
  · exact (r _ (by simp)).trans (selectedV7104Right D h p _ (by simp)).symm

include h in
theorem selectedV7104FiniteSegal {m : Fin n → Nat} (u v : SelectedV7104Nerve D m)
    (p : SelectedV7104Seam D i k u.val v.val) :
    ∃! z : SelectedV7104Nerve D m,
      (∀ b : SelectedV7104Box n, (b i).hi ≤ k → z.val.lab b = u.val.lab b) ∧
      (∀ b : SelectedV7104Box n, k ≤ (b i).lo → z.val.lab b = v.val.lab b) := by
  have e : selectedV7104Restrict D (selectedV7104Clamp m) (selectedV7104Glue D h p) =
      selectedV7104Glue D h p := by
    apply selectedV7104Ext
    intro b
    exact congrArg₂ (D.mul i.val) (congrArg (fun z => z.lab b) u.property)
      (congrArg (fun z => z.lab b) v.property)
  refine ⟨⟨selectedV7104Glue D h p,e⟩,⟨selectedV7104Left D h p,selectedV7104Right D h p⟩,?_⟩
  intro z q
  exact Subtype.ext ((selectedV7104Segal D h p).unique q
    ⟨selectedV7104Left D h p,selectedV7104Right D h p⟩)
end Grid

section Cubes
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)

def selectedV7104Whole : SelectedV7104Span := ⟨0,1,by decide⟩
def selectedV7104Mask (i : Nat) (s : SelectedV7104Span) (x : X) :=
  if s.hi = 0 then D.face i false x else if s.lo = 0 then x else D.face i true x

include h in
theorem selectedV7104Tiny (i : Nat) (x : X) :
    SelectedV7104Line D i (fun s => selectedV7104Mask D i s x) := by
  have H := h.laws (i+1)
  have par (a b : Bool) : D.face i a (D.face i b x) = D.face i b x := H.parallel (Fin.last i) a b x
  have left (z : X) : D.mul i (D.face i false z) z = z := H.left (Fin.last i) z
  have right (z : X) : D.mul i z (D.face i true z) = z := H.right (Fin.last i) z
  have unit (c : Bool) : D.mul i (D.face i c x) (D.face i c x) = D.face i c x :=
    (congrArg (D.mul i (D.face i c x)) (par true c).symm).trans (right _)
  constructor
  · intro a b p
    simp only [selectedV7104Mask]
    split_ifs <;> first | rfl | exact par _ _ | omega
  · intro a b p
    simp only [selectedV7104Mask]
    split_ifs <;> first | rfl | exact par _ _
  · intro a b c p q
    simp only [selectedV7104Mask]
    split_ifs <;> first | rfl | exact left _ | exact right _ | exact unit _ | omega

include h in
theorem selectedV7104Commute (i j : Nat) (e : i ≠ j) (a c : Bool) (x : X) :
    D.face i a (D.face j c x) = D.face j c (D.face i a x) := by
  rcases lt_or_gt_of_ne e with l | l
  · have H := h.laws (j+1)
    exact (H.lower ⟨i,Nat.lt_succ_of_lt l⟩ (Fin.last j) l a c x).trans
      (H.upper ⟨i,Nat.lt_succ_of_lt l⟩ (Fin.last j) l c a x).symm
  · have H := h.laws (i+1)
    exact (H.upper ⟨j,Nat.lt_succ_of_lt l⟩ (Fin.last i) l a c x).trans
      (H.lower ⟨j,Nat.lt_succ_of_lt l⟩ (Fin.last i) l c a x).symm

include h in
theorem selectedV7104MaskLine (i j : Nat) (e : i ≠ j) (s : SelectedV7104Span)
    {f : SelectedV7104Span → X} (l : SelectedV7104Line D j f) :
    SelectedV7104Line D j (fun t => selectedV7104Mask D i s (f t)) := by
  have w (c : Bool) : SelectedV7104Line D j (fun t => D.face i c (f t)) := by
    constructor
    · intro a b p
      rw [selectedV7104Commute D h j i e.symm,l.src]
    · intro a b p
      rw [selectedV7104Commute D h j i e.symm,l.tgt]
    · intro a b d p q
      exact (selectedV7104Boundary D h j i e.symm c _ _ ((l.tgt a b p).trans (l.src b d q).symm)).symm.trans
        (congrArg (D.face i c) (l.comp a b d p q))
  by_cases p : s.hi = 0
  · simpa only [selectedV7104Mask,if_pos p] using w false
  by_cases q : s.lo = 0
  · simpa only [selectedV7104Mask,if_neg p,if_pos q] using l
  · simpa only [selectedV7104Mask,if_neg p,if_neg q] using w true

abbrev SelectedV7104Cube (n : Nat) := SelectedV7104Nerve D (fun _ : Fin n => 1)
def selectedV7104Eval (x : SelectedV7104Cube D n) := x.val.lab (fun _ => selectedV7104Whole)

include h in
theorem selectedV7104Realize (n : Nat) (x : X) :
    ∃ z : SelectedV7104Cube D n, selectedV7104Eval D z = x := by
  classical
  let c := selectedV7104BoxMap (selectedV7104Clamp (fun _ : Fin n => 1))
  have aux (S : Finset (Fin n)) : ∃ f : SelectedV7104Box n → X,
      f (fun _ => selectedV7104Whole) = x ∧ (∀ b, f (c b) = f b) ∧
      (∀ b (i : Fin n), i ∉ S → ∀ t, f (Function.update b i t) = f b) ∧
      ∀ b (i : Fin n), i ∈ S → SelectedV7104Line D i.val (fun t => f (Function.update b i t)) := by
    induction S using Finset.induction_on with
    | empty => exact ⟨fun _ => x,rfl,fun _ => rfl,fun _ _ _ _ => rfl,by simp⟩
    | @insert i S hi ih =>
      obtain ⟨f,u,v,w,l⟩ := ih
      refine ⟨fun b => selectedV7104Mask D i.val (b i) (f b),?_,?_,?_,?_⟩
      · exact u
      · intro b
        dsimp only
        rw [v]
        have lo : (c b i).lo = 0 ↔ (b i).lo = 0 := by change min _ 1 = 0 ↔ _; omega
        have up : (c b i).hi = 0 ↔ (b i).hi = 0 := by change min _ 1 = 0 ↔ _; omega
        simp only [selectedV7104Mask,lo,up]
      · intro b j e t
        have a : i ≠ j := fun p => e (Finset.mem_insert.mpr (Or.inl p.symm))
        have d : j ∉ S := fun p => e (Finset.mem_insert_of_mem p)
        dsimp only
        rw [w b j d t,Function.update_of_ne a]
      · intro b j e
        rcases Finset.mem_insert.mp e with rfl | r
        · simp only [Function.update_self,w b _ hi]
          exact selectedV7104Tiny D h _ _
        · have a : i ≠ j := fun p => hi (p.symm ▸ r)
          simp only [Function.update_of_ne a]
          exact selectedV7104MaskLine D h _ _ (fun q => a (Fin.ext q)) (b i) (l b j r)
  obtain ⟨f,u,v,_,l⟩ := aux Finset.univ
  exact ⟨⟨⟨f,fun b i => l b i (Finset.mem_univ i)⟩,selectedV7104Ext D v⟩,u⟩

theorem selectedV7104Detect {x y : SelectedV7104Cube D n}
    (e : selectedV7104Eval D x = selectedV7104Eval D y) : x = y := by
  classical
  have aux (S : Finset (Fin n)) (b : SelectedV7104Box n)
      (bd : ∀ i, (b i).hi ≤ 1) (out : ∀ i, i ∉ S → b i = selectedV7104Whole) :
      x.val.lab b = y.val.lab b := by
    induction S using Finset.induction_on generalizing b with
    | empty =>
      have q : b = fun _ => selectedV7104Whole := funext (fun i => out i (by simp))
      rw [q]
      exact e
    | @insert i S hi ih =>
      have p := ih (Function.update b i selectedV7104Whole) (by
        intro j
        by_cases h : j = i
        · subst j; simp [selectedV7104Whole]
        · rw [Function.update_of_ne h]; exact bd j) (by
          intro j hj
          by_cases h : j = i
          · subst j; exact Function.update_self _ _ _
          · rw [Function.update_of_ne h]
            exact out j (by simp [h,hj]))
      have r : b i = selectedV7104Whole ∨ b i = SelectedV7104Span.mk 0 0 le_rfl ∨
          b i = SelectedV7104Span.mk 1 1 le_rfl := by
        have t := bd i
        cases q : b i with
        | mk a c l =>
          rw [q] at t
          change c ≤ 1 at t
          simp only [selectedV7104Whole,SelectedV7104Span.mk.injEq]
          omega
      rcases r with r | r | r
      · rw [← r,Function.update_eq_self] at p
        exact p
      · have v := ((x.val.line b i).src 0 1 (by decide)).symm.trans
          ((congrArg (D.face i.val false) p).trans ((y.val.line b i).src 0 1 (by decide)))
        rw [← r,Function.update_eq_self] at v
        exact v
      · have v := ((x.val.line b i).tgt 0 1 (by decide)).symm.trans
          ((congrArg (D.face i.val true) p).trans ((y.val.line b i).tgt 0 1 (by decide)))
        rw [← r,Function.update_eq_self] at v
        exact v
  apply Subtype.ext
  apply selectedV7104Ext
  intro b
  exact (congrArg (fun z => z.lab b) x.property).symm.trans
    ((aux Finset.univ (selectedV7104BoxMap (selectedV7104Clamp (fun _ => 1)) b)
      (fun _ => min_le_right _ _) (by simp)).trans (congrArg (fun z => z.lab b) y.property))

def selectedV7104Equiv (n : Nat) : SelectedV7104Cube D n ≃ X :=
  Equiv.ofBijective (selectedV7104Eval D)
    ⟨fun _ _ => selectedV7104Detect D,selectedV7104Realize D h n⟩
end Cubes

section Evidence
abbrev SelectedV7104Tile (n i : Nat) (x y : SelectedV7103Object i) :=
  {z : SelectedV7104Cube selectedV7103Omega n //
    selectedV7103Omega.face i false (selectedV7104Eval selectedV7103Omega z) = x.cell ∧
    selectedV7103Omega.face i true (selectedV7104Eval selectedV7103Omega z) = y.cell}

def selectedV7104Read (n i : Nat) (x y : SelectedV7103Object i) :
    SelectedV7104Tile n i x y ≃ SelectedV7103Hom x y :=
  let E := selectedV7104Equiv selectedV7103Omega selectedV7103Global n
  { toFun := fun z => ⟨E z.val,z.property⟩
    invFun := fun z => ⟨E.symm z.val,by
      change selectedV7103Omega.face i false (E (E.symm z.val)) = _ ∧
        selectedV7103Omega.face i true (E (E.symm z.val)) = _
      rw [E.apply_symm_apply]
      exact z.property⟩
    left_inv := fun z => Subtype.ext (E.symm_apply_apply z.val)
    right_inv := fun z => Subtype.ext (E.apply_symm_apply z.val) }

theorem selectedV7104Five (A B : SelectedV688Vertex a b) (U V : SelectedV685Global A.steps B.steps)
    (n : Nat) : ∃ x y, Nonempty ((U ⟶ V) ≃ SelectedV7104Tile (n+3) 2 x y) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV7103OmegaFive A B U V
  exact ⟨x,y,⟨(e.trans (selectedV7103Recover (SelectedV7103Direction 2) x y).symm).trans
    (selectedV7104Read (n+3) 2 x y).symm⟩⟩

theorem selectedV7104NoFill (A : SelectedV688Vertex a b) (n : Nat) :
    ∃ x y, (¬ Nonempty (SelectedV7104Tile (n+3) 2 x y)) ∧
      (¬ Nonempty (SelectedV7104Tile (n+3) 2 y x)) := by
  obtain ⟨x,y,p,q⟩ := selectedV7103OmegaNoFill A
  exact ⟨x,y,fun ⟨z⟩ => p ⟨selectedV7103Recover (SelectedV7103Direction 2) x y
    (selectedV7104Read _ _ x y z)⟩,fun ⟨z⟩ => q ⟨selectedV7103Recover (SelectedV7103Direction 2) y x
    (selectedV7104Read _ _ y x z)⟩⟩

theorem selectedV7104Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y, Nonempty (SelectedV7104Tile (d+2) (d+1) x y) ∧
      ¬ Nonempty (SelectedV7104Tile (d+2) (d+1) y x) := by
  obtain ⟨x,y,⟨f⟩,k⟩ := selectedV7103Directed A d
  exact ⟨x,y,⟨(selectedV7104Read _ _ x y).symm f⟩,fun ⟨z⟩ => k ⟨selectedV7104Read _ _ y x z⟩⟩
end Evidence

section Reconstruction
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
def selectedV7104Two (i : Nat) (x y : X) (s : SelectedV7104Span) :=
  match s.lo,s.hi with
  | 0,0 => D.face i false x
  | 0,1 => x
  | 0,_+2 => D.mul i x y
  | 1,0 => D.face i true x
  | 1,1 => D.face i true x
  | 1,_+2 => y
  | _+2,_ => D.face i true y

include h in
theorem selectedV7104TwoLine (i : Nat) (x y : X) (k : SelectedV7104Match D i x y) :
    SelectedV7104Line D i (selectedV7104Two D i x y) := by
  have H := h.laws (i+1)
  have par (a b : Bool) (z : X) : D.face i a (D.face i b z) = D.face i b z :=
    H.parallel (Fin.last i) a b z
  have src : D.face i false (D.mul i x y) = D.face i false x := H.src (Fin.last i) x y k
  have tgt : D.face i true (D.mul i x y) = D.face i true y := H.tgt (Fin.last i) x y k
  have left (z : X) : D.mul i (D.face i false z) z = z := H.left (Fin.last i) z
  have right (z : X) : D.mul i z (D.face i true z) = z := H.right (Fin.last i) z
  have unit (c : Bool) (z : X) : D.mul i (D.face i c z) (D.face i c z) = D.face i c z :=
    (congrArg (D.mul i (D.face i c z)) (par true c z).symm).trans (right _)
  have l := left (D.mul i x y)
  have r := right (D.mul i x y)
  rw [src] at l
  rw [tgt] at r
  have m := left y
  unfold SelectedV7104Match at k
  rw [← k] at m
  constructor
  · rintro (_|(_|a)) (_|(_|b)) p <;> first | omega | rfl | exact par _ _ _ | exact src | exact k.symm
  · rintro (_|(_|a)) (_|(_|b)) p <;> first | omega | rfl | exact par _ _ _ | exact tgt
  · rintro (_|(_|a)) (_|(_|b)) (_|(_|c)) p q <;>
      first | omega | rfl | exact left _ | exact right _ | exact unit _ _ | exact m | exact l | exact r

include h in
theorem selectedV7104Axis (i : Fin n) (f : SelectedV7104Span → X)
    (p : SelectedV7104Line D i.val f) :
    ∃ z : SelectedV7104Grid D n, ∀ t, z.lab (Function.update (fun _ => selectedV7104Whole) i t) = f t := by
  classical
  have aux (S : Finset (Fin n)) (e : i ∉ S) : ∃ g : SelectedV7104Box n → X,
      (∀ t, g (Function.update (fun _ => selectedV7104Whole) i t) = f t) ∧
      (∀ b (j : Fin n), j ∉ insert i S → ∀ t, g (Function.update b j t) = g b) ∧
      ∀ b (j : Fin n), j ∈ insert i S → SelectedV7104Line D j.val (fun t => g (Function.update b j t)) := by
    induction S using Finset.induction_on with
    | empty =>
      refine ⟨fun b => f (b i),fun _ => by simp only [Function.update_self],?_,?_⟩
      · intro b j q t
        have a : i ≠ j := fun w => q (Finset.mem_insert.mpr (Or.inl w.symm))
        simp only [Function.update_of_ne a]
      · intro b j q
        have a : j = i := by simpa using q
        subst j
        simp only [Function.update_self]
        exact p
    | @insert j S hj ih =>
      have ne : i ≠ j := fun w => e (Finset.mem_insert.mpr (Or.inl w))
      obtain ⟨g,u,w,l⟩ := ih (fun d => e (Finset.mem_insert_of_mem d))
      have a : j ∉ insert i S := by simp [Ne.symm ne,hj]
      refine ⟨fun b => selectedV7104Mask D j.val (b j) (g b),?_,?_,?_⟩
      · intro t
        simp only [Function.update_of_ne (Ne.symm ne),u]
        rfl
      · intro b k q t
        simp only [Finset.mem_insert,not_or] at q
        have r : k ∉ insert i S := by simp [q.1,q.2.2]
        simp only [w b k r t,Function.update_of_ne (Ne.symm q.2.1)]
      · intro b k q
        by_cases d : j = k
        · subst k
          simp only [Function.update_self,w b _ a]
          exact selectedV7104Tiny D h _ _
        · have r : k ∈ insert i S := by
            simp only [Finset.mem_insert] at q ⊢
            exact q.imp_right (fun s => s.resolve_left (Ne.symm d))
          simp only [Function.update_of_ne d]
          exact selectedV7104MaskLine D h _ _ (fun z => d (Fin.ext z)) (b j) (l b k r)
  obtain ⟨g,u,_,l⟩ := aux (Finset.univ.erase i) (by simp)
  exact ⟨⟨g,fun b j => l b j (by by_cases e : j = i <;> simp [e])⟩,u⟩

variable (E : SelectedV7102Ops Y) (F : X → Y)
def SelectedV7104Action :=
  ∀ (n : Nat) (z : SelectedV7104Nerve D (fun _ : Fin n => 2)),
    ∃ w : SelectedV7104Nerve E (fun _ : Fin n => 2), ∀ b, w.val.lab b = F (z.val.lab b)

theorem selectedV7104Map (p : SelectedV7102Map D E F) : SelectedV7104Action D E F := by
  intro n z
  let w : SelectedV7104Grid E n := {
    lab := fun b => F (z.val.lab b)
    line := by
      intro b i
      have l := z.val.line b i
      constructor
      · intro a d q
        exact (p.face i.val false _).symm.trans (congrArg F (l.src a d q))
      · intro a d q
        exact (p.face i.val true _).symm.trans (congrArg F (l.tgt a d q))
      · intro a d c q r
        exact (p.mul i.val _ _ ((l.tgt a d q).trans (l.src d c r).symm)).symm.trans
          (congrArg F (l.comp a d c q r)) }
  exact ⟨⟨w,selectedV7104Ext E (fun b => congrArg F (congrArg (fun t => t.lab b) z.property))⟩,fun _ => rfl⟩

include h in
theorem selectedV7104Probe (p : SelectedV7104Action D E F) (i : Nat) (f : SelectedV7104Span → X)
    (l : SelectedV7104Line D i f) :
    ∃ g, SelectedV7104Line E i g ∧ ∀ s : SelectedV7104Span, s.hi ≤ 2 → g s = F (f s) := by
  obtain ⟨z,q⟩ := selectedV7104Axis D h (Fin.last i) f l
  let m := fun _ : Fin (i+1) => 2
  let c := selectedV7104Clamp m
  let u : SelectedV7104Nerve D m := ⟨selectedV7104Restrict D c z,by
    apply selectedV7104Ext
    intro b
    change z.lab (selectedV7104BoxMap c (selectedV7104BoxMap c b)) = z.lab (selectedV7104BoxMap c b)
    apply congrArg z.lab
    funext j
    simp [c,selectedV7104BoxMap,selectedV7104Clamp]⟩
  obtain ⟨w,r⟩ := p (i+1) u
  let b := fun _ : Fin (i+1) => selectedV7104Whole
  refine ⟨fun s => w.val.lab (Function.update b (Fin.last i) s),w.val.line b (Fin.last i),?_⟩
  intro s e
  dsimp only
  rw [r]
  change F (z.lab (selectedV7104BoxMap c (Function.update b (Fin.last i) s))) = _
  have t : selectedV7104BoxMap c b = b := rfl
  rw [selectedV7104Update,t]
  have d : (⟨c.act (Fin.last i) s.lo,c.act (Fin.last i) s.hi,c.mono _ s.valid⟩ : SelectedV7104Span) = s := by
    have a := s.valid.trans e
    simp only [c,m,selectedV7104Clamp,min_eq_left a,min_eq_left e]
  rw [d]
  exact congrArg F (q s)

include h in
theorem selectedV7104Reconstruction :
    SelectedV7104Action D E F ↔ SelectedV7102Map D E F := by
  refine ⟨fun p => ?_,selectedV7104Map D E F⟩
  constructor
  · intro i c x
    obtain ⟨g,l,w⟩ := selectedV7104Probe D h E F p i _ (selectedV7104Tiny D h i x)
    cases c with
    | false =>
      have e := l.src 0 1 (by decide)
      rw [w ⟨0,1,by decide⟩ (by decide),w ⟨0,0,by decide⟩ (by decide)] at e
      exact e.symm
    | true =>
      have e := l.tgt 0 1 (by decide)
      rw [w ⟨0,1,by decide⟩ (by decide),w ⟨1,1,by decide⟩ (by decide)] at e
      exact e.symm
  · intro i x y k
    obtain ⟨g,l,w⟩ := selectedV7104Probe D h E F p i _ (selectedV7104TwoLine D h i x y k)
    have e := l.comp 0 1 2 (by decide) (by decide)
    rw [w ⟨0,1,by decide⟩ (by decide),w ⟨1,2,by decide⟩ (by decide),w ⟨0,2,by decide⟩ (by decide)] at e
    exact e.symm
end Reconstruction


section Slice
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable {i k : Nat} {f g : SelectedV7104Span → X}
def selectedV7104Splice (i k : Nat) (f g : SelectedV7104Span → X) (s : SelectedV7104Span) :=
  if a : s.hi ≤ k then f s else if b : k ≤ s.lo then g s else
    D.mul i (f ⟨s.lo,k,by omega⟩) (g ⟨k,s.hi,by omega⟩)

theorem selectedV7104Before (s : SelectedV7104Span) (p : s.hi ≤ k) :
    selectedV7104Splice D i k f g s = f s := dif_pos p

theorem selectedV7104After (e : f ⟨k,k,le_rfl⟩ = g ⟨k,k,le_rfl⟩)
    (s : SelectedV7104Span) (p : k ≤ s.lo) : selectedV7104Splice D i k f g s = g s := by
  by_cases q : s.hi ≤ k
  · have w : s = ⟨k,k,le_rfl⟩ := by
      rcases s with ⟨a,b,u⟩
      change k ≤ a at p
      change b ≤ k at q
      simp only [SelectedV7104Span.mk.injEq]
      omega
    rw [selectedV7104Before D _ q,w]
    exact e
  · simp only [selectedV7104Splice,dif_neg q,dif_pos p]

variable (l : SelectedV7104Line D i f) (r : SelectedV7104Line D i g)
  (e : f ⟨k,k,le_rfl⟩ = g ⟨k,k,le_rfl⟩)

include h l r e in
theorem selectedV7104Cross (a b : Nat) (p : a ≤ k) (q : k ≤ b) :
    selectedV7104Splice D i k f g ⟨a,b,p.trans q⟩ = D.mul i (f ⟨a,k,p⟩) (g ⟨k,b,q⟩) := by
  by_cases u : b ≤ k
  · have d := Nat.le_antisymm u q
    subst b
    rw [selectedV7104Before D (k := k) ⟨a,k,p⟩ le_rfl,← e]
    exact ((h.laws (i+1)).right (Fin.last i) (f ⟨a,k,p⟩)).symm.trans
      (congrArg (D.mul i (f ⟨a,k,p⟩)) (l.tgt _ _ p))
  by_cases v : k ≤ a
  · have d := Nat.le_antisymm p v
    subst a
    rw [selectedV7104After D e ⟨k,b,q⟩ le_rfl,e]
    exact ((h.laws (i+1)).left (Fin.last i) (g ⟨k,b,q⟩)).symm.trans
      (congrArg (fun t => D.mul i t (g ⟨k,b,q⟩)) (r.src _ _ q))
  · simp only [selectedV7104Splice,dif_neg u,dif_neg v]

include h l r e in
theorem selectedV7104SpliceLine : SelectedV7104Line D i (selectedV7104Splice D i k f g) := by
  have H := h.laws (i+1)
  have m (a b : Nat) (p : a ≤ k) (q : k ≤ b) :
      D.face i true (f ⟨a,k,p⟩) = D.face i false (g ⟨k,b,q⟩) :=
    (l.tgt a k p).trans (e.trans (r.src k b q).symm)
  have L := fun (s : SelectedV7104Span) (p : s.hi ≤ k) =>
    selectedV7104Before D (i := i) (f := f) (g := g) s p
  have R := selectedV7104After D (i := i) e
  have C := selectedV7104Cross D h l r e
  constructor
  · intro a b p
    rcases le_total b k with u|u
    · rw [L _ u,L _ (p.trans u),l.src]
    rcases le_total k a with v|v
    · rw [R _ v,R _ v,r.src]
    rw [C a b v u,L _ v]
    exact (H.src (Fin.last i) _ _ (m a b v u)).trans (l.src a k v)
  · intro a b p
    rcases le_total b k with u|u
    · rw [L _ u,L _ u,l.tgt]
    rcases le_total k a with v|v
    · rw [R _ v,R _ (v.trans p),r.tgt]
    rw [C a b v u,R _ u]
    exact (H.tgt (Fin.last i) _ _ (m a b v u)).trans (r.tgt k b u)
  · intro a b c p q
    rcases le_total c k with u|u
    · rw [L _ (q.trans u),L _ u,L _ u,l.comp]
    rcases le_total k a with v|v
    · rw [R _ v,R _ (v.trans p),R _ v,r.comp]
    rw [C a c v u]
    rcases le_total b k with w|w
    · rw [L _ w,C b c w u,← l.comp a b k p w]
      exact (H.assoc (Fin.last i) _ _ _ ((l.tgt a b p).trans (l.src b k w).symm) (m b c w u)).symm
    · rw [C a b v w,R _ w,← r.comp k b c w q]
      exact H.assoc (Fin.last i) _ _ _ (m a b v w) ((r.tgt k b w).trans (r.src b c q).symm)
end Slice

section Strong
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
variable {j : Fin n} {k : Nat} (x y : SelectedV7104Grid D n)

def selectedV7104Ray (x : SelectedV7104Grid D n) (b : SelectedV7104Box n) (i : Fin n)
    (s : SelectedV7104Span) := x.lab (Function.update b i s)

def selectedV7104Pasting (j : Fin n) (k : Nat) (b : SelectedV7104Box n) :=
  selectedV7104Splice D j.val k (selectedV7104Ray D x b j) (selectedV7104Ray D y b j) (b j)

def SelectedV7104Agree (j : Fin n) (k : Nat) :=
  ∀ b : SelectedV7104Box n, selectedV7104Ray D x b j ⟨k,k,le_rfl⟩ =
    selectedV7104Ray D y b j ⟨k,k,le_rfl⟩

theorem selectedV7104PastLeft (b : SelectedV7104Box n) (p : (b j).hi ≤ k) :
    selectedV7104Pasting D x y j k b = x.lab b := by
  unfold selectedV7104Pasting
  rw [selectedV7104Before D (b j) p]
  unfold selectedV7104Ray
  rw [Function.update_eq_self]

theorem selectedV7104PastRight (e : SelectedV7104Agree D x y j k)
    (b : SelectedV7104Box n) (p : k ≤ (b j).lo) :
    selectedV7104Pasting D x y j k b = y.lab b := by
  unfold selectedV7104Pasting
  rw [selectedV7104After D (e b) (b j) p]
  unfold selectedV7104Ray
  rw [Function.update_eq_self]

include h in
theorem selectedV7104ProductLine {i d : Nat} (ne : i ≠ d) (f g : SelectedV7104Span → X)
    (a : SelectedV7104Line D d f) (b : SelectedV7104Line D d g)
    (p : ∀ s, SelectedV7104Match D i (f s) (g s)) :
    SelectedV7104Line D d (fun s => D.mul i (f s) (g s)) := by
  constructor
  · intro u v l
    exact (selectedV7104Boundary D h _ _ ne false _ _ (p _)).trans
      (congrArg₂ (D.mul i) (a.src u v l) (b.src u v l))
  · intro u v l
    exact (selectedV7104Boundary D h _ _ ne true _ _ (p _)).trans
      (congrArg₂ (D.mul i) (a.tgt u v l) (b.tgt u v l))
  · intro u v w l r
    exact (selectedV7104Exchange D h _ _ ne _ _ _ _ (p _) (p _)
      ((a.tgt u v l).trans (a.src v w r).symm) ((b.tgt u v l).trans (b.src v w r).symm)).trans
      (congrArg₂ (D.mul i) (a.comp u v w l r) (b.comp u v w l r))

def selectedV7104Paste (e : SelectedV7104Agree D x y j k) : SelectedV7104Grid D n where
  lab := selectedV7104Pasting D x y j k
  line b i := by
    by_cases eq : i = j
    · subst i
      have u : (fun s => selectedV7104Pasting D x y j k (Function.update b j s)) =
          selectedV7104Splice D j.val k (selectedV7104Ray D x b j) (selectedV7104Ray D y b j) := by
        funext s
        have v (t : SelectedV7104Grid D n) :
            selectedV7104Ray D t (Function.update b j s) j = selectedV7104Ray D t b j := by
          funext r
          unfold selectedV7104Ray
          rw [Function.update_idem]
        simp only [selectedV7104Pasting,Function.update_self,v]
      rw [u]
      exact selectedV7104SpliceLine D h (x.line b j) (y.line b j) (e b)
    have a := Ne.symm eq
    by_cases l : (b j).hi ≤ k
    · have u := fun s => selectedV7104PastLeft D x y (j := j) (k := k)
        (Function.update b i s) (by rwa [Function.update_of_ne a])
      simp only [u]
      exact x.line b i
    by_cases r : k ≤ (b j).lo
    · have u := fun s => selectedV7104PastRight D x y e
        (Function.update b i s) (by rwa [Function.update_of_ne a])
      simp only [u]
      exact y.line b i
    let L : SelectedV7104Span := ⟨(b j).lo,k,by omega⟩
    let R : SelectedV7104Span := ⟨k,(b j).hi,by omega⟩
    have swap (s t : SelectedV7104Span) :
        Function.update (Function.update b i s) j t = Function.update (Function.update b j t) i s := by
      funext m
      by_cases u : m = i
      · subst m; simp [eq]
      by_cases v : m = j
      · subst m; simp [a]
      simp [u,v]
    have u (s : SelectedV7104Span) :
        selectedV7104Pasting D x y j k (Function.update b i s) =
          D.mul j.val (selectedV7104Ray D x (Function.update b j L) i s)
            (selectedV7104Ray D y (Function.update b j R) i s) := by
      unfold selectedV7104Pasting
      rw [Function.update_of_ne a]
      simp only [selectedV7104Splice,dif_neg l,dif_neg r,selectedV7104Ray,swap,L,R]
    simp only [u]
    apply selectedV7104ProductLine D h (fun p => a (Fin.ext p)) _ _
      (x.line (Function.update b j L) i) (y.line (Function.update b j R) i)
    intro s
    unfold SelectedV7104Match
    rw [← swap,← swap]
    exact ((x.line (Function.update b i s) j).tgt _ _ L.valid).trans
      ((e _).trans ((y.line (Function.update b i s) j).src _ _ R.valid).symm)

include h in
theorem selectedV7104SegalIff :
    SelectedV7104Agree D x y j k ↔ ∃! z : SelectedV7104Grid D n,
      (∀ b : SelectedV7104Box n, (b j).hi ≤ k → z.lab b = x.lab b) ∧
      (∀ b : SelectedV7104Box n, k ≤ (b j).lo → z.lab b = y.lab b) := by
  constructor
  · intro e
    refine ⟨selectedV7104Paste D h x y e,
      ⟨selectedV7104PastLeft D x y,selectedV7104PastRight D x y e⟩,?_⟩
    rintro z ⟨l,r⟩
    apply selectedV7104Ext
    intro b
    by_cases u : (b j).hi ≤ k
    · exact (l b u).trans (selectedV7104PastLeft D x y b u).symm
    by_cases v : k ≤ (b j).lo
    · exact (r b v).trans (selectedV7104PastRight D x y e b v).symm
    let L : SelectedV7104Span := ⟨(b j).lo,k,by omega⟩
    let R : SelectedV7104Span := ⟨k,(b j).hi,by omega⟩
    have t := (z.line b j).comp _ _ _ L.valid R.valid
    change D.mul j.val (z.lab (Function.update b j L)) (z.lab (Function.update b j R)) =
      z.lab (Function.update b j (b j)) at t
    rw [Function.update_eq_self,l (Function.update b j L) (by simp [L]),r (Function.update b j R) (by simp [R])] at t
    exact t.symm.trans (selectedV7104Cross D h (x.line b j) (y.line b j) (e b) _ _ L.valid R.valid).symm
  · rintro ⟨z,⟨l,r⟩,_⟩ b
    exact (l (Function.update b j ⟨k,k,le_rfl⟩) (by simp)).symm.trans
      (r (Function.update b j ⟨k,k,le_rfl⟩) (by simp))
end Strong

section Finite
variable (D : SelectedV7102Ops X) (h : SelectedV7102Strict D)
include h in
theorem selectedV7104FiniteIff {m : Fin n → Nat} (x y : SelectedV7104Nerve D m)
    (j : Fin n) (k : Nat) (bound : k ≤ m j) :
    SelectedV7104Agree D x.val y.val j k ↔ ∃! z : SelectedV7104Nerve D m,
      (∀ b : SelectedV7104Box n, (b j).hi ≤ k → z.val.lab b = x.val.lab b) ∧
      (∀ b : SelectedV7104Box n, k ≤ (b j).lo → z.val.lab b = y.val.lab b) := by
  constructor
  · intro e
    obtain ⟨z,⟨l,r⟩,u⟩ := (selectedV7104SegalIff D h x.val y.val).mp e
    have fixed : selectedV7104Restrict D (selectedV7104Clamp m) z = z := by
      apply u
      constructor
      · intro b p
        exact (l (selectedV7104BoxMap (selectedV7104Clamp m) b)
          ((min_le_left _ _).trans p)).trans (congrArg (fun t => t.lab b) x.property)
      · intro b p
        exact (r (selectedV7104BoxMap (selectedV7104Clamp m) b)
          (le_min p bound)).trans (congrArg (fun t => t.lab b) y.property)
    exact ⟨⟨z,fixed⟩,⟨l,r⟩,fun t v => Subtype.ext (u t.val v)⟩
  · rintro ⟨z,⟨l,r⟩,_⟩ b
    exact (l (Function.update b j ⟨k,k,le_rfl⟩) (by simp)).symm.trans
      (r (Function.update b j ⟨k,k,le_rfl⟩) (by simp))
end Finite

#print axioms selectedV7104Lists
#print axioms selectedV7104Pack
#print axioms selectedV7104Transport
#print axioms selectedV7104Arrows
#print axioms selectedV7104Res
#print axioms selectedV7104Fiber
#print axioms SelectedV7104Letter
#print axioms selectedV7104Move
#print axioms selectedV7104Letters
#print axioms selectedV7104Forget
#print axioms SelectedV7104Compatible
#print axioms selectedV7104Effective
#print axioms selectedV7104UnitBarrier
#print axioms selectedV7104NoExtension
#print axioms selectedV7104RootBarrier
#print axioms SelectedV7104Match
#print axioms selectedV7104Boundary
#print axioms selectedV7104Exchange
#print axioms SelectedV7104Span
#print axioms SelectedV7104Box
#print axioms selectedV7104Put
#print axioms SelectedV7104Line
#print axioms SelectedV7104Grid
#print axioms selectedV7104Ext
#print axioms SelectedV7104Order
#print axioms selectedV7104BoxMap
#print axioms selectedV7104Update
#print axioms selectedV7104Restrict
#print axioms selectedV7104Functorial
#print axioms selectedV7104Identity
#print axioms selectedV7104Clamp
#print axioms SelectedV7104Nerve
#print axioms selectedV7104Pull
#print axioms SelectedV7104Seam
#print axioms selectedV7104Left
#print axioms selectedV7104Right
#print axioms selectedV7104Parallel
#print axioms selectedV7104Glue
#print axioms selectedV7104Segal
#print axioms selectedV7104FiniteSegal
#print axioms selectedV7104Whole
#print axioms selectedV7104Mask
#print axioms selectedV7104Tiny
#print axioms selectedV7104Commute
#print axioms selectedV7104MaskLine
#print axioms SelectedV7104Cube
#print axioms selectedV7104Eval
#print axioms selectedV7104Realize
#print axioms selectedV7104Detect
#print axioms selectedV7104Equiv
#print axioms SelectedV7104Tile
#print axioms selectedV7104Read
#print axioms selectedV7104Five
#print axioms selectedV7104NoFill
#print axioms selectedV7104Directed
#print axioms selectedV7104Two
#print axioms selectedV7104TwoLine
#print axioms selectedV7104Axis
#print axioms SelectedV7104Action
#print axioms selectedV7104Map
#print axioms selectedV7104Probe
#print axioms selectedV7104Reconstruction
#print axioms selectedV7104Splice
#print axioms selectedV7104Before
#print axioms selectedV7104After
#print axioms selectedV7104Cross
#print axioms selectedV7104SpliceLine
#print axioms selectedV7104Ray
#print axioms selectedV7104Pasting
#print axioms SelectedV7104Agree
#print axioms selectedV7104PastLeft
#print axioms selectedV7104PastRight
#print axioms selectedV7104ProductLine
#print axioms selectedV7104Paste
#print axioms selectedV7104SegalIff
#print axioms selectedV7104FiniteIff
end
end KUOS.Architecture.QiC60SharedEdgeV7104
