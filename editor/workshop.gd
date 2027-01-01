extends SceneTree

## Standalone native developer tool. Run with godot --path . -s editor/workshop.gd.
const GROUP_LABELS:=["Plateformes","Zones","Objets","Créatures"]
const ACCENT:=Color("55e4ca")
const GOLD:=Color("ffd260")
const INFO:=Color("b8d4ed")
const PANEL:=Color("132643")
var main:VBoxContainer
var doc:=LevelDocument.new()
var bank:ArtBank
var board:=WorkshopBoard.new()
var campaign:=OptionButton.new()
var category:=OptionButton.new()
var types:=OptionButton.new()
var mode:Button
var inspect:=CodeEdit.new()
var header:=Label.new()
var status:=Label.new()
var coords:=Label.new()
var location:=Label.new()
var warnings:=Label.new()
var menu_layers:=[]
var metadata:=false
var updating:=false
var confirm:=ConfirmationDialog.new()
var browser:=FileDialog.new()
var after_confirm:Callable
var save_mode:=false
var source_buffer:=""
var open_level:=0

func _init() -> void:
	_start.call_deferred()

func _start() -> void:
	auto_accept_quit=false
	root.title="Super Chochodile Bros   •   Atelier de niveaux"
	root.min_size=Vector2i(1050,610)
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.close_requested.connect(_request_quit)
	Engine.max_fps=40
	bank=ArtBank.new()
	var args:=OS.get_cmdline_user_args()
	if args.has("--level") and args.find("--level")+1<args.size():
		open_level=clampi(args[args.find("--level")+1].to_int(),0,99)
	doc.load_level(Route.file_name(open_level))
	var shell:=PanelContainer.new()
	root.add_child(shell)
	shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell.add_theme_stylebox_override("panel",_style(Color("0b192e"),0,12))
	shell.theme=_theme()
	main=VBoxContainer.new()
	main.add_theme_constant_override("separation",8)
	shell.add_child(main)
	var tools:=_bar()
	_label(tools,"ATELIER",20,ACCENT)
	_space(tools,6)
	tools.add_child(campaign)
	campaign.custom_minimum_size.x=238
	campaign.fit_to_longest_item=false
	campaign.clip_text=true
	_reload_list()
	campaign.item_selected.connect(_picked)
	_button(tools,"Nouveau",_new)
	_button(tools,"Ouvrir",_open)
	_button(tools,"Copie…",_save)
	_button(tools,"Intégrer",_integrate,GOLD)
	_filler(tools)
	_button(tools,"Annuler",_undo.bind(true))
	_button(tools,"Rétablir",_undo.bind(false))
	_button(tools,"Jouer  F5",_play,ACCENT)
	var work:=_bar()
	work.add_child(category)
	for label in GROUP_LABELS:category.add_item(label)
	category.item_selected.connect(_tools)
	work.add_child(types)
	types.custom_minimum_size.x=144
	_tools(0)
	mode=_button(work,"Placer",_insert,ACCENT)
	_button(work,"Dupliquer",_duplicate)
	_button(work,"Retirer",_delete)
	_label(work,"Pas",14,INFO)
	var snap:=OptionButton.new()
	work.add_child(snap)
	for n in [1,5,10,25,50,100]:snap.add_item("%d px"%n,n)
	snap.select(2)
	snap.item_selected.connect(func(i:int):doc.snap=snap.get_item_id(i))
	_filler(work)
	_button(work,"Départ",_seek.bind("start"))
	_button(work,"Arrivée",_seek.bind("goal"))
	_button(work,"Gardien",_seek.bind("boss"))
	_button(work,"−",_zoom.bind(0.8))
	_button(work,"+",_zoom.bind(1.25))
	var content:=HSplitContainer.new()
	content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	main.add_child(content)
	content.add_child(board)
	board.setup(doc,bank)
	board.before_select=_sync
	board.selection_changed.connect(_selection)
	board.modified.connect(_modified)
	board.coordinates.connect(_position)
	board.placed.connect(_placed)
	board.rejected.connect(func(message:String):_say(message,true))
	var side:=PanelContainer.new()
	side.custom_minimum_size=Vector2(282,360)
	side.add_theme_stylebox_override("panel",_style(PANEL,13,12))
	content.add_child(side)
	var column:=VBoxContainer.new()
	side.add_child(column)
	column.add_child(header)
	header.add_theme_font_size_override("font_size",19)
	header.add_theme_color_override("font_color",GOLD)
	header.clip_text=true
	var tabs:=HBoxContainer.new()
	column.add_child(tabs)
	_button(tabs,"Sélection",_inspect_selection)
	_button(tabs,"Niveau",_meta)
	inspect.size_flags_vertical=Control.SIZE_EXPAND_FILL
	inspect.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	inspect.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	inspect.gutters_draw_line_numbers=true
	inspect.indent_size=2
	inspect.add_theme_font_size_override("font_size",15)
	inspect.add_theme_stylebox_override("normal",_style(Color("0b192e"),9,7))
	inspect.text_changed.connect(_edit)
	column.add_child(inspect)
	var edit_bar:=HBoxContainer.new()
	column.add_child(edit_bar)
	_button(edit_bar,"Appliquer",_apply,ACCENT)
	_button(edit_bar,"Rétablir",_refresh_text)
	column.add_child(warnings)
	warnings.custom_minimum_size.y=54
	warnings.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	warnings.add_theme_font_size_override("font_size",14)
	var filters:=_bar()
	for i in LevelDocument.GROUPS.size():
		var check:=_toggle(filters,GROUP_LABELS[i],_set_layer.bind(LevelDocument.GROUPS[i]))
		menu_layers.append(check)
	_toggle(filters,"Grille",func(on:bool):board.show_grid=on;board.ink.queue_redraw())
	_toggle(filters,"Contours",func(on:bool):board.show_lines=on;board.ink.queue_redraw())
	_filler(filters)
	filters.add_child(coords)
	coords.add_theme_color_override("font_color",ACCENT)
	var foot:=_bar()
	foot.add_child(status)
	status.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	status.clip_text=true
	status.add_theme_font_size_override("font_size",14)
	foot.add_child(location)
	location.add_theme_color_override("font_color",GOLD)
	confirm.title="Confirmer"
	confirm.ok_button_text="Valider"
	confirm.cancel_button_text="Annuler"
	confirm.confirmed.connect(_confirmed)
	confirm.canceled.connect(_cancel)
	root.add_child(confirm)
	browser.access=FileDialog.ACCESS_FILESYSTEM
	browser.use_native_dialog=false
	browser.filters=PackedStringArray(["*.json ; Niveaux JSON"])
	browser.file_selected.connect(_file)
	root.add_child(browser)
	await process_frame
	await process_frame
	_loaded()
	if args.has("--smoke"):
		await _smoke(args)

