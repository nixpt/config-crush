# config.crush

Layered configuration for Crush programs, built on [toml.crush](../toml-crush)
and [schema.crush](../schema-crush): defaults, a TOML file, the environment and
the command line, with per-key provenance. Zero capabilities — the caller reads
the file and the environment and hands the text and maps in.

```crush
import config

let cfg = config.config_new()
config.config_layer(cfg, "defaults", {"port": 8080, "host": "127.0.0.1"})
let loaded = config.config_toml(cfg, "app.toml", fs.read("app.toml"))
if !loaded.ok { facet_fail(spec, loaded.error) }
config.config_env(cfg, env.all(), "APP_")
config.config_args(cfg, {"port": 9000})

config.config_int(cfg, "port", 0)     // 9000
config.config_source(cfg, "port")     // args
config.config_explain(cfg, "port")    // port = 9000 (defaults: 8080 < env: 9000 < args: 9000)
```

## Layers

| layer | how |
|---|---|
| defaults | `config_layer(cfg, "defaults", map)` |
| file | `config_toml(cfg, "app.toml", text)` → `{ok, error}` |
| environment | `config_env(cfg, env_map, "APP_")` |
| arguments | `config_args(cfg, map)` |

Later layers win. Every key keeps its whole stack (`config_trace`) and the layer
that won (`config_source`). Keys are dotted paths: TOML tables flatten to
`db.host`, arrays stay whole.

**Environment mapping.** `APP_PORT` → `port`, `APP_DB__HOST` → `db.host`: the
prefix is stripped, names are lowercased, `__` nests and a single `_` stays in
the name. A bare prefix is skipped; an empty prefix takes every variable.

**Typed getters** coerce what the environment can only deliver as strings:
`config_int` accepts `"9000"`, `config_bool` accepts
`true/1/yes/on` and `false/0/no/off`, `config_str` renders ints and bools.
Unparsable or missing values fall back; `config_require` /
`config_require_int` return `{ok, value, error}` instead, naming the key, the
bad value and the layer it came from.

**Validation.** `config_types(cfg, {"port": "int"})` declares the type of keys
that may arrive as strings; `config_effective(cfg)` applies it, and
`config_validate(cfg, schema)` runs a schema-crush schema over the result:

```crush
config.config_types(cfg, {"port": "int"})
let app = schema.s_strict(schema.s_object({"port": schema.s_int()}, ["port"]))
let check = config.config_validate(cfg, app)
if !check.ok { io.print(check.text) }   // $.port [S-TYPE]: expected int
```

## Tests and style

```sh
./run-tests.sh                 # 8 unit suites + 2 property tests
./scripts/style.sh             # polish: fmt --check + lint
./scripts/style.sh --fix       # rewrite with `polish fmt`
crush-pkg check                # 27 functions, dependencies from capsule.toml
```

The tests need `toml.crush`, `schema.crush` and `crush_test.crush`:
`run-tests.sh` looks in `../toml-crush` (`TOML_DIR=`), `../schema-crush`
(`SCHEMA_DIR=`) and `../crush-test/src` (`CRUSH_TEST_DIR=`), and runs each
`tests/test_*.crush` as a crush-test suite.

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache License 2.0](LICENSE-APACHE) at
your option.
