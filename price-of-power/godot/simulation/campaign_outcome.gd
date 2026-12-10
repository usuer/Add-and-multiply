class_name CampaignOutcome
extends Resource

const CHAPTER_OBLIGATIONS := preload("res://simulation/chapter_obligations.gd")

@export var generated: bool = false
@export var title: String = ""
@export var closing_scene: String = ""
@export var summary_lines: Array[String] = []
@export var continuation_hook: String = ""
@export var obligations: Array[Dictionary] = []

func generate(state: WorldState) -> void:
	if generated:
		return
	generated = true
	var rural: FactionState = state.factions["rural"]
	var guilds: FactionState = state.factions["guilds"]
	title = _ending_title(state)
	closing_scene = _ending_scene(state)
	summary_lines.append(_realm_summary(state, rural, guilds))
	summary_lines.append(_family_summary(state))
	summary_lines.append(_border_summary(state))
	summary_lines.append(_power_summary(state))
	continuation_hook = _build_hook(state)
	obligations = CHAPTER_OBLIGATIONS.entries(state)

func _ending_title(state: WorldState) -> String:
	match str(state.facts.get("new_rule", "")):
		"public_law": return "Первая запись"
		"conditional_amnesty": return "Три дня на ответ"
		"secret_purge": return "За дверью"
	if state.facts.get("second_seal_crisis") == "command_collapsed":
		return "Утро у северных ворот"
	return "Печать в старом ящике"

func _ending_scene(state: WorldState) -> String:
	var facts := state.facts
	match str(facts.get("new_rule", "")):
		"public_law":
			var household: Dictionary = facts.get("witness_household", {})
			if facts.get("bridge_witness_refuge") == "safe_house":
				if bool(household.get("settled", false)) and bool(household.get("heard", false)):
					return "На столе у судьи открытая книга приказов. Марек держит рядом запечатанное письмо Самуила. Возчик просит предупредить его, если судьям понадобятся показания. «Отвечу ему через храм», — говорит Марек и убирает письмо отдельно."
				return "Лада догоняет вас у дверей суда. «Самуил пришёл сам. Его дочь ждёт у мельницы и боится выйти на работу». Возчик обращается к судье. «Если будете звать, зовите меня. Дочь у ворот ничего не видела»."
			if facts.get("bridge_testimony") == "sealed":
				return "Самуил подходит к столу, где Марек держит весеннее показание под отдельной печатью. «Если будут звать при всех, можно сперва мне сказать? Я хочу, чтобы дочь услышала от меня»."
			if facts.get("bridge_receipt_found", false):
				if facts.get("grain_restitution_result") == "delivered":
					return "Гаврила приносит в открытый суд зимнюю накладную и новую расписку. По первой груз давно должен был быть в деревнях. По второй он дошёл этим летом. «Вот тут моя подпись. А кто тогда велел возчику свернуть?»"
				if facts.get("grain_restitution_result") == "registered":
					if facts.get("grain_debt_verdict", "") in ["", "unheard"]:
						return "Лада кладёт рядом зимнюю накладную и судебную опись мешков. «Я за них ещё не расписывался», — говорит Гаврила. Писец показывает ему строку: зерно принято на хранение. Место для подписи получателя пустое."
					return "Лада кладёт рядом зимнюю накладную и судебную опись мешков. Гаврила видит приписку о том, сколько мер выдали по решению. О том, кто зимой велел свернуть обоз, судья заводит отдельную запись."
				return "Лада приносит судьям накладную на пропавшее зерно. «По бумаге обоз дошёл во вторник. Позови Гаврилу. Пусть у всех на глазах скажет, дождались ли деревни телег». Судья просит писца записать, когда староста сможет прийти."
			return "Посыльный из замка приносит грамоту. Писарь проверяет печать и ищет номер в открытом реестре. «Этого номера в книге нет. Пусть канцелярия сперва внесёт приказ». Караульный закрывает ворота. Теперь княжескому посыльному тоже приходится ждать."
		"conditional_amnesty":
			return "Лодочник пришёл просить помилования. При судейском писце он отдаёт плату за ночной рейс и называет нанимателя. У двери женщина узнаёт на нём плащ своего мужа. «И его верну, — говорит лодочник. — Только дайте сказать, где взял». Писец приглашает её подойти к столу."
		"secret_purge":
			if bool(facts.get("renewed_payment_disclosed", false)):
				return "Мирон приносит Дарену выписку с вашей подписью. «Её уже прочитали на площади. Теперь люди спрашивают, кто проверит этот расход». Дарен складывает свой список вдвое. «Спроси князя, Мирон. Мне велено разбирать другие бумаги»."
			return "Караульный пропускает Дарена со списком задержанных. Женщина с миской для брата пытается пройти следом. «Скажите хотя бы, где он». Караульный смотрит на Дарена. Тот забирает список в кабинет и запирает дверь."
	if facts.get("second_seal_crisis") == "command_collapsed":
		return "Радомир возвращает вам карту. Один край размок, и переправа на нём почти не видна. Гонец спрашивает, что сказать людям, которые всё ещё ждут у реки. Радомир смотрит на вас и оставляет карту раскрытой."
	return "Марек находит для новой печати отцовский ящик. Она ложится в то же углубление. Посыльный берёт грамоту и спрашивает, к кому идти, если за стеной её не признают. Марек указывает на вашу дверь."

