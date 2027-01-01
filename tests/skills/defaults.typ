// The defaults table of the skill's symbol catalog, as Markdown.
// Read by sync.py.
#import "/src/lib.typ": default-styles

#let show-value(v) = if type(v) == dictionary {
  "(" + v.pairs().map(((k, x)) => k + ": " + repr(x)).join(", ") + ")"
} else {
  repr(v)
}
#let show-keys(d) = (
  d
    .pairs()
    .map(((k, v)) => (
      "`" + k + ": " + show-value(v) + "`"
    ))
    .join(", ")
)

#let families = (
  default-styles
    .pairs()
    .filter(((k, v)) => (
      type(v) == dictionary and k != "label"
    ))
)
#let base = (
  default-styles
    .pairs()
    .filter(((k, v)) => (
      type(v) != dictionary or k == "label"
    ))
    .to-dict()
)

#metadata(
  (
    "| Family | Defaults |\n|---|---|\n| *(all)* | "
      + show-keys(base)
      + " |\n"
      + families
        .map(((k, v)) => "| `" + k + "` | " + show-keys(v) + " |")
        .join("\n")
  ),
) <table>
