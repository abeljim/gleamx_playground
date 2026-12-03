//// Hello world, printing through an effect.
////
////   gleam run -m hello
////   gleam run -m hello --target javascript

import gleam/io
import gleam/string

/// Something that can show text. `greet` asks for it; a handler decides how.
pub effect Console {
  print(text: String) -> Nil
}

fn greet(name: String) -> Nil uses {Console} {
  print("Hello, " <> name <> "!")
}

/// Prints to standard output.
fn with_stdout(action: fn() -> a uses {Console, ..e}) -> a uses e {
  handle action() {
    print(text, resume) -> {
      io.println(text)
      resume(Nil)
    }
  }
}

/// Prints to standard output, loudly. Same `greet`, different handler.
fn shouting(action: fn() -> a uses {Console, ..e}) -> a uses e {
  handle action() {
    print(text, resume) -> {
      io.println(string.uppercase(text))
      resume(Nil)
    }
  }
}

pub fn main() {
  with_stdout(fn() { greet("world") })
  shouting(fn() { greet("gleamx") })
}
