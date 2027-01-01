// Tiny harness used by every `tests/*/test.typ` file.
//
// Pattern: each call to `test(body)` generates one diagram on its own page.
// The SVG renderer we use produces one SVG per page; the `tests/run.sh`
// script renders each file to SVG and can diff against a `ref/` folder.

#import "/src/lib.typ": cetz, diagram

#let test(body) = {
  set page(margin: 4pt, width: auto, height: auto)
  pagebreak(weak: true)
  diagram(body)
}

/// Assert that `coord` resolves to `(x, y)`. Use inside `test({ … })`, after
/// the elements the coordinate refers to.
#let expect(coord, want) = cetz.draw.get-ctx(ctx => {
  let (_, got) = cetz.coordinate.resolve(ctx, coord)
  assert(
    calc.abs(got.at(0) - want.at(0)) < 1e-6
      and calc.abs(got.at(1) - want.at(1)) < 1e-6,
    message: "expected " + repr(want) + ", got " + repr(got.slice(0, 2)),
  )
})
