extends Node2D
signal next
signal lmb
signal tutitem
signal tuturnped

var len=0
var b=false

var t_app=false
var t_app_br=false
var t_cof=false
var t_trash=false
var t_art=false

var j1=['Гм. Надеюсь, сегодня обойдётся без сюрпризов. Мои глаза всё ещё не отошли от вчерашнего',
'Ну-с, посмотрим, чем меня попытается удивить ваш музей на этот раз',
'Я выпил двойной эспрессо и готов к прекрасному. Не разочаруйте меня',
'Так-так... Проверим, что тут у нас сегодня: высокое искусство или очередной провал']
var j2=['Невероятно... Ни одной лишней детали. Композиция дышит! Браво!',
'Хм. Признаю, сегодня вы превзошли сами себя. В этой выставке чувствуется... скрытый нерв эпохи',
'Безупречно! Я напишу разгромную хвалебную статью. Если такие вообще бывают',
'Наконец-то хоть кто-то в этом городе понимает разницу между метафорой и свалкой!']
var j3=['ЧТО ЭТО ТАКОЕ?! Вы серьёзно выставили обычный хлам под софиты?! Это оскорбление моего вкуса!',
'О боже, от этого так называемого "шедевра" невыносимо несёт! Патрик, кого вы наняли на ночь?!',
'Я критик с двадцатилетним стажем, а не санитар помойки! Немедленно уберите это безобразие! Штраф!',
'Обычный мусор на главном подиуме?! Вы называете это постмодернизмом?! Это просто свинство! Выговор!']
var j4=['Экспонаты на месте, хвалю. Но кто-нибудь, ради всего святого, приберитесь в зале — здесь невозможно пройти!',
'Искусство великолепно, но чистота в залах... Будто я гуляю по ночному клубу в шесть утра. Наведите порядок']
var j5=['Простите, но этот подиум пуст! Неужели вы пытаетесь продать мне концепцию "невидимого искусства"? Штраф!',
'Где экспонат?! Не говорите мне, что его украли за ночь! Это вопиющая халатность!']
var j6='С меня хватит! Три провала за неделю — это уже не случайность, это культурный терроризм! Патрик, увольте этого сотрудника немедленно, иначе я закрою ваш музей!'
var j7='Знаете... Я приходил сюда всю неделю, ожидая увидеть крах. Но этот музей ни разу не дрогнул. Передайте ночному работнику... что у него безупречный вкус. До встречи в следующем сезоне!'


func _input(event):
	if event.is_action_pressed("lmb"):
		lmb.emit()

func a():
	$Patrik.modulate.a=0
	$Suzzie.modulate.a=0
	$Dialogue_suz.modulate.a=0
	$Name_suz.modulate.a=0
	$Text_suz.modulate.a=0
	$Dialogue_pat.modulate.a=0
	$Name_pat.modulate.a=0
	$Text_pat.modulate.a=0

func suz(f,s,text):
	if f:
		$Anim1.play("suz")
	$Text_suz.text=text
	len=0
	b=false
	for i in $Text_suz.text:
		if i=='[':
			b=true
		elif i==']':
			b=false
		if !b:
			len+=1
	$Anim.play("suz",-1,1-len*0.002)
	await get_tree().create_timer(0.2).timeout
	await lmb
	if $Text_suz.visible_ratio<1:
		$Anim.stop()
		$Text_suz.visible_ratio=1
		await lmb
	if s:
		$Anim2.play("suz")
	next.emit()
	
func pat(f,s,text):
	if f:
		$Anim1.play("pat")
	$Text_pat.text=text
	len=0
	b=false
	for i in $Text_pat.text:
		if i=='[':
			b=true
		elif i==']':
			b=false
		if !b:
			len+=1
	$Anim.play("pat",-1,1-len*0.002)
	await get_tree().create_timer(0.2).timeout
	await lmb
	if $Text_pat.visible_ratio<1:
		$Anim.stop()
		$Text_pat.visible_ratio=1
		await lmb
	if s:
		$Anim2.play("pat")
	next.emit()
	
func _ready():
	first()
	a()
	