func _style(color:Color,r:int,pad:int) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(r)
	style.set_content_margin_all(pad)
	return style

func _theme() -> Theme:
	var theme:=Theme.new()
	theme.default_font=bank.small
	theme.default_font_size=15
	for kind in ["Button","OptionButton"]:
		var normal:=_style(Color("253f61"),9,8)
		if kind=="OptionButton":normal.content_margin_right=26
		theme.set_stylebox("normal",kind,normal)
		theme.set_stylebox("hover",kind,_style(Color("345b87"),9,8))
		theme.set_stylebox("pressed",kind,_style(Color("116c76"),9,8))
		theme.set_color("font_color",kind,Color("f1f8ff"))
		theme.set_color("font_hover_color",kind,Color.WHITE)
		theme.set_color("font_pressed_color",kind,ACCENT)
	theme.set_stylebox("panel","PopupMenu",_style(PANEL,10,10))
	theme.set_stylebox("panel","PanelContainer",_style(PANEL,10,10))
	return theme

func _bar() -> HBoxContainer:
	var bar:=HBoxContainer.new()
	bar.add_theme_constant_override("separation",7)
	main.add_child(bar)
	return bar

func _space(parent:Control,w:int) -> void:
	var spacer:=Control.new()
	spacer.custom_minimum_size.x=w
	parent.add_child(spacer)

func _filler(parent:Control) -> void:
	var spacer:=Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)

func _label(parent:Control,s:String,points:int,color:Color) -> void:
	var label:=Label.new()
	label.text=s
	label.add_theme_font_size_override("font_size",points)
	label.add_theme_color_override("font_color",color)
	parent.add_child(label)

func _button(parent:Control,s:String,cb:Callable,color:=Color.WHITE) -> Button:
	var btn:=Button.new()
	btn.text=s
	btn.pressed.connect(cb)
	btn.add_theme_color_override("font_color",color)
	btn.focus_mode=Control.FOCUS_NONE
	btn.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	parent.add_child(btn)
	return btn

func _toggle(parent:Control,s:String,cb:Callable) -> CheckBox:
	var btn:=CheckBox.new()
	btn.text=s
	btn.button_pressed=true
	btn.toggled.connect(cb)
	btn.focus_mode=Control.FOCUS_NONE
	parent.add_child(btn)
	return btn

func _reload_list() -> void:
	campaign.clear()
	var list:Array=JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG))
	for i in list.size():
		campaign.add_item("%s   %s"%[Atlas.label(i),list[i].name],i)
	campaign.select(int(doc.level.id))

func _request_quit() -> void:
	_confirm_dirty(func():quit())

func _confirm_dirty(cb:Callable) -> void:
	if not doc.dirty and source_buffer==inspect.text:cb.call()
	else:_ask("Quitter cette carte sans enregistrer les changements ?",cb)

