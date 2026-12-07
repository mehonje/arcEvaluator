package lexer

import "core:strconv"
import "core:strings"
import "core:unicode"

Lexer :: struct {
	expression_string: string,
	idx:               int,
	char:              rune,
	string_builder:    ^strings.Builder,
}

lex :: proc(expression_string: string) -> ([dynamic]Token, LexerError) {
	tokens := make([dynamic]Token)

	string_builder := strings.builder_make()
	defer strings.builder_destroy(&string_builder)


	lexer := Lexer {
		expression_string = expression_string,
		idx               = 0,
		char              = 0,
		string_builder    = &string_builder,
	}

	advance(&lexer)

	previous_token: Token = nil

	lex_loop: for {
		token, err := get_next_token(&lexer, previous_token)
		if err != nil {
			destroy_tokens(tokens)
			return {}, err
		}

		#partial switch val in token {
		case Eol:
			break lex_loop
		}

		append(&tokens, token)

		previous_token = token
	}

	return tokens, nil
}

get_next_token :: proc(lexer: ^Lexer, previous_token: Token) -> (Token, LexerError) {
	strings.builder_reset(lexer.string_builder)

	for unicode.is_white_space(lexer.char) {
		advance(lexer)
	}

	if lexer.char == 0 {
		return Eol{}, nil
	}

	if unicode.is_digit(lexer.char) {
		dots := 0

		for (unicode.is_digit(lexer.char) || lexer.char == '.') {
			if lexer.char == '.' {
				dots += 1
			}
			strings.write_rune(lexer.string_builder, lexer.char)
			advance(lexer)
		}

		num_str := strings.to_string(lexer.string_builder^)

		if dots == 0 {
			int_val, ok := strconv.parse_i64(num_str)
			if !ok {
				return {}, ParseError{str = num_str}
			}

			return Number{val = f64(int_val)}, nil
		} else if dots == 1 {
			float_val, ok := strconv.parse_f64(num_str)
			if !ok {
				return {}, ParseError{str = num_str}
			}

			return Number{val = float_val}, nil
		} else {
			return {}, ParseError{str = num_str}
		}
	}

	if lexer.char == '+' {
		advance(lexer)
		return Operator.ADD, nil
	} else if lexer.char == '-' {
		_, is_operator := previous_token.(Operator)
		_, is_left_parenthese := previous_token.(Left_Parenthesis)
		_, is_comma := previous_token.(Comma)

		advance(lexer)
		if previous_token == nil || is_operator || is_left_parenthese || is_comma {
			return Operator.NEG, nil
		} else {
			return Operator.SUB, nil
		}
	} else if lexer.char == '*' {
		advance(lexer)
		return Operator.MUL, nil
	} else if lexer.char == '/' {
		advance(lexer)
		return Operator.DIV, nil
	} else if lexer.char == '^' {
		advance(lexer)
		return Operator.POW, nil
	}


	if lexer.char == '(' {
		advance(lexer)
		return Left_Parenthesis{}, nil
	}

	if lexer.char == ')' {
		advance(lexer)
		return Right_Parenthesis{}, nil
	}

	if lexer.char == ',' {
		advance(lexer)
		return Comma{}, nil
	}

	if unicode.is_alpha(lexer.char) {
		start_idx := lexer.idx

		function := false

		for unicode.is_alpha(lexer.char) || lexer.char == '_' || lexer.char == '(' {
			if lexer.char == '(' {
				function = true
				break
			}

			strings.write_rune(lexer.string_builder, lexer.char)

			advance(lexer)
		}

		name := strings.clone(strings.to_string(lexer.string_builder^))

		if function {
			return Function{name = name}, nil
		}

		return Variable{name = name}, nil
	}

	return {}, UnknownCharacterError{char = lexer.char}
}

advance :: proc(lexer: ^Lexer) -> rune {
	if lexer.idx >= len(lexer.expression_string) {
		lexer.char = 0
		return 0
	}

	char := rune(lexer.expression_string[lexer.idx])
	lexer.idx += 1
	lexer.char = char

	return char
}

destroy_tokens :: proc(tokens: [dynamic]Token) {
	for token in tokens {
		#partial switch val in token {
		case Function:
			delete(val.name)
		case Variable:
			delete(val.name)
		}
	}

	delete(tokens)
}
