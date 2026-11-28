extends Area2D

var Art: bool
var Pic: CompressedTexture2D
var shine:bool
var reek:bool
var dirt:bool
var pool:bool = false
var pool_col: Color
var mouse=false
var blink=true
var k=0
var timer=false
var col=false
var col_item=false
var level=true
var c=true
var colshape
var ped=false


func _ready():
	$Sprite.texture=Pic
	$Timer.start(2)
	var bitmap=BitMap.new()
	bitmap.create_from_image_alpha(Pic.get_image())
	var rect=Rect2(Vector2.ZERO,bitmap.get_size())
	var polygons:Array[PackedVector2Array]=bitmap.opaque_to_polygons(rect,2.0)
	for i in polygons:
		var colpol=CollisionPolygon2D.new()
		colpol.polygon=i
		colpol.position-=Vector2(bitmap.get_size())/2
		add_child(colpol)
		colshape=shape_owner_get_shape(shape_find_owner(colpol.get_index()),0)
		
func find_free_position(target_pos,radius=40.0):
	var space_state=get_world_2d().direct_space_state
	var query=PhysicsShapeQueryParameters2D.new()
	query.shape=$CollisionShape2D.shape
	query.collide_with_areas=true
	query.exclude=[get_rid()]
	var directions=[Vector2.RIGHT,Vector2.LEFT,Vector2(1,1).normalized(),Vector2(-1,1).normalized(),Vector2(1,-1).normalized(),Vector2(-1,-1).normalized()]
	query.transform=Transform2D(0,target_pos)
	if space_state.intersect_shape(query).is_empty():
		return target_pos
	while 1:
		for dir in directions:
			var test_pos=target_pos+dir*radius
			query.transform=Transform2D(0,test_pos)
			if space_state.intersect_shape(query).is_empty():
				return test_pos
				break
		radius+=1


func _process(delta):
	if !gl.dial and !gl.end:
		if !mouse and gl.item==name and get_global_mouse_position().y<930 and Input.is_action_just_pressed('lmb') and !gl.insp:
			if get_global_mouse_position().y>280:
				gl.item=''
				gl.takeitem=false
		elif mouse and !gl.insp or gl.item==name and !gl.insp:
			if blink:
				k+=delta
			else:
				k-=delta
			if k>0.2:
				blink=false
			elif k<-0.15:
				blink=true
			
			if Input.is_action_just_pressed('lmb'):
				gl.item=name
				if get_global_mouse_position().y<930:
					gl.arrow=Vector2(-100,-100)
					gl.pos=position
					$AnimationPlayer.stop()
					$AnimationPlayer.play_backwards('1')
					await get_tree().create_timer(0.125).timeout
					$Label.modulate.a=0
					if position.y<930:
						gl.arrow=position-Vector2(0,70)
			elif Input.is_action_just_pressed('rmb') and get_global_mouse_position().y>=930:
				gl.item=name
				
		else:
			k=0
		$Sprite.modulate=Color(1.0+k,1.0+k,1.0+k)
		if gl.player_pos.y>position.y+3:
			$Sprite.z_index=-1
		else:
			$Sprite.z_index=0
		
		if gl.item==name and col:
			gl.takeitem=true
		
		if !mouse and $Label.modulate.a==1:
			$AnimationPlayer.play_backwards('1')
			$Label.show()
			
	if col_item and c or col and c:
		position.x=randi_range(600,1450)
		position.y=randi_range(200,750)
		
func _on_body_entered(body):
	if position.y<930:
		col=true
	
func _on_body_exited(body):
	if position.y<930:
		col=false
		gl.takeitem=false

func _on_mouse_entered():
	mouse=true
	if gl.item!=name and !gl.insp and !gl.dial and !gl.end:
		if get_global_mouse_position().y>=930:
			$Label.scale=Vector2(0.5,0.5)
			if gl.ped!='':
				$Label.text='Положить'
				$AnimationPlayer.play('1')
				$Label.show()
			elif gl.urn:
				$Label.text='Выбросить'
				$AnimationPlayer.play('1')
				$Label.show()
		elif get_global_mouse_position().y<930:
			$Label.scale=Vector2(1,1)
			$Label.text='Взять'
			$AnimationPlayer.play('1')
			$Label.show()

func _on_mouse_exited():
	mouse=false

func _on_timer_timeout():
	c=false

func _on_area_entered(area: Area2D):
	if position.y<930:
		col_item=true

func _on_area_exited(area: Area2D):
	if position.y<930:
		col_item=false