func _ask(text:String,fn:Callable) -> void:
	after_confirm=fn
	confirm.dialog_text=text
	confirm.popup_centered(Vector2i(560,160))

func _confirmed() -> void:
	if after_confirm.is_valid():after_confirm.call()
	after_confirm=Callable()

func _cancel() -> void:
	after_confirm=Callable()
	campaign.select(int(doc.level.id))

func _picked(id:int) -> void:
	campaign.select(int(doc.level.id))
	_confirm_dirty(_load_campaign.bind(id))

func _load_campaign(id:int) -> void:
	if doc.load_level(Route.file_name(id)):_loaded()
	else:_say(doc.last_error,true)

func _new() -> void:
	_confirm_dirty(_create)

func _create() -> void:
	doc.blank(int(doc.level.id))
	_loaded()

func _open() -> void:
	_confirm_dirty(_show_files.bind(false))

func _save() -> void:
	if _sync():_show_files(true)

func _show_files(save:bool) -> void:
	save_mode=save
	browser.title="Enregistrer une copie" if save else "Ouvrir un niveau"
	browser.file_mode=FileDialog.FILE_MODE_SAVE_FILE if save else FileDialog.FILE_MODE_OPEN_FILE
	browser.current_dir=OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS) if save else ProjectSettings.globalize_path("res://levels")
	if save:browser.current_file="niveau-"+Atlas.label(int(doc.level.id))+".json"
	browser.popup_centered_ratio(0.82)

func _file(file:String) -> void:
	if save_mode:
		if doc.save_copy(file):
			_say("Copie enregistrée  •  "+file)
			_validate()
		else:_say(doc.last_error,true)
	elif doc.load_level(file):_loaded()
	else:_say(doc.last_error,true)

func _integrate() -> void:
	if not _sync():return
	var errors:=Route.validate(doc.level)
	if errors:
		_say(errors[0],true)
		return
	_ask("Remplacer le niveau "+Atlas.label(int(doc.level.id))+" de la campagne ?\nUne copie de l’ancien fichier sera conservée dans user://.",_replace)

func _replace() -> void:
	if not doc.integrate():
		_say(doc.last_error,true)
		return
	_reload_list()
	_loaded()
	_say("Campagne mise à jour. Relance les tests de jouabilité.")

func _loaded() -> void:
	campaign.select(int(doc.level.id))
	_cancel_tool()
	board.refresh()
	board.home()
	_selection()
	_validate()
	_position(Route.point(doc.selected()),board.zoom)
	_say("Clic • choisir et déplacer    Alt • superpositions    Clic droit • déplacer la vue    Molette • zoom")

func _meta() -> void:
	if not _sync():return
	metadata=true
	_refresh_text()

func _inspect_selection() -> void:
	if _sync():_selection()

func _selection() -> void:
	metadata=false
	_refresh_text()

func _refresh_text() -> void:
	updating=true
	var data:=doc.inspector() if metadata else doc.selected()
	var label:String={"start":"Départ","goal":"Arrivée","boss":"Gardien"}.get(doc.section,str(data.get("type","")).capitalize())
	header.text="Propriétés du niveau" if metadata else ("%s    %s"%[label,"#%d"%doc.index if doc.index>=0 else ""])
	source_buffer=JSON.stringify(data,"  ",false)
	inspect.text=source_buffer
	inspect.clear_undo_history()
	updating=false

func _edit() -> void:
	if not updating and source_buffer!=inspect.text:
		_say("Les modifications valides s’appliquent en changeant de sélection. Rétablir annule la saisie.")

func _sync() -> bool:
	if source_buffer==inspect.text:return true
	if not doc.update_from_json(inspect.text,metadata):
		_say(doc.last_error,true)
		return false
	board.refresh()
	_refresh_text()
	_validate()
	return true

func _apply() -> void:
	if _sync():
		board.grab_focus()
		_say("Propriétés appliquées.")

func _modified() -> void:
	board.refresh()
	_selection()
	_validate()

func _validate() -> void:
	var errors:=Route.validate(doc.level)
	warnings.text="Campagne valide" if not errors else errors[0]
	warnings.add_theme_color_override("font_color",ACCENT if not errors else GOLD)
	location.text=("●  " if doc.dirty else "")+Atlas.label(int(doc.level.id))+"   •   "+doc.level.name
	location.tooltip_text=doc.path
	location.clip_text=true
	location.custom_minimum_size.x=280
	campaign.select(int(doc.level.id))
	board.ink.queue_redraw()

func _tools(i:int) -> void:
	if mode and mode.is_inside_tree():_cancel_tool()
	types.clear()
	for k in LevelDocument.SETS[LevelDocument.GROUPS[i]]:types.add_item(k)
	if not types.item_selected.is_connected(_type_changed):types.item_selected.connect(_type_changed)

