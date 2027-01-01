// Internal helpers — not part of the public API.

#import "styles.typ": default

/// Merge dict `b` over dict `a`, one level deep.
#let _over(a, b) = {
  for (k, v) in b { a.insert(k, v) }
  a
}

/// Resolve a symbol's style, lowest precedence first: the package defaults
/// (`styles.typ`), the top-level `cetz-power.*` keys, the `cetz-power.<family>`
/// dict, the per-call overrides.
///
/// Dictionaries at the top level are other families' styles and are skipped,
/// except `label`, which cascades per key: a family's label keys overlay the
/// global ones instead of replacing them.
#let resolve-style(ctx, family, overrides) = {
  let user = ctx.style.at("cetz-power", default: (:))
  let base = _over(default, user)
  let fam = _over(
    default.at(family, default: (:)),
    user.at(family, default: (:)),
  )
  let merged = (:)
  for (k, v) in base {
    if type(v) != dictionary { merged.insert(k, v) }
  }
  merged = _over(merged, fam)
  merged.insert("label", _over(base.label, fam.at("label", default: (:))))
  _over(merged, overrides)
}

/// Remove `keys` from a dict of named arguments.
/// Returns `(taken, rest)`; absent keys get the value given in `keys`.
#let take(named, keys) = {
  let taken = (:)
  for (k, fallback) in keys {
    taken.insert(k, named.at(k, default: fallback))
    if k in named { let _ = named.remove(k) }
  }
  (taken, named)
}

/// Convert a scale value (number or `(x:, y:)`) to an `(x:, y:)` pair.
#let normalise-scale(s) = {
  if type(s) in (float, int) {
    (x: s, y: s)
  } else if type(s) == dictionary {
    (x: s.at("x", default: 1.0), y: s.at("y", default: 1.0))
  } else {
    (x: 1.0, y: 1.0)
  }
}
