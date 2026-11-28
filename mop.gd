extends Area2D
var mouse=false
var k=0
var blink=true
var col=false
var coltext=false

func _process(delta):
	if !gl.dial and !gl.end and !gl.insp:
		if gl.player_pos.y-20<position.y:
			$Bucket.z_index=0
			$Sprite.z_index=0
		else:
			$Bucket.z_index=-1
			$Sprite.z_index=-1
		if !mouse and gl.mop and get_global_mouse_position().y<930 and Input.is_action_just_pressed('lmb') and !gl.insp:
			if get_global_mouse_position().y>280 and gl.bl_dial==0:
				gl.mop=false
		elif mouse or gl.mop and !col:
			if blink:
				k+=delta
			else:
				k-=delta
			if k>0.2:
				blink=false
			elif k<-0.15:
				blink=true
				
			if Input.is_action_just_pressed("lmb") and get_global_mouse_position().y<930:
				gl.mop=true
				gl.arrow=Vector2(-100,-100)
				gl.pos=position
				$AnimationPlayer.stop()
				$AnimationPlayer.play_backwards('blink')
				await get_tree().create_timer(0.15).timeout
				$Label.modulate.a=0
				if $Sprite.visible:
					$Label.position=Vector2(-176,-154)
					gl.arrow=position-Vector2(0,140)
				else:
					$Label.position=Vector2(-176,-242)
					gl.arrow=position-Vector2(0,70)
		else:
			k=0
		$Sprite.modulate=Color(1.0+k,1.0+k,1.0+k)
		if !mouse and $Label.modulate.a==1:
			$AnimationPlayer.play_backwards('blink')
			
		if $Sprite.visible:
			$Label.text='Взять'
		else:
			if gl.mopdirt:
				$Label.text='Сполоснуть'
			else:
				$Label.text='Положить'

func _on_mouse_entered():
	if !gl.dial and !gl.end and !gl.insp:
		mouse=true
		if !gl.mop:
			$AnimationPlayer.play('blink')

func _on_mouse_exited():
	mouse=false


func _on_body_entered(body: CharacterBody2D):
	col=true
	coltext=true

func _on_body_exited(body: CharacterBody2D):
	col=false
	coltext=false
