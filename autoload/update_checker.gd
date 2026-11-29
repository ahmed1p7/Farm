extends Node
## فحص التحديثات عبر GitHub Releases: عند فتح اللعبة يُقارن أحدث إصدار منشور
## بإصدار اللعبة الحالي (config/version)، وعند وجود أحدث يُصدر إشارة
## update_available ليفتح فاحص الواجهة نافذة "يتوفر تحديث جديد".

signal update_available(info: Dictionary)
signal check_completed(found: bool)

## owner/repo على GitHub — يجب أن يطابق المستودع الفعلي.
const REPO_PATH := "ahmed1p7/Farm"
const API_TEMPLATE := "https://api.github.com/repos/%s/releases/latest"

var current_version := "0.0.0"
var latest_info := {}


func _ready() -> void:
	current_version = str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	check_for_updates.call_deferred()


func check_for_updates() -> void:
	if OS.has_feature("web"):
		check_completed.emit(false)
		return
	var http := HTTPRequest.new()
	http.timeout = 10.0
	add_child(http)
	http.request_completed.connect(_on_request_completed)
	var headers := PackedStringArray([
		"User-Agent: Farm-Game",
		"Accept: application/vnd.github+json",
	])
	var err := http.request(API_TEMPLATE % REPO_PATH, headers)
	if err != OK:
		push_warning("UpdateChecker: تعذر بدء الطلب (%d)" % err)
		check_completed.emit(false)


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		check_completed.emit(false)
		return
	var data: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(data) != TYPE_DICTIONARY:
		check_completed.emit(false)
		return
	var tag := String(data.get("tag_name", ""))
	var latest := _strip_v(tag)
	if _is_newer(latest, current_version):
		var apk_url := ""
		var assets: Array = data.get("assets", [])
		for asset in assets:
			if typeof(asset) == TYPE_DICTIONARY and String(asset.get("name", "")).to_lower().ends_with(".apk"):
				apk_url = String(asset.get("browser_download_url", ""))
				break
		latest_info = {
			"version": latest,
			"url": String(data.get("html_url", "")),
			"apk_url": apk_url,
		}
		update_available.emit(latest_info)
		check_completed.emit(true)
	else:
		check_completed.emit(false)


func _strip_v(tag: String) -> String:
	var t := tag.strip_edges()
	if t.begins_with("v") or t.begins_with("V"):
		t = t.substr(1)
	return t


func _is_newer(candidate: String, current: String) -> bool:
	var ca := candidate.split(".")
	var cb := current.split(".")
	for i in range(maxi(ca.size(), cb.size())):
		var va := int(ca[i]) if i < ca.size() else 0
		var vb := int(cb[i]) if i < cb.size() else 0
		if va > vb:
			return true
		if va < vb:
			return false
	return false