func _realm_summary(state: WorldState, rural: FactionState, guilds: FactionState) -> String:
	var result := "За столом выдач Лада передаёт писцу письма из деревень. «Если снова придётся ждать, скажите им сразу. Не отправляйте людей встречать пустую дорогу»."
	if str(state.facts.get("granary_roof", "")) == "collapsed":
		result = "У амбара староста пересчитывает сухие мешки: отсыревшие после обвала уже отделили. «Сколько деревням ждать теперь?» — спрашивает он у писца."
	elif state.facts.get("granary_roof") == "water_damage":
		result = "Плотников ещё ждут. Под течью поставили пустой короб. Лада просит старост назвать отдельно выдачу и потери, чтобы в осенней книге не записали людям то, что осталось мокнуть."
	elif rural.disposition >= 3 and guilds.disposition >= 0:
		result = "Староста из Долинной области и старшина цеха остались у писца, когда остальным пора было домой. «Покажите нам, что занесёте в книгу. За то, что видели сами, подпишемся»."
	match str(state.facts.get("grain_restitution_result", "")):
		"delivered": result += " В деревни довезли шесть мер зерна из старого обоза."
		"in_reserve": result += " В княжеский запас приняли все шесть найденных мер. Срок выдачи деревням не назначили."
		"registered":
			match str(state.facts.get("grain_debt_verdict", "")):
				"split": result += "\nЛада принимает три меры для деревень. Хозяин склада забирает остальные три, а свою расписку о долге сдаёт писцу."
				"villages": result += "\nПри старостах отмерили все шесть мер для деревень. Плату мельнику, четыре монеты, писец внёс в книгу казны отдельной строкой."
				"creditor":
					result += " Все шесть мер отдали в счёт старого долга."
					match str(state.facts.get("rural_repair", "")):
						"public_receipts": result += " Деревням выдали три меры из княжеского запаса по открытым распискам."
						"winter_credit":
							if state.facts.has("autumn_grain_delivery"):
								var delivered := int(state.facts["autumn_grain_delivery"])
								match delivered:
									0: result += " На осеннюю выдачу для деревень зерна в княжеском запасе не осталось."
									3: result += " Осенью деревни первыми получили три меры зерна по грамоте."
									_: result += " Осенью по грамоте деревням выдали %d из трёх мер." % delivered
							else:
								result += " Двор и старосты подписали книгу, где за деревнями закрепили первую очередь на осеннее зерно."
						"missed": result += " К концу главы деревни так и не получили условий возмещения."
						_: result += " Ответ на требование деревень ещё предстоит дать."
				"unheard": result += "\nСуд по долгу так и не собрался. Лада проверяет печать у мешков: зерно всё ещё нельзя выдать."
				_: result += "\nМешки опечатаны. Старосты и мельник ждут, кого судьи признают владельцем зерна."
		"missed": result += " Деревни так и не получили ответа, что делать с найденным зерном."
	result += _early_relief_in_autumn(state)
	match str(state.facts.get("miron_grain_oversight", "")):
		"open_weighing": result += " Горожане сверили свою долю у весов, пока писец стоял рядом с книгой."
		"ward_receipts": result += " Зерно развезли по кварталам. Две расписки ещё предстоит сверить с получателями."
	match str(state.facts.get("vardan_quay_terms", "")):
		"shared_warehouse": result += " Разгрузку на причале ведут городской писец и старшина Вардана."
		"city_only": result += " Ключи от причала остались у городского писца. Вардан ждёт его у ворот вместе с возчиками."
	match str(state.facts.get("river_night_help", "")):
		"well_crews": result += " После тревоги Лада не снимает список возчиков с колодезного навеса. Отмечает уже не тех, кто заболел, а тех, у кого завтра найдётся телега."
		"bread_neighbors": result += " Соседи снова принесли список дворов. Имена тех, кто выходил помогать ночью, они вписали рядом с теми, кому сами носили зерно."
		"gate_register": result += " Смотритель речного двора оставляет книгу караулу. «Старую забирайте. Новую со мной заведите, пока мы помним, как сверяли ночные грузы»."
		_:
			match str(state.facts.get("fever_recovery", "")):
				"well_watch": result += " В Речном квартале проверили колодцы и пометили те, из которых нельзя брать воду."
				"bread_rosters": result += " В Речном квартале семьи с больными получили зерно на дому."
				"reopen_trade": result += " Для купцов вновь открыли погрузочную площадку в Речном квартале."
				"neglected": result += " В Речном квартале каждый двор сам решал, как помочь больным."
	match str(state.facts.get("pump_charter", "")):
		"open_plans": result += " Местным мастерам открыли чертежи Тихона для изготовления и ремонта насосов."
		"guild_license": result += " Цех заплатил казне за право делать насосы и взял на себя обслуживание уже установленного."
	return result

