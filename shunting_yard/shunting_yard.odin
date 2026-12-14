package shunting_yard

import "../lexer"
import "core:strings"

Associativity :: enum {
	LEFT,
	RIGHT,
}

Operator_Info :: struct {
	precedence:    int,
	associativity: Associativity,
}

shunt :: proc(tokens: ^[dynamic]lexer.Token) -> ([dynamic]lexer.Token, Shunt_Error) {
	output_queue: [dynamic]lexer.Token
	operator_stack: [dynamic]lexer.Token
	defer delete(operator_stack)

	for token in tokens {
		#partial switch val in token {
		case lexer.Number:
			append(&output_queue, token)
		case lexer.Variable:
			name := strings.clone(val.name)
			append(&output_queue, lexer.Variable{name = name})
		case lexer.Function:
			name := strings.clone(val.name)
			append(&operator_stack, lexer.Function{name = name})
		case lexer.Operator:
			if val != .NEG {
				token_info := get_operator_info(token)

				for len(operator_stack) > 0 {
					top_operator := operator_stack[len(operator_stack) - 1]
					if _, is_left_parenthese := top_operator.(lexer.Left_Parenthesis);
					   is_left_parenthese {
						break
					}

					top_info := get_operator_info(top_operator)

					if top_info.precedence > token_info.precedence ||
					   (top_info.precedence == token_info.precedence &&
							   token_info.associativity == .LEFT) {
						append(&output_queue, pop(&operator_stack))
					} else {
						break
					}
				}
			}
			append(&operator_stack, token)
		case lexer.Comma:
			for len(operator_stack) > 0 {
				top_operator := operator_stack[len(operator_stack) - 1]
				if _, is_left_parenthese := top_operator.(lexer.Left_Parenthesis);
				   is_left_parenthese {
					break
				}


				append(&output_queue, pop(&operator_stack))
			}

			if len(operator_stack) == 0 {
				destroy_tokens(output_queue)
				return {}, Mismatched_Parenthesis{}
			}
		case lexer.Left_Parenthesis:
			append(&operator_stack, token)
		case lexer.Right_Parenthesis:
			for len(operator_stack) > 0 {
				top_operator := operator_stack[len(operator_stack) - 1]
				if _, is_left_parenthese := top_operator.(lexer.Left_Parenthesis);
				   is_left_parenthese {
					break
				}


				append(&output_queue, pop(&operator_stack))
			}

			if len(operator_stack) == 0 {
				destroy_tokens(output_queue)
				return {}, Mismatched_Parenthesis{}
			}


			pop(&operator_stack)

			if len(operator_stack) > 0 {
				top_operator := operator_stack[len(operator_stack) - 1]
				if _, is_function := top_operator.(lexer.Function); is_function {
					append(&output_queue, pop(&operator_stack))
				}
			}
		}
	}

	for len(operator_stack) > 0 {
		operator := pop(&operator_stack)
		if _, is_left_parenthese := operator.(lexer.Left_Parenthesis); is_left_parenthese {
			destroy_tokens(output_queue)
			return {}, Mismatched_Parenthesis{}
		}

		append(&output_queue, operator)
	}

	return output_queue, nil
}

get_operator_info :: proc(token: lexer.Token) -> Operator_Info {
	#partial switch val in token {
	case lexer.Operator:
		switch val {
		case .ADD:
			return {1, .LEFT}
		case .SUB:
			return {1, .LEFT}
		case .MUL:
			return {2, .LEFT}
		case .DIV:
			return {2, .LEFT}
		case .IMP_MUL:
			return {3, .LEFT}
		case .NEG:
			return {4, .RIGHT}
		case .POW:
			return {5, .RIGHT}
		}
	}

	return {0, .LEFT}
}

destroy_tokens :: proc(tokens: [dynamic]lexer.Token) {
	for token in tokens {
		#partial switch val in token {
		case lexer.Function:
			delete(val.name)
		case lexer.Variable:
			delete(val.name)
		}
	}

	delete(tokens)
}
