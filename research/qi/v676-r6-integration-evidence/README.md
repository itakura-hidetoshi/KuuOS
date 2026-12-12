# Qi v6.76 R6 — formal integration evidence

These append-only files preserve the fresh downloaded-byte audit performed before PR #3760. They are audit records of archived Lean executions, not a new Lean execution or mathematical authority.

The formal candidate is commit `50e126348a581b771c6a08ef4c51adbb51f5ee50`, based on `78697db8eae1471c7291e5d3c8d204175c529a73`, with expected merge tree `d1f9303f564da69af3b3d9681952a47230fe4779`.

- The readable summary binds exact source, archive, patch, runner, declarations, theorem and parent axiom audits, and corresponding olean observations.
- The two member manifests contain independently recomputed SHA-256 values for every independent and Sandbox archive member.
- `downloaded-bytes-audit-full.json.gz` contains the complete 7,731-check root audit report plus the recursive audit of all 10 distinct embedded ZIP archives (2,265 CRC entries). Its uncompressed SHA-256 is `f8f44919d3c435ba618b786ab34ee1050a1de493654cf5117ed125ee264463af`; compressed SHA-256 is `266bd5e6bb125760b654132c0cdfbfd08e52c7fe2d6b002a9f01098ecac60eb1`.
- `downloaded_bytes_audit.py` is the fixed audit implementation, not a CI bypass. Its isolated patch replay changes only a temporary directory.

The original independent ZIP is GitHub Actions Artifact `16612471927` from run `48962531673`; the embedded Sandbox is Artifact `16610249330`. Their original retention limits still apply. This Git commit preserves the audit records and manifests; it does not claim indefinite retention of the original ZIP or olean files.

For replay, place the script under an `audit_agent` directory in a new working directory, the downloaded independent ZIP named `qi-v676-r6-independent-16612471927.zip` in its parent, and the exact Git source as `QiC60StrictKuuHigherBifunctorObstructionV6_76.lean` beside the ZIP. Run only against the pinned inputs. A previous audit report is not evidence of a new execution. The summary records the initial auditor scope corrections without changing or suppressing historical proof logs.
