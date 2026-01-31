
property grammar : cs.Grammar

Class constructor
    This.grammar:=cs.Grammar.new()

Function addBinaryOp($op: Text; $precedence: Integer; $eval: Object; $evalOnDemand: Boolean)
    This.grammar.addBinaryOp($op; $precedence; $eval; $evalOnDemand)

Function addUnaryOp($op: Text; $eval: Object)
    This.grammar.addUnaryOp($op; $eval)

Function addFunction($name: Text; $func: Object)
    This.grammar.functions[$name]:=$func

Function addTransform($name: Text; $func: Object)
    This.grammar.transforms[$name]:=$func

Function compile($expression: Text) : cs.Expression
    var $lexer: cs.Lexer
    $lexer:=cs.Lexer.new(This.grammar)
    
    var $tokens: Collection
    $tokens:=$lexer.tokenize($expression)
    
    var $parser: cs.Parser
    $parser:=cs.Parser.new(This.grammar)
    $parser.addTokens($tokens)
    
    var $ast: Object
    $ast:=$parser.complete()
    
    return cs.Expression.new(This.grammar; $ast)

Function eval($expression: Text; $context: Object) : Variant
    var $expr: cs.Expression
    $expr:=This.compile($expression)
    return $expr.eval($context)
