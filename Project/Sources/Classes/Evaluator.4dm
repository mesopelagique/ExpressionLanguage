
property grammar : cs:C1710.Grammar
property context : Object
property relContext : Variant

Class constructor($grammar : cs:C1710.Grammar; $context : Object; $relativeContext : Variant)
	This:C1470.grammar:=$grammar
	This:C1470.context:=$context
	If (This:C1470.context=Null:C1517)
		This:C1470.context:={}
	End if 
	This:C1470.relContext:=$relativeContext
	If (This:C1470.relContext=Null:C1517)
		This:C1470.relContext:=This:C1470.context
	End if 
	
Function eval($ast : Object) : Variant
	If ($ast=Null:C1517)
		return Null:C1517
	End if 
	
	// Dispatch based on AST type
	Case of 
		: ($ast.type="Literal")
			return This:C1470.Literal($ast)
		: ($ast.type="Identifier")
			return This:C1470.Identifier($ast)
		: ($ast.type="BinaryExpression")
			return This:C1470.BinaryExpression($ast)
		: ($ast.type="UnaryExpression")
			return This:C1470.UnaryExpression($ast)
		: ($ast.type="ObjectLiteral")
			return This:C1470.ObjectLiteral($ast)
		: ($ast.type="ArrayLiteral")
			return This:C1470.ArrayLiteral($ast)
		: ($ast.type="ConditionalExpression")
			return This:C1470.ConditionalExpression($ast)
		: ($ast.type="FilterExpression")
			return This:C1470.FilterExpression($ast)
		: ($ast.type="FunctionCall")
			return This:C1470.FunctionCall($ast)
		Else 
			throw:C1805({message: "Unknown AST type: "+$ast.type})
	End case 
	
Function evalArray($arr : Collection) : Collection
	var $res : Collection
	$res:=New collection:C1472
	var $elem : Object
	For each ($elem; $arr)
		$res.push(This:C1470.eval($elem))
	End for each 
	return $res
	
Function evalMap($map : Object) : Object
	var $res : Object
	$res:={}
	var $key : Text
	For each ($key; $map)
		$res[$key]:=This:C1470.eval($map[$key])
	End for each 
	return $res
	
	// --- Handlers ---
	
Function ArrayLiteral($ast : Object) : Collection
	return This:C1470.evalArray($ast.value)
	
