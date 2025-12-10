extends Control
@onready var chat_text: ChatText = $ChatText
@onready var weather_api: HTTPRequest = $WeatherApi
@onready var character: Character =$Character
@onready var lineedit: LineEdit=$LineEdit
@onready var create_dialog: HTTPRequest = $CreateDialog
@onready var ask_question: HTTPRequest = $AskQuestion

var conversation_id:String #创建的对话id

var theDay:String
var temperture:String
var location:String

var sentences : String


# 这里只写开始，结束，和语言生成和思考的动画，其余动画请写在character中

func _ready() -> void:
	
	get_tree().root.set_transparent_background(true)
	character.animation_player.play("START")
	
# 教程天气代码没用了注释掉
# requestWheather()

# 将输入过的文本计入历史，说不定以后有用
var history_question: Array[String] = []
var history_answer: Array[String] = []
var question:String
# 文本的输入
# 按下enter键后录入文本
func _on_line_edit_text_submitted(new_text: String) -> void:
	character.animation_player.play(character.animationsthinking.pick_random())
	question = new_text
	history_question.append(new_text)
	print(new_text)
	print(history_question)
	lineedit.clear()
	create()

# 结束游戏
func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("quitgame"):
		character.animation_player.play("quitgame")
		await character.animation_player.animation_finished
		get_tree().quit()
	


# 教程的天气代码，用不到了给注释了
#func requestWheather() -> void:
#	weather_api.request("https://api.seniverse.com/v3/weather/now.json?key=SBd-Ixwb-jZgQsTs6&location=dalian&language=zh-Hans&unit=c")



#func _on_weather_api_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
#	var json = JSON.parse_string(body.get_string_from_utf8()) as Dictionary
#	print(json)
#	temperture= json.results[0].now.temperature as String
#	theDay= json.results[0].now.text as String
#	location = json.results[0].location.name as String
#	sentences[3] = location + "今天的天气是" +theDay  + ",\r\n温度是"+temperture+"摄氏度！"
	
#func _on_weather_request_timer_timeout() -> void:
#	requestWheather()


# 下面的内容是API调用
# 发起创建对话请求
func create():
	var url := 'https://qianfan.baidubce.com/v2/app/conversation'
	var body :={
		"app_id":"c1eea288-1014-45ab-810e-89ced3047b90"
	}
	var headers :=[
		'Content-Type: application/json',
		'X-Appbuilder-Authorization: Bearer bce-v3/ALTAK-MG0CiHqdlSFKMMNHxDCTJ/10ad0ecc614635db58902a70cbcd3f16f6196882'
	]
	# 利用API发起对话请求
	create_dialog.request(url,headers,HTTPClient.METHOD_POST,JSON.new().stringify(body))

# 解析对话文档	
func _on_create_dialog_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var json := JSON.new()
	json.parse(body.get_string_from_utf8())
	print(json.data)
	conversation_id = json.data['conversation_id']
	ask(question)
	
func ask(question: String):
	# 每次对话都要创建一个请求
	var url := 'https://qianfan.baidubce.com/v2/app/conversation/runs'
	var body :={
		"app_id": "c1eea288-1014-45ab-810e-89ced3047b90",
		"query": question,
		"stream": false,
		"conversation_id": conversation_id
	}
	var headers :=[
		'Content-Type: application/json',
		'X-Appbuilder-Authorization: Bearer bce-v3/ALTAK-MG0CiHqdlSFKMMNHxDCTJ/10ad0ecc614635db58902a70cbcd3f16f6196882'
	]
	# 利用API发起对话请求
	ask_question.request(url,headers,HTTPClient.METHOD_POST,JSON.new().stringify(body))

func _on_ask_question_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var json := JSON.new()
	json.parse(body.get_string_from_utf8())
	print("answer: %s" %[json.data['answer']])
	sentences=json.data['answer']
	history_answer.append(json.data['answer'])
	chat_text.text = sentences
	chat_text.play_chat()
	character.animation_player.play(character.animationsspeaking.pick_random())