func _early_relief_in_autumn(state: WorldState) -> String:
	var relief: Dictionary = state.facts.get("lowland_relief", {})
	if not bool(relief.get("delivered", false)):
		return ""
	match str(relief.get("route", "")):
		"court":
			return "\nГаврила спрашивает амбарного писаря, можно ли осенью нанять тех же возчиков. Весной он лично принял у них все шесть мер."
		"guild":
			return "\nКогда Лада спросила, кто знает дорогу к дальним деревням, Гаврила назвал людей, которых весной прислала Ярина. У неё же он попросил ещё раз дать подводы."
		"river":
			if state.facts.get("vardan_relief_leverage") == "berth":
				return "\nЗа весеннее зерно Вардан получил право разгружать свои зерновые лодки первыми у одного причала. Этот уговор действовал до осенней выдачи. Гаврила уже спрашивает, кто повезёт следующий груз."
			if relief.get("credit") == "paid":
				return "\nВесенний счёт за зерно закрыли деньгами. На очередную выдачу Гаврила всё равно ищет перевозчиков, которые весной ходили от Вардана."
			return "\nГаврила хранит расписку за зерно, доставленное лодками Вардана. Когда в деревнях снова спрашивают о муке, староста вспоминает весенний рейс."
	return ""

func _family_summary(state: WorldState) -> String:
	var result: String
	var security := str(state.facts.get("family_security", ""))
	var away := security in ["country_cloister", "breached"]
	match security:
		"country_cloister":
			result = "Из обители приходит письмо для двора. «Дети спрашивают, когда домой. Я не назову дня, пока не узнаю, кто будет стоять у их двери», — пишет Адела."
		"breached":
			result = "Лада приносит письмо без названия места. Адела сама увезла детей и согласна говорить о возвращении только через сестру князя. «Адреса мне не спрашивай», — говорит Лада."
		"child_bait":
			result = "За ужином Всеволод снова спрашивает, что он сделал неправильно в ту ночь. Адела дожидается, пока он выйдет: «От меня он уже слышал. Теперь объясни ему сам, чьим это было решением»."
			match str(state.facts.get("family_bait_repair", "")):
				"owned": result = "Всеволод заходит сам и оставляет дверь приоткрытой. «Пап, можно я посижу? Только если для меня опять есть тайное задание, давай без него»."
				"deferred": result = "Адела садится напротив: «Я сказала Всеволоду, что он ни в чём не виноват. Тебя он так и не спросил. Может, спросит позже»."
		_:
			var spouse: CharacterState = state.characters["spouse"]
			if spouse.trust < 20:
				result = "Адела приносит список дежурных, чтобы вы оба знали, кто у детей за дверью. Ты предлагаешь остаться. «В другой раз. Сегодня я пришла из-за смены»."
			elif bool(state.facts.get("prologue_met_spouse", false)):
				result = "Милица приносит дедову чашку со сколом. Ставит рядом вторую, как делал он. «Это тебе. Я с тобой посижу, пока не позвали?» Адела оставляет дверь открытой и садится с другой стороны стола."
			else:
				result = "У детской Адела показывает, где дети вчера оставили ключ. «Завтра познакомь их со сменой сам. Милица до сих пор спрашивает у меня имя каждого, кто идёт по коридору»."
	if int(state.facts.get("debt_to_family", 0)) > 0:
		result += "\nЛада приносит семейную расписку вместе с ответом Аделы. В расходах на осень этот долг всё ещё учтён." if away else "\nАдела кладёт рядом семейную расписку. «С этим я до сих пор считаюсь. Скажи, когда мы об этом поговорим»."
	elif state.facts.get("family_debt_status") == "repaid":
		result += "\nДолг дому закрыт. В семейной книге Адела снова записала плату за уроки."
	match str(state.facts.get("family_guard_handoff", "")):
		"introduced": result += " Милица уже знает караульных по именам и сама относит им ключ."
		"delegated": result += " Адела знает обе смены у детской и сама утверждает замену дежурных."
	if away:
		match str(state.facts.get("family_guard_review_result", "")):
			"day_visit":
				result += "\nПосле проверки Адела привезла детей на день. Всеволод оставил в замке новую тетрадь: «Чтобы было зачем вернуться». На ночлег они уехали за город."
			"reviewed":
				result += "\nЧеловек Аделы сверил книгу с караулом. «Я теперь знаю, кто дежурит. Детям я пока ничего не обещала», — передала она через Ладу."
			"unverified":
				result += "\nПроверяющий не смог подтвердить, кто принял караул. Адела оставила детей за городом и попросила сначала назвать ответственного за ночную смену."
			_:
				match str(state.facts.get("family_letter_reply", "")):
					"ready_to_discuss": result += " Собственного свидетеля она уже согласилась прислать к караулу."
					"awaiting_guards": result += " Условия, присланные вами в письме, она ещё не смогла проверить."
					"trust_through_lada": result += " Через Ладу вы снова начали переписываться, и место укрытия осталось в семье."
	return result

