extends Node2D
signal lmb
signal shop
signal eats

var items: Array
var item_scene=preload("res://item.tscn")
var ped_scene=preload("res://pedestal.tscn")
var pool_scene=preload("res://pool.tscn")
var pool_tex=preload("res://art/pool.png")
var inv:Array
var level_items:Array
var level_ped:Array
var level_pool:Array[String]
var Item
var Ped
var col=false
var c_items=3
var c_ped=1
var c_ped_lev=0
var c_urn=0
var c_arts=0
var c_lev=1
var c_pools=0
var musics:Array
var musics_dial:Array
var time=false
var c_night=1
var money=25
var c_mop=0
var eat=false
var time_lev=0
var c_inv=1


func _input(event):
	if event.is_action_pressed("lmb"):
		lmb.emit()

func _ready():
	print(preload("res://items/new_resource.tres").pic)
	$CanvasLayer2/Shop.modulate.a=0
	$AnimationPlayer.play("dialogue")
	for i in DirAccess.get_files_at("res://items/"):
		if load("res://items/"+i)!=null:
			items.append(load("res://items/"+i))
	for i in DirAccess.get_files_at("res://Audio/music/"):
		if load("res://Audio/music/"+i)!=null:
			musics.append(load("res://Audio/music/"+i))
	for i in DirAccess.get_files_at("res://Audio/music/dialogue/"):
		if load("res://Audio/music/dialogue/"+i)!=null:
			musics_dial.append(load("res://Audio/music/dialogue/"+i))
	$Arrow.play()
	$music.stream=musics_dial[randi_range(0,len(musics_dial)-1)]
	$music.play()
	$CanvasLayer/Reek.modulate.a=0
	$CanvasLayer/Reek.play()
	$CanvasLayer/Timer.start(0.75)

func new_item():
	var d_item=items[randi_range(0,len(items)-1)]
	if gl.tutorial:
		if len(level_items)==0:
			d_item=preload("res://items/apple_bronze.tres")
		elif len(level_items)==1:
			d_item=preload("res://items/apple.tres")
		else:
			d_item=preload("res://items/coffee.tres")
	if level_items.count(d_item.name)==0:
		if c_ped_lev>c_arts and d_item.art or c_ped_lev==c_arts and !d_item.art:
			if d_item.art:
				c_arts+=1
			else:
				gl.trash+=1
			level_items.append(d_item.name)
			var item=item_scene.instantiate()
			item.Pic=d_item.pic
			item.name=d_item.name
			item.Art=d_item.art
			item.shine=d_item.shine
			item.reek=d_item.reek
			item.dirt=d_item.dirt
			item.pool=d_item.pool
			item.pool_col=d_item.pool_col
			item.position.x=randi_range(600,1450)
			item.position.y=randi_range(200,750)
			add_child(item)

func new_ped():
	var ped=ped_scene.instantiate()
	if c_ped>1:
		ped.position.x=(1500/c_ped)*(c_ped_lev+1)+randi_range(-50,50)
	else:
		ped.position.x=randi_range(800,1200)
	ped.position.y=450+randi_range(0,1)*300+randi_range(-50,50)
	add_child(ped)
	c_ped_lev+=1
	ped.name='Pedestal'+str(c_ped_lev)
	level_ped.append(ped.name)

func data_clear():
	if len(level_items)>0:
		for i in level_items:
			get_node(i).free()
	for i in level_ped:
		get_node(String(i)).free()
	if len(level_pool)>0:
		for i in level_pool:
			get_node(String(i)).free()
	c_urn=0
	c_mop=0
	c_night+=1
	c_items=randi_range(1,2)+c_night
	if c_night==2:
		c_ped=1
	elif c_night<5:
		c_ped=2
	elif c_night<7:
		c_ped=3
	else:
		c_ped=4
	gl.arts=0
	gl.pools=0
	gl.trash=0
	gl.item=''
	gl.takeitem=false
	gl.insp=false
	gl.ped=''
	gl.urn=false
	gl.trashped=0
	gl.arturn=0
	gl.energy=false
	gl.coffee=false
	gl.backp=false
	gl.guestb=false
	c_inv=1
	c_ped_lev=0
	level_items=[]
	level_ped=[]
	level_pool=[]
	inv=[]
	c_pools=0
	c_arts=0
	gl.arrow=Vector2(-100,-100)
	time=false
	gl.pos=Vector2(960,670)
	$Player.position=Vector2(960,670)
	gl.level=true

