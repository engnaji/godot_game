@tool
extends Control

# --- المتغيرات ---

# مصفوفة لتخزين كل القوائم الفرعية لسهولة الوصول إليها
@onready var all_submenus := [$Campaign, $ChallengeLevels, $Shop]

# القائمة الفرعية المعروضة حالياً، تبدأ بقائمة الحملة
@onready var current_submenu: Control = $Campaign

var screen_tween: Tween
var parameters: Dictionary
var is_animating: bool = false  # لمنع التداخل أثناء الحركة

# --- دوال Godot الأساسية ---

func _ready() -> void:
	# عند بدء المشهد، قم بإخفاء كل القوائم ما عدا القائمة الحالية
	for menu in all_submenus:
		menu.visible = false
		menu.position = Vector2.ZERO  # تأكد من أن موضعها في المنتصف
	
	# إظهار القائمة الافتراضية
	current_submenu.visible = true
	
	# لطباعة أي بيانات يتم تمريرها إلى هذا المشهد (إذا وجدت)
	print("Parameters received: ", parameters)

# --- دوال الاستجابة للإشارات (Signals) ---
# ملاحظة: استخدم إشارة "button_pressed" من أزرار الـ ToggleButton

func _on_campaign_button_pressed() -> void:
	change_submenu($Campaign)

func _on_challenge_level_button_pressed() -> void:
	change_submenu($ChallengeLevels)

func _on_shop_button_pressed() -> void:
	change_submenu($Shop)

# --- الدوال المخصصة ---

# الدالة الأساسية لتغيير القائمة الفرعية مع حركة انتقالية
func change_submenu(new_submenu: Control) -> void:
	# 1. التحقق من الشروط: لا تنفذ أي شيء إذا كانت الحركة قيد التنفيذ أو إذا كانت نفس القائمة
	if is_animating or current_submenu == new_submenu:
		return
	
	is_animating = true
	
	# 2. إيقاف أي حركة سابقة لضمان عدم التداخل
	if screen_tween and screen_tween.is_valid():
		screen_tween.kill()
	
	# 3. حساب متغيرات الحركة
	var screen_width = get_viewport_rect().size.x
	# تحديد اتجاه الحركة: هل القائمة الجديدة على يمين الحالية؟
	var is_moving_right := all_submenus.find(new_submenu) > all_submenus.find(current_submenu)
	
	# تحديد إحداثيات الخروج والدخول بناءً على اتجاه الحركة
	var exit_x = -screen_width if is_moving_right else screen_width
	var entry_x = screen_width if is_moving_right else -screen_width
	
	# 4. إنشاء وتنفيذ الحركة (Tween)
	screen_tween = create_tween()
	screen_tween.set_parallel(true)  # لجعل حركتي الخروج والدخول متوازيتين
	
	# حركة القائمة الحالية (الخروج من الشاشة)
	screen_tween.tween_property(current_submenu, "position:x", exit_x, 0.5)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	# تجهيز القائمة الجديدة (جعلها مرئية ووضعها خارج الشاشة)
	new_submenu.visible = true
	new_submenu.position.x = entry_x
	
	# حركة القائمة الجديدة (الدخول إلى الشاشة)
	var tweener = screen_tween.tween_property(new_submenu, "position:x", 0, 0.5)\
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	
	# 5. انتظار انتهاء الحركة
	# [تصحيح مهم] ننتظر انتهاء حركة الدخول (Tweener) وليس الـ Tween بأكمله
	await tweener.finished
	
	# 6. تحديث الحالة بعد انتهاء الحركة
	current_submenu.visible = false
	current_submenu.position = Vector2.ZERO # إعادة الموضع للاستخدام المستقبلي
	current_submenu = new_submenu
	is_animating = false

# دالة مساعدة لإعادة تعيين حالة القوائم عند الحاجة
func reset_all_menus() -> void:
	# إيقاف أي حركة جارية
	if screen_tween and screen_tween.is_valid():
		screen_tween.kill()
	
	# إعادة كل القوائم إلى حالتها الأولية
	for menu in all_submenus:
		menu.visible = false
		menu.position = Vector2.ZERO
	
	# إظهار القائمة الافتراضية
	current_submenu = $Campaign # أو أي قائمة تريدها كافتراضية
	current_submenu.visible = true
	is_animating = false
