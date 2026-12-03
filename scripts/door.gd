extends StaticBody3D

var is_open := false
var _tween: Tween

func interact() -> String:
	is_open = not is_open
	if _tween:
		_tween.kill()
	_tween = create_tween()
	var target := -1.6 if is_open else 0.0
	_tween.tween_property(self, "rotation:y", target, 0.5)
	return "تم فتح الباب" if is_open else "تم إغلاق الباب"
