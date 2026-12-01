import std/os

switch("nimcache", projectDir() / ".nimcache")
switch("outdir", projectDir() / ".build")

# Nim needs a compiler executable, even when CC contains a shell command.
for compiler in ["gcc", "clang"]:
  let executable = findExe(compiler)
  if executable.len > 0:
    switch(compiler & ".exe", executable)
    switch(compiler & ".linkerexe", executable)