func first():
	await lmb
	$Anim.play("start_text")
	#await get_tree().create_timer(8.6).timeout
	await lmb
	$Anim.play("start_end")
	await get_tree().create_timer(0.75).timeout
	tutorial()

func item():
	if gl.item=='Apple_bronze' and !t_app_br:
		pat(true,false,'Посмотри, как сияет на свету этот фрукт! Наверняка он является произведением современного искусства.')
		t_app_br=true
	elif gl.item=='Apple' and !t_app:
		pat(true,false,'О боже! Какой смрад идёт от этого недоеденного яблока! Его нужно как можно скорее выкинуть, ведь нашим посетителям не понравится такое отношение.')
		t_app=true
	elif gl.item=='Coffee' and !t_cof:
		pat(true,false,'Кто-то решил не допивать свой стаканчик кофе и просто кинул его на пол. Возможно наша выставка вызвала у человека сильные эмоции!')
		await next
		pat(false,false,'Также ты могла заметить, что на полу осталась лужа, которую непременно нужно вытереть!')
		t_cof=true
	await next
	tutitem.emit()

func urnped():
	if t_app_br and !t_art:
		gl.dial=true
		$Anim.play("dial")
		await get_tree().create_timer(0.35).timeout
		pat(true,false,'Теперь нам ясно, что эта вещь - искусство. Её необходимо поставить на выставочный подиум. Подойди к нему, используя ЛКМ.')
		await next
		$Anim.play_backwards("dial")
		a()
		gl.dial=false
		await gl.tutor_ped
		gl.dial=true
		$Anim.play("dial")
		await get_tree().create_timer(0.35).timeout
		pat(true,false,'Осталось положить этот шедевр на подиум, кликнув всё также ЛКМ по нему снизу.')
		await next
		$Anim.play_backwards("dial")
		a()
		gl.dial=false
		await gl.tutor_pedit
		t_art=true
	elif !t_app_br and !t_trash or !t_trash and t_app or !t_trash and t_cof:
		gl.dial=true
		$Anim.play("dial")
		await get_tree().create_timer(0.35).timeout
		pat(true,false,'Мы выяснили, что эта вещь - мусор. Её необходимо выбросить в мусорный бак. Подойди к нему, используя ЛКМ.')
		await next
		$Anim.play_backwards("dial")
		a()
		gl.dial=false
		await gl.tutor_urn
		gl.dial=true
		$Anim.play("dial")
		await get_tree().create_timer(0.35).timeout
		pat(true,false,'Теперь осталось выкинуть этот предмет. Поэтому нажми на него мышкой внизу экрана, чтобы отправить его в мусорку.')
		await next
		$Anim.play_backwards("dial")
		a()
		gl.dial=false
		await gl.tutor_urnit
		t_trash=true
	else:
		await gl.tutor_urnit
	tuturnped.emit()
	
