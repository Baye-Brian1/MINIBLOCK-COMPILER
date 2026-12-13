# Parser test cases

These are parser-level cases. “Accept” means syntactically valid under `grammar.md`; name resolution and type-like checks are outside the parser. Invalid cases should produce a location-bearing syntax diagnostic. Add each as a separate input when the test harness exists.

| Case | Input | Expected |
|---|---|---|
| Minimal program | `begin call run end.` | Accept |
| Constants and variables | `const n = 4, m = 2; var x, y; begin x := n + m * 3; y := (x - 1) / 2 end.` | Accept; multiplication/division bind before addition/subtraction |
| Nested procedure block | `procedure outer; procedure inner; begin call inner end; begin call outer end.` | Accept; `outer` is declared in the program block and `inner` in `outer`'s block |
| Conditional | `begin if x <= 9 then x := x + 1 end.` | Accept |
| Loop and call | `begin while x <> 0 do call step end.` | Accept |
| Relational condition | `begin if (x + 1) >= y then call step end.` | Accept |
| Missing program period | `begin call run end` | Reject at end of input |
| Missing declaration semicolon | `var x begin x := 1 end.` | Reject at `begin` |
| Missing assignment expression | `begin x := ; end.` | Reject at `;` |
| Missing `then` | `begin if x = 1 call run end.` | Reject at `call` |
| Empty compound | `begin end.` | Reject: this grammar requires at least one statement |
| Unsupported `else` | `begin if x = 1 then call a else call b end.` | Reject; `else` is outside this version |

For the final automated suite, the harness should also check the parser return code and assert that an error message contains the correct line and column for malformed multi-line inputs.
