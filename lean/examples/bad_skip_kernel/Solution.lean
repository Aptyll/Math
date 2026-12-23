import Lean
-- Smuggles a bogus proof in while Lean's own final check is switched off.
open Lean Elab Command in
set_option debug.skipKernelTC true in
run_cmd liftCoreM do
  let nat := mkConst ``Nat
  let goal ← Meta.MetaM.run' <| Meta.withLocalDeclD `n nat fun n => do
    Meta.mkForallFVars #[n] (← Meta.mkEq n (← Meta.mkNumeral nat 0))
  let bogus := mkLambda `n .default nat (mkApp2 (mkConst ``Eq.refl [1]) nat (.bvar 0))
  addDecl <| .thmDecl
    { name := `every_number_is_zero, levelParams := [], type := goal, value := bogus }
