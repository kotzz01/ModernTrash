extends CharacterBody2D

@export var speed=100
var k=180
var mop=preload("res://art/Mop2.png")
var mop_dirt=preload("res://art/Mop2_dirt.png")

func _ready():
	$Animation.play()

func _input(event):
	if !gl.dial and !gl.end:
		if event.is_action_pressed("lmb") and get_global_mouse_position().y<930 and !gl.insp and !gl.clear:
			if get_global_mouse_position().y>335 or gl.mouse_urn:
				gl.pos=get_global_mouse_position()
				if !$run.playing:
					gl.player_stay=false
					$run.play()
					$Mop1.hide()
					$Mop1_dirt.hide()
					if gl.mopinv:
						$AnimationPlayer2.stop()
						$AnimationPlayer2.play("mop2")
						$Mop2.show()
				$click.play()
				await get_tree().create_timer(0.02).timeout
				if gl.item=='' and gl.ped=='' and !gl.urn and !gl.mop and gl.pool=='':
					gl.arrow=gl.pos-Vector2(0,20)

func text(text):
	$Label.modulate=Color(1,1,1,1)
	for i in text:
		$Label.text+=i
		await get_tree().create_timer(0.02).timeout
	await get_tree().create_timer(0.8).timeout
	$AnimationPlayer.play("1")
	await get_tree().create_timer(0.2).timeout
	$Label.text=''

func _physics_process(delta):
	if gl.mopinv:
		if gl.mopdirt:
			$Mop2.texture=mop_dirt
		else:
			$Mop2.texture=mop
	velocity=position.direction_to(gl.pos)*speed*k*delta
	if gl.coffee:
		velocity+=velocity*1/3
	if position.distance_to(gl.pos)>4*speed/100: 
		if position.distance_to(gl.pos)>80 and k<180:
			k+=10
		elif position.distance_to(gl.pos)<80 and k>160:
			k-=10
		if gl.pos.x-position.x>0:
			$Animation.flip_h=true
			$Mop2.flip_h=true
			$Mop2.offset.x=0
			$Mop2.z_index=0
		else:
			$Animation.flip_h=false
			$Mop2.flip_h=false
			$Mop2.offset.x=23
			$Mop2.z_index=-1
		$Animation.animation='run'
		move_and_slide()
	else:
		gl.player_stay=true
		$Animation.flip_h=false
		$Animation.animation='stay'
		if gl.clear and !$Timer.time_left:
			$Timer.start()
			$Mop1.play("default")
			$AnimationPlayer2.play("mop1")
		$Mop2.hide()
		if gl.mopinv:
			if gl.mopdirt:
				$Mop1.hide()
				$Mop1_dirt.show()
			else:
				$Mop1_dirt.hide()
				$Mop1.show()
		else:
			$Mop1.hide()
		$run.stop()
		gl.arrow=Vector2(-100,-100)
	if abs(velocity.x)<125 and abs(velocity.y)<125:
		gl.pos=position
	gl.player_pos=position
	

func _on_timer_timeout():
	$Mop1.stop()
	$AnimationPlayer2.play("mop2")
	gl.clear=false
