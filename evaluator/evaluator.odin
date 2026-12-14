package evaluator

import "../lexer"
import "base:runtime"
import "core:math"
import "core:strings"

evaluate :: proc(
	tokens: ^[dynamic]lexer.Token,
	variables: ^map[string]f64,
	allocator: runtime.Allocator,
	degree := false,
) -> (
	f64,
	Evaluator_Error,
) {
	evaluation_stack := make([dynamic]lexer.Token, allocator = allocator)
	defer delete(evaluation_stack)

	for token in tokens {
		if _, is_number := token.(lexer.Number); is_number {
			append(&evaluation_stack, token)
			continue
		}

		if variable, is_variable := token.(lexer.Variable); is_variable {
			variable_val, variable_exists := variables[variable.name]
			if !variable_exists {
				return {}, Unknown_Variable{name = variable.name}
			}
			append(&evaluation_stack, lexer.Number{val = variable_val})
			continue
		}

		#partial switch val in token {
		case lexer.Operator:
			num, err := evaluate_operator(val, &evaluation_stack)
			if err != nil {
				return 0.0, err
			}
			append(&evaluation_stack, lexer.Number{num})
		case lexer.Function:
			num, err := evaluate_function(val, &evaluation_stack, allocator, degree)
			if err != nil {
				return 0.0, err
			}
			append(&evaluation_stack, lexer.Number{num})
		}
	}

	return evaluation_stack[0].(lexer.Number).val, nil
}

evaluate_operator :: proc(
	operator: lexer.Operator,
	evaluation_stack: ^[dynamic]lexer.Token,
) -> (
	f64,
	Evaluator_Error,
) {
	switch operator {
	case .ADD:
		if len(evaluation_stack) < 2 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 2}
		}

		right := pop(evaluation_stack).(lexer.Number).val
		left := pop(evaluation_stack).(lexer.Number).val
		return left + right, nil
	case .SUB:
		if len(evaluation_stack) < 2 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 2}
		}

		right := pop(evaluation_stack).(lexer.Number).val
		left := pop(evaluation_stack).(lexer.Number).val
		return left - right, nil
	case .MUL:
		if len(evaluation_stack) < 2 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 2}
		}

		right := pop(evaluation_stack).(lexer.Number).val
		left := pop(evaluation_stack).(lexer.Number).val
		return left * right, nil
	case .DIV:
		if len(evaluation_stack) < 2 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 2}
		}

		right := pop(evaluation_stack).(lexer.Number).val
		left := pop(evaluation_stack).(lexer.Number).val

		if right == 0.0 {
			return 0, Operator_Domain_Error{operator, 0.0}
		}

		return left / right, nil
	case .IMP_MUL:
		if len(evaluation_stack) < 2 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 2}
		}

		right := pop(evaluation_stack).(lexer.Number).val
		left := pop(evaluation_stack).(lexer.Number).val
		return left * right, nil
	case .POW:
		if len(evaluation_stack) < 2 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 2}
		}

		right := pop(evaluation_stack).(lexer.Number).val
		left := pop(evaluation_stack).(lexer.Number).val
		return math.pow(left, right), nil
	case .NEG:
		if len(evaluation_stack) < 1 {
			return 0, Not_Enough_Values{recieved = len(evaluation_stack), expected = 1}
		}

		num := pop(evaluation_stack).(lexer.Number).val
		return -num, nil
	}

	unreachable()
}

