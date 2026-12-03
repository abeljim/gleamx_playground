//// A program that reads and writes files through a `Files` effect, run once
//// against an in-memory file system and once against the real disk.
////
////   gleamx run                         # Erlang
////   gleamx run --target javascript

import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub effect Files {
  read(path: String) -> Result(String, String)
  write(path: String, contents: String) -> Result(Nil, String)
}

/// Counts the words in each file and writes a summary to `output`. It only
/// says *what* it does with files; the handler it runs under decides how.
pub fn summarise(
  paths: List(String),
  output: String,
) -> Result(Int, String) uses {Files} {
  use counts <- result.try(
    list.try_map(paths, fn(path) {
      use text <- result.map(read(path))
      #(path, list.length(string.split(string.trim(text), " ")))
    }),
  )
  let total = list.fold(counts, 0, fn(sum, count) { sum + count.1 })
  let lines =
    list.map(counts, fn(count) { count.0 <> ": " <> int.to_string(count.1) })
  let summary =
    string.join(list.append(lines, ["total: " <> int.to_string(total)]), "\n")
  use _ <- result.map(write(output, summary))
  total
}

/// Handles `Files` with the real file system.
pub fn with_disk(action: fn() -> a uses {Files, ..e}) -> a uses e {
  handle action() {
    read(path, resume) ->
      resume(
        simplifile.read(path) |> result.map_error(simplifile.describe_error),
      )
    write(path, contents, resume) ->
      resume(
        simplifile.write(path, contents)
        |> result.map_error(simplifile.describe_error),
      )
  }
}

/// Handles `Files` with an in-memory file system, returning the files as
/// they are at the end. Useful in tests.
pub fn with_memory(
  files: Dict(String, String),
  action: fn() -> a uses {Files, ..e},
) -> #(a, Dict(String, String)) uses e {
  let run = handle action() {
    read(path, resume) -> fn(files) {
      let contents =
        dict.get(files, path) |> result.replace_error("no such file: " <> path)
      resume(contents)(files)
    }
    write(path, contents, resume) -> fn(files) {
      resume(Ok(Nil))(dict.insert(files, path, contents))
    }
    value -> fn(files) { #(value, files) }
  }
  run(files)
}

pub fn main() {
  let files =
    dict.from_list([#("a.txt", "one two three"), #("b.txt", "four five")])
  let #(result, files) =
    with_memory(files, fn() { summarise(["a.txt", "b.txt"], "summary.txt") })
  io.println("In memory: " <> string.inspect(result))
  io.println(dict.get(files, "summary.txt") |> result.unwrap(""))

  let missing =
    with_memory(files, fn() { summarise(["a.txt", "nope.txt"], "out.txt") })
  io.println("Missing file: " <> string.inspect(missing.0))

  let directory = "build/playground"
  let assert Ok(Nil) = simplifile.create_directory_all(directory)
  let assert Ok(Nil) = simplifile.write(directory <> "/c.txt", "six seven")
  let result =
    with_disk(fn() {
      summarise([directory <> "/c.txt"], directory <> "/summary.txt")
    })
  io.println("On disk: " <> string.inspect(result))
}
