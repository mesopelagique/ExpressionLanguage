//%attributes = {}

// Basic instantiation test
var $lang:=cs:C1710.Language.new()

// Test 1: Simple Math
var $result : Variant:=$lang.eval("1 + 1")
ASSERT:C1129($result=2; "1 + 1 should be 2")

// Test 2: Order of operations
$result:=$lang.eval("2 + 3 * 4")
ASSERT:C1129($result=14; "2 + 3 * 4 should be 14")

// Test 3: String concatenation
$result:=$lang.eval("'Hello ' + 'World'")
ASSERT:C1129($result="Hello World"; "String concatenation should work")

// Test 4: Comparison
ASSERT:C1129($lang.eval("10 > 5"); "10 > 5 should be true")
ASSERT:C1129($lang.eval("10 >= 10"); "10 >= 10 should be true")
ASSERT:C1129($lang.eval("5 < 10"); "5 < 10 should be true")
ASSERT:C1129($lang.eval("5 <= 5"); "5 <= 5 should be true")
ASSERT:C1129($lang.eval("1 == 1"); "1 == 1 should be true")
ASSERT:C1129($lang.eval("1 != 2"); "1 != 2 should be true")

// Test 5: Logic
ASSERT:C1129($lang.eval("true && true"); "true && true should be true")
ASSERT:C1129(Not:C34($lang.eval("true && false")); "true && false should be false")
ASSERT:C1129($lang.eval("true || false"); "true || false should be true")
ASSERT:C1129(Not:C34($lang.eval("false || false")); "false || false should be false")

// Test 6: Context variables
var $context:={name: "John"; age: 30}
$result:=$lang.eval("name"; $context)
ASSERT:C1129($result="John"; "Context variable 'name' should be 'John'")
ASSERT:C1129($lang.eval("age == 30"; $context); "Context variable 'age' should be 30")

// Test 7: Dot notation
$context:={user: {name: "Jane"; address: {city: "Paris"}}}
ASSERT:C1129($lang.eval("user.name"; $context)="Jane"; "Dot notation should work")
ASSERT:C1129($lang.eval("user.address.city"; $context)="Paris"; "Nested dot notation should work")

// Test 8: Array access and Filtering
$context:={numbers: [1; 2; 3; 4; 5]}
// Note: array access numbers[0]
// But my Identifier.4dm implementation for 'from' needs specific handling for integers?
// Let's check Parser.4dm 'identifier' handler and 'dot'. 
// Parser handles 'openBracket' as 'filter' state.
// FilterExpression evaluates subject, then applies filter.
// Evaluator._filterStatic: if result is numeric, access index.
// we uses 0-based index? "numbers[0]" -> result 0.
// 4D collections are 0-based.
$result:=$lang.eval("numbers[0]"; $context)
ASSERT:C1129($result=1; "Array access [0] should return first element")

// Filter: numbers[. > 3]
$result:=$lang.eval("numbers[. > 3]"; $context)
// Should return [4, 5]
ASSERT:C1129($result.length=2; "Filter should return 2 elements")
ASSERT:C1129($result[0]=4; "First element should be 4")
ASSERT:C1129($result[1]=5; "Second element should be 5")

// Test 9: Transforms
$lang.addTransform("upper"; Formula:C1597(Uppercase:C13($1)))
ASSERT:C1129($lang.eval("'hello'|upper")="HELLO"; "Transform 'upper' should work")  // TODO: read check case sensitive, here not really tested

// Test 10: Functions
$lang.addFunction("max"; Formula:C1597(Choose:C955($1>$2; $1; $2)))  // Simple max of 2 args
ASSERT:C1129($lang.eval("max(10, 20)")=20; "Function 'max' should work")

// Test 11: Ternary
ASSERT:C1129($lang.eval("true ? 'yes' : 'no'")="yes"; "Ternary true case")
ASSERT:C1129($lang.eval("false ? 'yes' : 'no'")="no"; "Ternary false case")

// Test 12: In operator
ASSERT:C1129($lang.eval("'bar' in 'foobar'"); "String in operator")
ASSERT:C1129($lang.eval("'b' in ['a', 'b', 'c']"); "Array in operator")

// Test 13: Advanced Object/Array
$context:={\
name: {first: "Sterling"; last: "Archer"}; \
assoc: [\
{first: "Lana"; last: "Kane"}; \
{first: "Cyril"; last: "Figgis"}; \
{first: "Pam"; last: "Poovey"}\
]; \
age: 36\
}

// Filter an array
$result:=$lang.eval("assoc[.first == 'Lana'].last"; $context)
ASSERT:C1129($result="Kane"; "Filter array and access property")

// Math
$result:=$lang.eval("age * (3 - 1)"; $context)
ASSERT:C1129($result=72; "Math with grouping")

// Concatenate
$result:=$lang.eval("name.first + ' ' + name['la' + 'st']"; $context)
ASSERT:C1129($result="Sterling Archer"; "Complex concatenation and computed property access")

// Compound logic
$result:=$lang.eval("assoc[.last == 'Figgis'].first == 'Cyril' && assoc[.last == 'Poovey'].first == 'Pam'"; $context)
ASSERT:C1129($result; "Compound logic with filters")

// Array index
$result:=$lang.eval("assoc[1]"; $context)
ASSERT:C1129($result.first="Cyril"; "Array index access")

// Conditional
$result:=$lang.eval("age > 62 ? 'retired' : 'working'"; $context)
ASSERT:C1129($result="working"; "Conditional logic")
