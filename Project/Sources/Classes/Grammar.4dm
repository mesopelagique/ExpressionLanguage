
property elements : Object
property functions : Object
property transforms : Object

Class constructor
	This:C1470.elements:={}
	
	This:C1470.elements["."]:={type: "dot"}
	
	This:C1470.elements["["]:={type: "openBracket"}
	This:C1470.elements["]"]:={type: "closeBracket"}
	This:C1470.elements["|"]:={type: "pipe"}
	This:C1470.elements["{"]:={type: "openCurl"}
	This:C1470.elements["}"]:={type: "closeCurl"}
	This:C1470.elements[":"]:={type: "colon"}
	This:C1470.elements[","]:={type: "comma"}
	This:C1470.elements["("]:={type: "openParen"}
	This:C1470.elements[")"]:={type: "closeParen"}
	This:C1470.elements["?"]:={type: "question"}
	
	This:C1470.elements["+"]:={\
		type: "binaryOp"; \
		precedence: 30; \
		eval: Formula:C1597($1+$2)\
		}
	This:C1470.elements["-"]:={\
		type: "binaryOp"; \
		precedence: 30; \
		eval: Formula:C1597($1-$2)\
		}
	This:C1470.elements["*"]:={\
		type: "binaryOp"; \
		precedence: 40; \
		eval: Formula:C1597($1*$2)\
		}
	This:C1470.elements["/"]:={\
		type: "binaryOp"; \
		precedence: 40; \
		eval: Formula:C1597($1/$2)\
		}
/*
This.elements["//"]:={\
type: "binaryOp"; \
precedence: 40; \
eval: Formula(Trunc($1/$2))\
}
*/
	This:C1470.elements["%"]:={\
		type: "binaryOp"; \
		precedence: 50; \
		eval: Formula:C1597($1%$2)\
		}
	This:C1470.elements["^"]:={\
		type: "binaryOp"; \
		precedence: 50; \
		eval: Formula:C1597($1^$2)\
		}
	This:C1470.elements["=="]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($1=$2)\
		}
	This:C1470.elements["!="]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($1#$2)\
		}
	This:C1470.elements[">"]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($1>$2)\
		}
	This:C1470.elements[">="]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($1>=$2)\
		}
	This:C1470.elements["<"]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($1<$2)\
		}
	This:C1470.elements["<="]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($1<=$2)\
		}
	This:C1470.elements["&&"]:={\
		type: "binaryOp"; \
		precedence: 10; \
		evalOnDemand: Formula:C1597(Choose:C955($1.eval(); $2.eval(); False:C215))\
		}
	This:C1470.elements["||"]:={\
		type: "binaryOp"; \
		precedence: 10; \
		evalOnDemand: Formula:C1597(Choose:C955($1.eval(); True:C214; $2.eval()))\
		}
	var $self:=This:C1470
	This:C1470.elements["in"]:={\
		type: "binaryOp"; \
		precedence: 20; \
		eval: Formula:C1597($self.inOperator($1; $2))\
		}
	This:C1470.elements["!"]:={\
		type: "unaryOp"; \
		precedence: 999; \
		eval: Formula:C1597(Not:C34($1))\
		}
	
	This:C1470.functions:={}
	This:C1470.transforms:={}
	
Function inOperator($left : Variant; $right : Variant) : Boolean
	If (Value type:C1509($right)=Is text:K8:3)
		return (Position:C15($left; $right)>0)
	End if 
	If (Value type:C1509($right)=Is collection:K8:32)
		return ($right.indexOf($left)#-1)
	End if 
	return False:C215
	
Function addBinaryOp($op : Text; $precedence : Integer; $eval : Object; $evalOnDemand : Boolean)
	var $def : Object
	$def:={type: "binaryOp"; precedence: $precedence}
	If ($evalOnDemand)
		$def.evalOnDemand:=$eval
	Else 
		$def.eval:=$eval
	End if 
	This:C1470.elements[$op]:=$def
	
Function addUnaryOp($op : Text; $eval : Object)
	This:C1470.elements[$op]:={type: "unaryOp"; precedence: 999; eval: $eval}
	