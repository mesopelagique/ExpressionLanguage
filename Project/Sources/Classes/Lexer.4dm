
property grammar : cs:C1710.Grammar
property numericRegex : Text
property identRegex : Text
property escEscRegex : Text
property whitespaceRegex : Text
property preOpRegexElems : Collection
property postOpRegexElems : Collection
property minusNegatesAfter : Collection
property splitRegex : Text

Class constructor($grammar : cs:C1710.Grammar)
	This:C1470.grammar:=$grammar
	This:C1470.numericRegex:="^-?(?:(?:[0-9]*\\.[0-9]+)|[0-9]+)$"
	This:C1470.identRegex:="^[a-zA-Zа-яА-Я_\\u00C0-\\u00D6\\u00D8-\\u00F6\\u00F8-\\u00FF$][a-zA-Zа-яА-Я0-9_\\u00C0-\\u00D6\\u00D8-\\u00F6\\u00F8-\\u00FF$]*$"
	This:C1470.escEscRegex:="\\\\\\\\"
	This:C1470.whitespaceRegex:="^\\s*$"
	This:C1470.splitRegex:=""
	
	This:C1470.preOpRegexElems:=New collection:C1472(\
		"'(?:[^'\\\\]|\\\\.)*'"; \
		"\"(?:[^\"\\\\]|\\\\.)*\""; \
		"\\s+"; \
		"\\btrue\\b"; \
		"\\bfalse\\b"\
		)
	
	This:C1470.postOpRegexElems:=New collection:C1472(\
		"[a-zA-Zа-яА-Я_\\u00C0-\\u00D6\\u00D8-\\u00F6\\u00F8-\\u00FF$][a-zA-Z0-9а-яА-Я_\\u00C0-\\u00D6\\u00D8-\\u00F6\\u00F8-\\u00FF$]*"; \
		"(?:(?:[0-9]*\\.[0-9]+)|[0-9]+)"\
		)
	
	This:C1470.minusNegatesAfter:=New collection:C1472(\
		"binaryOp"; \
		"unaryOp"; \
		"openParen"; \
		"openBracket"; \
		"question"; \
		"colon"\
		)
	
Function tokenize($str : Text) : Collection
	var $elements : Collection:=This:C1470.getElements($str)
	return This:C1470.getTokens($elements)
	
Function getElements($str : Text) : Collection
	var $regex : Text
	$regex:=This:C1470._getSplitRegex()
	var $elements : Collection:=New collection:C1472
	
	var $start : Integer:=1
	var $pos : Integer
	var $len : Integer
	var $found : Boolean
	var $match : Text
	
	Repeat 
		$found:=Match regex:C1019($regex; $str; 1; $pos; $len)
		If ($found)
			// Avoid infinite loop if match is empty
			If ($len=0)
				// Consume one character if match is empty to force progress
				// This shouldn't happen with correct regex but is a safety net
				$elements.push($str[[1]])
				$str:=Substring:C12($str; 2)
			Else 
				$match:=Substring:C12($str; $pos; $len)
				
				If ($pos>1)
					$elements.push(Substring:C12($str; 1; $pos-1))
				End if 
				
				$elements.push($match)
				$str:=Substring:C12($str; $pos+$len)
			End if 
		Else 
			If (Length:C16($str)>0)
				$elements.push($str)
				$str:=""
			End if 
		End if 
		
	Until (Length:C16($str)=0)
	
	return $elements
	
Function getTokens($elements : Collection) : Collection
	var $tokens : Collection
	$tokens:=New collection:C1472
	var $negate : Boolean:=False:C215
	
	var $elem : Text
	var $i : Integer
	For each ($elem; $elements)
		If (This:C1470._isWhitespace($elem))
			If ($tokens.length>0)
				$tokens[$tokens.length-1].raw:=$tokens[$tokens.length-1].raw+$elem
			End if 
		Else 
			If (($elem="-") && This:C1470._isNegative($tokens))
				$negate:=True:C214
			Else 
				If ($negate)
					$elem:="-"+$elem
					$negate:=False:C215
				End if 
				$tokens.push(This:C1470._createToken($elem))
			End if 
		End if 
	End for each 
	
	If ($negate)
		$tokens.push(This:C1470._createToken("-"))
	End if 
	
	return $tokens
	