func _border_summary(state: WorldState) -> String:
	var result := _border_situation(state)
	if bool(state.facts.get("quiet_crossing_help", false)):
		result += " Перевозчик снова прислал расписку. Радомир держит её отдельно от донесения: «Имена караульных здесь все. Его я куда запишу?»"
	match str(state.facts.get("northern_terms", "")):
		"joint_ledger": result += " Илва приносит запись осмотра. Две печати на листе: одна от писца Ардена, другая из Марки."
		"sealed_manifests": result += " Илва передаёт караулу список с северной печатью. Обозы узнают по именам в списках, но проверять чужой склад договор не позволяет."
		"refused_access": result += " У караула только свой список обозов. Илва напоминает, что предложение осматривать склады с двух сторон вы отклонили."
		"ignored": result += " Илва возвращает условия проверки без подписи. Старостам пока нечего объявлять у заставы."
	var shelter := str(state.facts.get("north_shelter_result", ""))
	var waiting_place := " в укрытии у северных ворот" if shelter.is_empty() else ""
	match str(state.facts.get("north_gate_followup", "")):
		"cargo_cleared": result += "\n«Четыре меры в амбаре», — докладывает писарь. Семьи прошли первыми, а обоз впустила следующая смена, когда добилась сверки."
		"cargo_on_hold": result += "\nУ ворот прижались к стене телеги с мукой. Возчики ждут, пока сверят накладные. Семьи, которых пропустили первыми, уже нашли место на ночь."
		"families_sheltered": result += "\nВозчики с мукой прошли первыми. Потом старосты подтвердили имена, и караул открыл ворота для семей."
		"families_waiting": result += "\nМуку уже приняли. Лада просит писаря не закрывать книгу: семьям, которые ждут проверки%s, всё ещё нужны поручители." % waiting_place
		_:
			match str(state.facts.get("north_gate_relief", "")):
				"families": result += "\nСемьи прошли через северные ворота первыми. О проверке обоза итоговой записи нет."
				"cargo": result += "\nМуку пропустили в город, а семьи остались ждать проверки%s." % waiting_place
				"missed":
					result += " Семьи и обоз остались ждать у северных ворот." if shelter.is_empty() else " Обоз остался ждать у северных ворот."
	match shelter:
		"city_yard": result += " В гостевом дворе у храма Лада раздаёт хлеб и записывает, кому нужен лекарь."
		"outer_yard": result += " Хлеб семьям развозят в сторожевой двор за воротами. Писарь ещё ждёт поручителей."
		"parish_homes": result += " В списке Лады напротив каждой семьи теперь есть адрес прихода, где её приняли."
		"unassigned": result += " Список на постоянное жильё не подписан. Семьи ночуют во временном укрытии."
	return result

func _border_situation(state: WorldState) -> String:
	var northern_crossing := str(state.facts.get("northern_crossing", ""))
	var crisis := str(state.facts.get("second_seal_crisis", ""))
	var earlier := _battle_summary(state)
	if earlier.is_empty():
		match str(state.facts.get("northern_negotiation", "")):
			"stand_down": earlier = "После переговоров северный отряд отошёл от дороги."
			"refused": earlier = "На предложение прекратить столкновения север ответил отказом."
	var current := ""
	match northern_crossing:
		"held": current = "Радомир показывает на карте каменную переправу: после ночной тревоги она осталась за Арденом."
		"lost": current = "Радомир отодвигает отметку на карте: после ночной тревоги дальнюю переправу держат северяне."
		"contested": current = "Радомир отмечает две заставы по разные стороны переправы. Пока ход через неё зависит и от арденцев, и от северян."
	if current.is_empty():
		match crisis:
			"capital_held", "command_collapsed": current = "На последней карте Радомира дальняя переправа осталась за северянами."
			"border_held": current = "Северный обоз не прошёл через городские ворота. У караула ещё сверяют ночные записи."
			"false_orders_rejected": current = "Городу удалось разобрать спорные приказы. С севера после тревоги ещё ждут надёжных вестей."
	if not current.is_empty():
		return current if earlier.is_empty() else "%s %s" % [earlier, current]
	if not earlier.is_empty():
		return earlier
	match str(state.facts.get("northern_posture", "")):
		"fortified": return "На северных дорогах укрепили заставы. У караулов есть приказ держать подступы, но ясного соглашения с соседом пока нет."
		"parley": return "Арден предложил тайные переговоры. Соглашение ещё не подписано."
		"ambush": return "Радомир готовил засаду у переправы. Подтверждения, что она сработала, в столице нет."
		"personally_inspected": return "После вашей поездки пограничники вернулись на заставы и теперь сверяют донесения с картой, которую привезли вы."
		"local_watch": return "На северной дороге дежурят люди местных старост. Те ждут ответа, кому сдавать оружие после тревоги."
		"mutual_inspection_offered": return "Грамота о взаимной проверке складов отправлена. До ответа старосты не знают, оставлять ли обозы под охраной."
	return "На северных дорогах нет общей службы донесений. О том, что происходит между заставами, двор по-прежнему узнаёт с опозданием."