func tutorial():
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,true,'А, Сьюззи! Отлично, ты вовремя. Сразу к делу: днём у нас аншлаг, посетители ведут себя как дикари, а утром приходит [font_size=40]Джон[/font_size] - наш главный критик. Если он увидит на подиуме огрызок вместо скульптуры, нам [color=#e93c2dff]конец[/color].')
	await next
	suz(true,true,'Не переживайте, мистер Патрик! Уберу всё до блеска. Только... я тут мельком глянула в зал. Там в углу лежит помятая газета. Это ведь мусор?')
	await next
	pat(true,false,'Тише ты! Это инсталляция за сорок тысяч долларов! Искусство нынче... [i]специфическое[/i]. Но отличить шедевр от хлама легко, если знать четыре правила.')#[b]Записывай![/b]
	await next
	pat(false,false,'Поговорим про шедевры. Первое - [i]лоск[/i]. их у нас стараются натереть до блеска, чтобы они прямо-таки сияли и переливались.')
	await next
	pat(false,false,'Второе - [i]форма[/i]. Художники любят идеальные линии и особый, [i]нелогичный[/i] вид. Если банка целая и ровная, либо же с ней сделали что-то странное, например, вставили в неё цветы - это арт-объект.')
	await next
	pat(false,false,'Теперь слушай внимательно. Если хотя бы одно из этих правил подтверждает, что эта вещь - шедевр, то [font_size=36][b]всегда[/b][/font_size] ставь на подиум, без исключений!')
	await next
	pat(false,false,'А теперь, что касается мусора. Первое - [i]живность и запашок[/i]. Над чьим-то забытым бутербродом будут виться мухи или тянуться подозрительный запах.')
	await next
	pat(false,true,'Второе - [i]грязь[/i]. Долго лежащая на полу бутылка будет запачканной и мутной. И снова здесь работает золотое правило - если хотя бы один их этих двух признаков подтверждает, что в твоих руках мусор, то [font_size=36][b]смело[/b][/font_size] кидай его в мусорку!')
	await next
	suz(true,true,'Поняла! Если блестит или имеет нелогичный характер - на подиум. Если грязное или дурно пахнет - в помойку. Звучит несложно!')
	await next
	pat(true,false,'Вот и славно. Также вокруг предметов бывает бардак: крошки, грязные следы или лужа пролитого сока. Но не думай, что это признак xлама, потому что грязь на полу могут распространять посетители.')
	await next
	pat(false,false,'В этом случае нужно поработать [font_size=36]шваброй[/font_size], ведь пол всегда должен быть чистым.')
	await next
	pat(false,false,'И чтобы лучше запомнить эти правила, я тебе покажу всё на примере. Подойди к любому предмету и возьми его, используя левую кнопку мыши.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_item
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,false,'На полу сложно различить, что мусор, а что шедевр. Поэтому подобранные вещи лучше осмотреть, нажав по нему правой кнопкой мыши в нижней части экрана.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_insp
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	item()
	await tutitem
	pat(false,false,'Теперь можно закончить осмотр предмета, нажав правой кнопкой мыши в любой точке экрана.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_insp
	urnped()
	await tuturnped
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,false,'Молодец, Сьюззи! Я уже вижу в тебе достойного работника нашего музея. Осталось ещё несколько вещей, с которыми мы не разобрались. Бери следующий предмет и осмотри его на наличие признаков.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_insp
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	item()
	await tutitem
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_insp
	urnped()
	await tuturnped
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,false,'Остался последний предмет. Рассвет уже скоро, так что желательно разобраться с ним побыстрее. Бери его и осмотри, как следует!')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_insp
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	item()
	await tutitem
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_insp
	urnped()
	await tuturnped
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,false,'Теперь разберёмся с лужей пролитого кофе. Возьми швабру в углу на ЛКМ и вымой пол шваброй, кликнув на эту лужу.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_pool
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,false,'Осталось только сполоснуть швабру и поставить её на место, используя ЛКМ.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	await gl.tutor_mop
	gl.dial=true
	$Anim.play("dial")
	await get_tree().create_timer(0.35).timeout
	pat(true,false,'Что ж, я поздравляю тебя с окончанием первого рабочего дня! То есть ночи, если быть конкретнее. Желаю тебе удачи в работе, Сьюззи!')
	await next
	pat(false,false,'Ах да, забыл тебе сказать: [b]три выговора от Джона[/b] за неделю - и я буду вынужден тебя [color=#e93c2dff]уволить[/color]. Жду от тебя чистого музея, а от меня - ежедневная оплата.')
	await next
	$Anim.play_backwards("dial")
	a()
	gl.dial=false
	gl.tutorial=false
	
func john(ped):
	gl.dial=true
	a()
	$Patrik.texture=preload("res://art/john.png")
	$Name_pat.text='Джон'
	$Anim.play("dial")
	pat(true,false,j1[randi_range(0,3)])
	await next
	if gl.arts<ped:
		pat(false,false,j3[randi_range(0,1)])
	elif gl.trash>0 or gl.pools>0:
		pat(false,false,j4[randi_range(0,3)])
	elif gl.arts==ped:
		pat(false,false,j2[randi_range(0,3)])
	await next
	$Anim.play_backwards("dial")
	a()
	gl.John.emit()
	gl.dial=false
