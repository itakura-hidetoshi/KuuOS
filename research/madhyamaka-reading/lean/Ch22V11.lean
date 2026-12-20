namespace Madhyamaka.Ch22V11

inductive Label where
  | empty | nonempty | both | neither

structure Context where
  fits : Label → Prop
  purpose : Prop
  independentGround : Prop

inductive Mode where
  | fixed | pedagogical

def Pedagogical (c : Context) (l : Label) : Prop := c.fits l ∧ c.purpose

def Fixed (c : Context) (_ : Label) : Prop := c.independentGround

inductive SampleFit : Label → Prop where
  | empty : SampleFit .empty

def Permitted (c : Context) (mode : Mode) (l : Label) : Prop :=
  match mode with
  | .fixed => Fixed c l
  | .pedagogical => Pedagogical c l

structure Event where
  spoken : Prop
  understood : Prop

def supported : Context := ⟨SampleFit, True, False⟩

def unsupported : Context := ⟨(fun _ => False), True, False⟩

theorem noFixedWithoutGround (c : Context) (h : ¬ c.independentGround) :
    ∀ l, ¬ Fixed c l := fun _ hf => h hf

theorem noPedagogyWithoutFit (c : Context) (l : Label) (h : ¬ c.fits l) :
    ¬ Pedagogical c l := fun hp => h hp.1

theorem noPedagogyWithoutPurpose (c : Context) (l : Label) (h : ¬ c.purpose) :
    ¬ Pedagogical c l := fun hp => h hp.2

theorem sameLabelDifferentMode : Permitted supported .pedagogical .empty ∧
    ¬ Permitted supported .fixed .empty :=
  ⟨⟨SampleFit.empty, True.intro⟩, fun h => h⟩

theorem noFixedDoesNotDeterminePedagogy :
    ∃ a b : Context, (∀ l, ¬ Fixed a l) ∧ (∀ l, ¬ Fixed b l) ∧
      Pedagogical a .empty ∧ ¬ Pedagogical b .empty :=
  ⟨supported, unsupported, fun _ h => h, fun _ h => h,
    sameLabelDifferentMode.1, fun h => h.1⟩

theorem supportedDoesNotLicenseAll : ¬ Pedagogical supported .nonempty := by
  intro h
  have hf : SampleFit .nonempty := h.1
  cases hf

theorem permittedNotEffective :
    ∃ e : Event, Permitted supported .pedagogical .empty ∧ e.spoken ∧ ¬ e.understood :=
  ⟨⟨True, False⟩, sameLabelDifferentMode.1, True.intro, fun h => h⟩

theorem nonAssertionNotContentNegation
    (truth : Label → Prop) (h : truth .empty) :
    (¬ Permitted supported .fixed .empty) ∧ truth .empty :=
  ⟨sameLabelDifferentMode.2, h⟩

#print axioms noFixedWithoutGround
#print axioms noPedagogyWithoutFit
#print axioms noPedagogyWithoutPurpose
#print axioms sameLabelDifferentMode
#print axioms noFixedDoesNotDeterminePedagogy
#print axioms supportedDoesNotLicenseAll
#print axioms permittedNotEffective
#print axioms nonAssertionNotContentNegation

end Madhyamaka.Ch22V11
