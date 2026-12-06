package evaluator

Evaluator_Error :: union {
	Not_Enough_Values,
	Not_Number,
	Unknown_Function,
}


Not_Enough_Values :: struct {
	expected: int,
	recieved: int,
}

Not_Number :: struct {}

Unknown_Function :: struct {
	name: string,
}
