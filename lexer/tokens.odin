package lexer

Token :: union {
	Number,
	Function,
	Operator,
	Left_Parenthesis,
	Right_Parenthesis,
	Eol,
	Variable,
	Comma,
}

Number :: struct {
	val: f64,
}

Function :: struct {
	name: string,
}

Operator :: enum {
	ADD,
	SUB,
	MUL,
	DIV,
	POW,
	NEG,
}

Left_Parenthesis :: struct {}

Right_Parenthesis :: struct {}

Eol :: struct {}

Variable :: struct {
	name: string,
}

Comma :: struct {}
