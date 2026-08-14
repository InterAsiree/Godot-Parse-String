extends Resource
class_name ParseString
## 多语言占位符解析工具 (模组: parse_string)
##
## 在字符串中使用 [code]$n[/code] (n 从 1 开始) 作为占位符,
## 调用 [method parse] / [method parse_lang] 时按顺序传入参数进行替换:
## - 参数缺失时使用 [member missing] 填充
## - 参数可以是任何可被 [method @GlobalScope.str] 格式化的类型 (String、数字、bool、Vector、Color、Object 等)
## - [code]$$[/code] 表示转义的字面量 [code]$[/code]
## - 每个实例可通过 [method set_language_str] 保存多语言版本,
##   解析时按 "指定语言 → 全局语言 → 默认语言 → 第一个可用语言" 的顺序回退

## 默认语言键, 当目标语言缺失时回退到它
static var default_language: String = "US"
## 当前全局语言, 由 [method set_language] 修改
static var language: String = "US"
## 占位符参数缺失时使用的文本
static var missing: String = "   "

## 各语言的解析字符串, 键为语言代码 (如 "US"、"zh-cn"、"jp")
@export var collection: Dictionary[String, String] = {}

## 构造时传入默认语言的解析字符串; 传入空字符串则只创建空实例
func _init(string: String = "") -> void:
	if string.is_empty():
		return
	collection[default_language] = string

## 设置指定语言的解析字符串 (传入空字符串也会被记录)
func set_language_str(lang: String, string: String) -> void:
	collection[lang] = string

## 设置全局语言
static func set_language(lang: String) -> void:
	language = lang

## 使用当前全局语言解析, 返回替换后的字符串 (兼容原 API)
static func parse(parse_string: ParseString, ...args) -> String:
	return _parse_impl(parse_string, args)

## 使用指定语言解析, 不修改全局 [member language]
static func parse_lang(parse_string: ParseString, lang: String, ...args) -> String:
	return _parse_impl(parse_string, args, lang)

static func _parse_impl(parse_string: ParseString, args: Array, lang_override: String = "") -> String:
	var lang_string := _select_lang_string(parse_string, lang_override)
	if lang_string.is_empty():
		return ""

	var result := ""
	var i := 0
	var length := lang_string.length()
	while i < length:
		var ch := lang_string[i]
		if ch != "$":
			result += ch
			i += 1
			continue

		# $$ 转义为字面量 $
		if i + 1 < length and lang_string[i + 1] == "$":
			result += "$"
			i += 2
			continue

		var token := _parse_replacement_symbol(lang_string, i + 1)
		if token[0] == -1:
			# 不是合法的占位符, 原样输出 $
			result += ch
			i += 1
			continue

		var arg_index: int = token[1]
		if arg_index < 1 or arg_index > args.size():
			result += missing
		else:
			# 任意 str() 可格式化的类型都能作为参数
			result += str(args[arg_index - 1])
		i += 1 + token[0]
	return result

# 按 指定语言 -> 全局语言 -> 默认语言 -> 第一个可用语言 的顺序选择解析字符串
static func _select_lang_string(parse_string: ParseString, lang_override: String) -> String:
	var collection := parse_string.collection
	if collection.is_empty():
		return ""
	if not lang_override.is_empty() and collection.has(lang_override):
		return collection[lang_override]
	if collection.has(language):
		return collection[language]
	if collection.has(default_language):
		return collection[default_language]
	return collection.values()[0]

# 解析 $ 后的替换标识符
# 返回 [digit_count, index]; 非法时返回 [-1]
# 其中 index 为 1 起始的参数序号, digit_count 为占位符消耗的位数
static func _parse_replacement_symbol(string: String, index: int) -> Array:
	if index >= string.length():
		return [-1]
	var start := index
	while index < string.length() and string[index].is_valid_int():
		index += 1
	if index == start:
		return [-1]
	return [index - start, string.substr(start, index - start).to_int()]