func _battle_summary(state: WorldState) -> String:
	if bool(state.facts.get("northern_patrol_recalled", false)):
		if state.army.battle_log.is_empty():
			return "Отряд, выставленный у переправы, отозвали к воротам до первого завершённого хода боя."
		return "Первое столкновение у переправы прервал приказ вернуться к городским воротам."
	match state.army.status:
		ArmyState.BattleStatus.VICTORY:
			return "Первую вылазку северян у каменной переправы отбили."
		ArmyState.BattleStatus.DEFEAT:
			return "Первое столкновение у каменной переправы закончилось поражением дружины."
		ArmyState.BattleStatus.RETREATED:
			if bool(state.facts.get("northern_ordered_withdrawal", false)):
				return "По вашему приказу воевода отвёл войско от каменной переправы к арденским заставам."
			return "После первого боя у каменной переправы дружина отвела уцелевшие отряды к своим заставам."
		ArmyState.BattleStatus.DEPLOYMENT:
			return "По первой тревоге у каменной переправы войско вышло на позиции, но приказа начать бой не получило."
		ArmyState.BattleStatus.FIGHTING:
			return "У первого столкновения у каменной переправы так и нет подтверждённого исхода."
	return ""

func _power_summary(state: WorldState) -> String:
	var result := ""
	match str(state.facts.get("new_rule", "")):
		"public_law": result = "Марек вносит княжеские приказы в открытый реестр. Караульные и старшины теперь могут сверить номер и подпись с записью. Судьи разбирают спорные приказы при свидетелях."
		"conditional_amnesty": result = "По вашему указу рядовые участники могут получить помилование. У них три дня, чтобы назвать нанимателей и вернуть похищенное. Судьи принимают показания. Семьи пострадавших ждут, когда вызовут тех, кто отдавал приказы."
		"secret_purge": result = "Дарен решает, кого из служащих двора и стражи отстранить или задержать. Караулы исполняют его приказы. Имена и причины задержаний доступны только в закрытых списках Дарена."
		"old_order_survived": result = "Совет сохранил прежний порядок. Марек пока не получил распоряжения о том, кто будет сверять новые приказы с княжеской книгой."
	if result.is_empty():
		result = _crisis_summary(state)
	var verdict: Dictionary = state.facts.get("council_verdict", {})
	if verdict.get("choice") != "handle_vardan":
		var vardan := _vardan_summary(state)
		if not vardan.is_empty():
			result += " " + vardan
	var note := str(verdict.get("epilogue", ""))
	if not note.is_empty():
		result += " " + note
	var night_review: Dictionary = state.facts.get("night_order_review", {})
	if not night_review.is_empty():
		if verdict.get("choice") != "publish_record":
			result += " Сверка подтвердила подмену одного ночного приказа." if night_review.get("result") == "confirmed" else " После сверки части ночных бумаг всё ещё не хватает."
		if night_review.get("choice") == "sealed":
			result += " Имена караульных хранятся у писца под печатью."
		else:
			result += " Старшины слышали вывод сверки и знают, какие смены приняли эти бумаги."
	result += _vardan_compensation_coda(state)
	if state.facts.get("ilya_reply") == "letter":
		result += "\nУ Саввы осталось письмо брата. Он просит у Марека чистый лист. «Адреса у меня нет. Но я напишу сейчас, а то потом опять не решусь»."
	match str(state.facts.get("daren_watch_repair", "")):
		"paired_posts": result += " Ключи у ворот теперь передают при свидетелях обеих служб."
		"retained_shifts": result += " Прежние смены остались на постах до сверки книг."
		_:
			match str(state.facts.get("command_structure", "")):
				"military": result += " Перед тревогой вы подчинили дружину и стражу Радомиру."
				"split": result += " Перед тревогой Дарену оставили городскую стражу, а Радомиру — войско на границе."
				"joint": result += " Перед тревогой вы требовали две подписи под общими приказами, Дарена и Радомира."
	if state.facts.get("second_seal_crisis") == "false_orders_rejected" and state.facts.get("miron_public_witnesses", false):
		result += " Двое цеховых старшин, которых привёл Мирон, могут объяснить судьям, почему караул остался у складов."
	result += _market_pledge_coda(state)
	result += _witness_household_coda(state)
	return result

