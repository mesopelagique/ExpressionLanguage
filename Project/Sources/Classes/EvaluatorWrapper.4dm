
property evaluator : cs.Evaluator
property ast : Object

Class constructor ($evaluator: cs.Evaluator; $ast: Object)
    This.evaluator:=$evaluator
    This.ast:=$ast

Function eval() : Variant
    return This.evaluator.eval(This.ast)
