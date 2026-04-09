extends Node2D

# --- Database Config ---
const DB_PATH = "res://database.db"
const TABLE_NAME = "users"
var db : SQLite = null

# --- UI Node References ---
@onready var name_input = $TextEdit
@onready var password_input = $TextEdit2
@onready var search_button = $Search
@onready var update_button = $Update
@onready var delete_button = $Delete
@onready var insert_button = $Insert
@onready var output_itemlist = $ItemList

func _ready():
	initialize_database()
	
	# Connect Button Signals
	search_button.pressed.connect(_on_search_button_pressed)
	update_button.pressed.connect(_on_update_button_pressed)
	delete_button.pressed.connect(_on_delete_button_pressed)
	insert_button.pressed.connect(_on_insert_button_pressed)
	output_itemlist.item_selected.connect(_on_item_selected)

	fetch_and_display_users()

func initialize_database():
	db = SQLite.new()
	db.path = DB_PATH
	db.open_db()
	
	var table_schema = {
		"id": {"data_type": "int", "primary_key": true, "auto_increment": true},
		"name": {"data_type": "text", "not_null": true, "unique": true},
		"password": {"data_type": "text", "not_null": true}
	}
	db.create_table(TABLE_NAME, table_schema)

func fetch_and_display_users(search_term = ""):
	output_itemlist.clear()
	var query_str = "SELECT id, name, password FROM " + TABLE_NAME
	
	if search_term != "":
		query_str += " WHERE name LIKE ?"
		db.query_with_bindings(query_str, ["%" + search_term + "%"])
	else:
		db.query(query_str)
		
	var results = db.query_result
	for row in results:
		var display_text = "ID: " + str(row.id) + " | User: " + str(row.name) + " | Pass: " + str(row.password)
		output_itemlist.add_item(display_text)
		output_itemlist.set_item_metadata(output_itemlist.get_item_count() - 1, row.id)

# --- Button Logic ---

func _on_insert_button_pressed():
	var row_data = {
		"name": name_input.text.strip_edges(),
		"password": password_input.text
	}
	if row_data.name == "" or row_data.password == "": return
	
	if db.insert_row(TABLE_NAME, row_data):
		name_input.text = ""
		password_input.text = ""
		fetch_and_display_users()

func _on_search_button_pressed():
	fetch_and_display_users(name_input.text.strip_edges())

func _on_update_button_pressed():
	var selected = output_itemlist.get_selected_items()
	if selected.is_empty(): return
	
	var user_id = output_itemlist.get_item_metadata(selected[0])
	var new_name = name_input.text.strip_edges()
	var new_pass = password_input.text
	
	# FIX: Using direct SQL Query to bypass "Dictionary to String" conversion errors
	var update_sql = "UPDATE " + TABLE_NAME + " SET name = ?, password = ? WHERE id = ?"
	var bindings = [new_name, new_pass, user_id]
	
	if db.query_with_bindings(update_sql, bindings):
		fetch_and_display_users()
		print("Update Successful")

func _on_delete_button_pressed():
	var selected = output_itemlist.get_selected_items()
	if selected.is_empty(): return
	
	var user_id = output_itemlist.get_item_metadata(selected[0])
	
	# FIX: Using direct SQL Query for consistency
	var delete_sql = "DELETE FROM " + TABLE_NAME + " WHERE id = ?"
	
	if db.query_with_bindings(delete_sql, [user_id]):
		name_input.text = ""
		password_input.text = ""
		fetch_and_display_users()
		print("Delete Successful")

func _on_item_selected(index: int):
	var user_id = output_itemlist.get_item_metadata(index)
	db.query_with_bindings("SELECT * FROM " + TABLE_NAME + " WHERE id = ?", [user_id])
	var res = db.query_result
	if !res.is_empty():
		name_input.text = str(res[0].name)
		password_input.text = str(res[0].password)


func _on_logout_pressed() -> void:
	pass # Replace with function body.