func end():
	if gl.insp or $AnimationPlayer.is_playing():
		$AnimationPlayer.play_backwards("black")
		await get_tree().create_timer(0.3).timeout
	$Arrow.position=Vector2(-100,-100)
	gl.pos=$Player.position
	$CanvasLayer2.layer=300
	
	$CanvasLayer/End.text='Смена завершена!


Нажмите ЛКМ, чтобы продолжить'
	$AnimationPlayer.play("end")
	await get_tree().create_timer(0.25).timeout
	await lmb
	if musics.count($music.stream):
		$music.stop()
		$music.stream=musics_dial[randi_range(0,len(musics_dial)-1)]
		$music.play()
	$AnimationPlayer.play("end2")
	await get_tree().create_timer(0.5).timeout
	$CanvasLayer/Dialogue.john(c_ped_lev)
	await gl.John
	$AnimationPlayer.play("end3")
	var sal=12*gl.arts+4*(c_items-c_ped-gl.trash)+6*(c_pools-gl.pools)+int(time_lev/10)
	var fin=-(5*gl.trash+6*gl.pools+12*gl.trashped+9*(c_ped-gl.arts-gl.trashped)+12*gl.arturn)
	money+=sal
	money+=fin
	var color_sf="#3cc02eff"
	var bon=''
	if fin==0 and gl.guestb:
		money+=int(sal*0.2)
		bon='+[color=#3cc02eff]%s$[/color] (бонус за книгу отзывов)' % int(sal*0.2)
	if sal+fin<0:
		color_sf="#e33934ff"
	#print(gl.trash,' ',30*gl.arts,' ',10*(c_items-c_ped-2*gl.trash),' ',15*(c_pools-2*gl.pools),' ',-40*gl.trashped,' ',-15*(c_ped-gl.arts-gl.trashped))
	$CanvasLayer/End.text='Получено денег: [color=#3cc02eff]%s$[/color] за %s шедевров, [color=#3cc02eff]%s$[/color] за %s убранного мусора, [color=#3cc02eff]%s$[/color] за %s вымытых следов, [color=#3cc02eff]%s$[/color] за оставшееся время

