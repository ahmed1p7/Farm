class_name UiTheme
## سمة الواجهة المشتركة: خط عربي (Noto Sans Arabic) مع خط المحرك كاحتياط،
## وأحجام مناسبة لدقة 320×180 البكسلية.

static var _theme: Theme

const ARABIC_FONT_PATH := "res://assets/fonts/NotoSansArabic-Regular.ttf"


static func get_theme() -> Theme:
	if _theme == null:
		var font := load(ARABIC_FONT_PATH) as FontFile
		if font != null:
			font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
			font.hinting = TextServer.HINTING_LIGHT
			font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
			font.fallbacks = [ThemeDB.fallback_font]
		_theme = Theme.new()
		_theme.default_font = font
		_theme.default_font_size = 10
	return _theme


static func make_panel_style(bg: Color = Color(0.1, 0.11, 0.17, 0.85)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color(0.1, 0.11, 0.17)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 7.0
	sb.content_margin_right = 7.0
	sb.content_margin_top = 3.0
	sb.content_margin_bottom = 4.0
	return sb
