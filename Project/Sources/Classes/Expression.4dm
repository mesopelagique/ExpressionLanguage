
property grammar : cs.Grammar
property ast : Object

Class constructor ($grammar: cs.Grammar; $ast: Object)
    This.grammar:=$grammar
    This.ast:=$ast

Function eval($context: Object) : Variant
    var $evaluator: cs.Evaluator
    $evaluator:=cs.Evaluator.new(This.grammar; $context)
    return $evaluator.eval(This.ast)