Function BinaryExpression($ast : Object) : Variant
	var $op : Object
	$op:=This:C1470.grammar.elements[$ast.operator]
	
	If ($op.evalOnDemand#Null:C1517)
		// Create wrappers for lazy evaluation
		// We need an object that has an .eval() method
		var $leftWrap : cs:C1710.EvaluatorWrapper
		$leftWrap:=cs:C1710.EvaluatorWrapper.new(This:C1470; $ast.left)
		
		var $rightWrap : cs:C1710.EvaluatorWrapper
		$rightWrap:=cs:C1710.EvaluatorWrapper.new(This:C1470; $ast.right)
		
		return $op.evalOnDemand.call(This:C1470; $leftWrap; $rightWrap)
	Else 
		var $leftVal : Variant
		$leftVal:=This:C1470.eval($ast.left)
		var $rightVal : Variant
		$rightVal:=This:C1470.eval($ast.right)
		return $op.eval.call(This:C1470; $leftVal; $rightVal)
	End if 
	
Function ConditionalExpression($ast : Object) : Variant
	var $test : Variant
	$test:=This:C1470.eval($ast.test)
	
	If (OB Is true($ast; "consequent"))
		If ($test)
			return This:C1470.eval($ast.consequent)
		End if 
		return This:C1470.eval($ast.alternate)
	Else 
		If ($test)
			return $test
		End if 
		return This:C1470.eval($ast.alternate)
	End if 
	
Function FilterExpression($ast : Object) : Variant
	var $subject : Variant
	$subject:=This:C1470.eval($ast.subject)
	
	If ($ast.relative)
		return This:C1470._filterRelative($subject; $ast.expr)
	Else 
		return This:C1470._filterStatic($subject; $ast.expr)
	End if 
	
Function FunctionCall($ast : Object) : Variant
	var $poolName : Text
	$poolName:=$ast.pool  // "functions" or "transforms"
	
	var $pool : Object
	$pool:=This:C1470.grammar[$poolName]
	
	var $func : Object  // Formula
	$func:=$pool[$ast.name]
	
	If ($func=Null:C1517)
		throw:C1805({message: $poolName+" "+$ast.name+" is not defined."})
	End if 
	
	var $args : Collection
	$args:=This:C1470.evalArray($ast.args)
	
	return $func.apply(This:C1470; $args)
	
Function Identifier($ast : Object) : Variant
	If (OB Is defined:C1231($ast; "from"))
		var $context : Variant
		$context:=This:C1470.eval($ast.from)
		
		If ($context=Null:C1517)
			return Null:C1517  // Undefined in JS returns undefined
		End if 
		
		If (Value type:C1509($context)=Is collection:K8:32)
			$context:=$context[0]
		End if 
		
		// Check if context is object or collection
		If (Value type:C1509($context)=Is object:K8:27)
			return $context[$ast.value]
		End if 
		// If collection, maybe integer index?
		// But Identifier value is text. "0" -> 0
		// We supports array access via [index] which parses to FilterExpression or similar?
		// No, `exes[2]` -> identifier "exes", filter "[2]".
		// But `name.first` -> identifier "name", identifier "first", encapsulated.
		// If we have `from`, we access property.
		return Null:C1517
	Else 
		If ($ast.relative)
			// Check for implicit self-reference (empty identifier in relative context)
			If ($ast.value="")
				return This:C1470.relContext
			End if 
			
			If (Value type:C1509(This:C1470.relContext)=Is object:K8:27)
				return This:C1470.relContext[$ast.value]
			End if 
			// If relContext is not object (e.g. primitive in array filter), what then?
			// But if value is not empty, we are trying to access property of primitive?
			// return undefined
			return Null:C1517
		Else 
			return This:C1470.context[$ast.value]
		End if 
	End if 
	
Function Literal($ast : Object) : Variant
	return $ast.value
	
Function ObjectLiteral($ast : Object) : Object
	return This:C1470.evalMap($ast.value)
	
Function UnaryExpression($ast : Object) : Variant
	var $right : Variant
	$right:=This:C1470.eval($ast.right)
	return This:C1470.grammar.elements[$ast.operator].eval.call(This:C1470; $right)
	
Function _filterRelative($subject : Variant; $expr : Object) : Collection
	var $results : Collection
	$results:=New collection:C1472
	
	var $subjects : Collection
	If (Value type:C1509($subject)=Is collection:K8:32)
		$subjects:=$subject
	Else 
		$subjects:=New collection:C1472($subject)
	End if 
	
	var $elem : Variant
	For each ($elem; $subjects)
		var $subEval : cs:C1710.Evaluator
		$subEval:=cs:C1710.Evaluator.new(This:C1470.grammar; This:C1470.context; $elem)
		If ($subEval.eval($expr))
			$results.push($elem)
		End if 
	End for each 
	
	return $results
	
Function _filterStatic($subject : Variant; $expr : Object) : Variant
	var $res : Variant
	$res:=This:C1470.eval($expr)
	
	If (Value type:C1509($res)=Is boolean:K8:9)
		If ($res)
			return $subject
		Else 
			return Null:C1517
		End if 
	End if 
	
	// Access property/index
	If (Value type:C1509($subject)=Is collection:K8:32)
		// Expect integer index
		return $subject[$res]
	End if 
	
	If (Value type:C1509($subject)=Is object:K8:27)
		return $subject[String:C10($res)]
	End if 
	
	return Null:C1517
	