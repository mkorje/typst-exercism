#import "utils.typ": error, global-name, global-prefix, map

// Whether the passed content is an exercise's metadata record.
#let is-exercise(it) = (
  it != none
    and it.func() == metadata
    and type(it.value) == dictionary
    and it.value.at("prefix", default: none) == global-prefix
)

/// Create a new exercise environment.
///
/// Returns the function to be used when creating instances of this
/// environment. If two arguments are provided when called, then the first is
/// the question and the second the solution. The solution can be omitted and
/// an optional named title argument can always be provided.
///
/// The returned function leaves a metadata record of the instance where it is
/// created (which can be labelled, see @show-ref) for @exercises to find.
/// -> function
#let new(
  /// A unique key for the environment.
  ///
  /// It is the responsibility of the caller to ensure this is unique.
  /// -> str
  identifier,
  /// The environment's supplement.
  ///
  /// If a function is specified, it is passed the environment's body and
  /// should return content.
  /// -> none | content | function
  supplement: none,
  /// How to number the environment. Accepts a #numbering-type.
  ///
  /// If a function is specified, it is called with the context of where the
  /// instance was created.
  /// -> none | str | function
  numbering: "1",
  /// Whether to further separate instances of this environment into groups
  /// based on its location in the document.
  ///
  /// See @group for more information.
  /// -> none | function
  group: none,
) = {
  return (..args) => {
    // Get the exercise's title, question, and solution.
    if args.pos().len() not in (1, 2) {
      error("expected either one or two arguments")
    }
    let item = (
      title: args.at("title", default: none),
      question: args.at(0),
      solution: args.at(1, default: none),
    )

    metadata((
      prefix: global-prefix,
      environment: (
        identifier: identifier,
        supplement: supplement,
        numbering: numbering,
        group: group,
      ),
      item: item,
    ))
  }
}

/// Type signature of the function expected in @new.group.
/// -> str
#let group(
  /// -> location
  location,
) = {}

/// Get an environment's exercises, in order.
///
/// The returned dictionary structure is unstable and can change. It is
/// unlikely you need to use this, see @solutions and @questions instead.
///
/// Requires ```typc context```.
/// -> array
#let exercises(
  /// Key of the environment to use.
  /// -> str
  identifier,
  /// If @new.group was specified when creating the environment, then a
  /// specific instance of the value returned by @new.group must be given.
  /// -> none | str
  group: none,
) = {
  // Get all the exercises for the environment with the given identifier.
  let exercises = query(metadata).filter(x => (
    is-exercise(x) and x.value.environment.identifier == identifier
  ))

  // Error out if group is not specified when required.
  if group == none and exercises.any(x => x.value.environment.group != none) {
    error("env '" + identifier + "' requires a group to be specified")
  }

  exercises
    .enumerate()
    .filter(((_, x)) => (
      group == none or (x.value.environment.group)(x.location()) == group
    ))
    .enumerate(start: 1)
    .map(((n, (position, x))) => {
      let label = x.at("label", default: none)

      // Trick to save a layout iteration by not using the figure's counter.
      let number = if x.value.environment.numbering != none {
        counter(global-name("context")).display(
          (..) => numbering(x.value.environment.numbering, n),
          at: x.location(),
        )
      }

      let kind-id = if group != none {
        (identifier, group)
      } else {
        (identifier,)
      }

      let label-id = if label != none {
        ("label", str(label))
      } else {
        ("position", str(position))
      }

      let solution = if x.value.item.solution != none {
        (
          kind: global-name("kind", ..kind-id, "solution"),
          label: std.label(global-name("solution", identifier, ..label-id)),
          arguments: std.arguments(
            x.value.item.solution,
            supplement: x.value.environment.supplement,
            numbering: map(number, x => (..) => x),
            placement: none,
            caption: x.value.item.title,
            gap: 0em,
            outlined: false,
          ),
        )
      }

      (
        question: (
          kind: global-name("kind", ..kind-id, "question"),
          label: std.label(global-name("question", identifier, ..label-id)),
          arguments: std.arguments(
            x.value.item.question,
            supplement: x.value.environment.supplement,
            numbering: map(number, x => (..) => x),
            placement: none,
            caption: x.value.item.title,
            gap: 0em,
            outlined: false,
          ),
        ),

        solution: solution,
      )
    })
}

