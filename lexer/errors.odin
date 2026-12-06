package lexer

LexerError :: union {
	UnknownCharacterError,
	ParseError,
}

UnknownCharacterError :: struct {
	char: rune,
}

ParseError :: struct {
	str: string,
}
