package evaluator

Evaluator_Error :: union {
	Not_Enough_Values,
	Not_Number,
	Unknown_Function,
	Unknown_Variable,
	Function_Domain_Error,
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
	recieved: f64,
}