/// Display an exercise's question.
/// -> content
#let question(
  /// One of the exercises returned by @exercises.
  /// -> dictionary
  exercise,
  /// How to format the question.
  ///
  /// See @formatting for more information.
  /// -> function
  formatting,
) = {
  // Undo show-set rules on figures.
  show figure.where(kind: exercise.question.kind): set align(start)
  show figure.where(kind: exercise.question.kind): set block(breakable: true)

  show figure.where(kind: exercise.question.kind): it => {
    formatting(
      it.body,
      it.supplement,
      (it.numbering)(),
      map(it.caption, x => x.body),
      map(exercise.solution, x => x.label),
    )
  }

  [
    #figure(
      kind: exercise.question.kind,
      ..exercise.question.arguments,
    ) #exercise.question.label
  ]
}

/// Display an exercise's solution.
/// -> content
#let solution(
  /// One of the exercises returned by @exercises.
  /// -> dictionary
  exercise,
  /// How to format the solution.
  ///
  /// See @formatting for more information.
  /// -> function
  formatting,
) = if exercise.solution != none {
  // Undo show-set rules on figures.
  show figure.where(kind: exercise.solution.kind): set align(start)
  show figure.where(kind: exercise.solution.kind): set block(breakable: true)

  show figure.where(kind: exercise.solution.kind): it => {
    formatting(
      it.body,
      it.supplement,
      (it.numbering)(),
      map(it.caption, x => x.body),
      exercise.question.label,
    )
  }

  [
    #figure(
      kind: exercise.solution.kind,
      ..exercise.solution.arguments,
    ) #exercise.solution.label
  ]
}

/// Display all the collected questions with the given formatting.
///
/// Requires ```typc context```.
/// -> content
#let questions(
  /// Key of the environment to use.
  /// -> str
  identifier,
  /// How to format each question.
  ///
  /// See @formatting for more information.
  /// -> function
  formatting,
  /// If @new.group was specified when creating the environment, then a
  /// specific instance of the value returned by @new.group must be given.
  /// -> none | str
  group: none,
) = for x in exercises(identifier, group: group) { question(x, formatting) }

/// Display all the collected solutions with the given formatting.
///
/// Requires ```typc context```.
/// -> content
#let solutions(
  /// Key of the environment to use.
  /// -> str
  identifier,
  /// How to format each solution.
  ///
  /// See @formatting for more information.
  /// -> function
  formatting,
  /// If @new.group was specified when creating the environment, then a
  /// specific instance of the value returned by @new.group must be given.
  /// -> none | str
  group: none,
) = for x in exercises(identifier, group: group) { solution(x, formatting) }

/// Type signature of the function expected in @questions.formatting and
/// @solutions.formatting.
/// -> content
#let formatting(
  /// -> content
  body,
  /// -> none | content
  supplement,
  /// -> none | content
  number,
  /// -> none | content
  title,
  /// Label pointing to the accompanying solution (question) of the current
  /// question (solution).
  /// -> none | label
  opposite,
) = {}

/// Show rule to enable correct references to questions.
///
/// Should be applied with ```typ #show ref: show-ref``` at the start of the
/// document.
///
/// Note that the label itself isn't redirected, and if queried directly will
/// point to the metadata left where the exercise was created.
/// -> ref
#let show-ref(
  /// -> ref
  it,
) = {
  if not is-exercise(it.element) { return it }

  // Redirect reference target to the correct element.
  ref(
    label(global-name(
      "question",
      it.element.value.environment.identifier,
      "label",
      str(it.target),
    )),
    supplement: it.supplement,
    form: it.form,
  )
}
