// Internal helpers — not part of the public API.

#import "styles.typ": default

/// `value`, or `fallback` when it is `auto`.
#let or-auto(value, fallback) = if value == auto { fallback } else { value }

/// Fail with the accepted names when `given` holds an unknown key, so a typo
/// or an outdated argument never passes silently.
#let check-keys(what, given, allowed) = {
  let unknown = given.keys().filter(k => k not in allowed)
  assert(
    unknown == (),
    message: what
      + ": unknown argument "
      + unknown.map(repr).join(", ")
      + ". Accepted: "
      + allowed.dedup().sorted().join(", "),
  )
}

/// Overlay stroke `over` on `base`: parts `over` leaves open (the thickness
/// in `red`, the paint in `1.2pt`) come from `base`.
/// -> dictionary | none
#let fold-stroke(base, over) = {
  if over == auto { return base }
  if over == none or base == none { return over }
  let (b, o) = (stroke(base), stroke(over))
  let parts = (
    paint: or-auto(o.paint, b.paint),
    thickness: or-auto(o.thickness, b.thickness),
    cap: or-auto(o.cap, b.cap),
    join: or-auto(o.join, b.join),
    dash: or-auto(o.dash, b.dash),
    miter-limit: or-auto(o.miter-limit, b.miter-limit),
  )
  for (k, v) in parts { if v != auto { ((k): v) } }
}

/// The paint of a stroke, for filling glyph parts in the outline colour.
/// -> color | gradient | tiling
#let solid-paint(s) = or-auto(stroke(s).paint, black)

/// Overlay style dict `b` on `a`: `stroke` folds, `label` merges per key,
/// anything else replaces.
#let _overlay(a, b) = {
  for (k, v) in b {
    a.insert(k, if k == "stroke" and k in a {
      fold-stroke(a.stroke, v)
    } else if (
      k == "label"
    ) {
      a.at("label", default: (:)) + v
    } else {
      v
    })
  }
  a
}

/// Resolve a symbol's style, lowest precedence first: the top-level
/// `cetz-power.*` keys, the `cetz-power.<family>` dict, the per-call
/// overrides. At each level the package defaults (`styles.typ`) come first.
///
/// Strokes fold (`stroke: red` keeps the thickness) and `label` merges per
/// key. A secondary stroke such as `primary-stroke` folds over `stroke`.
/// Unknown keys are an error.
#let resolve-style(ctx, family, overrides) = {
  let user = ctx.style.at("cetz-power", default: (:))
  let known = default.at(family, default: none)
  let own = user.at(family, default: (:))

  // Top-level dicts are the styles of families; only `label` applies to all.
  let shared(d) = {
    for (k, v) in d {
      if type(v) != dictionary or k in ("label", "stroke") { ((k): v) }
    }
  }
  let base = shared(default)
  if known != none {
    let allowed = base.keys() + known.keys()
    check-keys(family, overrides, allowed)
    check-keys("cetz-power." + family, own, allowed)
  }

  let style = base
  for layer in (shared(user), known, own, overrides) {
    if layer != none { style = _overlay(style, layer) }
  }
  for (k, v) in style {
    if k.ends-with("-stroke") and v not in (auto, none) {
      style.insert(k, fold-stroke(style.stroke, v))
    }
  }
  style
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
  if type(s) == dictionary { (x: 1, y: 1) + s } else { (x: s, y: s) }
}
