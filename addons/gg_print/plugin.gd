@tool
extends EditorPlugin

## gg.print() plugin
##
## Once loaded, "gg.print()" can be used to log clickable output that will take you to the source code in the editor.
##
## @tutorial(EditorLog setup in the engine source): https://github.com/godotengine/godot/blob/4.2.2-stable/editor/editor_log.cpp#L384


## The "namespace" that "print" will be available under
const AUTOLOAD_NAME = "gg"

const AUTOLOAD_SCENE = "res://addons/gg_print/print.tscn"

## This listener will get attached to the Editor's log output
const OUTPUT_PANEL_LISTENER = "res://addons/gg_print/output_panel_listener.tscn"

var _output_panel: RichTextLabel

var output_panel_listener: GGOutputPanelListener


func _enter_tree() -> void:
	_output_panel = _find_output_panel()
	if _output_panel:
		#print("Found output panel at %s" % [_output_panel.get_path()])
		output_panel_listener = load(OUTPUT_PANEL_LISTENER).instantiate()
		_output_panel.add_child(output_panel_listener)


func _exit_tree() -> void:
	if _output_panel.get_children().has(output_panel_listener):
		_output_panel.remove_child(output_panel_listener)
		output_panel_listener.free()


func _enable_plugin() -> void:
	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_SCENE)
	print("gg.print() editor integration enabled")


func _disable_plugin() -> void:
	remove_autoload_singleton(AUTOLOAD_NAME)
	print("gg.print() editor integration disabled")


func _find_output_panel() -> RichTextLabel:
	var base := EditorInterface.get_base_control()
	if not base:
		return null

	var editor_log := _find_node_by_class(base, "EditorLog")
	if not editor_log:
		return null

	return _find_node_by_class(editor_log, "RichTextLabel") as RichTextLabel

func _find_node_by_class(root: Node, classname: String) -> Node:
	if root.get_class() == classname:
		return root

	for child in root.get_children():
		var found := _find_node_by_class(child, classname)
		if found:
			return found

	return null
