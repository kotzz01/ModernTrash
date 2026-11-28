extends Area2D
var col=false
var mouse=false
var k=0
var blink=true

func _process(delta):
	if gl.player_pos.y<position.y+40:
		z_index=0
	else:
		z_index=-1
	
	if !gl.dial and !gl.end and !gl.insp:
		if !mouse and gl.urn and get_global_mouse_position().y<930 and Input.is_action_just_pressed('lmb') and !gl.insp:
			if get_global_mouse_position().y>335 and gl.bl_dial==0:
				gl.urn=false
		elif mouse or gl.urn and !col:
			if blink:
				k+=delta
			else:
				k-=delta
			if k>0.2:
				blink=false
			elif k<-0.15:
				blink=true
				
			if Input.is_action_just_pressed("lmb") and get_global_mouse_position().y<930:
				gl.urn=true
				gl.arrow=Vector2(-100,-100)
				gl.pos=position+Vector2(0,40)
				$AnimationPlayer.stop()
				$AnimationPlayer.play_backwards('blink')
				await get_tree().create_timer(0.15).timeout
				$Label.modulate.a=0
				gl.arrow=position-Vector2(2,100)
		else:
			k=0
		$Sprite.modulate=Color(1.0+k,1.0+k,1.0+k)
		if !mouse and $Label.modulate.a==1:
			$AnimationPlayer.play_backwards('blink')


func _on_body_entered(body: CharacterBody2D):
	if gl.tutorial:
		gl.tutor_urn.emit()
	col=true

func _on_body_exited(body: CharacterBody2D):
	col=false

func _on_mouse_entered():
	if !gl.dial and !gl.end and !gl.insp:
		mouse=true
		gl.mouse_urn=true
		if !gl.urn:
			$AnimationPlayer.play('blink')

func _on_mouse_exited():
	mouse=false
	gl.mouse_urn=false
