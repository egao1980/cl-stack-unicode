# cl-stack-unicode

[`unicode-protocol`](https://github.com/egao1980/unicode-protocol) with the best backend this Lisp and platform have. Depend on this system, not on a backend.

```lisp
(asdf:load-system "cl-stack-unicode")
(stack-unicode:default-unicode-backend)   ; #<ICU-BACKEND> on SBCL / CCL / ECL / Miser with ICU natives
(stack-unicode:casefold "Straße")         ; "strasse"
(stack-unicode:idna-name-to-ascii "bücher.de")
```

## Order

The stack's order for a default backend: a cl-stack backend, then the implementation's own tables, then pure Lisp.

| Lisp / platform | Loaded | Chosen |
|---|---|---|
| SBCL, CCL, ECL, Miser on macOS arm64, Linux x86-64 / arm64, Windows x86-64 (cl-stack-icu natives) | `unicode-backend-icu` | ICU4C (tier `:cl-stack`) |
| ABCL | `unicode-backend-icu4j` | ICU4J (tier `:cl-stack`) |
| SBCL elsewhere | `unicode-backend-sbcl` + `unicode-backend-cl-unicode` | SBCL's tables (`:native`); IDNA from cl-unicode |
| any other Lisp | `unicode-backend-cl-unicode` | pure Lisp (`:pure-lisp`) |

The `.asd` chooses what to load with feature expressions; [`unicode-protocol`](https://github.com/egao1980/unicode-protocol#choosing-a-backend-020) chooses among what is loaded, by tier and per capability, whatever the load order. `*unicode-backend-preference*` or `use-unicode-backend` override it.

With cl-repo the feature expressions are evaluated by the client's Lisp. Until [cl-repository#469](https://github.com/egao1980/cl-repository/issues/469) ships, `cl-repo test --lisp <other>` from an SBCL client installs SBCL's set: CCL / ECL / Miser on the ICU platforms are fine (same backend), ABCL and Lisps off those platforms miss their backend. CI runs the client on the target Lisp and is not affected.

## Tests

`cl-repo test`: which backend this Lisp gets, then the shared `unicode-protocol/conformance` suite against it.

## License

MIT