func _market_pledge_coda(state: WorldState) -> String:
	if not state.facts.get("miron_hearing_promised", false):
		return ""
	match str(state.facts.get("miron_pledge_repair", "")):
		"heard_at_court": return "\nСудья выслушал троих просителей о зерне. У дворца вывесили суть жалоб и дату проверки."
		"filed_separately": return "\nПисец принял жалобы по отдельности. Всем троим выдали расписки о приёме."
	var market: Dictionary = state.story_timeline.resolved.get("market_speech", {})
	match str(market.get("choice", "")):
		"answer": return "\nВы ответили на площади, когда Мирон привёл людей с жалобами на выдачу зерна."
		"listen": return "\nНа площади вы выслушали Мирона из толпы. Люди ждут обещанного разговора с князем."
		"disperse": return "\nКараул разогнал собрание. Люди так и не смогли передать князю жалобы о выдаче зерна."
	return "\nМирон не дождался обещанного разговора о выдаче зерна."

func _witness_household_coda(state: WorldState) -> String:
	var household: Dictionary = state.facts.get("witness_household", {})
	if not bool(household.get("settled", false)) or not bool(household.get("heard", false)):
		return ""
	match str(household.get("choice", "")):
		"mediation":
			return "\nРута хранит свой экземпляр графика. «Когда понесу деньги, пусть он отмечает каждый взнос и на моём листе тоже. Я теперь сама буду сверять»."
		"paid":
			return "\nРута просит оставить расписку у неё. «Отец порвёт свой лист, чтобы больше про долг не вспоминать. А я сохраню. Если с нас опять спросят, будет что показать»."
		"work":
			return "\nРута откладывает деньги с работы у Ярины в отдельный кошель. «Долг ещё есть, только заработок теперь мой. Сама решу, сколько отнести в этот раз»."
		"missed":
			return "\nИз храма передали весть о Руте. Она пока остаётся на заработках и просит сказать отцу, что сама напишет, когда сможет приехать домой."
	return ""

func _crisis_summary(state: WorldState) -> String:
	match str(state.facts.get("second_seal_crisis", "unresolved")):
		"capital_held": return "К утру склады снова подчинились замку. Старшины требуют установить, у кого было право отдавать ночные приказы."
		"border_held": return "Северные ворота удержаны под вашим личным командованием. В столице победу помнят вместе с дымом сгоревших складов."
		"false_orders_rejected": return "На площади огласили спорные грамоты. Теперь старшины хотят знать, кто будет проверять и новые распоряжения."
		"command_collapsed": return "Приказы из дворца снова доходят до караулов. У стражи и дружины пока нет общего ответа, почему ночью они разошлись."
	return "Совет ещё не подвёл итог делу второй печати."

func _vardan_summary(state: WorldState) -> String:
	match str(state.facts.get("vardan_stance", "")):
		"inside_council": return "Вардан вернул печать и сохраняет место в совете по условиям сделки."
		"in_custody":
			if state.facts.get("second_seal_custody") == "judges":
				return "Вардан под стражей, печать передали судьям."
			return "Вардан под стражей. Обвинение ещё предстоит доказать."
		"escaped_exchange": return "После сорванного обмена Вардан ушёл с причала. Дарен больше не докладывал, что его видел."
		"released_for_hearing": return "Вардан освобождён под обязательство явиться к судьям."
		"open_enemy": return "Вардан объявлен врагом. Ареста никто не подтвердил."
		"false_bargain": return "Согласованный с Варданом обмен остался без подтверждённого итога."
	return ""

func _vardan_compensation_coda(state: WorldState) -> String:
	if state.facts.get("vardan_stance") != "inside_council":
		return ""
	match str(state.facts.get("vardan_compensation_result", "")):
		"two_paid": return "\nДвое хозяев складов получили на двоих шесть мер зерна Вардана в счёт убытков за прежние рейсы. Третий подал отдельное заявление о пропавшем грузе."
		"claims_registered": return "\nСудьи записали отдельные требования об убытках за рейсы до сделки. Лодочников по-прежнему не преследуют за эти рейсы. По каждой расписке судьям ещё предстоит проверить сумму."
	match str(state.facts.get("vardan_compensation", "")):
		"settlement": return "\nВардан согласился выделить шесть мер собственного зерна на возмещение за прежние рейсы. Писарь ещё проверяет убытки и записывает, кто согласен принять зерно."
		"individual_claims": return "\nСудьи принимают отдельные требования о возмещении за рейсы до сделки. Лодочников по-прежнему защищает обещание не преследовать их за эти рейсы."
	return "\nСделка защищает лодочников Вардана от преследования за прежние рейсы. Пострадавшие ещё ждут решения о том, как требовать возмещения."

