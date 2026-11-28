# log in page
extends Control

# town scene
const TOWN_SCENE := "res://Scenes/main_town.tscn"

# log in page modes
enum Mode { CHOOSE, LOG_IN, SIGN_UP }

var _mode := Mode.CHOOSE


# set up the log in page
func _ready() -> void:
	%Email.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
	%Password.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD

	%LogInButton.pressed.connect(_on_login_or_continue)
	%SignUpButton.pressed.connect(_on_signup_or_switch)
	%BackButton.pressed.connect(_show_mode.bind(Mode.CHOOSE))
	%SubmitButton.pressed.connect(_on_submit_pressed)
	%Password.text_submitted.connect(func(_text): _on_submit_pressed())

	_show_mode(Mode.CHOOSE)

	if Auth.has_saved_session():
		%Subtitle.text = "Welcome back! Continue with your saved account?"
		%LogInButton.text = "Continue"
		%SignUpButton.text = "Switch Account"


func _on_login_or_continue() -> void:
	if not Auth.has_saved_session():
		_show_mode(Mode.LOG_IN)
		return

	_set_busy(true, "Loading your account...")
	if await Auth.restore_session():
		_go_to_town()
	else:
		_set_busy(false, "Couldn't restore your login. Try signing in again.")
		if not Auth.has_saved_session():
			%LogInButton.text = "Log In"
			%SignUpButton.text = "Create Account"
			_show_mode(Mode.LOG_IN)


func _on_signup_or_switch() -> void:
	if not Auth.has_saved_session():
		_show_mode(Mode.SIGN_UP)
		return

	_set_busy(true, "Switching accounts...")
	await Auth.sign_out()
	%Email.text = ""
	%LogInButton.text = "Log In"
	%SignUpButton.text = "Create Account"
	_set_busy(false, "")
	_show_mode(Mode.LOG_IN)
	
# switch pages
func _show_mode(mode: Mode) -> void:
	_mode = mode

	%StartButtons.visible = mode == Mode.CHOOSE
	%Form.visible = mode != Mode.CHOOSE

	%Username.visible = mode == Mode.SIGN_UP
	%SubmitButton.text = "Create Account" if mode == Mode.SIGN_UP else "Log In"

	# page text
	%Subtitle.text = {
		Mode.CHOOSE: "Welcome, traveler! Log in or create an account to start exploring.",
		Mode.LOG_IN: "Welcome back!",
		Mode.SIGN_UP: "Pick a username for your adventure.",
	}[mode]

	%Password.text = ""
	%Status.text = ""


# log in / sign up button
func _on_submit_pressed() -> void:
	if %SubmitButton.disabled:
		return

	_set_busy(true, "Please wait...")
	var result: Dictionary
	if _mode == Mode.SIGN_UP:
		result = await Auth.sign_up(%Username.text, %Email.text, %Password.text)
	else:
		result = await Auth.sign_in(%Email.text, %Password.text)

	_set_busy(false, result.message)

	if Auth.is_logged_in():
		_go_to_town()
	elif result.ok:

		_show_mode(Mode.LOG_IN)
		%Status.text = result.message


# lock buttons while loading
func _set_busy(busy: bool, message: String) -> void:
	for button in [%LogInButton, %SignUpButton, %SubmitButton, %BackButton]:
		button.disabled = busy
	%Status.text = message


# go to town
func _go_to_town() -> void:
	_set_busy(true, "Loading your outfit...")

	if not await GlobalManager.load_outfit():
		_set_busy(false, "Couldn't load your outfit. Try again.")
		return

	%Password.text = ""
	get_tree().change_scene_to_file(TOWN_SCENE)