evaluate_function :: proc(
	function: lexer.Function,
	evaluation_stack: ^[dynamic]lexer.Token,
	allocator: runtime.Allocator,
	degree: bool,
) -> (
	f64,
	Evaluator_Error,
) {
	length := len(evaluation_stack)

	arity := get_token_arity(function)
	if length < arity {
		return 0.0, Not_Enough_Values{recieved = length, expected = arity}
	}

	arguments := make([dynamic]f64, arity, allocator)
	defer delete(arguments)

	for idx := arity - 1; idx >= 0; idx -= 1 {
		token := pop(evaluation_stack)
		if _, is_number := token.(lexer.Number); !is_number {
			return 0.0, Not_Number{}
		}

		arguments[idx] = token.(lexer.Number).val
	}

	switch function.name {
	case "abs":
		// abs/1
		return math.abs(arguments[0]), nil
	case "max":
		// max/2
		return max(arguments[0], arguments[1]), nil
	case "min":
		// min/2
		return min(arguments[0], arguments[1]), nil
	case "floor":
		// floor/1
		return math.floor(arguments[0]), nil
	case "ceiling":
		// ceiling/1
		return math.ceil(arguments[0]), nil
	case "sin":
		// sin/1
		if degree {
			return math.sin(math.to_radians(arguments[0])), nil
		} else {
			return math.sin(arguments[0]), nil
		}
	case "cos":
		// cos/1
		if degree {
			return math.cos(math.to_radians(arguments[0])), nil
		} else {
			return math.cos(arguments[0]), nil
		}
	case "tan":
		// tan/1
		if degree {
			return math.tan(math.to_radians(arguments[0])), nil
		} else {
			return math.tan(arguments[0]), nil
		}
	case "csc":
		// csc/1
		if degree {
			return 1 / math.sin(math.to_radians(arguments[0])), nil
		} else {
			return 1 / math.sin(arguments[0]), nil
		}
	case "sec":
		// sec/1
		if degree {
			return 1 / math.cos(math.to_radians(arguments[0])), nil
		} else {
			return 1 / math.cos(arguments[0]), nil
		}
	case "cot":
		// cot/1
		if degree {
			return 1 / math.tan(math.to_radians(arguments[0])), nil
		} else {
			return 1 / math.tan(arguments[0]), nil
		}
	case "asin":
		// asin/1
		if degree {
			return math.asin(math.to_radians(arguments[0])), nil
		} else {
			return math.asin(arguments[0]), nil
		}
	case "acos":
		// acos/1
		if degree {
			return math.acos(math.to_radians(arguments[0])), nil
		} else {
			return math.acos(arguments[0]), nil
		}
	case "atan":
		// atan/1
		if degree {
			return math.atan(math.to_radians(arguments[0])), nil
		} else {
			return math.atan(arguments[0]), nil
		}
	case "sqrt":
		// sqrt/1
		if arguments[0] < 0 {
			name := strings.clone(function.name, allocator)
			return 0.0, Function_Domain_Error{name = name, recieved = arguments[0]}
		}
		return math.sqrt(arguments[0]), nil
	case "root":
		// root/2
		if arguments[0] < 0 {
			name := strings.clone(function.name, allocator)
			return 0.0, Function_Domain_Error{name = name, recieved = arguments[0]}
		}
		return math.pow(arguments[0], 1.0 / arguments[1]), nil

	}

	name := strings.clone(function.name, allocator)
	return 0.0, Unknown_Function{name = name}
}

get_token_arity :: proc(token: lexer.Token) -> int {
	#partial switch val in token {
	case lexer.Operator:
		switch val {
		case .ADD:
			return 2
		case .SUB:
			return 2
		case .MUL:
			return 2
		case .DIV:
			return 2
		case .IMP_MUL:
			return 2
		case .POW:
			return 2
		case .NEG:
			return 1
		}
	case lexer.Function:
		switch val.name {
		case "abs":
			return 1
		case "max":
			return 2
		case "min":
			return 2
		case "floor":
			return 1
		case "ceiling":
			return 1
		case "sin":
			return 1
		case "cos":
			return 1
		case "tan":
			return 1
		case "csc":
			return 1
		case "sec":
			return 1
		case "cot":
			return 1
		case "asin":
			return 1
		case "acos":
			return 1
		case "atan":
			return 1
		case "sqrt":
			return 1
		case "root":
			return 2
		}
	}

	return 0
}
