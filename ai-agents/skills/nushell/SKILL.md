---
name: nushell
description: Conventions for writing and refactoring Nushell code so it is lint-clean and easy to read. Use whenever writing, editing, reviewing or refactoring Nushell (.nu files, `nu -c`, or Nushell embedded in bash heredocs / CI YAML), or when the user mentions nu-lint.
---

# Nushell

Write Nushell that passes nu-lint with the user's config and that a reader understands without
running it. Prefer making the code clearer over adding comments.

## Lint

- Config: `~/.config/nu-lint.toml` (in dotfiles: `nu-lint/.config/nu-lint.toml`). nu-lint finds it
  automatically; read it first, since rules turned off there are deliberate.
- Run `nu-lint -f compact <file-or-dir>` after every change and aim for **0 violations**. For
  Nushell embedded in another file (YAML, heredoc), extract the script to a temp `.nu` file or pipe
  it with `nu-lint --stdin`.
- Fix the code rather than suppressing. Suppress only when the rule doesn't fit, with a reason:
  - one line: `# nu-lint-ignore: <rule>` on the line before;
  - findings reported for the whole file at 1:1 (e.g. `dont_mix_different_effects` in a top-level
    script that must read files, write files and print): `# nu-lint-ignore-file: <rule>`. A
    line-level ignore does not cover these.
- Before suppressing or turning a rule off, read `nu-lint rules explain <rule>`. Don't change the
  user's config without asking.

## Explicit returns

nu-lint doesn't check this; it is the user's convention.

- Every `def` that returns a value ends with `return`:
  ```nu
  def purlkey []: string -> string { return ($in | str replace --regex '[?#].*$' '') }

  def package-refs []: record -> record {
    return (
      $in.components? | default []
      | where ($it.purl? | is-not-empty)
      | reduce --fold {} {|component, refs| $refs | upsert $component.purl $component."bom-ref" }
    )
  }
  ```
- When the input comes from the pipeline, write `$in` explicitly: `return ($in | uniq --repeated)`.
- Exceptions: one-expression closures passed to `each`, `where`, `reduce`, `update`…
  (`{|c| $c.name }`), and functions returning `nothing`.

## Structure

- **One function per job.** Keep the top-level script a short summary of what happens; put
  each piece of work in a named function. A `match` on the case is often clearer than chained `if`s:
  ```nu
  match $type {
    'cyclonedx' => { import-cyclonedx $path $out }
    'rootfs' => { make-binaries-executable $path; trivy-sbom $type $path $out }
    _ => { trivy-sbom $type $path $out }
  }
  ```
- **Happy path with early returns.** By default, handle edge cases first with
  `if … { return … }` (or `error make`) and keep the main logic unindented, rather than nesting
  `if`/`else`. Use `if`/`else` when both branches are equally normal, e.g. choosing a value.
  ```nu
  if ($duplicates | is-empty) { return $sbom }
  let pruned = …
  ```
- **Treat every iteration the same.** Avoid special-casing the first iteration when the general
  path gives the same result.
- **Pass state as parameters, not captured `mut`.** Closures can't capture `mut` variables; instead
  of `let k = $keep` workarounds, give the function a parameter (`def remove-duplicates [known: record]`).
- **Name intermediate results** (`let children = …`, `let groups = …`) instead of one long line with
  nested parentheses and recursion inline.
- **Type every signature**, input and output: `def f [path: path]: nothing -> nothing`. Use `path`
  for file parameters (`string_param_as_path`); declare `nothing -> nothing` rather than leaving it
  out (`missing_output_type`).

## Naming

- Descriptive names: `component`, `dep`, `file`, `known`, `pruned_files`, `not_executable`, never
  `c`, `d`, `k`, `acc`, `it2`.
- Name magic values as constants, with a comment saying what they are. Compare bytes as bytes:
  ```nu
  const ELF_MAGIC = 0x[7F 45 4C 46]   # \x7FELF: Linux executables and libraries
  const PE_MAGIC = 0x[4D 5A]          # MZ: Windows executables and DLLs

  def is-binary []: path -> bool {
    let start = open --raw $in | first 4
    return (($start | bytes starts-with $ELF_MAGIC) or ($start | bytes starts-with $PE_MAGIC))
  }
  ```
  not `(open --raw $f | first 4 | encode hex) =~ '^(7F454C46|4D5A)'`.
- If needed for clarity, a predicate gets a question name (`is-binary`, `is_duplicate`) so call sites read as sentences:
  `if ($file | is-binary) { … }`.

## Comments

- Say **why** the code exists, not what each command does. Give a short before/after example for
  data transformations: `# [war{components: [a, b]}] -> [war, a, b]`.
- Explain a non-obvious choice where it is made, e.g. why `reduce` instead of `flatten`.
- Keep comments short; if a block needs a long explanation, restructure it first.

## Errors

- Functions raise errors with `error make {msg: …}`; don't `exit` inside a function
  (`exit_only_in_main`). The top level catches and reports once:
  ```nu
  try {
    main-work
  } catch {|err|
    print --stderr $"error: ($err.msg)"
    exit 1
  }
  ```
- Error output goes to stderr (`print --stderr`, `errors_to_stderr`).

## Idioms (all from nu-lint findings)

| Instead of                               | Write                                               | Rule                                                       |
| ---------------------------------------- | --------------------------------------------------- | ---------------------------------------------------------- |
| `$env \| get --optional X \| default ''` | `$env.X?`, then `is-empty` / `compact --empty`      | `default_empty_masks_missing`                              |
| `$x \| get --optional field`             | `$x.field?`                                         | `get_optional_to_cell_path`                                |
| `$record \| get $dynamic_key`            | `$record \| get --optional $dynamic_key`            | `unsafe_dynamic_record_access`                             |
| `$list \| get 0`                         | `$list.0?` or `($pipeline).0?`                      | `unchecked_get_index`                                      |
| `split row '-' \| get 1`                 | `parse '{prio}-{src}-{rest}'`                       | `split_row_get_inline`, `split_first_to_parse`             |
| `where $it != ''`                        | `compact --empty`                                   | `where_not_empty_to_compact`                               |
| `where {\|c\| $c.ref not-in $x }`        | `where ref not-in $x` (use `$it.` only when needed) | `where_closure_drop_parameter`, `omit_it_in_row_condition` |
| `each { … } \| ignore` for side effects  | `for item in $list { … }`                           | `each_nothing_to_for_loop`                                 |
| `{a: 1, b: …long…}` on one line          | one field per line                                  | `wrap_wide_records`                                        |

## Gotchas

- A line starting with `++` (continuing a list expression) is parsed as an external command: wrap
  the whole expression in parentheses.
- `str downcase` is deprecated: `str lowercase`.

## Nushell embedded in bash / CI YAML

- Run it as `nu --no-config-file /dev/stdin <<'NU' … NU`. The quoted `'NU'` stops bash expansion;
  `--no-config-file` ignores the machine's config.
- Pass inputs as environment variables (`$env.X`), never by templating values into the script.
- Azure DevOps: never write `$(` in the script (macro syntax); `##vso[...]` logging commands work
  from stdout and stderr; stderr doesn't fail a Bash step unless `failOnStderr: true`.
- Check the Nushell version on the target (agent image, CI) and test with that version: syntax and
  commands change between releases.

## Verify

1. `nu-lint` shows 0 violations (or only justified suppressions).
2. Run the changed code on real inputs, including error cases and exit codes, with the target
   Nushell version.
3. For refactors, compare output before and after on the same inputs; behaviour must not change
   unless intended.
