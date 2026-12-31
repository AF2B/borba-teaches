/-! Episode 16: programs that talk to the world. -/

/-- The rule is pure: text in, text out. -/
def report (content : String) : String :=
  let lines := (content.splitOn "\n").filter (!·.isEmpty)
  s!"{lines.length} lines"

/-- Reads one file. A failure becomes a message at the border. -/
def showReport (path : System.FilePath) : IO Unit := do
  try
    let content ← IO.FS.readFile path
    IO.println s!"{path}: {report content}"
  catch _ =>
    IO.println s!"{path}: could not be read"

/-- Where a compiled program starts. -/
def main (args : List String) : IO UInt32 := do
  if args.isEmpty then
    IO.eprintln "usage: report file..."
    return 1
  for path in args do
    showReport path
  return 0

#eval showReport "orders.txt"
#eval showReport "missing.txt"
