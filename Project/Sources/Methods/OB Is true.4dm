#DECLARE($object : Object; $property : Text) : Boolean

If ($object=Null)
    return False
End if

// Get property value
var $value : Variant
$value:=$object[$property]

// Check based on type
If ($value=Null)
    return False
End if

If (Value type($value)=Is boolean)
    return $value
End if

If (Value type($value)=Is object)
    return ($value#Null)
End if

If (Value type($value)=Is text)
    return ($value#"")
End if

If (Value type($value)=Is real)
    return ($value#0)
End if

If (Value type($value)=Is longint)
    return ($value#0)
End if

return True