Штрафы: [color=#e33934ff]-%s$[/color] за %s хлама на подуимах, [color=#e33934ff]-%s$[/color] за %s пустых подиумов, [color=#e33934ff]-%s$[/color] за %s мусора, [color=#e33934ff]-%s$[/color] за %s следов, [color=#e33934ff]-%s$[/color] за %s выброшенных шедевров

Итого: [color=%s]%s$[/color]%s

Накопленная сумма: [color=#3cc02eff]%s$[/color]



' % [12*gl.arts,gl.arts,4*(c_items-c_ped-gl.trash),c_items-c_ped-gl.trash,6*(c_pools-gl.pools),c_pools-gl.pools, int(time_lev/10),
12*gl.trashped,gl.trashped,9*(c_ped-gl.arts-gl.trashped),c_ped-gl.arts-gl.trashped,5*gl.trash,gl.trash,6*gl.pools,gl.pools,12*gl.arturn,gl.arturn,
color_sf,sal+fin,bon,
money]
	await get_tree().create_timer(2,5).timeout
	data_clear()
	await shop
	if c_night>0 and c_night<4:
		$CanvasLayer/Arenda.text="%s дней до оплаты аренды (100$)" % int(8-c_night)
	elif c_night>=4 and c_night<7:
		$CanvasLayer/Arenda.text="%s дня до оплаты аренды (100$)" % int(8-c_night)
	elif c_night==7:
		$CanvasLayer/Arenda.text="%s день до оплаты аренды (100$)" % int(8-c_night)
	else:
		$CanvasLayer/Arenda.hide()
	$CanvasLayer2/Eats.text='Потратить деньги на продукты (15$)'
	$CanvasLayer2/Energy.text=' Купить
за 2$'
	$CanvasLayer2/Coffee.text=' Купить
за 3$'
	$CanvasLayer2/Backpack.text=' Купить
за 6$'
	$CanvasLayer2/Guestbook.text=' Купить
за 4$'
	$AnimationPlayer.play("shop")
	$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
	await get_tree().create_timer(0.6).timeout
	await eats
	$money.play()
	money-=15
	$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
	if c_night==8:
		$CanvasLayer2/Eats.text='Заплатить за аренду (100$)'
		await eats
		$money.play()
		money-=100
		$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
	$CanvasLayer2/Eats.text='Пойти на следующую смену'
	await eats
	eat=false
	$AnimationPlayer.play("end4")
	await get_tree().create_timer(0.3).timeout
	$CanvasLayer/Time.show()
	$CanvasLayer2/Button_end.show()
	$AnimationPlayer.play("end5")
	await get_tree().create_timer(0.3).timeout
	gl.end=false
	
func _process(delta):
	if gl.level:
		if c_urn==0:
			$Urn.position.x=randi_range(320,438)+randi_range(0,1)*1200
			c_urn=1
		if c_mop==0:
			$Mop.position.x=randi_range(320,418)+randi_range(0,1)*1200
			c_mop=1
		if c_ped_lev<c_ped:
			new_ped()
		elif len(level_items)<c_items:
			new_item()
		else:
			gl.level=false
			await get_tree().create_timer(1.2).timeout
			for i in level_items:
				var item_pool=get_node(i)
				if item_pool.pool:
					var pool=pool_scene.instantiate()
					pool.color=item_pool.pool_col
					pool.position=item_pool.position-Vector2(5,30)
					c_pools+=1
					gl.pools+=1
					pool.name='pool'+str(c_pools)
					level_pool.append(pool.name)
					add_child(pool)
					
	if !gl.dial and !gl.end:
		if !time and $CanvasLayer/Time.visible:
			$CanvasLayer2.layer=-10
			$music.stop()
			$music.stream=musics[randi_range(0,len(musics)-1)]
			$music.play()
			if gl.energy:
				$Timer_lev.start(95)
			else:
				$Timer_lev.start(80)
			time=true
		elif !gl.tutorial and !$CanvasLayer/Time.visible:
			gl.end=true
			end()
		elif time:
			time_lev=$Timer_lev.time_left
			$CanvasLayer/Time.text="%s:%s" % [int(time_lev/60),int(int(time_lev)%60)]
			$CanvasLayer/Night.text="Ночь %s" % c_night
		if gl.arrow!=Vector2(-100,-100) and $Arrow.modulate.a!=1 and get_global_mouse_position().y<930:
			$AnimationPlayer.play("arrow")
		elif gl.arrow==Vector2(-100,-100):
			$Arrow.modulate.a=0
		$Arrow.position=gl.arrow
		if gl.arrow.y>880:
			$Arrow.z_index=0
		else:
			$Arrow.z_index=-1
		gl.bl_dial=$CanvasLayer/Dialogue/Black.modulate.a
		if gl.item!='':
			Item=get_node(gl.item)
			if Item in inv:
				if Input.is_action_just_released("lmb") and !gl.insp:
					if gl.ped!='' and Ped.col:
						if get_node(gl.ped).item=='':
							if gl.tutorial:
								gl.tutor_pedit.emit()
							Item=get_node(gl.item)
							inv.erase(Item)
							inv_s()
							Item.get_node("Label").modulate.a=0
							Item.position=Vector2(-100,-100)
							Ped.get_node('Sprite2').texture=Item.get_node('Sprite').texture
							Ped.get_node('Sprite2').show()
							if Item.Art:
								gl.arts+=1
							else:
								gl.trashped+=1
								gl.trash-=1
							Ped.item=gl.item
							gl.ped=''
							Item.scale=Vector2(0.5,0.5)
							gl.item=''
							$take.pitch_scale=randf_range(0.65,0.75)
							$take.play()
						else:
							if $Player/Label.text=='':
								$Player.text('Этот подиум уже занят!')
					elif gl.urn and $Urn.col:
						if gl.tutorial:
							gl.tutor_urnit.emit()
						Item=get_node(gl.item)
						inv.erase(Item)
						inv_s()
						Item.get_node("Label").modulate.a=0
						Item.position=Vector2(-100,-100)
						gl.urn=false
						if Item.Art:
							gl.arturn+=1
						else:
							gl.trash-=1
						Item.scale=Vector2(0.5,0.5)
						gl.item=''
						$take.pitch_scale=randf_range(0.65,0.75)
						$take.play()
					else:
						Item=get_node(gl.item)
						inv.erase(Item)
						inv_s()
						Item.get_node("Label").modulate.a=0
						Item.position=Item.find_free_position(gl.player_pos+Vector2(0,10))
						Item.scale=Vector2(0.5,0.5)
						gl.item=''
						$take.pitch_scale=randf_range(0.65,0.75)
						$take.play()
				elif Input.is_action_just_released("rmb"):
					if $CanvasLayer/Black.modulate.a==0 and !gl.insp:
						if gl.tutorial:
							gl.tutor_insp.emit()
						gl.insp=true
						if !Item.reek:
							$CanvasLayer/Reek.hide()
						if !Item.dirt:
							$CanvasLayer/Inspection/Dirt.hide()
						$AnimationPlayer.play("black")
						$CanvasLayer/Inspection.texture=Item.get_node('Sprite').texture
						await get_tree().create_timer(0.3).timeout
						if Item.shine:
							$CanvasLayer/Inspection/Shine.position=Vector2(-100,-100)
							$CanvasLayer/Inspection/Shine.show()
							$AnimationPlayer.play("shine")
					elif $CanvasLayer/Black.modulate.a>0.39:
						if gl.tutorial:
							gl.tutor_insp.emit()
						gl.insp=false
						gl.item=''
						$AnimationPlayer.play_backwards("black")
						await get_tree().create_timer(0.3).timeout
						$CanvasLayer/Reek.show()
						$CanvasLayer/Inspection/Dirt.show()
						$CanvasLayer/Inspection/Shine.hide()
			elif gl.takeitem and Item.col and !gl.insp:
				if len(inv)<c_inv and !gl.mopinv:
					if gl.tutorial:
						gl.tutor_item.emit()
					Item.scale=Vector2(0.8,0.8)
					Item.mouse=false
					inv.append(Item)
					inv_s()
					gl.takeitem=false
					gl.item=''
					gl.arrow=Vector2(-100,-100)
					Item.get_node("Label").modulate.a=0
					$take.pitch_scale=randf_range(0.95,1.05)
					$take.play()
				else:
					gl.item=''
					if $Player/Label.text=='':
						$Player.text('Не хватает места!')
		if gl.ped!='':
			Ped=get_node(gl.ped)
			if Ped.col and !gl.insp:
				if Input.is_action_just_pressed('lmb') and Ped.mouse and $Player/Label.text=='':
					Ped.coltext=true
				if len(inv)<c_inv:
					if Ped.item!='':
						Item=get_node(Ped.item)
						Ped.get_node('Sprite2').hide()
						Item.scale=Vector2(0.8,0.8)
						if Item.Art:
							gl.arts-=1
						else:
							gl.trashped-=1
							gl.trash+=1
						Item.mouse=false
						inv.append(Item)
						inv_s()
						gl.takeitem=false
						gl.item=''
						gl.arrow=Vector2(-100,-100)
						Item.get_node("Label").modulate.a=0
						$take.pitch_scale=randf_range(0.95,1.05)
						$take.play()
						Ped.item=''
				elif Ped.item!='' and Ped.coltext:
					if $Player/Label.text=='':
						$Player.text('Не хватает места!')
						Ped.coltext=false
		if gl.mop:
			if $Mop.col and !gl.insp:
				if Input.is_action_just_pressed('lmb') and $Mop.mouse and $Player/Label.text=='':
					$Mop.coltext=true
				if !gl.mopinv and len(inv)<1:
					gl.pos=$Player.position
					gl.mopinv=true
					gl.mop=false
					$Mop/Sprite.hide()
				elif !gl.mopinv and len(inv)>0 and $Mop.coltext:
					if $Player/Label.text=='':
						$Player.text('Не могу взять, пока держу предмет в руках!')
						$Mop.coltext=false
				elif gl.mopinv:
					if gl.mopdirt:
						gl.mopdirt=false
						gl.mop=false
					else:
						gl.pos=$Player.position
						$Mop/Sprite.show()
						gl.mopinv=false
						gl.mop=false
						if gl.tutorial:
							gl.tutor_mop.emit()
		if gl.pool!='' and gl.player_stay and !gl.clear and !gl.mopdirt:
			level_pool.erase(gl.pool)
			gl.clear=true
	
	if Input.is_action_pressed("exit"):
		get_tree().quit()

func inv_s():
	if len(inv)>0:
		var inv_k=0
		for i in inv:
			inv_k+=1
			if len(inv)==1 or inv_k==2 and len(inv)==3:
				i.position=Vector2(960,1025)
			elif len(inv)==2:
				if inv_k==1:
					i.position=Vector2(880,1025)
				else:
					i.position=Vector2(1040,1025)
			elif len(inv)==3:
				if inv_k==1:
					i.position=Vector2(820,1025)
				else:
					i.position=Vector2(1100,1025)

func _on_timer_timeout():
	$CanvasLayer/TextureRect.offset_transform_position.x=randi_range(-600,600)
	$CanvasLayer/TextureRect.offset_transform_position.y=randi_range(-600,600)
	$CanvasLayer/TextureRect.offset_transform_rotation=randi_range(0,360)

func _on_area_entered(area: Area2D):
	col=true

func _on_area_area_exited(area: Area2D):
	col=false

func _on_music_finished():
	if !gl.dial and !gl.tutorial and !gl.end:
		$music.stream=musics[randf_range(1,len(musics))]
	else:
		$music.stream=musics_dial[randi_range(0,len(musics_dial)-1)]
	$music.play()


func _on_TIMER_timeout():
	gl.end=true
	end()

func _on_button_end_up():
	if !gl.end and len(inv)==0 and !gl.mopinv:
		$Timer_lev.stop()
		$Timer_lev.timeout.emit()
	else:
		if $Player/Label.text=='':
			$Player.text('Я могу закончить смену только с пустыми руками!')


func _on_shop_button_up():
	shop.emit()


func _on_eats_button_up():
	eats.emit()
	eat=true

func _on_energy_button_up():
	if !gl.energy and money>=2:
		$money.play()
		gl.energy=true
		money-=2
		$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
		$CanvasLayer2/Energy.text='Куплено!'

func _on_coffee_button_up():
	if !gl.coffee and money>=3:
		$money.play()
		gl.coffee=true
		money-=3
		$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
		$CanvasLayer2/Coffee.text='Куплено!'

func _on_backpack_button_up():
	if !gl.backp and money>=6:
		$money.play()
		gl.backp=true
		c_inv=3
		money-=6
		$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
		$CanvasLayer2/Backpack.text='Куплено!'

func _on_guestbook_button_up():
	if !gl.guestb and money>=4:
		$money.play()
		gl.guestb=true
		money-=4
		$CanvasLayer2/Money.text='Накопленная сумма денег: [color=#3cc02eff]%s$[/color]'%money
		$CanvasLayer2/Guestbook.text='Куплено!'