func _build_hook(state: WorldState) -> String:
	if state.facts.get("own_payment_registered", false):
		return "В зале суда поставили два стула перед столом писца. «Один для перевозчика, второй для вас, князь», — говорит он. На княжеском стуле лежит та самая копия вызова."
	if bool(state.facts.get("court_order_exposed", false)):
		if bool(state.facts.get("court_petition_referred", false)):
			return "Судьи приняли прошение семьи. У выхода один из родственников спрашивает Марека: «Если дело дойдёт до княжеского приказа, кто вызовет князя?» Марек берёт вопрос в протокол."
		return "У дверей совета Марек ждёт с прошением семьи. «Они спрашивают, кто велел увести их родного. Пока у меня ответ только на то, что их бумагу получили. Отдаём судьям?»"
	var verdict: Dictionary = state.facts.get("council_verdict", {})
	match str(verdict.get("choice", "")):
		"publish_record":
			return "Старшина догоняет Марека после оглашения. «Я могу показать лист, с которым пришли на склад. Только обещайте посмотреть его при мне. Один такой уже потерялся». Марек спрашивает, кто ещё видел этот лист."
		"handle_vardan":
			match str(state.facts.get("vardan_stance", "")):
				"released_for_hearing":
					return "Марек оставляет в реестре место напротив расписки Вардана. Хозяин склада заглядывает через плечо: «Здесь его имя. А когда мне приводить своих людей?»"
				"in_custody":
					return "Из караульной Вардан просит судей выслушать его отдельно от людей со складов. Он говорит, что может вспомнить, кто забрал печать. Дарен приносит просьбу, но списков от Вардана пока нет."
				"inside_council":
					return "На пристани Вардан останавливает писца: «Прежде чем звать моих людей, скажите им, о чём будут спрашивать. Кто возил зерно и кто брал печать — разные списки»."
		"separate_claims":
			return "Марек ставит перед судьёй два короба. «Если в обоих делах назовут одного человека, как записывать?» Судья просит прежде установить, что он видел в каждом случае."
	match str(state.facts.get("new_rule", "")):
		"public_law":
			if state.facts.get("second_seal_custody") == "judges":
				return "Судьи кладут вещь из описи рядом с ночными грамотами. «Печать у нас, — говорит судья. — Теперь зовите того, кто видел передачу, а потом того, кто нёс приказ»."
			if bool(state.facts.get("bridge_receipt_found", false)):
				if state.facts.get("grain_restitution_result") in ["delivered", "in_reserve", "registered"]:
					return "Судья разворачивает зимнюю накладную. «Теперь известно, где нашли мешки. Кто видел, когда обоз свернул к складу?» Лада просит писца позвать возчиков по одному."
				return "На первое открытое слушание судьи просят принести спасённую накладную. Лада разыскивает тех, кто перетаскивал мешки у настила: «Пусть скажут, сколько взяли с каждой телеги. Книга этого не знает»."
			return "На рассвете Марек отнесёт судьям книги выдач. Лада обещает привести старосту, который проверял мешки сам. «Запишите, чего он видел, и чего не мог видеть», — просит она."
		"conditional_amnesty":
			return "Пока амнистия ещё действует, лодочник просит пустить его к Мареку через кухню. «Я расскажу, кто меня нанял. Только потом дайте мне самому сказать дома, где я был»."
		"secret_purge":
			return "Дарен кладёт на стол закрытый список. За дверью женщина всё ещё ждёт брата. Марек спрашивает, хотя бы сообщить ей, в какой караульной его держат."
	match str(state.facts.get("vardan_stance", "")):
		"in_custody":
			return "Караульный приносит просьбу Вардана о бумаге. Тот обещает назвать тех, кому платил старый князь, но хочет говорить при судьях. Марек спрашивает, что из сказанного они смогут проверить по книгам."
		"escaped_exchange":
			return "Дарен докладывает, что после обмена Вардана на пристани больше не видели. «Могу оставить людей у причала. Но если они уйдут ловить его дальше, здесь снова некому будет смотреть за грузом»."
	if state.facts.get("vardan_stance") == "inside_council":
		return "Новый советник Вардан принёс прошение своих людей. Он просит назвать при дворе тех, кого сделка защищает, прежде чем Дарен начнёт новые задержания."
	var posture := str(state.facts.get("northern_posture", ""))
	var ambush_waited := state.army.status in [ArmyState.BattleStatus.NONE, ArmyState.BattleStatus.DEPLOYMENT]
	var ambush_recalled := bool(state.facts.get("northern_patrol_recalled", false)) and state.army.battle_log.is_empty()
	if posture == "ambush" and (ambush_waited or ambush_recalled):
		return "Радомир возвращает карту: у переправы всё ещё отмечена ловушка. «Здесь нет вести, что мы там узнали. Я могу выслать человека и получить ответ»."
	if str(state.facts.get("northern_crossing", "")) == "lost" or state.facts.get("second_seal_crisis") == "command_collapsed":
		var relief := str(state.facts.get("north_gate_relief", ""))
		match str(state.facts.get("north_gate_followup", "")):
			"cargo_on_hold":
					return "У навеса староста просит не отправлять обоз обратно: «Я могу снова привести возчика. Пусть покажет свою копию при том, кто вёл книгу заставы»."
			"families_sheltered":
				relief = "families"
		match str(state.facts.get("north_shelter_result", "")):
			"city_yard":
				return "В гостевом дворе староста держит пачку писем. «За переправой остались те, кто не знает, что мы дошли. Найдётся кто-нибудь, кто туда поедет?»"
			"outer_yard":
				return "Из сторожевого двора староста приходит узнать, дадут ли ещё хлеба. «Кому привести поручителей, когда они найдутся? Тому же писарю или новая смена никого не знает?»"
			"parish_homes":
				return "Староста показывает Ладе адреса из трёх приходов. «Кому теперь нести вести с севера? Если оставить их у ворот, ни один из этих людей не узнает»."
		match relief:
			"families":
				return "Семьи с северной дороги уже в городе. Староста принёс список прибывших и просит помочь им найти кров на зиму."
			"cargo":
				return "Пекари, принявшие муку, готовы отправить хлеб семьям в укрытии у северных ворот. Они просят записать, за чей счёт его испекут."
		return "Семьи с северной дороги просят пропустить их в город. У пограничных ворот с ними спорит чиновник: в его книге эти дворы всё ещё числятся у переправы."
	if state.facts.get("second_seal_crisis") == "border_held":
		return "Смотритель речного склада просит позвать обоих ночных писцов. «В книге смена есть. А кто отменил караул, мне говорили двое, и они назвали разных людей»."
	if posture == "parley":
		match str(state.facts.get("northern_negotiation", "")):
			"stand_down":
				return "Старосты принесли первую просьбу после отхода северного отряда. Они хотят открыть дорогу к зимней ярмарке и спрашивают, кто ответит за обещанную безопасность."
			"refused":
				return "У Марека остался письменный отказ. Староста последней северной заставы просит решить, эвакуировать ли семьи перед холодами."
		return "Илва просит ещё раз прочесть посланную на север грамоту. «Ответа с подписью у нас нет. Когда старосты спросят, можно ли вести обоз, что вы хотите, чтобы я сказала?»"
	if str(state.facts.get("family_security", "")) in ["country_cloister", "breached"]:
		match str(state.facts.get("family_guard_review_result", "")):
			"day_visit": return "У двери детской караульный держит закрытую тетрадь Всеволода. Мальчик оставил её у отца намеренно. Лада просит узнать у Аделы, когда забрать."
			"reviewed": return "Адела прислала просьбу показать проверяющему и следующую смену. «Того дежурного я теперь знаю по имени. Пусть он скажет, кто сменит его ночью»."
			"unverified": return "Лада вернулась без детей. «Книгу показали. Кто именно будет дежурить ночью, у двери так и не сказали». На новом письме Адела оставила место для ответа."
		return "Лада приносит письмо Аделы. «Она спрашивает, чьё имя вы назовёте детям перед первой ночью дома. Хочет услышать это при обоих караулах»."
	if int(state.facts.get("debt_to_family", 0)) > 0:
		return "Семейный управляющий и воевода дожидаются конца совета. Один принёс расписку, другой список нужд на границе. Адела просит сперва назвать, что именно тебе под силу вернуть к обещанному сроку."
	return "Марек остаётся у стола, когда остальных отпустили. Перед ним старые книги обоза и ночные грамоты. «Какое дело завтра открываем первым? Люди, которых нужно выслушать, не все дождутся в городе»."

func to_data() -> Dictionary:
	return {"generated": generated, "title": title, "summary_lines": summary_lines.duplicate(),
		"closing_scene": closing_scene, "continuation_hook": continuation_hook, "obligations": obligations.duplicate(true)}

func load_data(data: Dictionary, state: WorldState) -> void:
	generated = bool(data.get("generated", false))
	title = str(data.get("title", ""))
	closing_scene = str(data.get("closing_scene", ""))
	summary_lines.assign(data.get("summary_lines", []))
	continuation_hook = str(data.get("continuation_hook", ""))
	obligations.assign((data.get("obligations", []) as Array).duplicate(true))
	if generated and not data.has("obligations"):
		obligations = CHAPTER_OBLIGATIONS.entries(state)