Function _createToken($element : Text) : Object
	var $token : Object
	$token:={type: "literal"; value: $element; raw: $element}
	
	If (($element[[1]]="'") | ($element[[1]]="\""))
		$token.value:=This:C1470._unquote($element)
	Else 
		If (Match regex:C1019(This:C1470.numericRegex; $element))
			$token.value:=Num:C11($element)
		Else 
			If ($element="true")
				$token.type:="literal"
				$token.value:=True:C214
			Else 
				If ($element="false")
					$token.type:="literal"
					$token.value:=False:C215
				Else 
					If (This:C1470.grammar.elements[$element]#Null:C1517)
						$token.type:=This:C1470.grammar.elements[$element].type
					Else 
						If (Match regex:C1019(This:C1470.identRegex; $element))
							$token.type:="identifier"
						Else 
							throw:C1805({message: "Invalid expression token: "+$element})
						End if 
					End if 
				End if 
			End if 
		End if 
	End if 
	
	return $token
	
Function _unquote($str : Text) : Text
	var $quote : Text
	$quote:=$str[[1]]
	var $content : Text
	$content:=Substring:C12($str; 2; Length:C16($str)-2)
	
	// Replace escaped quotes
	$content:=Replace string:C233($content; "\\"+$quote; $quote)
	// Replace escaped backslashes
	$content:=Replace string:C233($content; "\\\\"; "\\")
	
	return $content
	
Function _isWhitespace($str : Text) : Boolean
	return Match regex:C1019(This:C1470.whitespaceRegex; $str)
	
Function _isNegative($tokens : Collection) : Boolean
	If ($tokens.length=0)
		return True:C214
	End if 
	var $lastType : Text
	$lastType:=$tokens[$tokens.length-1].type
	return (This:C1470.minusNegatesAfter.indexOf($lastType)#-1)
	
Function _getSplitRegex() : Text
	If ((This:C1470.splitRegex#Null:C1517) && (This:C1470.splitRegex#""))
		return This:C1470.splitRegex
	End if 
	
	var $elemArray : Collection:=New collection:C1472
	
	// Get grammar elements keys
	ARRAY TEXT:C222($arrKeys; 0)
	OB GET PROPERTY NAMES:C1232(This:C1470.grammar.elements; $arrKeys)
	
	var $i : Integer
	For ($i; 1; Size of array:C274($arrKeys))
		$elemArray.push($arrKeys{$i})
	End for 
	
	// Sort by length desc
	// Correct sorting for strings as requested by user
	$elemArray:=$elemArray.sort(Formula:C1597(Length:C16($1.value)>Length:C16($1.value2)))
	
	// Escape regex chars in elements
	For ($i; 0; $elemArray.length-1)
		$elemArray[$i]:=This:C1470._escapeRegExp($elemArray[$i])
	End for 
	
	// Combine parts avoiding empty strings
	var $parts : Collection:=New collection:C1472
	
	// Pre-ops
	If (This:C1470.preOpRegexElems.length>0)
		$parts.push(This:C1470.preOpRegexElems.join("|"))
	End if 
	
	// Elements
	If ($elemArray.length>0)
		$parts.push($elemArray.join("|"))
	End if 
	
	// Post-ops
	If (This:C1470.postOpRegexElems.length>0)
		$parts.push(This:C1470.postOpRegexElems.join("|"))
	End if 
	
	var $regex : Text
	$regex:="("+$parts.join("|")+")"
	
	This:C1470.splitRegex:=$regex
	return $regex
	
Function _escapeRegExp($str : Text) : Text
	var $res : Text
	$res:=$str
	// Replace special regex chars: . * + ? ^ $ { } ( ) | [ ] \With backslash prefixed
	// We can do this with a comprehensive replace or regex replace
	$res:=Replace string:C233($res; "\\"; "\\\\")  // Must be first
	$res:=Replace string:C233($res; "."; "\\.")
	$res:=Replace string:C233($res; "*"; "\\*")
	$res:=Replace string:C233($res; "+"; "\\+")
	$res:=Replace string:C233($res; "?"; "\\?")
	$res:=Replace string:C233($res; "^"; "\\^")
	$res:=Replace string:C233($res; "$"; "\\$")
	$res:=Replace string:C233($res; "{"; "\\{")
	$res:=Replace string:C233($res; "}"; "\\}")
	$res:=Replace string:C233($res; "("; "\\(")
	$res:=Replace string:C233($res; ")"; "\\)")
	$res:=Replace string:C233($res; "|"; "\\|")
	$res:=Replace string:C233($res; "["; "\\[")
	$res:=Replace string:C233($res; "]"; "\\]")
	
	If (Match regex:C1019(This:C1470.identRegex; $str))
		$res:="\\b"+$res+"\\b"
	End if 
	
	return $res
	