# JSON

We read JSON into our own types with the package `json`, and write it with `std.Json`. A type that is read has both:

```blood
@derive(std.Json, json.Read)
pub struct Example { name: str, size: u64 = 0 }

let read = json.decode<Example>(text)?
let text = std.json.encode(read)
```

Never read with `std.json.decode`. `scripts/check.sh` fails on it.

## Why

`std.Json` makes a whole reader for each type. In the server for Linux on x86-64 that was about 1.3 of 9.5 MB, for 212 types, and each new field added to it. `json.Read` makes only a list of the fields and one step for each; all the rest is in the program once. For numbers, see [the budget of the server](client-server.md).

## What it does

- It takes and refuses the same as `std.Json`: missing fields get their default, unknown fields are skipped, and a key that is there twice, a number out of range, broken UTF-8 and more than 128 levels are refused.
- An error is the same `std.json.Bad`, with the same place. For an unknown name of an enum, or a field that its variant lacks, that is where the value begins. Up to Blood 0.0.26 it was before the spaces in front of it. Where `std.Json` names no field, such as in broken JSON inside an enum, ours does. So [names from a newer version](storage.md) work the same.
- One known difference: with a wrong value and, after it, a field that is there twice, ours names the wrong value and `std.Json` can name the field. Both refuse the text. `json.compare` lets that pass, and nothing else of the kind.
- It reads once from start to end and keeps no second copy of the text.
- `json.Reading` keeps the first mistake and then reads nothing more, so a reader can't fail and needs no code after each step to hand a mistake up. Whoever calls it looks for the mistake once at the end. An `impl json.Read` of its own sets `r.bad` and returns any value.
- `json.compare` runs both readers over texts, their beginnings and random damage. The tests of `json` and `protocol` do that for everything on the wire. A new command is in there once `commands()` in the protocol's tests has it, and a new parameter type once `reading_tests.blood` names it.

## Limits

- At most 64 fields in a struct or a variant, and 64 variants in an enum. More is refused when building.
- A type of its own that `std.Json` can't derive needs `impl json.Read`, as the ones for `Map` and numbers in `packages/json/read.blood`.
- A field with JSON as it is needs both marks: `@std.Json(raw) @json.Read(raw: true) json: str`.
- For JSON whose form isn't ours, such as a provider's answer, use `std.json.Doc` and take out what is needed.
