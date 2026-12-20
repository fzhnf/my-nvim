local ls = require 'luasnip'

local parse = ls.parser.parse_snippet

local function alias(trigs, desc, body)
  local out = {}
  for _, trig in ipairs(trigs) do
    out[#out + 1] = parse({ trig = trig, desc = desc }, body)
  end
  return out
end

local snippets = {
  parse({ trig = 'im', desc = 'Snippet for import statement' }, [[import "${1:core:fmt}"]]),
  parse(
    { trig = 'ims', desc = 'Snippet for multiple import statements' },
    [[
    import "${1:core:fmt}"
    import "${2:core:os}"]]
  ),
  parse({ trig = 'co', desc = 'Snippet for a constant' }, [[${1:NAME} :: ${2:value}]]),
  parse({ trig = 'cos', desc = 'Snippet for multiple constants' }, [[${1:NAME}, ${2:OTHER} :: ${3:value}, ${4:value}]]),
  parse({ trig = 'typ', desc = 'Snippet for a procedure type' }, [[${1:Name} :: proc($2)$3]]),
  parse(
    { trig = 'tys', desc = 'Snippet for a struct declaration' },
    [[
    ${1:Name} :: struct {
    	$0
    }]]
  ),
  parse(
    { trig = 'tyu', desc = 'Snippet for a union declaration' },
    [[
    ${1:Name} :: union {
    	${2:int},
    }]]
  ),
  parse(
    { trig = 'tye', desc = 'Snippet for an enum declaration' },
    [[
    ${1:Name} :: enum {
    	${2:First},
    }]]
  ),
  parse({ trig = 'tyd', desc = 'Snippet for a distinct type declaration' }, [[${1:Name} :: distinct ${2:int}]]),
  parse(
    { trig = 'pkgm', desc = 'Snippet for main package & procedure' },
    [[
    package main

    main :: proc() {
    	$0
    }]]
  ),
  parse(
    { trig = 'proc', desc = 'Snippet for procedure declaration' },
    [[
    ${1:name} :: proc($2)$3 {
    	$0
    }]]
  ),
  parse({ trig = 'var', desc = 'Snippet for a variable declaration' }, [[${1:name}: ${2:type}]]),
  parse({ trig = 'vars', desc = 'Snippet for multiple variable declarations' }, [[${1:name}, ${2:other}: ${3:type}]]),
  parse(
    { trig = 'switch', desc = 'Snippet for switch statement' },
    [[
    switch ${1:expression} {
    case ${2:value}:
    	$0
    }]]
  ),
  parse({ trig = 'cs', desc = 'Snippet for case clause' }, [[case ${1:value}:$0]]),
  parse(
    { trig = 'for', desc = 'Snippet for a for loop' },
    [[
    for ${1} {
    	$0
    }]]
  ),
  parse(
    { trig = 'fori', desc = 'Snippet for a counted for loop' },
    [[
    for ${1:i} := ${2:0}; $1 < ${3:count}; $1 += 1 {
    	$0
    }]]
  ),
  parse(
    { trig = 'forr', desc = 'Snippet for a range-based for loop' },
    [[
    for ${1:value}, ${2:index} in ${3:items} {
    	$0
    }]]
  ),
  parse(
    { trig = 'when', desc = 'Snippet for compile-time when statement' },
    [[
    when ${1:ODIN_OS == .Linux} {
    	$0
    }]]
  ),
  parse({ trig = 'map', desc = 'Snippet for a map type' }, [[map[${1:key}]${2:value}]]),
  parse({ trig = 'in', desc = 'Snippet for any type' }, [[any]]),
  parse(
    { trig = 'if', desc = 'Snippet for if statement' },
    [[
    if ${1:condition} {
    	$0
    }]]
  ),
  parse(
    { trig = 'el', desc = 'Snippet for else branch' },
    [[
    else {
    	$0
    }]]
  ),
  parse(
    { trig = 'ife', desc = 'Snippet for if else' },
    [[
    if ${1:condition} {
    	$2
    } else {
    	$0
    }]]
  ),
  parse(
    { trig = 'ir', desc = 'Snippet for checking an error and returning it' },
    [[
    if ${1:err} != nil {
    	return $1
    }]]
  ),
  parse({ trig = 'fp', desc = 'Snippet for fmt.println()' }, [[fmt.println("$1")]]),
  parse({ trig = 'ff', desc = 'Snippet for fmt.printf()' }, [[fmt.printf("${1:%v}", ${2:value})]]),
  parse({ trig = 'lp', desc = 'Snippet for log.info()' }, [[log.info("$1")]]),
  parse({ trig = 'lf', desc = 'Snippet for log.infof()' }, [[log.infof("${1:%v}", ${2:value})]]),
  parse({ trig = 'lv', desc = "Snippet for logging a variable's content" }, [[log.infof("${1:var} = %#v", ${1:var})]]),
  parse({ trig = 'tl', desc = 'Snippet for logging from a test' }, [[log.info("$1")]]),
  parse({ trig = 'tlf', desc = 'Snippet for formatted logging from a test' }, [[log.infof("${1:%v}", ${2:value})]]),
  parse({ trig = 'tlv', desc = "Snippet for logging a variable's content from a test" }, [[log.infof("${1:var} = %#v", ${1:var})]]),
  parse({ trig = 'make', desc = 'Snippet for make statement' }, [[make(${1:type}, ${2:0})]]),
  parse({ trig = 'new', desc = 'Snippet for new statement' }, [[new(${1:type})]]),
  parse({ trig = 'pn', desc = 'Snippet for panic' }, [[panic("${1:message}")]]),
  parse({ trig = 'dp', desc = 'Snippet for defer statement' }, [[defer ${1:procedure}($0)]]),
  parse(
    { trig = 'tp', desc = 'Snippet for Test procedure' },
    [[
    @(test)
    test_${1:name} :: proc(t: ^testing.T) {
    	$0
    }]]
  ),
  parse(
    { trig = 'tdt', desc = 'Snippet for table driven test' },
    [[
    @(test)
    test_${1:name} :: proc(t: ^testing.T) {
    	cases := []struct {
    		name:     string,
    		input:    ${2:int},
    		expected: ${3:int},
    	}{
    		{name = "${4:case}", input = ${5:1}, expected = ${6:2}},
    	}
    	for tc in cases {
    		testing.expect_value(t, tc.input, tc.expected)
    		$0
    	}
    }]]
  ),
  parse({ trig = 'te', desc = 'Snippet for testing.expect()' }, [[testing.expect(t, ${1:condition})]]),
  parse({ trig = 'tev', desc = 'Snippet for testing.expect_value()' }, [[testing.expect_value(t, ${1:actual}, ${2:expected})]]),
  parse(
    { trig = 'pinit', desc = 'Snippet for init procedure' },
    [[
    @(init)
    init_${1:name} :: proc "contextless" () {
    	$0
    }]]
  ),
  parse(
    { trig = 'pmain', desc = 'Snippet for main procedure' },
    [[
    main :: proc() {
    	$0
    }]]
  ),
  parse(
    { trig = 'sort', desc = 'Snippet for sorting a slice with slice.sort_by()' },
    [[
    slice.sort_by(${1:items}, proc(a, b: ${2:int}) -> bool {
    	return ${3:a < b}
    })]]
  ),
  parse({ trig = 'json', desc = 'Snippet for struct json tag' }, [[`json:"$1"`]]),
  parse({ trig = 'xml', desc = 'Snippet for struct xml tag' }, [[`xml:"$1"`]]),
  parse(
    { trig = 'om', desc = 'Snippet for checking whether a key exists in a map' },
    [[
    if ${1:value}, ${2:ok} := ${3:map}[${4:key}]; ${2:ok} {
    	$0
    }]]
  ),
}

vim.list_extend(
  snippets,
  alias(
    { 'meth', 'pum' },
    'Snippet for procedure declaration taking a pointer parameter',
    [[
    ${1:method} :: proc(${2:receiver}: ^${3:Type}, $4)$5 {
    	$0
    }]]
  )
)

return snippets
