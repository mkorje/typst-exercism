/// [outputs: render, svg, pdf, pdftags, html]
/// [pdf-standard: ua-1]
///
/// Only two layout iterations are required to place the exercises.

#import "/src/lib.typ" as exercism
#import "@preview/layout-ltd:0.1.0": layout-limiter

#set document(title: [Convergence])

#show: layout-limiter.with(max-iterations: 2)
#show ref: exercism.show-ref

#let exercise = exercism.new("exercise", supplement: [Exercise])
#let formatting(body, supplement, number, _, opposite) = block[
  *#supplement #number.* #body
]

#exercise[Question 1][Solution 1]
#exercise[Question 2][Solution 2]

#context exercism.questions("exercise", formatting)
#context exercism.solutions("exercise", formatting)

#let chapter = counter("chapter")
#let problem = exercism.new(
  "problem",
  supplement: [Problem],
  group: location => str(chapter.at(location).first()),
  numbering: nums => numbering("1a", chapter.get().first(), nums),
)

#chapter.step()
#problem[Question 1a][Solution 1a]
#problem[Question 1b][Solution 1b]
#context exercism.questions("problem", formatting, group: "1")

#chapter.step()
#problem[Question 2a][Solution 2a]
#context exercism.questions("problem", formatting, group: "2")

#context exercism.solutions("problem", formatting, group: "1")
#context exercism.solutions("problem", formatting, group: "2")
