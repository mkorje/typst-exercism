/// [outputs: render, svg, pdf, pdftags, html]
/// [pdf-standard: ua-1]
///
/// Only three (or four, for html) layout iterations are required to resolve
/// links.

#import "/src/lib.typ" as exercism
#import "@preview/layout-ltd:0.1.0": layout-limiter

#set document(title: [Convergence])

#show: it => context layout-limiter(
  max-iterations: if target() == "html" { 4 } else { 3 },
  it,
)
#show ref: exercism.show-ref

#let exercise = exercism.new("exercise", supplement: [Exercise])
#let formatting(body, supplement, number, _, opposite) = block[
  #link(opposite)[#supplement #number.] #body
]

#exercise[Question 1][Solution 1]
#exercise[Question 2][Solution 2] <blah>

See @blah.

#context exercism.questions("exercise", formatting)
#context exercism.solutions("exercise", formatting)

#let chapter = counter("chapter")
#let problem = exercism.new(
  "problem",
  supplement: [Problem],
  group: location => str(chapter.at(location).first()),
  numbering: nums => numbering("1a", chapter.at(here()).first(), nums),
)

#chapter.step()
#problem[Question 1a][Solution 1a]
#problem[Question 1b][Solution 1b] <foo>
#context exercism.questions("problem", formatting, group: "1")

#chapter.step()
See @foo.
#problem[Question 2a][Solution 2a]
#context exercism.questions("problem", formatting, group: "2")

#context exercism.solutions("problem", formatting, group: "1")
#context exercism.solutions("problem", formatting, group: "2")
