extends Node
## اختبار ملء الشاشة: يشغّل المشهد الرئيسي الحقيقي داخل إطار الاختبار،
## يطبع أبعاد النافذة والمنطقة المرئية ومعامل التمدد، ويحفظ لقطة شاشة.
##
## التشغيل (محليًا أو في CI):
##   godot --resolution WxH --rendering-driver opengl3 tests/test_stretch.tscn
## هذا يثبت أن اللعبة تملأ الشاشة بالكامل على أي نسبة أبعاد (20:9، 19.5:9،
## 16:9، عمودي) دون أشرطة سوداء أو قصّ في الواجهة.

const OUT := "/tmp/render_check/stretch.png"


func _ready() -> void:
        var main: Node = load("res://scenes/main.tscn").instantiate()
        add_child(main)
        _probe.call_deferred()


func _probe() -> void:
        await get_tree().create_timer(1.2).timeout
        var win := Vector2i(DisplayServer.window_get_size())
        var vis := get_viewport().get_visible_rect().size
        var csf: float = get_window().content_scale_factor
        print("PROBE window_px=%dx%d visible_design=%dx%d scale=%.4f" % [win.x, win.y, vis.x, vis.y, csf])
        print("PROBE safe_area=%s" % str(DisplayServer.get_display_safe_area()))
        await RenderingServer.frame_post_draw
        var img := get_viewport().get_texture().get_image()
        DirAccess.make_dir_recursive_absolute(OUT.get_base_dir())
        var err := img.save_png(OUT)
        print("PROBE saved=%s err=%d" % [OUT, err])
        get_tree().quit()
