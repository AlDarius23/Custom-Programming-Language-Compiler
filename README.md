# Custom Language Compiler

A compiler frontend (Lexer and Parser) for an original, strongly-typed programming language, built using Flex and Bison. This project focuses on lexical tokenization, syntactic tree parsing, and rigorous semantic validation.

## Features

- **Custom Grammar:** Supports essential programming constructs including `if/else`, `while`, `for` loops, functions, and object-oriented `class` structures.
- **Semantic Analysis:** Built-in type checking (`int`, `float`, `bool`, `string`, `void`) and operand compatibility validation during expressions and assignments.
- **Scope Management:** A robust Symbol Table (`SymTable`) handling global and local scopes, tracking variables, function parameters, and class members.
- **Error Handling:** Real-time console reporting for syntax errors, type mismatches, missing declarations, and invalid function calls.

## Tech Stack

- **Lexical Analyzer:** Flex (`limbaj.l`)
- **Syntax/Semantic Analyzer:** Bison (`limbaj.y`)
- **Core Logic:** C++ (`SymTable.cpp`, `SymTable.h`)

## Compilation & Execution

To build and run the compiler, ensure you have `flex`, `bison`, and `g++` installed on your system.

Use the provided bash script to compile the project:
```bash
./compile.sh
