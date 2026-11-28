extends Area2D
var mouse=false
var k=0
var blink=true
var color:Color
var col=true

func _ready():
	$Sprite.modulate=color
	$Sprite.modulate.a=0.8

func _process(delta):
	if gl.clear and gl.pool==name:
		if !$Timer.time_left:
			$Timer.start()
		$Sprite.modulate.a-=delta*0.22
	else:
		if !gl.dial and !gl.end and !gl.insp and gl.mopinv and !col:
			if !mouse and gl.pool==name and get_global_mouse_position().y<930 and Input.is_action_just_pressed('lmb') and !gl.insp:
				if get_global_mouse_position().y>280 and gl.bl_dial==0:
					gl.pool=''
			elif mouse or gl.pool==name:
				if blink:
					k+=delta
				else:
					k-=delta
				if k>0.2:
					blink=false
				elif k<-0.15:
					blink=true
				if Input.is_action_just_pressed("lmb") and get_global_mouse_position().y<930:
					gl.pool=name
					gl.arrow=Vector2(-100,-100)
					gl.pos=position+Vector2(0,40)
					$AnimationPlayer.stop()
					$AnimationPlayer.play_backwards('blink')
					await get_tree().create_timer(0.15).timeout
					$Label.modulate.a=0
					gl.arrow=position+Vector2(4,15)
			else:
				k=0
			if !mouse and $Label.modulate.a==1:
				$AnimationPlayer.play_backwards('blink')
	$Sprite.modulate=Color(color.r+k*color.r,color.g+k*color.g,color.b+k*color.b,$Sprite.modulate.a)
		

func _on_mouse_entered():
	if !gl.dial and !gl.end and !gl.insp and gl.mopinv and !col:
		mouse=true
		if gl.pool!=name:
			$AnimationPlayer.play('blink')
			$Label.show()

func _on_mouse_exited():
	mouse=false

func _on_area_entered(area: Area2D):
	col=true

func _on_area_exited(area: Area2D):
	col=false


func _on_timer_timeout():
	gl.pool=''
	if gl.tutorial:
		gl.tutor_pool.emit()
	gl.mopdirt=true
	gl.pools-=1
	queue_free()
