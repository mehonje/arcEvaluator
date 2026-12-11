package evaluator

import "../lexer"

Evaluator_Error :: union {
	Not_Enough_Values,
	Not_Number,
	Unknown_Function,
	Unknown_Variable,
	Function_Domain_Error,
	Operator_Domain_Error,
}

Not_Enough_Values :: struct {
	expected: int,
	recieved: int,
}

Not_Number :: struct {}

Unknown_Function :: struct {
	name: string,
}

Unknown_Variable :: struct {
	name: string,
}

Function_Domain_Error :: struct {
	name:     string,
	recieved: f64,
}

Operator_Domain_Error :: struct {
	operator: lexer.Operator,
	recieved: f64,
}
