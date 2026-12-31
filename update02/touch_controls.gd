extends Control
signal interact_pressed
const JOY_R:=78.0
const BTN_R:=48.0
var move:=Vector2.ZERO
var throttle:=0.0
var brake:=0.0
var steer:=0.0
var _look:=Vector2.ZERO
var _joy:=-1
var _cam:=-1
var _interact:=-1
var _gas:=-1
var _brake:=-1
var _left:=-1
var _right:=-1
var _origin:=Vector2.ZERO
var _knob:=Vector2.ZERO
var _on:=true
func _ready()->void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter=Control.MOUSE_FILTER_IGNORE; resized.connect(reset)
func portrait()->bool: return size.y>size.x
func set_enabled(v:bool)->void:
    if v==_on:return
    _on=v; visible=v; reset()
func reset()->void:
    _joy=-1;_cam=-1;_interact=-1;_gas=-1;_brake=-1;_left=-1;_right=-1;move=Vector2.ZERO;throttle=0;brake=0;steer=0;_look=Vector2.ZERO;queue_redraw()
func take_look()->Vector2:
    var v:=_look;_look=Vector2.ZERO;return v
func _pos(key:String)->Vector2:
    match key:
        "talk": return size-Vector2(92,95)
        "gas": return size-Vector2(100,225)
        "brake": return size-Vector2(220,125)
        "left": return size-Vector2(310,125)
        "right": return size-Vector2(40,125)
    return Vector2.ZERO
func _input(e:InputEvent)->void:
    if not _on or portrait():return
    if e is InputEventScreenTouch:
        if e.pressed:
            if e.position.distance_to(_pos("talk"))<BTN_R:_interact=e.index
            elif e.position.distance_to(_pos("gas"))<BTN_R:_gas=e.index
            elif e.position.distance_to(_pos("brake"))<BTN_R:_brake=e.index
            elif e.position.distance_to(_pos("left"))<BTN_R:_left=e.index
            elif e.position.distance_to(_pos("right"))<BTN_R:_right=e.index
            elif e.position.x<size.x*0.43 and _joy==-1:_joy=e.index;_origin=e.position;_knob=_origin
            elif _cam==-1:_cam=e.index
        else:
            if e.index==_joy:_joy=-1;move=Vector2.ZERO
            if e.index==_cam:_cam=-1
            if e.index==_gas:_gas=-1
            if e.index==_brake:_brake=-1
            if e.index==_left:_left=-1
            if e.index==_right:_right=-1
            if e.index==_interact:
                _interact=-1
                if not e.canceled:interact_pressed.emit.call_deferred()
        _update_drive();queue_redraw()
    elif e is InputEventScreenDrag:
        if e.index==_joy:
            var v:Vector2=(e.position-_origin).limit_length(JOY_R);_knob=_origin+v;move=v/JOY_R;queue_redraw()
        elif e.index==_cam:_look+=e.relative
func _update_drive()->void:
    throttle=1.0 if _gas!=-1 else 0.0;brake=1.0 if _brake!=-1 else 0.0
    steer=(1.0 if _left!=-1 else 0.0)-(1.0 if _right!=-1 else 0.0)
func _notification(what:int)->void:
    if what==NOTIFICATION_APPLICATION_FOCUS_OUT:reset()
func _draw()->void:
    if portrait():
        draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,0.86));draw_string(get_theme_default_font(),Vector2(20,size.y/2),"Telefonu yatay çevir",HORIZONTAL_ALIGNMENT_CENTER,size.x-40,32);return
    var base:=_origin if _joy!=-1 else Vector2(125,size.y-115)
    draw_circle(base,JOY_R,Color(1,1,1,0.18));draw_circle(_knob if _joy!=-1 else base,32,Color(1,1,1,0.48))
    _button(_pos("talk"),"ETKİLEŞİM",_interact!=-1)
    _button(_pos("gas"),"GAZ",_gas!=-1);_button(_pos("brake"),"FREN",_brake!=-1)
    _button(_pos("left"),"◀",_left!=-1);_button(_pos("right"),"▶",_right!=-1)
func _button(p:Vector2,t:String,active:bool)->void:
    draw_circle(p,BTN_R,Color(0.2,0.65,0.85,0.65 if active else 0.25));draw_string(get_theme_default_font(),p+Vector2(-BTN_R+5,7),t,HORIZONTAL_ALIGNMENT_CENTER,BTN_R*2-10,16)
