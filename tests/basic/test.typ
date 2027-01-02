/// [outputs: render, svg, pdf, pdftags, html]
/// [pdf-standard: ua-1]
///
/// Basic package usage.

#import "/src/lib.typ" as exercism

#set document(title: [Basic])

#show ref: exercism.show-ref

#let exercise = exercism.new("exercise", supplement: [Exercise])

#exercise(title: [Primes])[Is 57 prime?][No, it is 3 times 19.] <primes>

#exercise[
  Consider the first few squares.

  + What are they?
  + What are their differences?
][
  They are 1, 4 and 9.

  Their differences are 3 and 5.
]

#exercise[What is 9 + 10?]

See @primes, or @primes[Problem].

#context exercism.questions(
  "exercise",
  (body, supplement, number, title, solution) => block[
    #supplement #number#if title != none [ (#title)]. #body

    #if solution != none { link(solution)[Solution] }
  ],
)

#context exercism.solutions(
  "exercise",
  (
    body,
    _,
    number,
    _,
    question,
  ) => block[#link(question)[Solution #number]. #body],
)
