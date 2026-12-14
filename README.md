# arcEvaluator
**arcEvaluator** is an expression evaluator written in Odin. It can evaluate mathematical expressions containing variables, functions, and standard arithmetic operators.

## Features
* Variables\
Supports multi-character variable names like `abc` and `average`.
* Functions\
Trigonometric, sqrt, root, log, logbase, max, min, and many more.
* Radians and Degrees

## Design
Uses a [shunting-yard algorithm](https://en.wikipedia.org/wiki/Shunting_yard_algorithm) to turn [infix notation](https://en.wikipedia.org/wiki/Infix_notation) (`2 + 3 * 4`) into [postfix notation](https://en.wikipedia.org/wiki/Reverse_Polish_notation) (`2 3 4 * +`), which can be evaluated faster and more efficiently.\
Written in Odin, arcEvaluator can compile to cross-platform binaries or be used as a package in your own project.

## License
arcEvaluator is licensed under the [GNU GPLv3 license](LICENSE).
