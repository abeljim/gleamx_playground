//// Hello world.
////
////   gleamx run -m hello
////   gleamx run -m hello --target javascript

import gleam/io
import gleam/string

/// Printing performs the stdlib's `io.Console` effect, so this is inferred as
/// `fn(String) -> Nil uses {io.Console}`. Console is ambient: it never needs
/// handling, but it can be handled.
fn greet(name: String) -> Nil {
  io.println("Hello, " <> name <> "!")
}

/// The same `greet`, louder: a handler for `io.Console`.
fn shouting(action: fn() -> a uses {io.Console, ..e}) -> a uses e {
  handle action() {
    io.print(text, resume) -> {
      io.print(string.uppercase(text))
      resume(Nil)
    }
    io.print_error(text, resume) -> {
      io.print_error(string.uppercase(text))
      resume(Nil)
    }
  }
}

pub fn main() {
  greet("world")
  shouting(fn() { greet("gleamx") })

  let #(Nil, output) = io.capture(fn() { greet("captured") })
  io.println("Captured " <> string.inspect(output))
}
