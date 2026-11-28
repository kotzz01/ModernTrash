extends Area2D
var item=''
var mouse=false
var blink=true
var k=0
var col=false
var coltext=false


func _process(delta):
	if gl.player_pos.y<position.y:
		z_index=0
	else:
		z_index=-1
	if !gl.dial and !gl.end and !gl.insp:
		if !mouse and gl.ped==name and get_global_mouse_position().y<930 and Input.is_action_just_pressed('lmb') and !gl.insp:
			if get_global_mouse_position().y>280 and gl.bl_dial==0:
				gl.ped=''
		elif mouse or gl.ped==name and !col:
			if blink:
				k+=delta
			else:
				k-=delta
			if k>0.2:
				blink=false
			elif k<-0.15:
				blink=true
				
			if Input.is_action_just_pressed("lmb") and get_global_mouse_position().y<930:
				gl.ped=name
				gl.pos=position
				gl.arrow=Vector2(-100,-100)
				$AnimationPlayer.stop()
				$AnimationPlayer.play_backwards('blink')
				await get_tree().create_timer(0.15).timeout
				$Label.modulate.a=0
				gl.arrow=position-Vector2(0,120)
		else:
			k=0
		$Sprite.modulate=Color(1.0+k,1.0+k,1.0+k)
		$Sprite2.modulate=Color(1.0+k,1.0+k,1.0+k)
		if !mouse and $Label.modulate.a==1:
			$AnimationPlayer.play_backwards('blink')
			$Label.show()
		
		if item!='':
			$Label.text='Взять'
		else:
			$Label.text='Подойти'

func _on_mouse_entered():
	if !gl.dial and !gl.end and !gl.insp:
		mouse=true
		if gl.ped!=name:
			$AnimationPlayer.play('blink')
			$Label.show()

func _on_mouse_exited():
	mouse=false

func _on_area_body_entered(body: CharacterBody2D):
	if gl.tutorial:
		gl.tutor_ped.emit()
	col=true
	coltext=true

func _on_area_body_exited(body: CharacterBody2D):
	col=false
	coltext=false
