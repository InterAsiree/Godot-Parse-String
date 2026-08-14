# ParseString

一个轻量级的 **Godot 4 多语言占位符解析模组**。

用 `$n` 占位符为每种语言各写一套模板 (UI 文案、对话、日志等), 运行时用任意可被 `str()` 格式化的值填充。

> 引擎: **Godot 4.4+** (在 4.7 / GL Compatibility 下开发) · 许可: **MIT** · 仓库: [Godot-Parse-String](https://github.com/InterAsiree/Godot-Parse-String.git)

[English](README.md) | 🌐 **中文**

---

## 特性

- **多语言模板**: 一个 `ParseString` 资源可保存多种语言的模板 (`US` / `zh-cn` / `jp` / ...)
- **任意可 `str()` 格式化的类型**: `$1`… 占位符支持 String、数字、`bool`、`Vector2/3`、`Color`、`Object` 等
- **语言回退**: `指定语言 → 全局语言 → 默认语言 → 第一个可用语言`
- **缺参回退**: 参数缺失时用 `missing` 填充, 不会崩溃
- **`$$` 转义**: 输出字面量 `$`
- **零副作用解析**: `parse_lang()` 指定语言解析, 不修改全局语言
- **编辑器自测**: `项目 → Tools → ParseString 自测` 可在输出面板直接验证功能

## 安装

1. 将本文件夹内容复制到目标项目的 `res://addons/parse_string/`
2. 在编辑器中: `项目 → 项目设置 → 插件`, 启用 **ParseString**

启用后 `ParseString` 类全局可用 (也会出现在 `资源 → 新建资源` 中)。

## 快速开始

```gdscript
# 1. 创建实例, 传入默认语言 (US) 的模板
var ps := ParseString.new("hello, world! $1")
ps.set_language_str("zh-cn", "你好$1,$2世界!")
ps.set_language_str("jp", "$1、こんにちは $2")

# 2. 切换全局语言并解析
ParseString.set_language("zh-cn")
print(ParseString.parse(ps, "小明", 3.14))    # 你好小明,3.14世界!
print(ParseString.parse(ps, true, false))     # 你好True,False世界!

# 3. 指定语言解析, 不修改全局语言
print(ParseString.parse_lang(ps, "jp", "Taro"))   # Taro、こんにちは

# 4. 任意 str() 可格式化的类型
var pos := ParseString.new("pos: $1")
print(ParseString.parse(pos, Vector2(1.5, 2.5)))  # pos: (1.5, 2.5)

# 5. $$ 转义与缺参回退
var price := ParseString.new("cost: $$1 = ￥$1")
print(ParseString.parse(price, 10))           # cost: $1 = ￥10
print(ParseString.parse(ps, "只有一个参数"))     # 你好只有一个参数,   世界!
```

也可以把模板放进 `.tres` 资源文件, 在检查器中直接编辑多语言字典。

## 语法说明

| 语法 | 含义 |
| --- | --- |
| `$n` | 占位符, n 为从 1 开始的参数序号 (`$1`、`$12`) |
| `$$` | 转义的字面量 `$` |
| 其他 `$` | 原样输出 |

参数统一用 `str()` 转换, 因此**所有可被 `str()` 格式化的类型**都支持; 参数缺失时回退到 `missing` (默认 3 个空格)。

## API 参考

| 成员 | 类型 | 说明 |
| --- | --- | --- |
| `default_language` | `static String` | 默认语言键, 回退链第 3 级 (`"US"`) |
| `language` | `static String` | 当前全局语言 (`"US"`) |
| `missing` | `static String` | 缺参时使用的文本 (`"   "`) |
| `collection` | `@export Dictionary[String,String]` | 各语言的模板字符串, 键为语言代码 |
| `ParseString.new(template := "")` | 构造 | 传入默认语言模板; 空串则只创建空实例 |
| `set_language_str(lang, template)` | 方法 | 设置指定语言的模板 |
| `set_language(lang)` | `static` | 设置全局语言 |
| `parse(ps, ...args)` | `static` | 用全局语言解析 |
| `parse_lang(ps, lang, ...args)` | `static` | 用指定语言解析, 不改全局语言 |

回退顺序: 指定语言 → 全局语言 → `default_language` → 字典中第一个可用语言; 空字典解析结果为 `""`。

## 更新日志

### v1.1.0
- **支持所有可被 `str()` 格式化的类型**作为参数 (此前仅限 `String` / `int` / `float` / `bool`)
- 迁移为独立仓库发布; MIT 许可; 中英双语文档

### v1.0.0
- 修复: 字符串以 `$` 结尾时 `_parse_replacement_symbol` 越界崩溃
- 修复: `$0` 会错误取到 `args[-1]` (最后一个参数) 或空参数数组崩溃的问题, 现在视为缺参
- 简化: 所有类型统一用 `str()` 输出, 删除了硬编码的 `['False','True']` 分支
- 新增: `$$` 转义, 可输出字面量 `$`
- 新增: `parse_lang()`, 指定语言解析且不修改全局语言
- 重构: 解析核心收敛到 `_parse_impl`, 语言选择收敛到 `_select_lang_string`, 回退逻辑更清晰
- 文档: 全部公开成员补充 GDScript 文档注释, 编辑器内悬停可见

## 许可

MIT — 见 [LICENSE](LICENSE)。