func _type_changed(_i:int) -> void:
	_cancel_tool()

func _insert() -> void:
	if board.insert_group:
		_cancel_tool()
		return
	if not _sync():return
	board.insert_group=LevelDocument.GROUPS[category.selected]
	board.insert_kind=types.get_item_text(types.selected)
	mode.text="Annuler la pose"
	_say("Clique sur la carte pour placer l’objet. Maj permet d’en placer plusieurs.")

func _placed() -> void:
	menu_layers[category.selected].button_pressed=true
	if not board.insert_group:_cancel_tool()

func _cancel_tool() -> void:
	board.insert_group=""
	mode.text="Placer"
	board.ink.queue_redraw()

func _undo(undo:bool) -> void:
	if not _sync():return
	if doc.restore(undo):
		_modified()
		_say("Modification annulée." if undo else "Modification rétablie.")
	else:_say("Aucune autre modification.")

func _duplicate() -> void:
	if doc.index<0:
		_say("Sélectionne un élément duplicable.")
		return
	if not _sync():return
	doc.clone_selection()
	_modified()

func _delete() -> void:
	if not _sync():return
	if doc.index<0:
		_say("Le départ, l’arrivée et le gardien sont des repères fixes.")
		return
	doc.delete_selection()
	_modified()

func _seek(tag:String) -> void:
	if not _sync():return
	if not doc.level.has(tag):
		_say("Le gardien est présent au dixième niveau de chaque monde.")
		return
	doc.select(tag)
	board.center_on(Route.point(doc.selected()))
	_selection()
	board.ink.queue_redraw()

func _position(p:Vector2,scale:float) -> void:
	coords.text="x %d   y %d    •   %d %%"%[roundi(p.x),roundi(p.y),roundi(scale*100)]

func _zoom(k:float) -> void:
	board.magnify(board.size*0.5,k)

func _set_layer(visible:bool,group:String) -> void:
	board.layers[group]=visible
	board.ink.queue_redraw()

func _say(message:String,bad:=false) -> void:
	status.text=message
	status.tooltip_text=message
	status.add_theme_color_override("font_color",GOLD if bad else INFO)

func _play() -> void:
	if not _sync():return
	var file:="user://essai-%d.json"%OS.get_process_id()
	if not doc.save_copy(file,false):
		_say(doc.last_error,true)
		return
	var pid:=OS.create_instance(["--path",ProjectSettings.globalize_path("res://"),"--","--playtest",ProjectSettings.globalize_path(file)])
	if pid<0:_say("Impossible de démarrer le jeu.",true)
	else:_say("Essai lancé. Reviens ici par le menu Pause du jeu.")

func _input(event:InputEvent) -> void:
	if browser.visible or confirm.visible or not event is InputEventKey or not event.pressed or event.echo:return
	if event.keycode==KEY_F5:
		_play()
		return
	if event.keycode==KEY_ESCAPE:
		_cancel_tool()
		board.grab_focus()
		return
	if event.is_command_or_control_pressed() and event.keycode==KEY_S:
		_save()
		return
	if inspect.has_focus():return
	if event.is_command_or_control_pressed():
		match event.keycode:
			KEY_Z:_undo(not event.shift_pressed)
			KEY_Y:_undo(false)
			KEY_D:_duplicate()
			KEY_O:_open()
			KEY_N:_new()
	elif event.keycode==KEY_DELETE:_delete()
	elif event.keycode==KEY_HOME:_seek("start")
	elif event.keycode==KEY_END:_seek("goal")

func _smoke(args:PackedStringArray) -> void:
	while not bank.poll():await process_frame
	board.ink.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var at:=args.find("--smoke")+1
	if at<args.size():root.get_texture().get_image().save_png(args[at])
	var n:int=doc.level.items.size()
	category.select(2)
	_tools(2)
	_insert()
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT
	click.position=Vector2(412,226)
	click.pressed=true
	board._gui_input(click)
	if doc.level.items.size()!=n+1 or doc.section!="items":return _fail()
	_duplicate()
	_delete()
	_undo(true)
	if doc.level.items.size()!=n+2:return _fail()
	_undo(false)
	_undo(true)
	_undo(true)
	_undo(true)
	if doc.level.items.size()!=n:return _fail()
	_meta()
	var data:=doc.inspector()
	data.name="Essai du banc"
	inspect.text=JSON.stringify(data)
	if not _sync() or doc.level.name!=data.name:return _fail()
	_undo(true)
	_seek("goal")
	if doc.section!="goal" or not Route.validate(doc.level).is_empty():return _fail()
	print("WORKSHOP OK")
	quit()

func _fail() -> void:
	printerr("WORKSHOP FAILED")
	quit(1)
