# editor-defaults

Shared editor defaults for indentation and whitespace, with per-language overrides kept in a single JSON file. Point your editor at `.editorconfig` and keep the override map next to it.

```sh
$ ./scripts/ec-render.sh go
[*.go]
indent_style = tab
indent_size = 4
end_of_line = lf
charset = utf-8
trim_trailing_whitespace = true
insert_final_newline = true
```

## How it works

`.editorconfig` holds the directives editors read directly: charset, line endings, final newline, trailing whitespace, and indentation. Every section starts from the `[*]` block and overrides only what the language needs.

`config/editor-defaults.json` is the same policy in flat dotted keys. `scripts/ec-render.sh` resolves a language by looking up `languages.<ext>.<property>` first and falling back to `defaults.<property>`, which keeps the two files honest when a language is added.

`scripts/ec-lint.sh` checks the pair: the JSON parses, `root = true` is the first directive, no section header appears twice, no tab indentation sneaks in, and every language override carries both `indent_style` and `indent_size`.

## Options

| Script | Argument | Default | Purpose |
| --- | --- | --- | --- |
| `scripts/ec-lint.sh` | config path | `config/editor-defaults.json` | JSON override map |
| `scripts/ec-lint.sh` | editorconfig path | `.editorconfig` | file to inspect |
| `scripts/ec-render.sh` | extension | required | language key, e.g. `py` or `go` |
| `scripts/ec-render.sh` | config path | `config/editor-defaults.json` | JSON override map |

Exit codes: `0` clean, `1` failed checks, `2` missing input file, `3` unknown extension.

## Output

Rendering `py` shows the merged view, including keys that exist only as a language override:

```sh
$ ./scripts/ec-render.sh py
[*.py]
indent_style = space
indent_size = 4
end_of_line = lf
charset = utf-8
trim_trailing_whitespace = true
insert_final_newline = true
max_line_length = 100
```

## Project layout

```
.editorconfig                directives editors read directly
config/editor-defaults.json  flat dotted override map
scripts/ec-lint.sh           consistency checks for the pair
scripts/ec-render.sh         resolve one section from the map
tests/run_tests.sh           exercises both scripts
```

## Development and tests

```sh
./tests/run_tests.sh
```

The harness runs the linter on the real tree, renders `go`, `py`, and `md`, and lints a temporary copy with the root marker removed to confirm the failure path.

## Limitations

The renderer reads the flat JSON with `grep`, so it expects one key per line and string values. Nested objects and numeric values are not supported on purpose; the file stays greppable.

## License

MIT. See `LICENSE`.
