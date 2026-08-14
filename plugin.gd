@tool
extends EditorPlugin
## ParseString 模组插件入口。
## 模组主体是运行时脚本 ParseString.gd (class_name ParseString),
## 本插件只负责分发与自测: 在编辑器菜单 项目 → Tools 中提供 "ParseString 自测"。

const ParseStringScript := preload("ParseString.gd")

const SELF_TEST_MENU := "ParseString 自测"

func _enter_tree() -> void:
	add_tool_menu_item(SELF_TEST_MENU, _run_self_test)

func _exit_tree() -> void:
	remove_tool_menu_item(SELF_TEST_MENU)

func _run_self_test() -> void:
	var ps = ParseStringScript.new("hello $1")
	ps.set_language_str("zh-cn", "你好$1,$2世界!")
	ps.set_language_str("jp", "$1,こんにちは $2")
	ParseStringScript.set_language("zh-cn")
	print("[ParseString] zh-cn: ", ParseStringScript.parse(ps, "小明", 3.14))
	print("[ParseString] jp(parse_lang, 不改全局): ", ParseStringScript.parse_lang(ps, "jp", "Taro", true))
	var esc := ParseStringScript.new("$$1 = $1")
	print("[ParseString] $$ 转义: ", ParseStringScript.parse(esc, 10))
	print("[ParseString] 缺参回退: [", ParseStringScript.parse_lang(ps, "zh-cn", "只有一个参数"), "]")
	print("[ParseString] 空集合: [", ParseStringScript.parse(ParseStringScript.new()), "]")
