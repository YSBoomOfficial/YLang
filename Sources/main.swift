let code: CharStream = """
let foo3 = "hello"
let myBool = true
var myInt = (1 + 1) / 21
var negativeDouble = -3.14

fn myFunc() {
    print(str = "Hello", times = 3)
    print("World!", times = 27)
    print(text, times = 27,)
    print(str = text, times = 27)
    print(text)
}

fn myFunc(a: Int, b: Int,) -> Int {
    1 + 1
}

for i in array {
    print(i)
    break
}

if 1 + 5 {
  let blockVar = -99
}
else if -1 - 1 {}
else {}

// single line comment 1
// single line comment 2
/*  
    this comment
    spans multiple
    lines
*/

"""

Parser(
    tokeniser: Tokeniser(code: code)
).parse()

