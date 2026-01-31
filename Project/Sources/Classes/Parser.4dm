
property grammar : cs.Grammar
property state : Text
property tree : Object
property exprStr : Text
property relative : Boolean
property stopMap : Object
property cursor : Object
property subParser : cs.Parser
property parentStop : Boolean
property states : Object
property nextIdentEncapsulate : Boolean
property nextIdentRelative : Boolean
property curObjKey : Text

Class constructor($grammar : cs.Grammar; $prefix : Text; $stopMap : Object)
	This.grammar:=$grammar
	This.state:="expectOperand"
	This.tree:=Null
	This.exprStr:=""
	If ($prefix#"")
		This.exprStr:=$prefix
	End if 
	This.relative:=False
	This.stopMap:=$stopMap
	If (This.stopMap=Null)
		This.stopMap:={}
	End if 
	
	This.cursor:=Null
	This.subParser:=Null
	This.parentStop:=False
	
	This._initStates()
	
Function _initStates()
	This.states:={}
	
	// expectOperand
	This.states.expectOperand:={\
		tokenTypes: {\
		literal: {toState: "expectBinOp"}; \
		identifier: {toState: "identifier"}; \
		unaryOp: {}; \
		openParen: {toState: "subExpression"}; \
		openCurl: {toState: "expectObjKey"; handler: Formula(This.objStart())}; \
		dot: {toState: "traverse"}; \
		openBracket: {toState: "arrayVal"; handler: Formula(This.arrayStart())}\
		}\
		}
	
	// expectBinOp
	This.states.expectBinOp:={\
		tokenTypes: {\
		binaryOp: {toState: "expectOperand"}; \
		pipe: {toState: "expectTransform"}; \
		dot: {toState: "traverse"}; \
		question: {toState: "ternaryMid"; handler: Formula(This.ternaryStart())}\
		}; \
		completable: True\
		}
	
	// expectTransform
	This.states.expectTransform:={\
		tokenTypes: {\
		identifier: {toState: "postTransform"; handler: Formula(This.transform($1))}\
		}\
		}
	
	// expectObjKey
	This.states.expectObjKey:={\
		tokenTypes: {\
		literal: {toState: "expectKeyValSep"; handler: Formula(This.objKey($1))}; \
		identifier: {toState: "expectKeyValSep"; handler: Formula(This.objKey($1))}; \
		closeCurl: {toState: "expectBinOp"}\
		}\
		}
	
	// expectKeyValSep
	This.states.expectKeyValSep:={\
		tokenTypes: {\
		colon: {toState: "objVal"}\
		}\
		}
	
	// postTransform
	This.states.postTransform:={\
		tokenTypes: {\
		openParen: {toState: "argVal"}; \
		binaryOp: {toState: "expectOperand"}; \
		dot: {toState: "traverse"}; \
		openBracket: {toState: "filter"}; \
		pipe: {toState: "expectTransform"}\
		}; \
		completable: True\
		}
	
	// postArgs
	This.states.postArgs:={\
		tokenTypes: {\
		binaryOp: {toState: "expectOperand"}; \
		dot: {toState: "traverse"}; \
		openBracket: {toState: "filter"}; \
		pipe: {toState: "expectTransform"}\
		}; \
		completable: True\
		}
	
	// identifier
	This.states.identifier:={\
		tokenTypes: {\
		binaryOp: {toState: "expectOperand"}; \
		dot: {toState: "traverse"}; \
		openBracket: {toState: "filter"}; \
		openParen: {toState: "argVal"; handler: Formula(This.functionCall())}; \
		pipe: {toState: "expectTransform"}; \
		question: {toState: "ternaryMid"; handler: Formula(This.ternaryStart())}\
		}; \
		completable: True\
		}
	
	// traverse
	This.states.traverse:={\
		tokenTypes: {\
		identifier: {toState: "identifier"}; \
		binaryOp: {toState: "expectOperand"; handler: Formula(This.traverseBinaryOp($1))}; \
		unaryOp: {toState: "expectOperand"; handler: Formula(This.traverseUnaryOp($1))}; \
		openBracket: {toState: "filter"; handler: Formula(This.traverseFilter($1))}; \
		dot: {toState: "traverse"}\
		}\
		}
	
	// filter
	This.states.filter:={\
		subHandler: Formula(This.h_filter($1)); \
		endStates: {\
		closeBracket: "identifier"\
		}\
		}
	
	// subExpression
	This.states.subExpression:={\
		subHandler: Formula(This.subExpression($1)); \
		endStates: {\
		closeParen: "expectBinOp"\
		}\
		}
	
	// argVal
	This.states.argVal:={\
		subHandler: Formula(This.argVal($1)); \
		endStates: {\
		comma: "argVal"; \
		closeParen: "postArgs"\
		}\
		}
	
	// objVal
	This.states.objVal:={\
		subHandler: Formula(This.objVal($1)); \
		endStates: {\
		comma: "expectObjKey"; \
		closeCurl: "expectBinOp"\
		}\
		}
	
	// arrayVal
	This.states.arrayVal:={\
		subHandler: Formula(This.arrayVal($1)); \
		endStates: {\
		comma: "arrayVal"; \
		closeBracket: "expectBinOp"\
		}\
		}
	
	// ternaryMid
	This.states.ternaryMid:={\
		subHandler: Formula(This.ternaryMid($1)); \
		endStates: {\
		colon: "ternaryEnd"\
		}\
		}
	
	// ternaryEnd
	This.states.ternaryEnd:={\
		subHandler: Formula(This.ternaryEnd($1)); \
		completable: True\
		}
	
Function addToken($token : Object) : Variant
	If (This.state="complete")
		throw({message: "Cannot add a new token to a completed Parser"})
	End if 
	
	var $state : Object
	$state:=This.states[This.state]
	var $startExpr : Text
	$startExpr:=This.exprStr
	This.exprStr:=This.exprStr+$token.raw
	
	If ($state.subHandler#Null)
		If (This.subParser=Null)
			This._startSubExpression($startExpr)
		End if 
		
		var $stopState : Variant
		$stopState:=This.subParser.addToken($token)
		
		If ($stopState#Null)
			This._endSubExpression()
			If (This.parentStop)
				return $stopState
			End if 
			This.state:=$stopState
		End if 
		
	Else 
		If ($state.tokenTypes[$token.type]#Null)
			var $typeOpts : Object
			$typeOpts:=$state.tokenTypes[$token.type]
			
			// Invoke handler
			If ($typeOpts.handler#Null)
				$typeOpts.handler.call(This; $token)
			Else 
				// Default handlers based on token type
				// We use dynamic calling or specific formulas?
				// Or implementing a switch here?
				// Better to have method names match types.
				Case of 
					: ($token.type="binaryOp")
						This.binaryOp($token)
					: ($token.type="dot")
						This.dot($token)
					: ($token.type="identifier")
						This.identifier($token)
					: ($token.type="literal")
						This.literal($token)
					: ($token.type="unaryOp")
						This.unaryOp($token)
				End case 
			End if 
			
			If ($typeOpts.toState#Null)
				This.state:=$typeOpts.toState
			End if 
			
		Else 
			If (This.stopMap[$token.type]#Null)
				return This.stopMap[$token.type]
			Else 
				throw({message: "Token "+$token.raw+" ("+$token.type+") unexpected in expression: "+This.exprStr+" at state: "+This.state})
			End if 
		End if 
	End if 
	
	return Null
	
Function addTokens($tokens : Collection)
	var $token : Object
	For each ($token; $tokens)
		This.addToken($token)
	End for each 
	
Function complete() : Object
	If ((This.cursor#Null) && (Not(OB Is true(This.states[This.state]; "completable"))))
		throw({message: "Unexpected end of expression: "+This.exprStr})
	End if 
	
	If (This.subParser#Null)
		This._endSubExpression()
	End if 
	
	This.state:="complete"
	
	If (This.cursor#Null)
		return This.tree
	Else 
		return Null
	End if 
	
Function _startSubExpression($exprStr : Text)
	var $endStates : Object
	$endStates:=This.states[This.state].endStates
	
	If ($endStates=Null)
		This.parentStop:=True
		$endStates:=This.stopMap
	End if 
	
	This.subParser:=cs.Parser.new(This.grammar; $exprStr; $endStates)
	
Function _endSubExpression()
	This.states[This.state].subHandler.call(This; This.subParser.complete())
	This.subParser:=Null
	
Function _placeAtCursor($node : Object)
	If (This.cursor=Null)
		This.tree:=$node
	Else 
		This.cursor.right:=$node
		This._setParent($node; This.cursor)
	End if 
	This.cursor:=$node
	
Function _placeBeforeCursor($node : Object)
	This.cursor:=This.cursor._parent
	This._placeAtCursor($node)
	
Function _setParent($node : Object; $parent : Object)
	// We cannot use non-enumerable properties easily in 4D objects
	// Using simple property
	$node._parent:=$parent
	
	// --- Handlers ---
	
Function argVal($ast : Object)
	If ($ast#Null)
		This.cursor.args.push($ast)
	End if 
	
Function arrayStart()
	This._placeAtCursor({type: "ArrayLiteral"; value: []})
	
Function arrayVal($ast : Object)
	If ($ast#Null)
		This.cursor.value.push($ast)
	End if 
	
Function binaryOp($token : Object)
	var $precedence : Integer
	$precedence:=This.grammar.elements[$token.value].precedence
	If ($precedence=0)
		$precedence:=0
	End if 
	
	var $parent : Object
	$parent:=This.cursor._parent
	
	While (($parent#Null) && ($parent.operator#Null) && (This.grammar.elements[$parent.operator].precedence>=$precedence))
		This.cursor:=$parent
		$parent:=$parent._parent
	End while 
	
	var $node : Object
	$node:={type: "BinaryExpression"; operator: $token.value; left: This.cursor}
	
	This._setParent(This.cursor; $node)
	This.cursor:=$parent
	This._placeAtCursor($node)
	
Function dot($token : Object)
	This.nextIdentEncapsulate:=((This.cursor#Null) && (This.cursor.type#"UnaryExpression") && ((This.cursor.type#"BinaryExpression") || ((This.cursor.type="BinaryExpression") && (This.cursor.right#Null))))
	
	This.nextIdentRelative:=(This.cursor=Null) || ((This.cursor#Null) && Not(This.nextIdentEncapsulate))
	
	If (This.nextIdentRelative)
		This.relative:=True
	End if 
	
Function traverseBinaryOp($token : Object)
	If (This.cursor=Null)
		This._placeAtCursor({type: "Identifier"; value: ""; relative: True})
	End if 
	This.binaryOp($token)
	
Function traverseUnaryOp($token : Object)
	If (This.cursor=Null)
		This._placeAtCursor({type: "Identifier"; value: ""; relative: True})
	End if 
	This.unaryOp($token)
	
Function traverseFilter($token : Object)
	If (This.cursor=Null)
		This._placeAtCursor({type: "Identifier"; value: ""; relative: True})
	End if 
	// Standard filter handler call? Actually standard handler is subHandler.
	// But tokenTypes openBracket uses subExpression or filter?
	// In identifier state: openBracket: {toState: "filter"}
	// filter state has subHandler.
	// Here we traverse -> filter via openBracket.
	// We just need to transition to filter state. filter state will handle subExpression via subHandler?
	// Wait, state "filter" has subHandler. addToken calls subHandler if present.
	// BUT addToken checks state properties of CURRENT state to determine subHandler?
	// No: $state:=This.states[This.state]
	// If toState is "filter", the next token will be processed in "filter" state.
	// But the openBracket token itself triggers the transition.
	// In identifier state: openBracket: {toState: "filter"}
	// It does NOT have a handler.
	// So openBracket is consumed. The next tokens go to subHandler of filter?
	// No: subHandler intercepts ALL tokens until subExpression ends.
	// So if we transition to "filter", we need to start subExpression?
	// `identifier` state definition for `openBracket` has NO handler.
	// AND `filter` state has `subHandler`.
	// Does `addToken` look at NEW state subHandler?
	// `addToken`:
	// `$state:=This.states[This.state]`
	// ... `If ($state.subHandler#Null)` ...
	// So if current state is `traverse`, it has NO subHandler.
	// We handle `openBracket` in `traverse`.
	// Then we set state to `filter`.
	// Next token (inside brackets) will see `filter` state which HAS subHandler.
	// So `traverseFilter` just ensures node exists.
	
Function h_filter($ast : Object)
	This._placeBeforeCursor({\
		type: "FilterExpression"; \
		expr: $ast; \
		relative: This.subParser.relative; \
		subject: This.cursor\
		})
	
Function functionCall()
	This._placeBeforeCursor({\
		type: "FunctionCall"; \
		name: This.cursor.value; \
		args: []; \
		pool: "functions"\
		})
	
Function identifier($token : Object)
	var $node : Object
	$node:={type: "Identifier"; value: $token.value}
	
	If (This.nextIdentEncapsulate)
		$node.from:=This.cursor
		This._placeBeforeCursor($node)
		This.nextIdentEncapsulate:=False
	Else 
		If (This.nextIdentRelative)
			$node.relative:=True
			This.nextIdentRelative:=False
		End if 
		This._placeAtCursor($node)
	End if 
	
Function literal($token : Object)
	This._placeAtCursor({type: "Literal"; value: $token.value})
	
Function objKey($token : Object)
	This.curObjKey:=$token.value
	
Function objStart()
	This._placeAtCursor({type: "ObjectLiteral"; value: {}})
	
Function objVal($ast : Object)
	This.cursor.value[This.curObjKey]:=$ast
	
Function subExpression($ast : Object)
	This._placeAtCursor($ast)
	
Function ternaryEnd($ast : Object)
	This.cursor.alternate:=$ast
	
Function ternaryMid($ast : Object)
	This.cursor.consequent:=$ast
	
Function ternaryStart()
	This.tree:={type: "ConditionalExpression"; test: This.tree}
	This.cursor:=This.tree
	
Function transform($token : Object)
	This._placeBeforeCursor({\
		type: "FunctionCall"; \
		name: $token.value; \
		args: New collection(This.cursor); \
		pool: "transforms"\
		})
	
Function unaryOp($token : Object)
	This._placeAtCursor({type: "UnaryExpression"; operator: $token.value})
