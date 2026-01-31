# 4D Expression Language

Expression language for 4D

## Usage

### Basic Evaluation

```4d
var $lang :=cs.exl.Language.new()
$result:=$lang.eval("1 + 1") // 2
```

### Context Variables

```4d
var $context := {name: "John"; age: 30}
$result:=$lang.eval("name"; $context) // "John"
```

### Transforms

```4d
$lang.addTransform("upper"; Formula(Uppercase($1)))
$result:=$lang.eval("'hello'|upper") // "HELLO"
```

### Functions

```4d
$lang.addFunction("max"; Formula(Choose($1>$2; $1; $2)))
$result:=$lang.eval("max(10, 20)") // 20
```

### Advanced Usage

```4d
var $context:={ \
    name: {first: "Sterling"; last: "Archer"}; \
    assoc: [ \
        {first: "Lana"; last: "Kane"}; \
        {first: "Cyril"; last: "Figgis"}; \
        {first: "Pam"; last: "Poovey"}\
    ]; \
    age: 36 \
}

// Filter an array
$result:=$lang.eval("assoc[.first == 'Lana'].last"; $context) // "Kane"

// Math with grouping
$result:=$lang.eval("age * (3 - 1)"; $context) // 72

// Complex concatenation and computed property access
$result:=$lang.eval("name.first + ' ' + name['la' + 'st']"; $context) // "Sterling Archer"

// Compound logic with filters
$result:=$lang.eval("assoc[.last == 'Figgis'].first == 'Cyril' && assoc[.last == 'Poovey'].first == 'Pam'"; $context) // True

// Array index access
$result:=$lang.eval("assoc[1]"; $context) // {first: "Cyril", last: "Figgis"}

// Conditional logic
$result:=$lang.eval("age > 62 ? 'retired' : 'working'"; $context) // "working"
```

## Features

- **Operators**: Standard arithmetic (+, -, *, /, %, ^), comparison (==, !=, >, >=, <, <=), logic (&&, ||, !), and containment (in).
- **Types**: Strings, Numbers, Booleans, Objects, Arrays.
- **Context Binding**: Access variables from a provided context object.
- **Filters**: Filter arrays using `[.prop > value]` syntax.
- **Transforms**: Pipe values through transformation functions (e.g., `'text'|upper`).
- **Custom Functions**: Extend the language with custom 4D formulas.
