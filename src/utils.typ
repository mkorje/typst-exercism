#let global-prefix = "//exercism"
#let global-name(..args) = global-prefix + "/" + args.pos().join("/")

#let error(msg) = panic("exercism: " + msg)

#let map(val, f) = if val != none { f(val) } else { val }
