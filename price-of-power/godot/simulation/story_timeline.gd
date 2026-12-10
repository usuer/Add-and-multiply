class_name StoryTimeline
extends Resource

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const RURAL_GRAIN_SHARE := 3
const GRAIN_HEARING_PERIODS := 2
const PUMP_WORKSHOP_PERIODS := 3
const NORTHERN_NEGOTIATION_ROUTES := ["scout_report", "border_consequence"]
const NORTH_GATE_FLOUR := 4
const DECISION_FATIGUE := 4

const DEFINITIONS: Dictionary = {
	"granary_roof": {
		"cycle": 2, "title": "Вода в старом амбаре", "location": "Княжеский амбар",
		"summary": "Марта подставила ведро под течь, но несколько мешков уже промокло. «До нового дождя у меня одна смена. Либо мои люди помогут плотникам, либо вынесут мешки на купеческий склад. Купцы тогда увидят, сколько у нас зерна. А в кладовке под крышей лежит накладная на зимний обоз. Хотите выяснить, куда ушло зерно, — придётся сначала вынести бумаги».",
		"choices": {"repair": "Заплатить плотникам за срочный ремонт", "inspect": "Вынести старые накладные и проверить, куда везли зерно", "relocate": "Перевезти мешки на сухие частные склады"}
	},
	"dead_prince_order": {
		"cycle": 3, "title": "Пропавший заключённый и печать отца", "location": "Городская стража",
		"summary": "Дарен кладёт перед вами копию пропуска. По нему караул у восточного проезда выпустил заключённого Илью Луня и передал конвою. В тюрьму, куда его якобы везли, он так и не попал.\n\nМарек сравнил дату и печать. Грамоту составили на следующий день после смерти отца, но на воске его дорожная печать. Футляр пуст. Брат Ильи, дворцовый писец Савва, не вышел на службу. «До смены могу поговорить с караульными по одному, — говорит Дарен. — Если велите искать печать открыто, сейчас разошлю людей».",
		"choices": {"quiet": "Сверить приказы в канцелярии и найти Савву без огласки", "public": "Предупредить караулы и объявить розыск печати", "guard": "Отстранить караул и отдельно допросить его людей"}
	},
	"smiths_dispute": {
		"cycle": 4, "title": "Кузнецы закрыли ворота", "location": "Ремесленные ряды",
		"summary": "Ярина владеет мастерскими и ведёт их расчёты. Княжеский двор заказал инструменты для гарнизона. В казначейской книге плата уже выдана, а рабочие её не получили. Они заперли готовый заказ у себя.\n\n«Левко я вчера дала из своих. Сегодня пришли остальные. Дайте сверить обе книги при рабочих, пока воевода не прислал людей за инструментами. Если ждать нельзя, придётся заплатить из казны ещё раз или забрать заказ силой».",
		"choices": {"mediate": "Дать Ярине сверить счета казны и мастерской", "pay": "Выдать кузнецам жалованье из казны, пока разбираются со счетами", "seize": "Послать стражу за готовыми инструментами"}
	},
	"east_gate_witness": {
		"cycle": 4, "title": "Самуил видел, кто принял зерно у ворот", "location": "Восточные ворота",
		"summary": "Самуил узнаёт свою подпись. «Во вторник я отвёз мешки к Восточным воротам. Видел, кто принял телегу. Куда он повёз зерно потом, не знаю».\n\nВозчик просит записать приметы при Мареке. Его дочь Рута работает у человека, которому семья должна деньги. Если хозяин узнает, что Самуил ходил с показаниями, Рута может потерять работу.",
		"choices": {
			"seal": "Принять показания при Мареке и закрыть имя до суда",
			"public": "Попросить Самуила рассказать о грузе при старшинах",
			"refuse": "Отпустить Самуила и сохранить только бумагу"
		}
	},
	"aglaia_letter": {
		"cycle": 5, "title": "Письмо в рукаве", "location": "Дом семи фонарей",
		"summary": "У Восточных ворот задержали Милену, работницу Дома семи фонарей. В её рукаве нашли письмо. В нём номера накладных на княжеское зерно и приписка «принять второй рукой». Марек хочет по номерам выяснить, не велели ли выдать мешки кому-то ещё.\n\nАглая, хозяйка дома, видела лист у постояльца. «Пусть Милена сама скажет, как он к ней попал. Если отпустите её домой, я к утру найду, под каким именем гость снимал комнату». Дарен просит оставить Милену у караула для допроса.",
		"choices": {"question": "Выслушать Милену и Аглаю по отдельности", "deal": "Отпустить Милену и дать Аглае ночь на поиски", "guard": "Поручить Дарену допрос и передать ему письмо"}
	},
	"milena_account": {
		"cycle": 6, "title": "Милена просит больше не вызывать её в караул", "location": "Дом семи фонарей",
		"summary": "После допроса Милену отпустили домой, но велели каждый вечер отмечаться у того же караульного. Аглая передаёт её слова. «У двери опять руки затряслись. Если судья придёт ко мне без караула, я расскажу, как получила письмо».\n\nАглая просит прекратить вызовы. Можно сначала дать Милене поговорить с судьёй дома или сразу отменить явки. В обоих случаях письмо останется в деле.",
		"choices": {"private": "Попросить судью выслушать Милену дома, с её согласия", "release": "Снять обязанность отмечаться и сохранить письмо"}
	},
	"market_speech": {
		"cycle": 7, "title": "Мирон на Рыночной площади", "location": "Городской рынок",
		"summary": "Мирон, бывший городской судья, привёл старост к рыночным весам. «В амбарной книге записано, что зимой им выдали всё зерно. Пусть покажут расписки, а двор при них скажет, что удалось проверить».\n\nМожно послушать в толпе, где вас не узнают, или открыто ответить старостам. Дарен ждёт у края площади и готов разогнать собрание, если прикажете.",
		"choices": {"listen": "Выслушать старост в толпе, не раскрывая, кто вы", "answer": "Ответить старостам при всех и огласить, что проверено", "disperse": "Поручить Дарену разогнать собрание"}
	},
	"border_courier": {
		"cycle": 6, "title": "Гонец с северной дороги", "location": "Казармы",
		"summary": "Ваш воевода Радомир привёл гонца с заставы. Тот видел всадников без знамён. Они осмотрели мосты, расспросили мельника о хлебе и ушли в сторону соседней Северной марки.\n\n«Если пустим дозор сейчас, он ещё найдёт след, — говорит Радомир. — Кто командует всадниками, гонец не знает. Илва может сперва написать Отмару. Только ответ мы получим не сегодня».",
		"choices": {"scouts": "Отправить дозор проверить северную дорогу", "envoy": "Спросить северного соседа о всадниках", "dismiss": "Отпустить гонца без нового поручения"}
	},
	"scout_report": {
		"cycle": 8, "title": "Карта чужого похода", "location": "Военный зал",
		"summary": "Ваш дозор вернулся с картой. За переправой стоят обоз и лёгкая конница. «Вон дорога на Арден. Если всадники двинутся, у воды будут раньше телег», — говорит Радомир.\n\nУкрепление и засада обе выводят войско к дальней переправе. Заграждения требуют денег и видны с другого берега. Если сперва предложить разговор, Илва отправит посланника, а вы дождётесь ответа.",
		"choices": {"fortify": "Укрепить переправы и поднять гарнизоны", "parley": "Предложить тайную встречу на границе", "trap": "Оставить путь открытым и готовить засаду"}
	},
	"border_consequence": {
		"cycle": 8, "title": "Север отвечает делом", "location": "Пограничная канцелярия",
		"summary": "Всадников снова видели у дальних застав. Радомир просит заняться дорогой. Можно проверить посты самому или договориться со старостами, кто и как предупредит столицу. Илва предлагает вместо этого говорить с Северной маркой о совместном осмотре складов.",
		"choices": {"inspect": "Лично выехать к заставам с малой охраной", "local_watch": "Выдать старостам оружие и договориться о сигнальных кострах", "reopen_talks": "Предложить Марке совместный осмотр приграничных складов"}
	},
	"northern_terms": {
		"cycle": 11, "title": "Кто будет проверять северную переправу", "location": "Двор послов",
		"summary": "Илва кладёт ответ Отмара на карту переправы. Его обоз отошёл за реку. Маркграф предлагает посадить на переправе двух писцов, по одному с каждого берега. Всякий груз в Арден они будут сверять вместе.\n\n«Купцы боятся, что сосед увидит имена покупателей. Могу договориться об обмене списками через послов. Или оставим проверку своим. Только за всадников без знамён Отмар ни в одном варианте не ручается».",
		"choices": {
			"joint_ledger": "Сверять обозы на переправе при писцах обеих сторон",
			"sealed_manifests": "Обмениваться списками через послов",
			"refused_access": "Оставить проверку своим караулам"
		}
	},
	"savva_at_chapel": {
		"cycle": 9, "title": "Савва просит один разговор", "location": "Заброшенная часовня",
		"summary": "Савва, дворцовый писец, просит вас о встрече. Его брата Илью забрали из тюрьмы под видом перевода, и с тех пор его никто не видел. «Я знаю, кто платил возчику. Пошлите с Лукой ответ, и я принесу записи к старой часовне. Только не присылайте Дарена».\n\nРадомир может прикрыть встречу издали. Дарен просит взять Савву под стражу. Если пообещать письменно выслушать его без ареста, можно принять его в канцелярии.",
		"choices": {"meet": "Прийти в часовню, поручив Радомиру скрытую охрану", "arrest": "Послать Дарена взять Савву живым", "safe_passage": "Передать Савве письменную гарантию и позвать во дворец"}
	},
	"grain_restitution": {
		"cycle": 10, "title": "Нашли часть пропавшего зерна", "location": "Речной склад",
		"open_until_finale": true,
		"summary": "У речного склада осталось шесть мер из зимнего обоза. Гаврила привёл возчиков. Мельник держит расписку за помол. «Три недели мои люди мололи для двора. Ваш писарь велел мне взять плату зерном. Чем я с ними рассчитаюсь, если отдам мешки?»\n\nЛада предлагает вернуть зерно деревням. Можно забрать его в общий запас или оставить под печатью судей, пока они выясняют, что обещали мельнику. Мельник готов ждать решения до конца лета.",
		"choices": {
			"villages": "Вернуть найденное зерно пострадавшим деревням",
			"reserve": "Забрать зерно в общий запас княжеского амбара",
			"court": "Запечатать мешки у судей и проверить расписку о долге"
		}
	},
	"grain_debt_hearing": {
		"cycle": 12, "title": "Кому отдать зерно со спорного склада", "location": "Зал городских судей",
		"open_until_finale": true,
		"summary": "Судья разложил на столе расписку мельника и бирки с мешков. За помол двор должен четыре монеты. По биркам и накладной установили, что зерно зимой везли деревням.\n\nМельник говорит, что прежний писарь на словах разрешил ему взять все шесть мер. «Мне в субботу платить рабочим. Отдайте хотя бы три, и я закрою счёт». Лада просит вернуть деревням весь груз, а помол оплатить из казны. Если отдать мельнику все шесть мер, двор выполнит условия, на которые он ссылается. Гаврила останется без зерна.",
		"choices": {
			"split": "Три меры деревням, три — хозяину в счёт долга",
			"villages": "Все шесть мер деревням, мельнику заплатить монетами",
			"creditor": "Все шесть мер хозяину, просьбу деревень отложить"
		}
	},
	"rural_repair": {
		"cycle": 13, "title": "С чем Гавриле вернуться в деревни", "location": "Двор княжеского амбара",
		"open_until_finale": true,
		"summary": "Суд отдал мельнику весь найденный зимний груз. Теперь Гаврила принёс список дворов, где кончается мука. «Дайте три меры из вашего амбара. Если сейчас нельзя, запишите нас первыми на осень. Людей к дороге больше не позову, пока не будет даты».\n\nЭто новая выдача из княжеского запаса. По грамоте дворы получат до трёх мер, если зерно останется к осени. После подписи можно отложить зерно для них отдельно.",
		"choices": {
			"public_receipts": "Выдать зерно сейчас и дать старостам копию ведомости",
			"winter_credit": "Дать дворам первое место при осенней выдаче"
		}
	},
	"fever_outbreak": {
		"cycle": 10, "title": "Горячка в нижнем городе", "location": "Речной квартал",
		"summary": "В речном квартале слегли семьи и двое носильщиков. Жена одного просит койку в сухом складе, где Лада хотела устроить выдачу зерна. «На улице он ночь не выдержит», — говорит лекарь.\n\nМожно закрыть жилые улицы и возить туда еду или открыть лечебницы. Если денег нет, лекарь может обходить больных на дому при помощи старост, но отдельных коек не будет. Купцы просят пока не объявлять о болезни, чтобы не остановить работу.",
		"choices": {
			"quarantine": "Перекрыть квартал и доставлять пищу внутрь",
			"clinics": "Открыть временные лечебницы",
			"home_visits": "Объявить о горячке и наладить обход больных на дому",
			"conceal": "Не объявлять тревогу до точного диагноза"
		}
	},
	"fever_recovery": {
		"cycle": 11, "title": "Что нужно речному кварталу", "location": "Двор у речных складов",
		"open_until_finale": true,
		"summary": "У Лады десять помощников на весь речной квартал. Жена носильщика просит хлеба. «Муж уже садится, а к телегам ещё рано. Если дома будет мука, старшую не пошлю грузить вместо него».\n\nЛекарю нужны люди, чтобы осмотреть колодцы и подвезти чистую воду. Купцы просят открыть грузовой двор хотя бы под надзор одного писца. Лада сможет взяться за одно дело и доложит в следующем периоде.",
		"choices": {
			"well_watch": "Обойти колодцы с лекарем и указать, где брать воду",
			"bread_rosters": "Развезти зерно семьям, где заболевшие остались без заработка",
			"reopen_trade": "Пустить грузы через один пост с поимённой записью"
		}
	},
	"family_warning": {
		"cycle": 11, "title": "Печать в детской", "location": "Семейные покои",
		"summary": "Ваш сын Всеволод вытаскивает из-под подушки кусок воска со знаком отцовской печати. «Человек у двери сказал, что дедушка доверял ему секреты. Велел спрятать это и ждать, пока он вернётся. Мам, я что-то сделал?»\n\n«Нет. Ты хорошо сделал, что нам сказал», — отвечает Адела. Незнакомец уже прошёл внутрь замка. Адела хочет вывезти детей. Можно оставить их дома и сменить караул. Дарен предлагает оставить Всеволода в комнате под охраной, чтобы поймать того, кто вернётся за воском.",
		"choices": {"evacuate": "Тайно вывезти детей в загородную обитель", "double_guard": "Оставить семью во дворце и сменить внутреннюю охрану", "bait": "Оставить Всеволода в детской и устроить ловушку"}
	},
	"tikhon_pump": {
		"cycle": 12, "title": "Тихон просит испытать насос", "location": "Школьный двор",
		"summary": "Тихон привёз насос, чтобы поднять во дворы воду из реки выше города. Пока горячка, люди опасаются брать воду у причала. «До верхнего бака достал. Видите, шов мокрый? Ведро держит, дальше посмотрим. Лекарь проверит воду до раздачи».\n\nМожно дать людей на пробу у красильни сейчас, оплатить месяц работы над насосом или оставить помощников лекарям.",
		"choices": {"field_test": "Испытать насос в больном квартале", "workshop": "Дать Тихону мастерскую и месяц на доработку", "dismiss": "Отказать: во время горячки нужны лекари, а не опытная машина"}
	},
	"pump_charter": {
		"cycle": 14, "title": "Кому Тихон отдаст чертёж", "location": "Литейная",
		"open_until_finale": true,
		"summary": "Тихон кладёт на верстак стёртый клапан. «Двое мастеров просят чертёж. Дам им размеры, и они сами выточат такой. Меня за каждым клапаном звать не придётся».\n\nСтаршина предлагает, чтобы насосы собирал только его цех. За это он назначит мастера на ремонт и будет платить казне. Если чертёж получат разные мастерские, дворы смогут заказать насос у любой из них.",
		"choices": {
			"open_plans": "Разрешить местным мастерам копировать чертёж и чинить насосы",
			"guild_license": "Поручить сборку и ремонт цеху за плату в казну"
		}
	},
	"fathers_ledger": {
		"cycle": 13, "title": "Книга отцовских платежей", "location": "Личный архив князя",
		"summary": "В личных бумагах отца Марек нашёл книгу тайных расходов. Когда солдат отпустили со стены на посевную, северные офицеры получили зерно. Рядом записан перевозчик «В. Речной». «Зерно выдали, это ясно. Может, отец пообещал плату за то, чтобы у застав было тихо. За что именно заплатили, он не записал».\n\nМарек спрашивает, передать ли книгу судьям или пока сверить имена в узком кругу. Можно и самому возобновить плату перевозчику, чтобы на реке опять держали лодки для двора.",
		"choices": {"publish": "Открыть книгу совету и городским судьям", "inner_circle": "Сверить записи с близкими советниками без огласки", "continue_scheme": "Оставить книгу в тайне и возобновить плату перевозчику"}
	},
	"aglaia_invitation": {
		"cycle": 14, "title": "Закрытый вечер у Аглаи", "location": "Дом семи фонарей",
		"summary": "Аглая прислала приглашение в свой Дом семи фонарей. «Управляющий Вардана вечером садится играть с северными купцами. Один расспрашивал о дороге, по которой пойдёт обоз к Ардену. За столом они говорят свободнее. Хотите услышать сами, приходите без свиты».\n\nМожно послать человека Марека. Если пойдёте сами и вас узнают, в замке станут спрашивать, зачем вы скрыли визит.",
		"choices": {"attend": "Прийти тайно и самому слушать гостей", "agent": "Послать подготовленного человека вместо себя", "decline": "Отказаться от визита и уделить время семье"}
	},
	"vardan_offer": {
		"cycle": 15, "title": "Предложение Вардана", "location": "Старый речной причал",
		"summary": "Вардан ведёт речную торговлю и нанимает лодочников. «Печать вашего отца у меня. Отдам её Мареку. Хотите досматривать мои лодки с зерном и оружием — ставьте людей. Мне взамен нужно кресло в совете. И обещание, что моих лодочников не посадят за прежние рейсы».\n\nДосмотр новых грузов можно начать после сделки. Спор о возмещении старых потерь останется открытым. Если хотите задержать Вардана при передаче печати, Дарену понадобятся бумаги для судьи или человек, готовый дать показания.",
		"choices": {"accept": "Принять условия Вардана и дать ему место в совете", "counterfeit": "Согласиться для вида и поручить Дарену подготовить задержание", "refuse": "Отказаться от сделки и объявить Вардана врагом княжества"}
	},
	"divided_command": {
		"cycle": 16, "title": "Два командира — один приказ", "location": "Военный двор",
		"summary": "Один караул получил два приказа. Воевода Радомир велел идти к северным воротам. Начальник городской стражи Дарен — ждать у склада. Старший смены пришёл к вам с обеими бумагами.\n\n«При тревоге ждать ответа некогда», — говорит Радомир. Он готов отвечать за все посты. Дарен хочет оставить город за своими людьми: они знают улицы и возчиков. Можно разделить службы и решать споры во дворце. Можно потребовать две подписи на общем приказе.",
		"choices": {"radomir": "Подчинить Радомиру и войско, и городскую стражу", "daren": "Оставить городскую стражу Дарену, а войско — Радомиру", "joint": "Создать совместный штаб: общий приказ подписывают оба"}
	},
	"night_of_second_seal": {
		"cycle": 17, "title": "Ночь второй печати", "location": "Столица и северные ворота",
		"summary": "У складов ждут возы. На севере гарнизон ждёт приказа. Марек держит две грамоты с княжеской печатью, но с разными распоряжениями. Где вы возьмёте командование на себя?",
		"choices": {"capital": "Самому удержать склады в столице, поручить север Радомиру", "border": "Самому командовать у северных ворот, поручить город Дарену", "expose": "Огласить расходную книгу и предупредить о поддельных приказах"}
	},
	"north_gate_relief": {
		"cycle": 18, "title": "Семьи и обоз у северных ворот", "location": "Северные ворота Ардена",
		"open_until_finale": true,
		"summary": "У северных ворот две очереди: семьи без пропусков и телеги с мукой. Староста готов назвать, из каких дворов пришли люди. Смотритель амбаров волнуется, что возчики уедут, если муку сейчас не принять.\n\nДо смены караул успеет проверить одну очередь. Решите, кто пройдёт первым и кому ждать под навесом.",
		"choices": {
			"families": "Сначала впустить семьи, отдельно досмотреть повозки",
			"cargo": "Принять муку, для семей открыть внешний навес"
		}
	},
	"north_shelter": {
		"cycle": 18, "title": "Где поселить семьи с северной дороги", "location": "Двор у храма",
		"open_until_finale": true,
		"summary": "Лада принесла список семей с северной дороги, за которыми ещё никто не пришёл. «У храма есть гостевой двор. Для тех, кто пока без пропуска, найдём место за воротами. Хлеб нужен и там и там».\n\nУ старост есть другой выход: свободные дома в трёх приходах. Они готовы развезти семьи и записать адреса.",
		"choices": {
			"public_house": "Дать семьям кров у ворот и хлеб из княжеского запаса",
			"parish_hosts": "Разместить семьи в домах, которые нашли старосты"
		}
	},
	"new_rule": {
		"cycle": 18, "title": "Первое утро после второй печати", "location": "Большой зал совета",
		"summary": "Судья положил ночные грамоты перед советом. На вид обе княжеские. Одна велит снять охрану со склада, другая — держать пост. «Когда такое снова принесут, к кому пойдёт караульный?»\n\nМирон хочет открыть книгу приказов при суде, включая распоряжения самого князя. Дарен просит начать задержания без огласки, пока подозреваемые в городе. Судья предлагает дать исполнителям срок: пусть вернут похищенное и назовут тех, кто их нанял.\n\nСейчас решите, по каким правилам будут действовать суд и стража. Собранные улики разберут на отдельном слушании.",
		"choices": {"law": "Учредить открытый суд и реестр всех княжеских приказов", "mercy": "Помиловать исполнителей за возврат похищенного и показания", "purge": "Разрешить Дарену вести закрытую проверку и задерживать подозреваемых"}
	}
}

@export var resolved: Dictionary = {}
@export var reports: Array[Dictionary] = []

func available_events(cycle: int) -> Array[String]:
	var result: Array[String] = []
	for event_id: String in DEFINITIONS:
		if opening_cycle(event_id) <= cycle and not resolved.has(event_id) and _is_unlocked(event_id):
			result.append(event_id)
	result.sort_custom(func(a: String, b: String) -> bool: return opening_cycle(a) < opening_cycle(b))
	return result

func opening_cycle(event_id: String) -> int:
	var first_cycle := int(DEFINITIONS[event_id]["cycle"])
	if event_id == "milena_account":
		var letter: Dictionary = resolved.get("aglaia_letter", {})
		return maxi(first_cycle, int(letter.get("cycle", 0)) + 1)
	if event_id == "northern_terms":
		return maxi(first_cycle, _northern_offer_cycle() + 1)
	if event_id == "north_gate_relief":
		var night: Dictionary = resolved.get("night_of_second_seal", {})
		var final_cycle := CampaignCalendar.MONTH_NAMES.size() * CampaignCalendar.Period.size()
		return mini(final_cycle, maxi(first_cycle, int(night.get("cycle", 0)) + 1))
	if event_id in ["scout_report", "border_consequence"]:
		var border: Dictionary = resolved.get("border_courier", {})
		return maxi(first_cycle, int(border.get("cycle", first_cycle)) + 2)
	if event_id == "grain_restitution":
		var witness: Dictionary = resolved.get("east_gate_witness", {})
		var meeting: Dictionary = resolved.get("savva_at_chapel", {})
		return maxi(first_cycle, maxi(int(witness.get("cycle", 0)), int(meeting.get("cycle", 0))) + 1)
	if event_id == "grain_debt_hearing":
		var referral: Dictionary = resolved.get("grain_restitution", {})
		return maxi(first_cycle, int(referral.get("cycle", 0)) + GRAIN_HEARING_PERIODS)
	if event_id == "rural_repair":
		var hearing: Dictionary = resolved.get("grain_debt_hearing", {})
		return maxi(first_cycle, int(hearing.get("cycle", 0)) + 1)
	if event_id == "fever_recovery":
		var outbreak: Dictionary = resolved.get("fever_outbreak", {})
		return maxi(first_cycle, int(outbreak.get("cycle", 0)) + 1)
	if event_id == "pump_charter":
		var pump: Dictionary = resolved.get("tikhon_pump", {})
		var wait := PUMP_WORKSHOP_PERIODS if pump.get("choice") == "workshop" else 1
		return maxi(first_cycle, int(pump.get("cycle", 0)) + wait)
	return first_cycle

func deadline_cycle(event_id: String) -> int:
	var last_cycle := CampaignCalendar.MONTH_NAMES.size() * CampaignCalendar.Period.size()
	if event_id == "northern_terms":
		return int(DEFINITIONS["night_of_second_seal"]["cycle"]) - 1
	if DEFINITIONS[event_id].get("open_until_finale", false):
		return last_cycle
	return mini(opening_cycle(event_id) + 1, last_cycle)

func _is_unlocked(event_id: String) -> bool:
	var border: Dictionary = resolved.get("border_courier", {})
	if event_id == "milena_account":
		var letter: Dictionary = resolved.get("aglaia_letter", {})
		return letter.get("choice") == "guard" and bool(letter.get("followup_applied", false))
	if event_id == "northern_terms":
		return _northern_offer_cycle() > 0 and opening_cycle(event_id) <= deadline_cycle(event_id)
	if event_id == "north_gate_relief":
		var night: Dictionary = resolved.get("night_of_second_seal", {})
		return night.get("choice") in ["capital", "border", "expose"] and opening_cycle(event_id) <= deadline_cycle(event_id)
	if event_id == "north_shelter":
		return (resolved.get("north_gate_relief", {}) as Dictionary).get("choice") in ["families", "cargo"]
	if event_id == "scout_report":
		return str(border.get("choice", "")) == "scouts"
	if event_id == "border_consequence":
		return str(border.get("choice", "")) in ["envoy", "dismiss"]
	if event_id == "new_rule":
		return resolved.has("night_of_second_seal")
	if event_id == "divided_command":
		return not resolved.has("night_of_second_seal")
	if event_id == "east_gate_witness":
		return (resolved.get("granary_roof", {}) as Dictionary).get("choice") == "inspect"
	if event_id == "grain_restitution":
		var witness: Dictionary = resolved.get("east_gate_witness", {})
		var meeting: Dictionary = resolved.get("savva_at_chapel", {})
		return witness.get("choice") in ["seal", "public"] and meeting.get("choice") in ["meet", "safe_passage"]
	if event_id == "grain_debt_hearing":
		var referral: Dictionary = resolved.get("grain_restitution", {})
		return referral.get("choice") == "court" and opening_cycle(event_id) <= deadline_cycle(event_id)
	if event_id == "rural_repair":
		var hearing: Dictionary = resolved.get("grain_debt_hearing", {})
		return hearing.get("choice") == "creditor" and opening_cycle(event_id) <= deadline_cycle(event_id)
	if event_id == "fever_recovery":
		return resolved.has("fever_outbreak") and opening_cycle(event_id) <= deadline_cycle(event_id)
	if event_id == "pump_charter":
		var pump: Dictionary = resolved.get("tikhon_pump", {})
		return pump.get("choice") in ["field_test", "workshop"] and opening_cycle(event_id) <= deadline_cycle(event_id)
	return true

func update(state: WorldState) -> void:
	_apply_delayed_results(state)
	_resolve_neglected_events(state)

func _apply_delayed_results(state: WorldState) -> void:
	_update_opening_dispatch(state)
	_resolve_vardan_exchange(state)
	_resolve_vardan_compensation(state)
	_resolve_northern_reply(state)
	_resolve_pump_workshop(state)
	_resolve_grain_restitution(state)
	_resolve_fever_recovery(state)
	var roof: Dictionary = resolved.get("granary_roof", {})
	if roof.get("choice") == "inspect" and not roof.get("followup_applied", false) and state.calendar.cycle >= int(roof["cycle"]) + 2:
		roof["followup_applied"] = true
		if int(state.development.levels.get("granary", 0)) > 1:
			_add_report(state.calendar.cycle, "Накладные и зерно уцелели", "После спасения бумаг рабочие успели перенести мешки в новое крыло. Когда снова пошёл дождь, под течью были пустые полки. Накладная зимнего обоза у Марека.")
		else:
			state.resources["grain"] = maxi(0, int(state.resources["grain"]) - 6)
			state.facts["granary_roof"] = "water_damage"
			_add_report(state.calendar.cycle, "Крыша амбара снова протекла", "Накладную зимнего обоза уже забрал Марек. Крыша осталась без починки. После нового дождя пришлось списать то зерно, что намокло в амбаре.")
	if resolved.has("border_courier"):
		var record: Dictionary = resolved["border_courier"]
		if str(record.get("choice", "")) == "scouts" and not bool(record.get("followup_applied", false)) and state.calendar.cycle >= int(record.get("cycle", 0)) + 2:
			state.facts["northern_scouts_returned"] = true
			record["followup_applied"] = true
			resolved["border_courier"] = record
			state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "scouts_returned"})
			_add_report(state.calendar.cycle, "Дозор вернулся", "На карте дозора видны лагеря за дальней переправой. Радомир ждёт вас в военном зале, чтобы обсудить, как удержать дорогу к Ардену.")
	if resolved.has("smiths_dispute"):
		var smiths: Dictionary = resolved["smiths_dispute"]
		if str(smiths.get("choice", "")) == "mediate" and not bool(smiths.get("followup_applied", false)) and state.calendar.cycle >= int(smiths.get("cycle", 0)) + 1:
			smiths["followup_applied"] = true
			resolved["smiths_dispute"] = smiths
			state.facts["missing_armory_payment"] = true
			var link_text := "Ярина подняла платёжную книгу. Деньги отправили возчикам, которых нет в списке дворов. Имя получателя дописали уже после сдачи ведомости."
			if state.facts.get("second_seal_investigation") in ["quiet", "public", "guard_detained"]:
				state.facts["armory_order_mark_similarity"] = true
				link_text += " Марек положил рядом копию приказа о переводе Ильи. Росчерк в конце строки похож. «Возможно, написано одной рукой. Зовите писца, который принимал счёт. Я по одному росчерку имя не назову»."
			_add_report(state.calendar.cycle, "Ярина закончила сверку счетов", link_text)
	if resolved.has("aglaia_letter"):
		var letter: Dictionary = resolved["aglaia_letter"]
		if not bool(letter.get("followup_applied", false)) and state.calendar.cycle >= int(letter.get("cycle", 0)) + 1:
			var choice := str(letter.get("choice", ""))
			if choice == "deal":
				state.facts["aglaia_grey_guest"] = true
				var guest_alias := "Мартен Каль"
				state.facts["aglaia_guest_alias"] = guest_alias
				_add_report(state.calendar.cycle, "Имя от Аглаи", "На рассвете Аглая прислала записку. «Лида брала у него за комнату. Ей он назвался %s, торговцем шерстью. У Лиды же спрашивал, кто пишет грамоты во дворце. Он платил северными монетами, я сама видела. Имя в книге могло быть чужим»." % guest_alias)
			elif choice == "question":
				state.facts["aglaia_grey_guest"] = true
				_add_report(state.calendar.cycle, "Показания сошлись не полностью", "Обе описали гостя в сером плаще. Милена видела его у лестницы. Аглая смотрела из зала и видела лист рядом с платой за комнату. Установить, был ли это тот же лист, писец не смог. Имени гостя в показаниях нет.")
			elif choice == "guard":
				state.facts["aglaia_witness_silent"] = true
				_add_report(state.calendar.cycle, "Милена вернулась к Аглае", "Дарен принёс запись допроса. По словам караульного, Милена сама взяла письмо у гостя, имени она не назвала. Под записью стоит подпись караульного. Аглая отвела Милену домой. До решения судьи ей велели каждый вечер отмечаться у ворот.")
			letter["followup_applied"] = true
			resolved["aglaia_letter"] = letter

func _update_opening_dispatch(state: WorldState) -> void:
	var dispatch := str(state.facts.get("opening_grain_dispatch", ""))
	if dispatch not in ["in_transit", "contracted"]:
		return
	var lag := 2 if dispatch == "contracted" else 1
	if state.calendar.cycle < state.opening_decision.resolved_cycle + lag:
		return
	state.facts["opening_grain_dispatch"] = "delivered"
	if dispatch == "contracted":
		_add_report(state.calendar.cycle, "Сарнский обоз прибыл", "Старосты расписались за зерно, которое привезли купцы из Сарна. На эту выдачу мешки из княжеского амбара не брали.")
	elif state.opening_decision.grain_response == "partial":
		_add_report(state.calendar.cycle, "Ближние деревни получили зерно", "Старосты у южной дороги приняли восемь мер из вашего обоза. Гаврила ждёт отдельную поставку для дальних деревень.")
	else:
		_add_report(state.calendar.cycle, "Большой обоз дошёл до Долинной области", "Старосты ближних и дальних деревень расписались за зерно, которое вы отправили под охраной. За зимний обоз в книге стоит отметка о выдаче. Расписку старост Марек пока не нашёл.")

func _resolve_vardan_exchange(state: WorldState) -> void:
	var offer: Dictionary = resolved.get("vardan_offer", {})
	if offer.is_empty() or state.calendar.cycle <= int(offer.get("cycle", 0)):
		return
	if offer.get("choice") == "accept":
		if not offer.get("followup_applied", false):
			offer["followup_applied"] = true
			if not resolved.has("night_of_second_seal"):
				_add_report(state.calendar.cycle, "Первый досмотр после сделки", "Дарен сверил груз двух лодок Вардана с накладными. Груз сошёлся, обе лодки отпустили. У судей тем временем ждут трое хозяев, потерявших товар на прежних рейсах. Вардан готов поговорить с вами о возмещении во дворе послов.")
		if _savva_can_testify(state) and not state.facts.has("ilya_reply"):
			state.facts["ilya_reply"] = "letter"
			_add_report(state.calendar.cycle, "Письмо для Саввы", "Лада передала Савве письмо, которое прислал Вардан. Савва провёл пальцем по первой букве. «Илья так её пишет с детства». В письме две строки: «Я за рекой. Не посылай за мной. Узнаю, что могу вернуться, приду сам». Адреса нет. Савва сложил лист, потом развернул и прочёл ещё раз.")
		return
	if offer.get("choice") != "counterfeit" or offer.get("followup_applied", false):
		return
	offer["followup_applied"] = true
	var warned: bool = state.facts.get("aglaia_evening") == "attended" or bool(state.facts.get("second_seal_order_proof", false))
	var has_space := state.justice.prisoners < state.justice.prison_capacity
	if warned and has_space:
		state.facts["vardan_stance"] = "in_custody"
		state.facts["second_seal_custody"] = "judges"
		state.facts.erase("second_seal_holder")
		state.justice.prisoners += 1
		var result := "Дарен принёс судьям печать в том футляре, с которым Вардан пришёл на встречу. Его раскрыли при двух свидетелях. «Сам он под стражей. С утра на пристани у его людей никто не вышел на работу»."
		if _savva_can_testify(state):
			state.facts["ilya_reply"] = "unconfirmed"
			result += "\n\nУ Вардана нашли расписку лодочника: за переправу Ильи заплатили. С того берега ещё не ответили, садился ли он в лодку. Савва попросил у Марека копию. «Я столько ждал хоть бумаги с его именем. А теперь даже радоваться не получается»."
		_add_report(state.calendar.cycle, "Вардан в руках городских судей", result)
	else:
		state.facts["vardan_stance"] = "escaped_exchange"
		state.facts["second_seal_custody"] = "unknown"
		state.facts.erase("second_seal_holder")
		var result := "Дарен возвращается с пустым футляром. «Это всё, что принёс его возчик. Сказал, хозяин передумал. Мы даже не знаем, выносили ли печать сегодня из его дома»."
		if warned and not has_space:
			result = "Дарен ждал у суда: в тюрьме не нашлось места, куда можно было бы отвести Вардана после задержания. Пока искали другое помещение, от Вардана пришёл возчик. «Хозяин больше не ждёт». Печать он не принёс."
		_add_report(state.calendar.cycle, "Обмен сорвался", result)

func _resolve_vardan_compensation(state: WorldState) -> void:
	if state.facts.has("vardan_compensation_result"):
		return
	match state.facts.get("vardan_compensation", ""):
		"settlement":
			state.facts["vardan_compensation_result"] = "two_paid"
			_add_report(state.calendar.cycle, "Два хозяина приняли возмещение", "Двое хозяев получили по три меры зерна из амбара Вардана и закрыли свои требования за старый груз. Третий отказался. «У меня пропала бочка масла. Пусть судья посчитает, сколько она стоила». Судебный писец принял его заявление и выдал расписку.")
		"individual_claims":
			state.facts["vardan_compensation_result"] = "claims_registered"
			_add_report(state.calendar.cycle, "Судьи приняли три заявления о старых грузах", "Хозяевам выдали расписки и попросили привести тех, кто видел погрузку. Пока никому не назначили выплаты. Вардан прислал мальчишку узнать, сможет ли его писец посмотреть заявления перед слушанием.")

func _resolve_northern_reply(state: WorldState) -> void:
	for event_id: String in NORTHERN_NEGOTIATION_ROUTES:
		var record: Dictionary = resolved.get(event_id, {})
		if record.get("choice") not in ["parley", "reopen_talks"] or record.get("followup_applied", false):
			continue
		if state.calendar.cycle < int(record["cycle"]) + 2:
			continue
		record["followup_applied"] = true
		var standing := int(state.diplomacy.relations.get("north_march", 0))
		var case_notes: bool = state.facts.get("envoy_meetings") == "written_first"
		if standing >= 0 or (case_notes and standing > -20):
			record["inspection_offered"] = true
			state.facts["northern_negotiation"] = "stand_down"
			state.diplomacy.relations["north_march"] = mini(100, standing + 4)
			_add_report(state.calendar.cycle, "Северная марка согласилась отвести обоз", "Илва привезла ответ Отмара. Его роты с обозом останутся за переправой до осмотра складов. Последнюю строку она прочла вслух: «Кто нанял людей без моих знамён, с того и спрашивайте».")
		else:
			state.facts["northern_negotiation"] = "refused"
			_add_report(state.calendar.cycle, "Посланник вернулся без соглашения", "Отмар требует сперва признать спорные земли за Маркой. Илва привезла неподписанную грамоту домой. На обратном пути она видела обозы на прежних стоянках.")

func _northern_offer_cycle() -> int:
	for event_id: String in NORTHERN_NEGOTIATION_ROUTES:
		var record: Dictionary = resolved.get(event_id, {})
		if record.get("inspection_offered", false):
			return int(record["cycle"]) + 2
	return 0

func restore_northern_offer(state: WorldState) -> void:
	if state.facts.get("northern_negotiation") != "stand_down" or state.calendar.cycle > deadline_cycle("northern_terms"):
		return
	for event_id: String in NORTHERN_NEGOTIATION_ROUTES:
		var record: Dictionary = resolved.get(event_id, {})
		if record.get("followup_applied", false) and record.get("choice") in ["parley", "reopen_talks"]:
			record["inspection_offered"] = true

func _resolve_pump_workshop(state: WorldState) -> void:
	var record: Dictionary = resolved.get("tikhon_pump", {})
	if record.get("choice") != "workshop" or record.get("followup_applied", false):
		return
	if state.calendar.cycle < int(record["cycle"]) + PUMP_WORKSHOP_PERIODS:
		return
	record["followup_applied"] = true
	state.facts["tikhon_pump"] = "workshop_ready"
	var prepared := bool(state.facts.get("tikhon_trial_prepared", false))
	state.public_health = mini(100, state.public_health + (5 if prepared else 3))
	_add_report(state.calendar.cycle, "Тихон закончил работу в литейной", "У красильни набирают воду. Лекарь сравнил пробы, а Тихон поставил ведро перед подмастерьем. «Теперь меняй клапан сам. Я в прошлый раз всё сделал за тебя, вот ты и забыл». За водой больше не ходят на нижний берег." if prepared else "У красильни насос заработал. Воды пока хватает на один двор. Тихон оставил чертёж клапана у ведёр. «Если встанет, пришлите мне вот эту деталь. В прошлый раз за мной пришли и сказали только, что оно не того».")

func _resolve_fever_recovery(state: WorldState) -> void:
	var record: Dictionary = resolved.get("fever_recovery", {})
	if record.is_empty() or state.facts.has("fever_recovery") or state.calendar.cycle <= int(record["cycle"]):
		return
	var choice := str(record.get("choice", ""))
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	var text := ""
	match choice:
		"well_watch":
			state.public_health = mini(100, state.public_health + 3)
			rural.react(state.calendar.cycle, 2, "Дворам показали, где брать воду, пока лекари проверяют колодцы.")
			text = "Лекарь провёл мелом черту на срубах колодцев, за которыми теперь наблюдает. Жители спросили, можно ли брать там хотя бы воду для стирки. Лада послала бочки с верхней улицы. Тихон попросил показать ему, где длиннее всего ждут воду."
		"bread_rosters":
			state.public_order = mini(100, state.public_order + 4)
			state.public_health = mini(100, state.public_health + 1)
			rural.react(state.calendar.cycle, 3, "Зерно развезли семьям, где заболевшие остались без заработка.")
			text = "Лада развезла четыре меры. У дома носильщика старшая дочь уже стянула поясом мешок: собиралась идти на погрузку. Лада отдала им хлеб и показала, к каким дверям идти, если кончится ещё до её возвращения."
			match str(state.facts.get("fever_family_messages", "")):
				"temple_relay": text += " Лука спросил у тех, кто приносил записки, где ещё нужна помощь. Так в список попали семьи, которых не было в приходской книге."
				"palace_courier": text += " Посыльные Марека сверили адреса перед отправкой и успели найти два двора, которые недавно переехали."
		"reopen_trade":
			var supervised: bool = "sanitation" in state.technology.unlocked or (state.facts.get("fever_policy") == "clinics" and state.council.medicine_skill() >= 3)
			state.state_treasury += 5
			state.public_health = maxi(0, state.public_health - (1 if supervised else 4))
			guilds.react(state.calendar.cycle, 3, "Купцы выпустили задержанные грузы и внесли пошлину.")
			text = "При первом обозе писарь записал возчиков, груз и время въезда. Купцы внесли пять монет пошлины. " + ("Лекари заметили жар у носильщика и сменили его до отправки следующего обоза. Горячка всё ещё держится." if supervised else "К вечеру двое носильщиков слегли. Лекарь узнал об этом только на следующий день, когда телеги уже разошлись по городу.")
		_:
			return
	state.facts["fever_recovery"] = choice
	_add_report(state.calendar.cycle, "Донесение из речного квартала", text)

func _resolve_grain_restitution(state: WorldState) -> void:
	var record: Dictionary = resolved.get("grain_restitution", {})
	if record.is_empty() or state.facts.has("grain_restitution_result") or state.calendar.cycle <= int(record["cycle"]):
		return
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	var text := ""
	match str(record.get("choice", "")):
		"villages":
			state.facts["grain_restitution_result"] = "delivered"
			rural.react(state.calendar.cycle, 4, "Лада доставила найденное зерно в деревни по списку прежней недостачи.")
			guilds.react(state.calendar.cycle, -2, "Хозяин склада потерял казённое зерно, которое считал платой за помол.")
			text = "Гаврила вернулся с расписками. Деревни получили все шесть мер и записали, сколько досталось каждому двору. У двери уже ждал мельник. «Мешки у них. Теперь скажите, когда я заплачу рабочим»."
		"reserve":
			state.facts["grain_restitution_result"] = "in_reserve"
			state.resources["grain"] = int(state.resources["grain"]) + 6
			rural.react(state.calendar.cycle, -3, "Старосты увидели, что зерно со склада отправили в столичный резерв.")
			text = "Писец взвесил все шесть мер и внёс их в общий запас. Гаврила дошёл за телегой до амбара. «Мешки я вижу. Когда вести за ними людей?» У Лады нет срока. Расписка мельника осталась у Марека."
		"court":
			state.facts["grain_restitution_result"] = "registered"
			rural.react(state.calendar.cycle, -1, "Найденное зерно останется под печатью, пока судьи проверяют требование об оплате.")
			guilds.react(state.calendar.cycle, 2, "Судьи записали претензии сторон, прежде чем распоряжаться запасом.")
			text = "Судебный писец опечатал шесть мер и выдал Ладе копию описи. Гаврила сверил бирки, мельник принёс расписку. Судья запер дверь. «Пока не выясним, чем вам обещали заплатить, мешки останутся здесь»."
		_:
			return
	_add_report(state.calendar.cycle, "Что стало с зерном с речного склада", text)

func _resolve_neglected_events(state: WorldState) -> void:
	for event_id: String in DEFINITIONS:
		if resolved.has(event_id) or not _is_unlocked(event_id):
			continue
		if state.calendar.cycle <= deadline_cycle(event_id):
			continue
		var result := _neglect_consequence(state, event_id)
		resolved[event_id] = {"choice": "neglected", "cycle": state.calendar.cycle, "outcome": result}
		state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "story_event_neglected", "event": event_id})
		_add_report(state.calendar.cycle, "%s · без распоряжения" % DEFINITIONS[event_id]["title"], result)

func _add_report(cycle: int, title: String, text: String) -> void:
	reports.append({"cycle": cycle, "title": title, "text": text, "read": false})

func settle_north_gate(state: WorldState) -> void:
	if not state.calendar.is_demo_complete() or state.facts.has("north_gate_followup"):
		return
	var reinforced: bool = state.facts.get("north_gate_shift") == "reinforced"
	var rural := state.factions["rural"] as FactionState
	var text := ""
	match str(state.facts.get("north_gate_relief", "")):
		"families":
			if reinforced or _north_gate_has_cargo_records(state):
				state.facts["north_gate_followup"] = "cargo_cleared"
				state.resources["grain"] = int(state.resources["grain"]) + NORTH_GATE_FLOUR
				if reinforced:
					text = "У второго стола выслушали возчиков и сверили накладные."
				elif state.facts.get("vardan_river_manifest") == "listed":
					text = "Писарь сверил имена возчиков со списком Вардана и подтвердил, чей это обоз."
				else:
					text = "Писарь нашёл подтверждение в совместном журнале переправы."
				text += " К осенней выдаче в амбар приняли четыре меры муки. Семьи, которых впустили первыми, уже ночуют во дворе у храма."
			else:
				state.facts["north_gate_followup"] = "cargo_on_hold"
				text = "Писарь нашёл в книге заставы другие имена. Возчики говорят, что поменялись телегами в дороге. До проверки муку не приняли. Из храма Лада прислала записку: «Кого пропустили, всех уложили. На ночь осталось одно сухое одеяло»."
		"cargo":
			if reinforced or _north_gate_has_family_witnesses(state):
				state.facts["north_gate_followup"] = "families_sheltered"
				rural.react(state.calendar.cycle, 2, "Городской караул нашёл свидетелей и впустил семьи с северной дороги.")
				text = "Вторая смена записала показания старост и впустила людей. Лада отвела их к храму. Муку уже приняли, а тех, кто пришёл без грамот, записали в отдельную книгу."
			else:
				state.facts["north_gate_followup"] = "families_waiting"
				rural.react(state.calendar.cycle, -2, "Семьи с северной дороги всё ещё ждут допуска в Арден.")
				text = "Муку разгрузили давно. Несколько семей всё ещё под навесом. В книге стоят их имена, но строка для поручителей осталась пустой. Лада пошла искать людей, которые узнают приехавших в лицо."
		_:
			return
	_add_report(state.calendar.cycle, "Вторая смена у северных ворот", text)
	_settle_north_shelter(state)

func _settle_north_shelter(state: WorldState) -> void:
	var decision: Dictionary = resolved.get("north_shelter", {})
	var rural := state.factions["rural"] as FactionState
	var text := ""
	match str(decision.get("choice", "")):
		"public_house":
			if state.facts.get("north_gate_followup") == "families_waiting":
				state.facts["north_shelter_result"] = "outer_yard"
				text = "Лада отвела семьи из-под навеса в сторожевой двор за воротами. Туда доставили хлеб. Писарь ещё ждёт поручителей перед допуском в город."
			else:
				state.facts["north_shelter_result"] = "city_yard"
				text = "Семьи разместили в гостевом дворе у храма. Лада принесла хлеб и попросила записать, кому завтра нужен лекарь."
			rural.react(state.calendar.cycle, 3, "Семьям с северной дороги дали сухой кров и хлеб на первые дни.")
		"parish_hosts":
			state.facts["north_shelter_result"] = "parish_homes"
			text = "К утру старосты развезли семьи по свободным домам в трёх приходах. Лада оставила у писаря адреса, чтобы разлучённые родственники могли найти друг друга."
			rural.react(state.calendar.cycle, 1, "Старосты разместили семьи в приходах за городом.")
		_:
			return
	_add_report(state.calendar.cycle, "Ночлег для семей с северной дороги", text)

func _north_gate_has_cargo_records(state: WorldState) -> bool:
	return state.facts.get("vardan_river_manifest") == "listed" or (state.facts.get("northern_terms") == "joint_ledger" and state.facts.get("northern_crossing") != "lost")

func _north_gate_has_family_witnesses(state: WorldState) -> bool:
	return state.facts.get("northern_posture") in ["local_watch", "personally_inspected"] or state.facts.get("daren_watch_repair") == "paired_posts"

func has_autumn_grain_commitment(state: WorldState) -> bool:
	return state.facts.get("rural_repair") == "winter_credit" and not state.facts.has("autumn_grain_delivery")

func autumn_reserved_grain(state: WorldState) -> int:
	if not has_autumn_grain_commitment(state):
		return 0
	return clampi(int(state.facts.get("autumn_grain_reserved", 0)), 0, RURAL_GRAIN_SHARE)

func autumn_reserve_available(state: WorldState) -> int:
	if state.calendar.is_demo_complete() or not state.can_govern() or not has_autumn_grain_commitment(state):
		return 0
	return clampi(int(state.resources.get("grain", 0)), 0, RURAL_GRAIN_SHARE - autumn_reserved_grain(state))

func reserve_autumn_grain(state: WorldState, amount: int) -> bool:
	if amount <= 0 or amount > autumn_reserve_available(state):
		return false
	state.resources["grain"] = int(state.resources.get("grain", 0)) - amount
	state.facts["autumn_grain_reserved"] = autumn_reserved_grain(state) + amount
	return true

func settle_autumn_delivery(state: WorldState) -> void:
	if not state.calendar.is_demo_complete() or not has_autumn_grain_commitment(state):
		return
	var grain := int(state.resources.get("grain", 0))
	var reserved := autumn_reserved_grain(state)
	var from_stock := clampi(grain, 0, RURAL_GRAIN_SHARE - reserved)
	var delivered := reserved + from_stock
	state.resources["grain"] = grain - from_stock
	state.facts["autumn_grain_delivery"] = delivered
	var note := "Гаврила положил грамоту у весов. Лада внесла в книгу то, что смогли выдать. Для его дворов отмерили %d из трёх мер." % delivered
	var reaction := 2
	if delivered == 0:
		note = "Гаврила приехал с грамотой. Лада распахнула дверь амбара, чтобы он сам увидел пустой ларь. Она вписала недостачу в обе копии. «Заберите вашу, Гаврила. Я не подпишу, что вы что-то получили»."
		reaction = -3
	else:
		match str(state.facts.get("miron_grain_oversight", "")):
			"open_weighing": note += " Гаврила сам поставил гирю на весы при получателях."
			"ward_receipts": note += " Гавриле дали подписать только то количество, которое он получил."
			_: note += " Лада отдала Гавриле его копию с тем же числом."
		if delivered < RURAL_GRAIN_SHARE:
			note += " На остальное запаса не хватило."
			reaction = -1
		if reserved > 0:
			note += " Для выдачи открыли отдельный ларь, который вы велели запечатать заранее."
	(state.factions["rural"] as FactionState).react(state.calendar.cycle, reaction, note)
	_add_report(state.calendar.cycle, "Первая осенняя выдача", note)

func unread_reports() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for report: Dictionary in reports:
		if not bool(report.get("read", false)):
			result.append(report)
	return result

func mark_reports_read() -> void:
	for index in range(reports.size()):
		reports[index]["read"] = true

func resolved_history(limit: int = 6) -> Array[Dictionary]:
	var history: Array[Dictionary] = []
	for event_id: String in resolved:
		if not DEFINITIONS.has(event_id):
			continue
		var record: Dictionary = resolved[event_id]
		var event: Dictionary = DEFINITIONS[event_id]
		var choice_id := str(record.get("choice", ""))
		var choice_title := "Оставлено без ответа" if choice_id == "neglected" else str(record.get("choice_title", (event.get("choices", {}) as Dictionary).get(choice_id, choice_id)))
		var entry := {
			"event_id": event_id,
			"cycle": int(record.get("cycle", 0)),
			"title": str(record.get("title", event.get("title", event_id))),
			"choice": choice_title,
			"outcome": str(record.get("outcome", ""))
		}
		if record.has("reactions"):
			entry["reactions"] = (record["reactions"] as Array).duplicate(true)
		history.append(entry)
	history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["cycle"]) > int(b["cycle"]))
	if limit > 0 and history.size() > limit:
		history.resize(limit)
	return history

func _neglect_consequence(state: WorldState, event_id: String) -> String:
	match event_id:
		"north_shelter":
			state.facts["north_shelter_result"] = "unassigned"
			return "Лада не получила распоряжения о жилье. Писарь оставил адреса семей у ворот, чтобы утренняя смена знала, кого искать."
		"northern_terms":
			state.facts["northern_terms"] = "ignored"
			return "Илва не получила подписи. Войско Отмара пока стоит за переправой, а караулы всё ещё записывают обозы каждый в свою книгу."
		"north_gate_relief":
			state.facts["north_gate_relief"] = "missed"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2, "Люди с северной дороги так и не дождались распоряжения у ворот.")
			return "До конца августа писарь не получил приказа. Семьи остались у городских ворот, а возчики увели телеги с мукой обратно под навес."
		"fever_recovery":
			state.facts["fever_recovery"] = "neglected"
			state.public_health = maxi(0, state.public_health - 3)
			return "Совет так и не назначил ответственных за квартал. Каждый двор сам решал, откуда носить воду. Купцы разгружали возы подальше от заставы, а семьи без заработка ждали помощи у храма."
		"pump_charter":
			return "Тихон остался чинить опытный насос сам. Цех не получил права на сборку, а соседние мастера ушли без копии чертежа."
		"rural_repair":
			state.facts["rural_repair"] = "missed"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2, "Старосты не получили новой помощи после того, как зимний груз отдали мельнику.")
			return "Последняя телега ушла со двора, и Гаврила отправился домой. Он забрал список дворов, чтобы обойти их самому. Копия осталась у Лады. В амбаре ему не выдали зерно и не выписали грамоту на осень."
		"grain_debt_hearing":
			state.facts["grain_debt_verdict"] = "unheard"
			return "Судьи сложили расписку мельника и накладную в одно дело. Шесть мер остались под печатью. Лада отдала Гавриле копию описи. Срока выдачи в ней нет."
		"grain_restitution":
			state.facts["grain_restitution_result"] = "missed"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2, "Двор не распорядился вернуть найденное зерно, пока оно было на складе.")
			return "Мельник не дождался распоряжения и смолол найденное зерно в счёт старого долга. Лада забрала копию накладной для старост. Теперь по ней можно требовать возмещения, а этих мешков уже нет."
		"granary_roof":
			state.resources["grain"] = maxi(0, int(state.resources.get("grain", 0)) - 12)
			state.facts["granary_roof"] = "collapsed"
			return "В амбаре так и не дождались приказа. Во время второго дождя крыша обвалилась над полками. Намокший запас списали. Старые бумаги остались в кладовке. Накладной зимнего обоза у Марека по-прежнему нет."
		"dead_prince_order":
			state.facts["second_seal_investigation"] = "trail_cold"
			return "Когда Марек наконец послал за Саввой, дома никого не оказалось. В печи канцелярии нашли обгоревшие листы. На одном уцелела дата. Кто и зачем сжёг бумаги, писец не видел."
		"east_gate_witness":
			match str(state.facts.get("winter_convoy_method", "")):
				"gate":
					return "Самуил дважды приходил к храму. На третий день настоятель видел его на дороге из Ардена с дочерью. Выписка Дарена осталась у Марека рядом с накладной. Самуил так и не успел объяснить, кто принял телегу."
				"family":
					return "Когда Лада пришла к храму, там была только записка от дочери Самуила. «Отец больше ждать не может. Мы уехали к тётке». Марек оставил накладную в деле. Подпись есть, рассказа пока нет."
			return "Марек приготовил лист для показания и так и не дождался возчика. Соседи видели, как Самуил увёз дочь из Ардена. В деле осталась накладная с его подписью."
		"smiths_dispute":
			state.resources["tools"] = maxi(0, int(state.resources.get("tools", 0)) - 2)
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -5, "Княжеский двор две недели не отвечал на остановку кузниц.")
			return "Пока двор разбирался, кто должен ответить кузнецам, люди нашли работу у частных хозяев. Из готового заказа часть пришлось разобрать на железо. Когда за ним приехал караул, полки уже были пусты."
		"aglaia_letter":
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "ignored_arrest", "Княжеский двор оставил её работницу в руках стражи и не выслушал объяснение.", {"trust": -4, "resentment": 4})
			state.facts["aglaia_letter"] = "lost"
			return "Дождавшись вечерней смены, караул отвёл Милену в городскую тюрьму. В описи осталась строка о приёме письма, сам лист исчез. Аглаю к Милене не пустили. На вопросы Марека Милена отвечать отказалась."
		"milena_account":
			state.facts["milena_account"] = "lapsed"
			return "Срок отмечаться закончился. На последний вызов Аглая проводила Милену до ворот. Судья так и не поговорил с ней отдельно. Письмо и запись караульного остались в деле."
		"market_speech":
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "ignored_speech", "Князь не ответил на публичный вопрос о пропавшем зерне.", {"respect": -2, "grievance": 3})
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -2, "Вопрос Мирона о зерновых книгах остался без ответа двора.")
			var missed := "Мирон подождал неделю и опять встал у весов. На этот раз перед ним уже были люди из соседних кварталов. Он прочёл свои прежние вопросы и попросил поднять руку тех, кто получил ответ из дворца."
			if state.facts.get("miron_hearing_promised", false):
				missed += "\n\nТрое просителей, которых Мирон привёл на обещанный разговор, так и не дождались князя. Они увезли свои бумаги обратно в деревни."
			return missed
		"savva_at_chapel":
			state.facts["savva_fate"] = "vanished"
			(state.characters["savva"] as CharacterState).remember(state.calendar.cycle, "abandoned_contact", "Князь не ответил на последнюю просьбу о разговоре.", {"trust": -8, "grievance": 5})
			return "Посыльный пришёл в часовню, когда Саввы там уже не было. На ступени засохла кровь. Чья, он не знает. На следующий день Мареку принесли свежую грамоту о продаже земли на севере. На воске тот же оттиск дорожной печати."
		"border_courier":
			(state.factions["military"] as FactionState).react(state.calendar.cycle, -3, "Пограничное донесение пролежало без приказа.")
			return "Гонец ещё раз спросил у писца, ждать ли приказа. Вечером с заставы передали, что всадники уже ушли и их следы затоптали обозы."
		"border_consequence":
			state.facts["northern_posture"] = "unprepared"
			(state.factions["military"] as FactionState).react(state.calendar.cycle, -4, "Повторное сообщение с границы снова осталось без решения.")
			return "На двух дальних постах перестали зажигать огни. Караульные ушли в ближайшую крепость, пока у них не кончился провиант. Кто проходит по северной дороге между постами, в столице больше не знают."
		"fever_outbreak":
			state.public_health = maxi(0, state.public_health - 14)
			state.facts["fever_policy"] = "neglected"
			return "Лекарь второй раз пришёл за разрешением устроить койки. Теперь его позвали и в казармы: двоих караульных сменили среди ночи. Оба накануне дежурили у речных складов."
		"family_warning":
			state.facts["family_security"] = "breached"
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "children_left_exposed", "После находки в детской вы не изменили охрану семьи.", {"trust": -7, "resentment": 4})
			return "К завтраку детей уже не было. Адела оставила Ладе записку. «Я не дождалась смены караула. Будет письмо, Лада. Пусть в канцелярии не спрашивают тебя, куда мы поехали»."
		"tikhon_pump":
			(state.characters["tikhon"] as CharacterState).remember(state.calendar.cycle, "proposal_ignored", "Княжеский двор не ответил на предложение испытать насос во время горячки.", {"trust": -3, "respect": -2})
			return "Подмастерья попросили расчёт. Тихон продал трубы кожевнику и отдал им деньги. Если спросить, когда ждать насос, он показывает на верстак. Там осталась одна кривая ручка."
		"fathers_ledger":
			state.facts["fathers_ledger"] = "stolen_page"
			return "Марек раскрывает книгу на обрывке у корешка. «Здесь были последние выплаты. Ключи были у троих слуг и у вашей семьи. Мне спросить всех или сначала снять копии с того, что осталось?»"
		"aglaia_invitation":
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "invitation_ignored", "Вы оставили личное приглашение без ответа.", {"respect": -2})
			return "Утром Аглая вернула записку, на которую ждала ответа. «Купцы ушли с управляющим на рассвете. Теперь все говорят, что знают, о чём они договаривались. При мне они не говорили»."
		"vardan_offer":
			state.facts["vardan_stance"] = "unanswered"
			(state.characters["vardan"] as CharacterState).remember(state.calendar.cycle, "offer_ignored", "Князь не ответил на предложение и оставил ему свободу действовать первым.", {"respect": -3})
			return "Посыльный Вардана ушёл без ответа. Утром Дарен нашёл его контору пустой, а у оружейного склада осталась новая грамота с дорожной печатью. «Кладовщик говорит, он по ней сам отдал оружие. Приказ принесли ночью»."
		"divided_command":
			state.facts["command_structure"] = "unclear"
			return "Дарен забрал свободную смену к дворцу. Радомир отправил своих к воротам. Последним из зала вышел писарь, которого прислали от складов. На вопрос, кто теперь отвечает за ключи, он так и не получил ответа."
		"night_of_second_seal":
			state.facts["second_seal_crisis"] = "command_collapsed"
			state.public_order = maxi(0, state.public_order - 18)
			return "Караульные вернулись к складу, когда телеги уже ушли. Один принёс два приказа: сперва снять пост, потом поставить обратно. Марек записал, сколько мешков недосчитались. " + _settle_northern_front(state, "neglected")
		"new_rule":
			state.facts["new_rule"] = "old_order_survived"
			return "Марек убрал старую печать и принёс новую. Караульный попросил показать ему, как её проверять. Дарен дал ему рассмотреть оттиск. Больше к приказу пока приложить нечего."
	return "Дело слишком долго оставалось без решения, и обстоятельства решили его за вас."

func definition(event_id: String) -> Dictionary:
	return DEFINITIONS.get(event_id, {})

func contextual_definition(state: WorldState, event_id: String) -> Dictionary:
	var event: Dictionary = definition(event_id).duplicate(true)
	if event_id == "north_shelter":
		if state.facts.get("north_gate_relief") == "families":
			event["summary"] += " Семьи уже допущены в город."
		else:
			event["summary"] += " После обоза семьи ждут второй проверки. Ночлег сам по себе пропуска не даёт."
	if event_id == "north_gate_relief":
		if state.facts.get("northern_crossing") == "lost":
			event["summary"] += "\n\nПереправа занята. Этот караул стоит уже у стен Ардена, и семьи некуда отправить обратно."
		elif state.facts.get("northern_terms") == "joint_ledger":
			event["summary"] += "\n\nИлва принесла совместный журнал переправы. По нему можно сверить обоз, но семей без грамот в нём нет."
		if _north_gate_has_family_witnesses(state):
			event["summary"] += " У писаря есть люди, которых можно позвать поручиться за семьи без грамот."
		if state.facts.get("vardan_river_manifest") == "listed":
			event["summary"] += " У писаря есть и список перевозчиков Вардана. По нему можно сверить имена возчиков."
	if event_id == "grain_restitution":
		var discovery := _grain_warehouse_discovery(state)
		if not discovery.is_empty():
			event["summary"] = discovery + " " + str(event["summary"])
		if state.calendar.cycle + GRAIN_HEARING_PERIODS > deadline_cycle("grain_debt_hearing"):
			event["summary"] += " Сейчас судьи ещё могут принять мешки на хранение. Слушание возможно только после конца лета."
	if event_id == "grain_debt_hearing" and state.calendar.cycle == deadline_cycle(event_id):
		event["summary"] += " Лето заканчивается. Если всё зерно уйдёт мельнику, Гаврила сможет снова просить помощи только осенью."
	if event_id == "granary_roof":
		if state.facts.get("father_warned_of_traitor", false):
			event["summary"] += " Отец просил проверить те накладные."
		var grain_response := str(state.facts.get("grain_response", ""))
		var dispatch := str(state.facts.get("opening_grain_dispatch", ""))
		var relief: Dictionary = state.facts.get("lowland_relief", {})
		if dispatch == "delivered" and grain_response == "partial":
			event["summary"] += "\n\nБлижние деревни уже получили восемь мер. Под течью остались мешки для других выдач."
		elif dispatch == "delivered" and grain_response == "full":
			event["summary"] += "\n\nВаш весенний обоз уже у старост. Теперь под угрозой запас на другие выдачи."
		elif dispatch == "in_transit":
			event["summary"] += "\n\nНовый обоз в пути. Под течью запас на другие выдачи."
		elif dispatch == "delivered" and grain_response == "purchase":
			event["summary"] += "\n\nСтаросты приняли зерно из Сарна. Теперь под угрозой княжеский запас."
		elif dispatch == "contracted":
			event["summary"] += "\n\nКупцы везут зерно из Сарна. Под течью княжеский запас."
		elif grain_response == "defer":
			event["summary"] += "\n\nВы обещали старостам сначала сверить книги."
		if grain_response in ["partial", "defer"]:
			if relief.get("delivered", false):
				event["summary"] += " Гаврила принял отдельный обоз для дальних деревень."
			elif relief.has("route"):
				event["summary"] += " Отдельный обоз к дальним деревням в пути."
			else:
				event["summary"] += " Дальние деревни ещё ждут зерно."
		if state.facts.get("independent_grain_audit_promised", false):
			event["summary"] += "\n\nЛада привела писца из суда. Если спасёте накладные, он сможет сверить их независимо от амбарных писцов."
			event["choices"]["inspect"] = "Вынести накладные и поручить сверку судебному писцу"
		elif state.facts.get("grain_investigation_promised", false):
			event["summary"] += " Лада ждёт обещанную сверку для старост."
		if state.facts.get("granary_inspection") == "double_check":
			event["summary"] += " У Марты записан вес нового обоза, в старой книге только число мешков."
		if not COURT_AUTHORITY.is_present(state, "granary_keeper"):
			event["summary"] = str(event["summary"]).replace("У Марты", "У писца")
	if event_id == "dead_prince_order" and bool(state.facts.get("bridge_receipt_found", false)):
		event["summary"] += "\n\nМарек кладёт рядом накладную зимнего обоза. «В обеих бумагах Восточные ворота. В книге караула узнаем, кто там дежурил. Пока я даже не знаю, встречались ли люди, которые приносили эти листы»."
	if event_id == "east_gate_witness":
		match str(state.facts.get("winter_convoy_method", "")):
			"gate":
				event["location"] = "Храмовый двор"
				event["summary"] = "Марек раскрывает в храме выписку из книги караула. Самуил узнаёт метку. «Моя телега. В понедельник настила уже не было. Во вторник при мне сняли мешки у Восточных ворот. Человека, который их взял, могу описать. После разгрузки я уехал».\n\nСамуил просит оставить его имя у Марека. Если о встрече узнает хозяин, которому семья должна деньги, он может уволить Руту."
			"family":
				event["location"] = "Храмовый двор"
				event["summary"] = "Рута передала отцу просьбу Лады. В храме Самуил показывает на метку в накладной. «Телега моя. Видел, кто забрал с неё мешки у ворот. Дальше за ним не ездил». Возчик просит записать приметы без огласки. Его семья в долгу у хозяина, который даёт Руте работу."
				if COURT_AUTHORITY.is_present(state, "sister"):
					event["summary"] += "\n\nЛада знает мельничиху, у которой можно переждать, если Самуил даст закрытое показание. Он просит не называть его имени до суда."
					event["choices"]["seal"] = "Записать показание тайно и укрыть семью у мельничихи"
				else:
					event["summary"] += " Самуил просит закрыть запись и не называть его имени до суда."
			"secretary":
				event["location"] = "Храмовый двор"
				event["summary"] = "Самуил пришёл в храм с копией накладной, которую ему передала канцелярия. «Да, моя подпись. Во вторник довёз до Восточных ворот. Опишу, кто принял груз. Куда он повёз мешки, не знаю».\n\nСамуил просит обойтись без площади. Если хозяин узнает о показании, Рута может остаться без работы, а долг семьи придётся вернуть сразу."
	if event_id == "dead_prince_order" and state.facts.get("marek_briefing") == "evidence_first":
		event["summary"] += " Марек, как вы просили, сначала показывает даты. «Можно позвать человека, который записал передачу ключей. Имя в книге есть»."
	if event_id == "smiths_dispute" and bool(state.facts.get("bridge_receipt_found", false)):
		event["summary"] += " Ярина узнала помету «Восточные ворота» на обеих бумагах, за инструменты и за зерно. Она предлагает спросить у караула, какие грузы в тот день приняли."
	if event_id == "smiths_dispute" and state.facts.get("forge_priorities") == "tools":
		event["summary"] += " Заказ Глеба для деревенских плотников шёл отдельно. Ярина привезла расчёт за смены, которые делали гарнизонный заказ."
	if event_id == "aglaia_letter" and state.facts.get("second_seal_investigation") in ["quiet", "public", "guard_detained"]:
		event["summary"] += " У этих же ворот передали Илью. Марек пока держит бумаги о переводе и зерне отдельно."
	if event_id == "aglaia_letter" and bool(state.facts.get("missing_armory_payment", false)):
		event["summary"] += " Ярина узнала один из номеров. В её книге по нему списали деньги за кузнечный заказ. Марек просит сохранить лист и сверить записи."
	if event_id == "aglaia_letter" and state.facts.get("bridge_testimony") == "public":
		event["summary"] += " Один номер уже повторяют на рынке после выступления Самуила. Аглая напоминает, что его мог переписать любой из слушателей."
	if event_id == "aglaia_letter" and state.facts.get("aglaia_interview_terms") == "witness":
		event["summary"] += " Аглая напоминает об уговоре. «Марек уже пришёл. Скажите, что караульный может подождать снаружи»."
	if event_id == "smiths_dispute" and state.facts.get("zlata_payroll_handling") == "copy_shared":
		event["summary"] += " Двое подмастерьев дождались Ярину у ворот. У них копия расчёта, которую вы разрешили выдать. Они готовы положить её рядом с казначейской книгой."
	if event_id == "border_courier":
		if state.facts.get("envoy_meetings") == "written_first":
			event["summary"] += "\n\nИлва уже взяла у Марки письменные условия. «Если Отмар ответит, положим письма рядом и посмотрим, что изменилось»."
		elif not state.facts.has("envoy_meetings"):
			event["summary"] += "\n\nПеред отправкой гонца можно зайти к Илве во двор послов. Она ещё успеет взять у Марки письменные условия для переговоров."
	if event_id == "border_courier" and state.facts.get("grain_report_read") == "captain":
		event["summary"] += " Капитан уже осматривал дорогу к мосту в Долинную область. Он просит уточнить у гонца, на каких мостах останавливались всадники."
	if event_id == "fever_outbreak":
		if state.facts.get("grain_restitution_result") == "registered":
			event["summary"] += " «Мешки у судей под печатью. Я потому и дошла до вас, — говорит Лада. — Дверь к больным открыть можно, только выдавать зерно оттуда до суда я не вправе»."
		elif "grain_restitution" in available_events(state.calendar.cycle):
			event["summary"] += " Это тот берег, где нашли мешки из зимнего обоза. Лада уже договаривалась устроить там выдачу и теперь ищет для неё сухое место."
		match str(state.facts.get("temple_food_line", "")):
			"household_tokens": event["summary"] += " У отца Луки уже есть список дворов для доставки еды, но недавно приехавшие семьи в него не попали."
			"open_pots": event["summary"] += " К храмовой кухне привыкли ходить и новые жители. Отец Лука просит, чтобы на время горячки пищу развозили по дворам вместо общей очереди."
	if event_id == "fever_recovery":
		match str(state.facts.get("fever_policy", "")):
			"quarantine": event["summary"] += "\n\nГрузовой двор можно открыть отдельно. Оцепление жилых улиц при этом останется."
			"clinics": event["summary"] += "\n\nЛечебницы уже начали записывать адреса больных. Двор открыт, но купцы задерживают телеги, пока некому вести очередь и искать носильщиков."
			"home_visits": event["summary"] += "\n\nУ лекаря уже есть список больных по домам. Купцы ждут, чтобы на грузовом дворе описали, кто из носильщиков может вернуться к работе."
			"concealed", "neglected": event["summary"] += "\n\nЧасть заболевших до сих пор не внесли в общий список. Двор работает, но лодочники держат груз при себе, пока не знают, кто выйдет на смену."
	if event_id == "border_consequence":
		var first_choice := str((resolved.get("border_courier", {}) as Dictionary).get("choice", ""))
		if first_choice == "envoy":
			event["title"] = "Ответ северного соседа"
			event["summary"] = "Ваш посланник вернулся. Отмар ответил, что всадники искали конокрадов. По дороге назад посланник увидел за рекой новые склады и следы тяжёлых телег.\n\nРадомир смотрит на карту. «Давайте проверю посты при вас. Или договоримся со старостами, кто подаст тревогу». Илва может написать Отмару и предложить вместе осмотреть склады."
		elif first_choice == "dismiss":
			event["title"] = "Дальняя застава разоружена"
			event["summary"] = "После донесения гонца дозор не вышел. Теперь люди без знамён разоружили караул на дальней заставе и забрали книгу смен. Все караульные вернулись живыми.\n\nРадомир предлагает проехать к заставе вместе или поручить старостам первыми поднимать тревогу. Илва может запросить у Отмара осмотр складов за рекой. Кто нападал на пост, пока неизвестно."
	if event_id in NORTHERN_NEGOTIATION_ROUTES:
		if state.facts.get("envoy_meetings") == "written_first":
			event["summary"] += " На переговорах Илва сможет сослаться на условия, которые посол Марки передал письменно."
		elif int(state.diplomacy.relations.get("north_march", 0)) < 0:
			event["summary"] += " Илва предупреждает, что Отмар может не пойти навстречу. Спор о северных землях ещё не улажен."
	if event_id == "savva_at_chapel":
		var papers := PackedStringArray()
		if bool(state.facts.get("missing_armory_payment", false)):
			papers.append("выписку из оружейной ведомости")
		if bool(state.facts.get("aglaia_grey_guest", false)):
			var guest_alias := str(state.facts.get("aglaia_guest_alias", ""))
			if not guest_alias.is_empty():
				papers.append("имя гостя Аглаи — %s" % guest_alias)
			elif state.facts.get("aglaia_letter") == "statements_compared":
				papers.append("два показания о госте в сером плаще")
			else:
				papers.append("сведения про северные монеты гостя Аглаи")
		if bool(state.facts.get("marek_copy_saved", false)):
			papers.append("копию реестра приказов")
		if not papers.is_empty():
			event["summary"] += "\n\nМарек приготовил для сверки %s." % ", ".join(papers)
		if _can_compare_east_gate_log(state):
			event["summary"] += " Номера грамот можно сверить с книгой Восточных ворот и показанием Самуила."
		elif state.facts.get("bridge_witness_refuge") == "safe_house":
			event["summary"] += " Вопрос Самуилу можно передать через Ладу. Адрес укрытия останется у неё."
		elif state.facts.get("bridge_testimony") == "sealed":
			event["summary"] += " Показание Самуила сверят отдельно, без его имени."
	if event_id == "market_speech":
		event["summary"] += _early_relief_at_market(state)
		match str(state.facts.get("lowland_register", "")):
			"open": event["summary"] += " Мирон снял со столба копию сверки Лады. Он показывает толпе две разные цифры и просит назвать хозяев амбаров."
			"sealed": event["summary"] += " Марек принёс итог сверки Лады. По нему можно назвать недостачу без разглашения имён свидетелей."
		if state.facts.get("grain_report_read") in ["sister", "steward"]:
			event["summary"] += " Марек держит при себе прочитанный вами отчёт по Долинной области. Его можно огласить при старостах."
		if bool(state.facts.get("miron_hearing_promised", false)):
			event["summary"] += " Трое просителей уже у весов. Вы обещали Мирону выслушать каждого при горожанах."
	if event_id == "family_warning" and str(state.facts.get("second_seal_investigation", "")) == "public":
		event["summary"] += " «В городе ищут эту печать, — говорит Адела. — А Всеволоду её оттиск принесли прямо под дверь»."
	if event_id == "tikhon_pump":
		match str(state.facts.get("fever_policy", "")):
			"clinics": event["summary"] += " В лечебнице ему уже отложили кувшины для проб."
			"quarantine": event["summary"] += " Помощники ждут у заставы. Без пропуска им насос не донести."
			"home_visits": event["summary"] += " Лекарь после обхода отметил, какие дворы носят воду от самых дальних колодцев."
			"concealed": event["summary"] += " «В лечебнице сказали: „Какая горячка?“ А я оттуда троих знаю, которые слегли»."
		if bool(state.facts.get("tikhon_trial_prepared", false)):
			event["summary"] += " После разговора в школе лекари приготовили посуду для проб, а Тихон отметил место для забора воды выше по реке."
		if state.facts.get("fever_recovery") == "well_watch":
			event["summary"] += " После обхода колодцев уже известно, каким дворам нужен запасной источник воды."
	if event_id == "aglaia_invitation":
		var milena := str(state.facts.get("milena_account", ""))
		if milena == "voluntary":
			event["summary"] += "\n\nАглая добавила: «Милена снова встречает гостей у двери. Ваш человек может назваться ей, и она позовёт меня»."
		elif milena == "closed":
			event["summary"] += "\n\nАглая добавила: «Милене обещали, что её имя останется между нами. За столом будет мой человек. Если пошлёте кого-то, он его встретит»."
		elif (state.characters["aglaia"] as CharacterState).trust < 0:
			if resolved.get("aglaia_letter", {}).get("choice") == "guard":
				event["summary"] += "\n\nПриписка Аглаи: «Стражу оставьте во дворце. Милена до сих пор вздрагивает от людей Дарена»."
			else:
				event["summary"] += "\n\nПриписка Аглаи: «Свита сюда не нужна. Мои работницы и так боятся, что их начнут вызывать по одной»."
		if _family_away(state):
			event["summary"] += " Если останетесь в замке, письмо Аделе и детям можно передать через Ладу."
	if event_id == "vardan_offer":
		match str(state.facts.get("vardan_relief_leverage", "")):
			"supplied":
				event["summary"] += "\n\nВардан достаёт расписку за весенние мешки. «Гаврила с тех пор мне пишет, если в деревне кончается хлеб. Спросите у него, к кому он пойдёт, если вы сегодня меня выгоните»."
			"berth":
				event["summary"] += "\n\nВардан держит при себе грамоту на разгрузку зерна. «Весной вы дали моим лодкам место у причала. Гаврила теперь сам шлёт за ними. Мне нужно своё место и в совете, чтобы о каждом рейсе не просить у дверей»."
		if _savva_can_testify(state):
			event["summary"] += "\n\nСавва передал через Марека: «Я могу рассказать, когда и у кого была печать. Сначала скажите, что будет с Ильёй, если он ещё жив». Вардан говорит, что может доставить ответ от Ильи."
		if str(state.facts.get("fathers_ledger", "")) == "published":
			event["summary"] += " После публикации книги двое его поручителей перестали отвечать на письма."
		if bool(state.facts.get("second_seal_order_proof", false)):
			event["summary"] += " Марек свёл собранные свидетельства и бумаги по поддельным приказам. Судьи смогут проверить его выводы, даже если Савва не повторит показания публично."
	if event_id == "fathers_ledger":
		if bool(state.facts.get("father_warned_of_traitor", false)):
			event["summary"] += " Одна выплата датирована тем же вторником, что и запись о зимнем обозе. Расход отец заверил своей подписью. Связь между выплатой и обозом ещё предстоит проверить."
		if bool(state.facts.get("savva_named_vardan", false)):
			event["summary"] += " Савва уже назвал Вардана Речного, когда его спросили о переводе Ильи. В книге только инициалы. Марек предлагает выяснить, тот ли это человек."
		if _family_away(state):
			event["choices"]["inner_circle"] = "Показать книгу Мареку и Радомиру"
			event["summary"] += " Аделы и детей нет в столице. Отправлять семейные копии по дороге Марек пока не советует."
	if event_id == "divided_command" and state.facts.get("family_letter_reply") == "trust_through_lada":
		event["summary"] += " Из письма Аделы стало известно, в какую смену незнакомец прошёл к детской. Дарен и Радомир принесли две книги, и в них за один час отвечают разные люди."
	if event_id == "night_of_second_seal":
		event["summary"] = _night_brief(state)
		if state.facts.get("fathers_ledger") == "network_reactivated":
			event["summary"] += "\n\nС переправы пришла записка. Перевозчик, которому вы возобновили плату, готов оставить лодки на вашем берегу. Если вам придётся огласить книгу, он от своего обещания откажется."
			event["choices"]["expose"] = "Предупредить о подлоге и огласить книгу со своей выплатой"
		if not _has_full_ledger(state):
			event["choices"]["expose"] = "Показать горожанам сохранившиеся бумаги и предупредить о ложных приказах"
		match str(state.facts.get("command_structure", "")):
			"joint": event["summary"] += " Дарен перевернул одну грамоту. «Подпись Радомира есть. Моей нет. Ещё троим велели такую принять»."
			"split": event["summary"] += " По вашему прежнему приказу Дарен уже собирает городские смены, а Радомир остаётся у ворот."
			"unclear": event["summary"] += " Оба командира потребовали одну и ту же смену. Посыльный ждёт, кому нести ваш ответ."
		if bool(state.facts.get("radomir_handover_ready", false)):
			event["summary"] += " Связные, которых заранее подготовил Радомир, уже носят донесения между воротами и складами."
		if bool(state.facts.get("miron_public_witnesses", false)):
			event["summary"] += " Двое цеховых старшин ждут Мирона на площади. Они готовы при всех сравнить подлинные бумаги с приказами, которые принесли ночью."
		if bool(state.facts.get("second_seal_order_proof", false)):
			event["summary"] += " Марек принёс записи о прежней подмене. Они объяснят, зачем караулу остановить спорные телеги до сверки ночных грамот. Савву звать на площадь не придётся."
		match str(state.facts.get("market_watch", "")):
			"neighbors": event["summary"] += " Лавочники с рынка узнали одного из возчиков, приехавших за зерном по ночной грамоте. Они готовы повторить это перед глашатаем."
			"inspectors": event["summary"] += " Вечерняя смена Дарена уже стоит у выезда с рынка и знает, как отправить задержанный груз обратно к складам."
	if event_id == "new_rule":
		match str(state.facts.get("second_seal_crisis", "")):
			"capital_held":
				if state.facts.get("northern_crossing") == "lost":
					event["summary"] += " У двери староста с северной дороги спрашивает, кто в замке решал, что его деревня подождёт."
				else:
					event["summary"] += " Смотритель склада просит оставить у караула образец нового пропуска, пока люди Радомира ещё на переправе."
			"border_held": event["summary"] += " Торговец принёс ключ от сгоревшего склада. Он просит суд записать его убыток, прежде чем разойтись."
			"false_orders_rejected": event["summary"] += " Старшины, которые остановили ночные возы, просят указать в реестре, к кому им обращаться в следующий раз."
			"command_collapsed": event["summary"] = "К утру караул снова подчиняется замку. Один склад вскрыт.\n\n" + event["summary"]
		if state.facts.get("vardan_stance") == "in_custody":
			event["summary"] += " Вардан под стражей. Его самого в зале нет."
		if _has_full_ledger(state) and bool(state.facts.get("second_seal_order_proof", false)):
			event["summary"] += "\n\nМарек отделил старые платежи от документов о прежней подмене. Ночные грамоты лежат отдельно. Судьи могут сверить их с караульными записями."
		if bool(state.facts.get("court_order_exposed", false)):
			event["summary"] += " Родные погибшего чиновника принесли прошение. Они спрашивают, сможет ли новый суд проверять и распоряжения самого князя."
	return event

func _early_relief_at_market(state: WorldState) -> String:
	var relief: Dictionary = state.facts.get("lowland_relief", {})
	if not bool(relief.get("delivered", false)):
		return ""
	match str(relief.get("route", "")):
		"court":
			return "\n\nГаврила кладёт к весам расписку за новый княжеский обоз. «Эти мешки я взвешивал сам. Давайте теперь найдём тех, кто принимал зимние»."
		"guild":
			return "\n\nЯрина приводит возчика, который отвёз новую помощь на цеховых подводах. Он знает, у кого остались копии расписок. Мирон просит не смешивать их с книгой зимних выдач."
		"river":
			if state.facts.get("vardan_relief_leverage") == "berth":
				return "\n\nГаврила показывает расписку за весеннее зерно с лодок Вардана. У весов уже спорят, почему его лодки теперь пропускают к причалу первыми. Мирон просит сначала разобрать зимнюю недостачу."
			return "\n\nГаврила приносит расписку за весеннее зерно и спрашивает, будут ли ещё лодки Вардана. Мирон просит положить её отдельно. «За эти мешки вы расписались. За зимние кто?»"
	return ""

func _family_away(state: WorldState) -> bool:
	return state.facts.get("family_security") in ["country_cloister", "breached"]

func _has_full_ledger(state: WorldState) -> bool:
	return state.facts.get("fathers_ledger") in ["published", "inner_circle", "network_reactivated"]

func _savva_can_testify(state: WorldState) -> bool:
	return state.facts.get("savva_fate") in ["protected_witness", "voluntary_witness"]

func _night_brief(state: WorldState) -> String:
	var text := "У речных складов подняли тревогу. Почти сразу ответил колокол на северных воротах. Гонцы с обеих сторон ждут у вашей двери.\n\n"
	match str(state.facts.get("vardan_stance", "")):
		"inside_council":
			text += "Печать, которую вернул Вардан, заперта в замке. У склада возчик показывает старый оттиск и требует открыть дверь. Он говорит, что получил грамоту ещё до сделки. Смотритель ждёт подтверждения от вас."
			if state.facts.get("vardan_river_manifest") == "listed":
				text += " Вардан принёс обещанный список перевозчиков. Имена помогут отличить новые телеги от обычного обоза."
		"in_custody":
			text += "Вардан под стражей, печать передали судьям. На складе дежурному велели отдать ключи. Марек смотрит на дату: «Грамота будто бы выдана до ареста. Привезли её только сейчас»."
		"escaped_exchange":
			text += "После сорванного обмена Вардан не появлялся. Один возчик у склада назвался его человеком. У караула его имени нет, а на грамоте оттиск знакомый."
		_:
			if state.facts.get("command_structure") == "joint":
				text += "У складов остановили возчиков: на их грамоте только одна подпись. Гонец передаёт, что такие же бумаги уже приняли на соседней улице."
			else:
				text += "На одном складе смена уже ушла по чужому приказу. Смотритель заперся изнутри. За дверью требуют ключи и показывают княжескую печать."
	text += "\n\n"
	match state.army.status:
		ArmyState.BattleStatus.VICTORY:
			text += "Дружина выиграла сражение на северной дороге. Оттуда принесли записку: «Переправу держим. Смену пришлите до света»."
		ArmyState.BattleStatus.DEFEAT, ArmyState.BattleStatus.RETREATED:
			text += "Дружина уже отошла с северной дороги. Угроза теперь дошла до городских ворот."
		ArmyState.BattleStatus.DEPLOYMENT:
			text += "Войско ещё готовится к бою на северной дороге. Новый приказ потребует от Радомира отвести отряд к воротам."
		ArmyState.BattleStatus.FIGHTING:
			text += "Бой на северной дороге продолжается. Новый приказ потребует от Радомира вывести отряд к воротам."
		_:
			if state.facts.get("northern_negotiation") == "stand_down":
				text += "Основной обоз отвели по соглашению. У заставы всё равно заметили людей без знамён."
				match str(state.facts.get("northern_terms", "")):
					"joint_ledger": text += " Писцы с обоих берегов сверили списки. Этих людей Отмар в своём журнале не подтвердил."
					"sealed_manifests": text += " Из посольских списков неясно, кому подчиняются пришедшие."
					"refused_access", "ignored": text += " Общей книги у караулов нет, и показания о переправе расходятся."
			else:
				text += "За границей показались огни военного обоза."
	return text + "\n\nДарен просит князя к складам: нужно вернуть смены на посты. Радомир ждёт у северных ворот. Марек может созвать людей на площадь и при них сверить ночные грамоты."

func _settle_northern_front(state: WorldState, choice_id: String) -> String:
	var recalled := state.army.status in [ArmyState.BattleStatus.DEPLOYMENT, ArmyState.BattleStatus.FIGHTING]
	var victory := state.army.status == ArmyState.BattleStatus.VICTORY
	var defeated := state.army.status in [ArmyState.BattleStatus.DEFEAT, ArmyState.BattleStatus.RETREATED]
	var posture := str(state.facts.get("northern_posture", ""))
	var prepared := posture in ["fortified", "local_watch"]
	var crossing := "contested"
	if state.facts.get("northern_negotiation") == "stand_down" and choice_id != "neglected" and not defeated:
		var terms := str(state.facts.get("northern_terms", ""))
		if terms in ["", "joint_ledger"] or victory or (prepared and choice_id == "border" and not recalled):
			crossing = "held"
	elif (victory and choice_id != "neglected") or (prepared and choice_id == "border" and not defeated and not recalled):
		crossing = "held"
	elif defeated or (choice_id in ["capital", "neglected"] and not victory):
		crossing = "lost"
	var renewed_payment: bool = state.facts.get("fathers_ledger") == "network_reactivated"
	var boats_held := crossing == "contested" and renewed_payment and choice_id == "border" and not recalled
	if boats_held:
		crossing = "held"
		state.facts["quiet_crossing_help"] = true
	state.facts["northern_crossing"] = crossing
	var text := ""
	if recalled:
		state.army.status = ArmyState.BattleStatus.RETREATED
		state.army.pending_orders.clear()
		state.facts["northern_patrol_recalled"] = true
		text = "Радомир отозвал полевой отряд к городским воротам. "
	match crossing:
		"held":
			if boats_held:
				return text + "Перевозчик отвёл лодки к вашему берегу и спрятал вёсла. Люди без знамён не успели обойти заставу. Переправа осталась за Арденом. Писарь спросил, по какой статье провести следующую плату лодочнику."
			return text + "Дальняя переправа осталась за Арденом."
		"lost":
			return text + "Северяне заняли дальнюю переправу, но за городские ворота не прошли."
	return text + "К рассвету ни одна сторона не удерживает оба берега переправы."

func _river_quarter_at_night(state: WorldState, choice_id: String, grain_before: int) -> String:
	var story := ""
	var aid := ""
	var grain_to_save := 1
	var order_gain := 2
	match str(state.facts.get("fever_recovery", "")):
		"well_watch":
			aid = "well_crews"
			grain_to_save = 2
			story = "У красильни лекарь показал караульным верхний колодец. Воду оттуда до сих пор носили по дворам. Ночью по той же дороге стали подавать вёдра к складу."
		"bread_rosters":
			aid = "bread_neighbors"
			story = "У склада Лада узнала дочь носильщика. Девочка разбудила соседей, чьи двери прежде показала ей сама Лада. Они пришли за мешками, пока возчики спорили с караулом, и отнесли зерно на верхнюю улицу."
		"reopen_trade":
			aid = "gate_register"
			order_gain = 1
			story = "На грузовом посту писарь узнал обычных возчиков по книге. Один остался у него и показал караулу, какие телеги приехали после закрытия. Свои возы он отогнал от склада."
		_:
			return ""
	state.facts["river_night_help"] = aid
	if choice_id == "border":
		var grain_now := int(state.resources["grain"])
		var saved := clampi(grain_before - grain_now, 0, grain_to_save)
		state.resources["grain"] = grain_now + saved
		if saved > 0:
			story += " Когда пересчитали потери, в амбаре нашли ещё %s." % ("две меры" if saved == 2 else "одну меру")
	else:
		state.public_order = mini(100, state.public_order + order_gain)
	return "\n\n" + story

func can_choose(state: WorldState, event_id: String, choice_id: String) -> bool:
	if state.calendar.is_demo_complete() or not state.can_govern() or event_id not in available_events(state.calendar.cycle):
		return false
	if not (definition(event_id).get("choices", {}) as Dictionary).has(choice_id):
		return false
	return state.state_treasury >= choice_gold_cost(event_id, choice_id) and int(state.resources.get("grain", 0)) >= choice_grain_cost(event_id, choice_id)

func choice_grain_cost(event_id: String, choice_id: String) -> int:
	match "%s:%s" % [event_id, choice_id]:
		"rural_repair:public_receipts": return RURAL_GRAIN_SHARE
		"fever_recovery:bread_rosters": return 4
		"north_shelter:public_house": return 2
	return 0

func choice_gold_cost(event_id: String, choice_id: String) -> int:
	match "%s:%s" % [event_id, choice_id]:
		"grain_debt_hearing:villages": return 4
		"granary_roof:repair": return 5
		"smiths_dispute:pay": return 8
		"scout_report:fortify": return 12
		"fever_outbreak:quarantine", "fathers_ledger:continue_scheme": return 6
		"fever_outbreak:clinics": return 10
		"tikhon_pump:field_test": return 3
		"tikhon_pump:workshop": return 8
	return 0

func _can_compare_east_gate_log(state: WorldState) -> bool:
	return state.facts.get("bridge_gate_log_copied", false) and state.facts.get("bridge_testimony") == "public"

func _grain_warehouse_discovery(state: WorldState) -> String:
	var witness: Dictionary = resolved.get("east_gate_witness", {})
	var meeting: Dictionary = resolved.get("savva_at_chapel", {})
	if witness.get("choice") not in ["seal", "public"] or meeting.get("choice") not in ["meet", "safe_passage"]:
		return ""
	if state.facts.get("bridge_gate_log_matched", false) and _can_compare_east_gate_log(state):
		return "По выписке Дарена и показанию Самуила Марек нашёл ту же телегу в складской книге. Бирки на оставшихся мешках совпали с накладной."
	if witness.get("choice") == "seal" and state.facts.get("bridge_witness_refuge") == "safe_house":
		return "Марек взял из показания Самуила приметы телеги. Савва нашёл её в своём списке и указал на помету склада. При проверке бирок Марек не назвал хозяину имени возчика."
	return "В списке Саввы помета речного склада стояла рядом с телегой, которую описал Самуил. Марек приехал туда. Бирки на мешках совпали с накладной."

func _savva_corroboration(state: WorldState, choice_id: String) -> String:
	var result := ""
	if state.facts.get("marek_copy_saved", false):
		state.facts["second_seal_order_proof"] = true
		var source := "номера, которые Савва назвал по памяти" if choice_id == "arrest" else "номера из списка Саввы"
		result += "\n\nМарек проверил %s по копии реестра. Два номера в книге принадлежат обычным пропускам. Канцелярия таких распоряжений под ними не выдавала." % source
	if choice_id == "arrest":
		return result
	var witness: Dictionary = resolved.get("east_gate_witness", {})
	var heard_samuil: bool = witness.get("choice") in ["seal", "public"]
	if witness.get("choice") == "public" and _can_compare_east_gate_log(state):
		state.facts["bridge_gate_log_matched"] = true
		state.facts["second_seal_order_proof"] = true
		result += "\n\nВ списке Саввы под одним номером стоит выдача зерна. В выписке из книги ворот под ним пропуск телеги Самуила. «Вот откуда взяли номер, — говорит Марек. — Теперь надо выяснить, кто принёс караулу другую бумагу»."
	elif witness.get("choice") == "seal" and state.facts.get("bridge_testimony") == "sealed":
		state.facts["second_seal_order_proof"] = true
		result += "\n\nМарек прочёл Савве приметы телеги из закрытого показания, не называя свидетеля. В списке нашёлся тот же груз и тот же караульный пост, уже с другим распоряжением. «Эту строку я переписал», — сказал Савва. Марек сверил её с накладной и записал, какое распоряжение подменили. Кто поручил принять груз, ещё предстоит выяснить."
	if heard_samuil:
		result += "\n\nСавва показал помету у строки с телегой. «Так у нас обозначают двор мельника у реки». Марек записал адрес. Сколько зерна там осталось, он узнает на складе."
	elif not state.facts.get("marek_copy_saved", false):
		result += "\n\nМарек оставил список у себя. Он попробует проверить номера по записям караула. Пока у него только один рассказ о том, кто пользовался печатью."
	return result

func choose(state: WorldState, event_id: String, choice_id: String) -> bool:
	if not can_choose(state, event_id, choice_id):
		return false
	var presented := contextual_definition(state, event_id)
	if event_id == "night_of_second_seal" and not resolved.has("divided_command"):
		var missed := _neglect_consequence(state, "divided_command")
		resolved["divided_command"] = {"choice": "neglected", "cycle": state.calendar.cycle, "outcome": missed}
		_add_report(state.calendar.cycle, "Решение штаба опоздало", missed)
	var grain_before := int(state.resources["grain"])
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var outcome := _apply_choice(state, event_id, choice_id)
	if event_id == "night_of_second_seal":
		outcome += " " + _settle_northern_front(state, choice_id)
		outcome += _river_quarter_at_night(state, choice_id, grain_before)
		if choice_id == "expose" and _has_full_ledger(state):
			state.facts["ledger_disclosed_night"] = true
			outcome += "\n\nМарек прочёл записи из отцовской расходной книги. Именами тех, кто давал показания под печатью, он не поделился."
			if state.facts.get("fathers_ledger") == "network_reactivated":
				state.public_order = maxi(0, state.public_order - 2)
				state.facts["renewed_payment_disclosed"] = true
				outcome += " Когда Марек дошёл до свежей расписки с вашей подписью, кто-то у весов спросил: «Это уже после похорон?» Пришлось ответить, что да. С переправы больше не присылали обещанных лодок."
	if event_id == "granary_roof" and not COURT_AUTHORITY.is_present(state, "granary_keeper"):
		outcome = outcome.replace("Марта нашла", "Писец нашёл").replace("Марта подняла", "Писец поднял").replace("Марта вывела", "Писец вывел").replace("Марта отправила", "Писец отправил")
	if event_id == "savva_at_chapel":
		state.facts["savva_named_vardan"] = true
		outcome += _savva_corroboration(state, choice_id)
	state.add_fatigue(DECISION_FATIGUE)
	var record := {"choice": choice_id, "cycle": state.calendar.cycle, "outcome": outcome,
		"title": presented["title"], "choice_title": presented["choices"][choice_id]}
	var reactions := POLITICAL_BRIEF.reactions_since(state, reactions_before)
	if not reactions.is_empty():
		record["reactions"] = reactions
	resolved[event_id] = record
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "story_event_resolved", "event": event_id, "choice": choice_id})
	return true

func _apply_choice(state: WorldState, event_id: String, choice_id: String) -> String:
	match "%s:%s" % [event_id, choice_id]:
		"north_shelter:public_house":
			state.resources["grain"] = int(state.resources["grain"]) - choice_grain_cost(event_id, choice_id)
			return "Лада взяла хлеб на первые дни и послала за ключами. Она откроет гостевой двор для тех, кому выдадут пропуск, а для остальных приготовит кров снаружи."
		"north_shelter:parish_hosts":
			return "Старосты передали Ладе адреса и пошли за телегами. Она раздаст по копии списка, чтобы семьи знали, как найти друг друга."
		"northern_terms:joint_ledger", "northern_terms:sealed_manifests", "northern_terms:refused_access":
			return _set_northern_terms(state, choice_id)
		"north_gate_relief:families":
			state.facts["north_gate_relief"] = "families"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 4, "Семьи с северной дороги приняли в городе до досмотра обоза.")
			return "Староста назвал дворы, откуда пришли люди. Писарь занёс семьи в книгу, а Лада отвела их в пустой двор у храма. Возчиков оставили у ворот до второй смены, чтобы осмотреть муку при двух свидетелях."
		"north_gate_relief:cargo":
			state.facts["north_gate_relief"] = "cargo"
			state.resources["grain"] = int(state.resources["grain"]) + NORTH_GATE_FLOUR
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2, "Обоз прошёл первым. Семьи с северной дороги остались ждать у ворот.")
			return "Писарь сверил накладные, а в амбар приняли четыре меры муки. Семьи устроили под внешним навесом. Староста просит привести новую смену до темноты: люди боятся, что их снова оставят ждать."
		"fever_recovery:well_watch":
			return "Лекарь попросил провести его по больным дворам. Работники амбара понесли воду туда, где велено пока закрыть колодцы."
		"fever_recovery:bread_rosters":
			state.resources["grain"] = int(state.resources["grain"]) - choice_grain_cost(event_id, choice_id)
			return "В амбаре отмерили зерно. Лада попросила записать адреса, где больные остались без заработка, и послала две телеги по дворам."
		"fever_recovery:reopen_trade":
			return "У грузовых ворот оставили один пост. Писарь будет записывать возчиков по именам и сверять груз. Лекари просят сообщать о каждом носильщике с жаром."
		"pump_charter:open_plans":
			state.facts["pump_charter"] = "open_plans"
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Местные мастера получили право ремонтировать и повторять насос.")
			return "Тихон оставил копии чертежа у двух мастеров. У действующего насоса они вместе заменили клапан. Теперь соседние дворы могут заказать свой насос без разрешения цехового старшины."
		"pump_charter:guild_license":
			state.facts["pump_charter"] = "guild_license"
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 3, "Цех получил право на сборку насоса и обязался платить казне.")
			return "Старшина подписал договор и назначил мастера на ремонт действующего насоса. За исключительное право на сборку цех будет платить при каждом месячном расчёте."
		"rural_repair:public_receipts":
			state.resources["grain"] = int(state.resources["grain"]) - choice_grain_cost(event_id, choice_id)
			state.facts["rural_repair"] = "public_receipts"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 4, "Старосты получили зерно из княжеского запаса и копию ведомости.")
			return "При Ладе взвесили три меры из княжеского запаса. Гаврила отвёз их дворам из своего списка и вывесил ведомость у мельницы. Теперь каждый получатель может сверить свою долю."
		"rural_repair:winter_credit":
			state.facts["rural_repair"] = "winter_credit"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 1, "У дворов есть подписанная грамота на первую осеннюю выдачу.")
			return "Марек вписал дворы первыми на осеннюю выдачу. Лада и Гаврила расписались при свидетелях. Мешки пока не отмеряли.\n\nЛада задержалась у двери. «Если хочешь, отложим до трёх мер в отдельный ларь. Тогда их не потратят из общего запаса до осени»."
		"grain_debt_hearing:split", "grain_debt_hearing:villages", "grain_debt_hearing:creditor":
			return _settle_grain_debt(state, choice_id)
		"grain_restitution:villages":
			return "Лада послала за телегами. Старосты распишутся после того, как взвесят зерно у себя. Мельник оставил расписку о долге в канцелярии."
		"grain_restitution:reserve":
			return "Марек велел отвезти мешки в княжеский амбар и записать их отдельной строкой общего запаса. Лада скажет Гавриле, куда ушло зерно. Даты выдачи для деревень в распоряжении нет."
		"grain_restitution:court":
			var hearing := "Слушание отложили до осени. Мешки будут хранить под печатью."
			if state.calendar.cycle + GRAIN_HEARING_PERIODS <= deadline_cycle("grain_debt_hearing"):
				hearing = "Судьи выслушают мельника и старост через %d периода." % GRAIN_HEARING_PERIODS
			return "Марек позвал судебного писца. Тот сверит бирки и опечатает мешки. Лада заберёт копию описи для старост.\n\n" + hearing
		"granary_roof:repair":
			state.state_treasury -= 5
			state.facts["granary_roof"] = "repaired"
			return "Плотники заменили доску, рабочие перенесли мешки с мокрой полки. Запас уцелел. Накладные зимнего обоза так и остались в кладовке."
		"granary_roof:inspect":
			state.facts["granary_roof"] = "inspecting"
			state.facts["bridge_receipt_found"] = true
			var source := "Перед смертью отец сказал, что настил моста сняли ещё в понедельник." if state.facts.get("father_warned_of_traitor", false) else "Из письма плотников Марек узнал, что настил сняли ещё в понедельник."
			var result := "Рабочие вынесли накладную зимнего обоза. По ней мешки приняли у Восточных ворот во вторник. В амбарной книге тем же днём записан проезд по мосту в Долинную область. %s На накладной подпись возчика Самуила. Его можно разыскать в городе. Над полками всё ещё капает." % source
			var comparison := state.opening_followup.register_winter_grain_check(state)
			if not comparison.is_empty():
				result += "\n\n" + comparison
			return result
		"granary_roof:relocate":
			var water_gate_repaired: bool = state.facts.get("forge_priorities") == "water_parts"
			state.resources["grain"] = maxi(0, int(state.resources["grain"]) - (0 if water_gate_repaired else 2))
			state.facts["granary_roof"] = "grain_relocated"
			if water_gate_repaired:
				return "Плотники подняли заслонку на новом креплении Глеба и спустили лишнюю воду. Дорога до частных складов осталась сухой, и все мешки доехали. Хозяева сами пересчитали груз. Теперь им известно, сколько зерна осталось у двора."
			if state.facts.get("forge_priorities") == "tools":
				return "Заслонку у плотины пока держит временный упор, и дорога у воды размокла. Марта вывела телеги в объезд. Два мешка рассыпались. Остальные пересчитали и приняли хозяева частных складов."
			return "Марта вывела обоз к трём частным складам. В пути лопнули два мешка. Остальные купцы пересчитали и убрали с телег. Уже к вечеру они прислали узнать, сколько зерна двор готов продать."
		"dead_prince_order:quiet":
			state.facts["second_seal_investigation"] = "quiet"
			state.facts["savva_family_watched"] = true
			return "Дарен оставил человека присмотреть за домом Саввы. Марек взял у ключника список тех, кто входил в кабинет отца. Караулам о пропаже печати пока не объявили."
		"dead_prince_order:public":
			state.facts["second_seal_investigation"] = "public"
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, -2, "Двор узнал, что от имени умершего князя продолжают выходить приказы.")
			return "Глашатай у ворот предупредил о пропавшей печати. Караул теперь сверяет каждый пропуск с книгой. К вечеру даже на рынке спрашивали, сколько ещё грамот вышло с отцовским оттиском."
		"dead_prince_order:guard":
			state.facts["second_seal_investigation"] = "guard_detained"
			state.public_order = maxi(0, state.public_order - 2)
			return "Дарен отстранил троих из смены. Старшего вывели последним. «Знак на грамоте был тот самый. Я видел его на обозах сотню раз». Новый караул задерживает даже обычные пропуска, пока не найдёт запись в книге."
		"east_gate_witness:seal":
			state.facts["bridge_testimony"] = "sealed"
			if state.facts.get("winter_convoy_method") == "family" and COURT_AUTHORITY.is_present(state, "sister"):
				state.facts["bridge_witness_refuge"] = "safe_house"
				return "Марек записал приметы человека у ворот и запечатал показание. Самуил забрал копию обещания о тайне. Лада отвела его с дочерью к мельничихе и договорилась, как передавать вызовы. «Я с утра должна была на работу», — сказала дочь. Лада осталась у двери, пока та писала записку хозяину."
			return "Самуил описал метку на своей телеге и человека, который встретил груз. «Кому он служит, я не видел и за других не отвечу». Марек записал именно эти слова. Возчик унёс копию обещания держать его имя в тайне до суда."
		"east_gate_witness:public":
			state.facts["bridge_testimony"] = "public"
			var guilds := state.factions["guilds"] as FactionState
			guilds.react(state.calendar.cycle, 2, "Возчик подтвердил разницу между княжеской книгой и реальной выдачей.")
			return "Самуил при старшинах подтвердил свою подпись. Марек прочёл номер накладной, а возчик описал того, кто забрал мешки. К вечеру хозяин снял Руту со смены. Самуил вернулся к писцу. «Моё имя пусть стоит. Её вычеркните. Она у ворот не была»."
		"east_gate_witness:refuse":
			state.facts["bridge_testimony"] = "document_only"
			var documents := "Марек оставил в папке накладную и выписку Дарена." if state.facts.get("bridge_gate_log_copied", false) else "Марек оставил в папке накладную."
			return "Самуил забрал шапку. «Хорошо. Скажу дочери, что на площади меня не позовут говорить». %s В бумагах есть дата и подпись, а кто принимал мешки, по ним пока не узнать." % documents
		"smiths_dispute:mediate":
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 3, "Князь лично выслушал спор ремесленников с казной.")
			(state.characters["zlata"] as CharacterState).remember(state.calendar.cycle, "first_commission", "Вы доверили ей независимо сверить счета оружейного двора и казны.", {"respect": 4, "trust": 2})
			state.facts["zlata_met"] = true
			state.facts["smith_payment_audit"] = true
			return "Ярина положила обе книги рядом при двух работниках. «По казне деньги ушли во вторник. А итоговый счёт мастер записал только в четверг». Она просит до завтра оставить у неё копии со всеми подписями."
		"smiths_dispute:pay":
			state.state_treasury -= 8
			state.resources["tools"] = int(state.resources.get("tools", 0)) + 4
			(state.characters["zlata"] as CharacterState).remember(state.calendar.cycle, "workmen_paid", "Вы предпочли немедленно заплатить работникам, не дожидаясь спора чиновников.", {"respect": 2})
			state.facts["zlata_met"] = true
			return "Кузнецы расписались за жалованье и снова разожгли горны. Радомиру выдали готовую часть заказа. Ярина отложила новую расписку к казначейской выписке. Ей ещё предстоит узнать, кто забрал первую выплату."
		"smiths_dispute:seize":
			state.resources["tools"] = int(state.resources.get("tools", 0)) + 5
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -8, "Княжеская стража изъяла товар из кузниц во время спора об оплате.")
			(state.characters["zlata"] as CharacterState).remember(state.calendar.cycle, "workshop_seizure", "Вы забрали заказ силой, пока рабочие требовали жалованье.", {"trust": -5, "resentment": 6})
			state.facts["zlata_met"] = true
			return "Стражники вывезли инструменты. Ярина попросила их оставить расписку, раз товар берут без хозяев. К вечеру в мастерских уже никто не работал. Владельцы пошли к Ярине, чтобы вместе решить, принимать ли новые заказы двора."
		"aglaia_letter:question":
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "first_audience", "Вы выслушали её и задержанную раздельно, не обещая освобождения.", {"respect": 3})
			state.facts["aglaia_met"] = true
			state.facts["aglaia_letter"] = "statements_compared"
			return "Милена показала на лестницу. «Он сунул лист мне в рукав и велел нести к воротам. Я не успела прочесть». Аглая видела лист на столе рядом с платой за комнату. Писец оставил две записи. Утром он спросит, откуда каждая смотрела."
		"aglaia_letter:deal":
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "private_deal", "Вы дали ей одну ночь самой найти человека, оставив свободу её работнице.", {"trust": 4, "respect": 2})
			state.facts["aglaia_met"] = true
			state.facts["aglaia_letter"] = "aglaia_searching"
			return "Дарен оставил письмо у себя и выпустил Милену. Аглая завернула ей хлеб в полотенце. «Теперь домой. Лиду я сама спрошу, она брала у гостя за комнату». Дарен велел передать ответ караульному на рассвете."
		"aglaia_letter:guard":
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "letter_case", "Вы передали ему письмо и полную власть вести допрос.", {"trust": 3, "respect": 2})
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "worker_imprisoned", "Вы отказались разговаривать и оставили её работницу у стражи.", {"trust": -4, "resentment": 4})
			state.facts["aglaia_met"] = true
			state.facts["aglaia_letter"] = "with_guard"
			return "Дарен забрал Милену с письмом. Аглая у двери спросила, можно ли передать ей ужин. Караульный велел прийти, когда кончится допрос. К вечеру постоянные гости Дома семи фонарей уже отменяли встречи с людьми двора."
		"milena_account:private":
			state.facts["milena_account"] = "voluntary"
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "milena_voluntary", "Судья пришёл к Милене без караула и дал ей самой решить, что сказать.", {"trust": 3, "resentment": -2})
			return "Судья пришёл один. Милена сама позвала Аглаю остаться. «Гость подал мне лист у лестницы и велел нести к воротам. Кто написал, не видела. Мне его из рук в руки дали уже сложенным». Судья прочёл ей запись и отменил вечерние явки."
		"milena_account:release":
			state.facts["milena_account"] = "closed"
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "milena_released", "Вы избавили Милену от вызовов, оставив письмо и прежнюю запись в деле.", {"trust": 2})
			return "Писарь вычеркнул Милену из списка вечерних явок. Аглая показала ей отметку судьи, и та впервые с допроса сама вышла за покупками. Письмо осталось у Дарена. Новых показаний в деле нет."
		"market_speech:listen":
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "market_listener", "Неизвестный ему человек выслушал речь до конца и не попытался её сорвать.", {"respect": 2})
			state.facts["miron_met_in_disguise"] = true
			if state.facts.get("miron_hearing_promised", false):
				(state.factions["rural"] as FactionState).react(state.calendar.cycle, -1, "Трое просителей выступили на площади, но так и не поговорили с князем, хотя им обещали встречу.")
				return "Вы остались в толпе. Мирон дал слово всем троим, которых вы обещали выслушать. Одна женщина показала квитанцию за мешки, которых её двор так и не получил. Вы услышали каждую жалобу, но не назвали себя. Просители решили, что князь на площадь так и не пришёл."
			return "Вы встали в толпе. У весов женщина попросила Мирона прочесть, сколько зерна выдали её двору по книге. «Я с утра ждала у дороги. Ни одного мешка не получила». Мирон записал её имя. Вас он не узнал, и от двора ответа пока никто не услышал."
		"market_speech:answer":
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "public_answer", "Вы пришли на площадь и ответили перед толпой, не приказывая ему замолчать.", {"respect": 5, "trust": 2})
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 3, "Князь лично ответил на вопросы о пропавшем зерне.")
			state.facts["miron_public_debate"] = true
			var hearing := ""
			if state.facts.get("miron_hearing_promised", false):
				(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Князь сдержал слово и выслушал всех троих просителей от деревень при горожанах.")
				hearing = "Вы дали слово всем троим. Каждый сам рассказал, сколько зерна ждал его двор и сколько привезли. Марек записал три показания, пока Мирон держал для него под рукой расписки.\n\n"
			match str(state.facts.get("lowland_register", "")):
				"open":
					return hearing + "Мирон вслух прочёл обе цифры с листа Лады. Староста в толпе подтвердил, что выдача была меньше. Мирон попросил назвать свидетелей для сверки. Лада ответила, что их имена передаст судьям."
				"sealed":
					return hearing + "Вы огласили числа из сверки Лады. Мирон попросил показать подписи. Марек поднял итоговый лист, а книгу с именами оставил закрытой. «После суда попрошу её ещё раз», — сказал Мирон и отпустил людей."
			if state.facts.get("second_seal_investigation") == "public":
				return hearing + "Вы рассказали о найденной грамоте и о том, что Марек проверяет книги. Мирон выслушал. «О границе гонец кричал через час. Почему о мешках людям приходится звать вас самим?»"
			return hearing + "Вы назвали деревни, за которые в амбаре есть расписки. Мирон дождался, пока Марек закончит читать. «А теперь назовите день, когда старосты смогут проверить недостачу»."
		"market_speech:disperse":
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "speech_dispersed", "Вы разогнали мирное собрание вместо ответа.", {"trust": -7, "resentment": 8, "grievance": 8})
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -7, "Стража разогнала людей, требовавших объяснить недостачу зерна.")
			state.public_order = maxi(0, state.public_order - 3)
			state.facts["miron_speech_dispersed"] = true
			var dispersal := "Стража освободила площадь. Мирон ушёл, так и не получив ответа о зерне."
			if state.facts.get("miron_hearing_promised", false):
				dispersal += " Двое из тех, кого вы обещали выслушать, ушли при виде стражи. Третий оставил жалобу на скамье. Ни одному не дали слова."
			return dispersal + " Вечером торговцы переписали его вопросы и разнесли по лавкам. «На площадь теперь нельзя, так будем читать здесь», — сказал один из них."
		"border_courier:scouts":
			state.facts["northern_scouts_sent"] = true
			return "Капитан проводил дозор до заставы. Они должны вернуться через два периода и привезти карту. Пока он просит не объявлять тревогу по одному донесению."
		"border_courier:envoy":
			state.facts["northern_envoy_sent"] = true
			return "Илва перечислила в грамоте места, где видели всадников. Посланник повёз её Отмару. Ждём возвращения через два периода. Войска пока остаются на своих местах."
		"border_courier:dismiss":
			(state.factions["military"] as FactionState).react(state.calendar.cycle, -4, "Сообщение пограничного гонца оставили без проверки.")
			return "Гонец забрал пустой футляр для ответа. У ворот часовой спросил, ждать ли подкрепления. «Мне велели только вернуться»."
		"border_consequence:inspect":
			state.facts["northern_posture"] = "personally_inspected"
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "frontier_ride", "Вы сами выехали проверить слова пограничников вместо нового спора в совете.", {"respect": 4})
			return "На дороге вам показали стоянку и глубокие следы телег к северу. Вы подписали свой отчёт прямо в караульной, а пограничники вернулись на посты. В столицу теперь пойдёт донесение с вашей подписью."
		"border_consequence:local_watch":
			state.facts["northern_posture"] = "local_watch"
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Пограничным старостам доверили защищать дороги и подавать сигнал столице.")
			return "Старосты расписались за оружие и договорились с заставой, кто подаёт первый сигнал. Один спросил, когда оружие возвращать. В приказе срока нет."
		"border_consequence:reopen_talks":
			state.facts["northern_posture"] = "mutual_inspection_offered"
			return "Илва отправила новую грамоту. «Мы готовы показать свои склады в тот же день, что и вы». Ответ ждут через два периода. Марек оставил у себя копию предложения."
		"scout_report:fortify":
			state.state_treasury -= 12
			state.facts["northern_posture"] = "fortified"
			state.army.begin_border_battle("fortified")
			state.army.supplies += state.technology.campaign_supply_bonus()
			return "Радомир вывел войско к дальней переправе. Плотники взялись за заграждения. С другого берега уже видно, где встал гарнизон."
		"scout_report:parley":
			state.facts["northern_posture"] = "parley"
			return "Илва отправила посланника с предложением встретиться у переправы. Он вернётся с ответом через два периода. Пока Радомир держит отряд на нашей стороне дороги."
		"scout_report:trap":
			state.facts["northern_posture"] = "ambush"
			state.army.begin_border_battle("ambush")
			state.army.supplies += state.technology.campaign_supply_bonus()
			(state.factions["military"] as FactionState).react(state.calendar.cycle, 3, "Князь доверил войску подготовку скрытой обороны переправы.")
			return "На переправе осталась обычная смена. Радомир отвёл дружину с дороги под прикрытие леса. Он ждёт сигнала от заставы."
		"savva_at_chapel:meet":
			state.facts["savva_fate"] = "protected_witness"
			state.facts["second_seal_holder"] = "vardan"
			(state.characters["savva"] as CharacterState).remember(state.calendar.cycle, "chapel_meeting", "Вы пришли выслушать его и не отдали городской страже.", {"trust": 8, "respect": 3})
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "hidden_cover", "Вы доверили ему незаметно прикрыть опасную встречу.", {"trust": 3})
			return "Савва сел на ступень. «Я взял печать, чтобы вывести брата. Вардан Речной при мне заплатил возчику. В последний раз я видел печать у Вардана. Где Илья после перевода, я не знаю».\n\nСавву ранили стрелой, и люди Радомира укрыли его. Пока лекарь перевязывал ему руку, он отдал Мареку список из сумки."
		"savva_at_chapel:arrest":
			state.facts["savva_fate"] = "in_guard_custody"
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "chapel_arrest", "Вы поручили ему взять похитителя печати живым.", {"trust": 4, "respect": 2})
			(state.characters["savva"] as CharacterState).remember(state.calendar.cycle, "chapel_arrest", "Вместо разговора вы прислали стражу.", {"trust": -8, "resentment": 5})
			return "Савва сдался Дарену у часовни. На пути к лошадям из темноты выстрелили. Один караульный погиб, а сумку с бумагами кто-то унёс.\n\nНа допросе Савва назвал Вардана Речного и повторил номера грамот по памяти. Дарен записал его слова. Списка у него нет."
		"savva_at_chapel:safe_passage":
			state.facts["savva_fate"] = "voluntary_witness"
			state.facts["second_seal_holder"] = "vardan"
			(state.characters["savva"] as CharacterState).remember(state.calendar.cycle, "safe_passage", "Вы дали ему возможность явиться самому и отвечать без пытки.", {"trust": 10, "respect": 5})
			var account := "Савва предъявил вашу гарантию у ворот. Марек принял его без караула. Савва положил на стол свой список и указал на два номера. «Вардан Речной заплатил возчику при мне. За перевод Ильи велел выписать ему эти две грамоты. Печать он забрал. Я с тех пор ни её, ни брата не видел»."
			var guest_alias := str(state.facts.get("aglaia_guest_alias", ""))
			if not guest_alias.is_empty() and resolved.get("aglaia_letter", {}).get("choice") == "deal":
				state.facts["aglaia_alias_match"] = true
				account += "\n\nНа краю списка Марек нашёл имя, которое передала Аглая. За один из возов расписался %s. Савва человека, который поставил подпись, не видел." % guest_alias
			return account
		"fever_outbreak:quarantine":
			state.state_treasury -= 6
			state.public_health = mini(100, state.public_health + 2)
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2, "Стража перекрыла больной квартал вместе со здоровыми семьями.")
			state.facts["fever_policy"] = "quarantine"
			if state.facts.get("temple_food_line") == "open_pots":
				state.public_order = mini(100, state.public_order + 2)
				return "У заставы Лука выпросил проход для людей с котлами. Он водит их по дворам, в том числе по тем, которых нет в приходской книге. Когда пустые котлы вынесли обратно, у ворот уже ждали лавочники: им тоже нужно знать, сколько продержат улицу закрытой."
			return "Караульные поставили заграждение до рассвета. В первые дни заболевших за ним стало меньше. Когда пришёл Марек, с той стороны через доски протянули записку. «У матери жар. Лекаря тоже развернули. Кому нам сказать, чтобы его пустили?»"
		"fever_outbreak:clinics":
			state.state_treasury -= 10
			var treatment := 8 if state.council.medicine_skill() >= 3 else 3
			state.public_health = mini(100, state.public_health + treatment)
			state.facts["fever_policy"] = "clinics"
			return "У первых коек уже лежат больные. %s" % ("Старший лекарь велел записывать, когда у кого начался жар. «Тех, кто ещё ходит, утром осмотрим отдельно. На этих двоих оставьте человека до рассвета»." if treatment > 3 else "Двое помощников у двери спорят, куда нести следующего больного. Пока они ищут старшего лекаря, в дальней комнате некому подать воду.")
		"fever_outbreak:home_visits":
			state.public_health = maxi(0, state.public_health - 4)
			state.facts["fever_policy"] = "home_visits"
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -2, "После объявления о горячке больных носильщиков оставили дома. У причала задержались грузы.")
			return "Старосты записали адреса. Лекарь первым пошёл к носильщику, а сосед остался у его двери на ночь. Койки в складе не открыли, и до дальних дворов лекарь добрался только утром. У причала ждут две барки: больных грузчиков оставили дома, а сменить их пока некем."
		"fever_outbreak:conceal":
			state.public_health = maxi(0, state.public_health - 9)
			state.facts["fever_policy"] = "concealed"
			return "Рынок открыли по звонку. Через несколько дней пекарь с верхней улицы пришёл просить лекаря для жены. Он в речном квартале не бывал. Она забирала муку у возчиков, которым велели работать как обычно."
		"family_warning:evacuate":
			state.facts["family_security"] = "country_cloister"
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "children_evacuated", "Вы поставили безопасность детей выше видимости спокойствия во дворце.", {"trust": 4, "affection": 2})
			return "У ворот Адела пересчитала детские плащи и подозвала Ладу. «Если он будет писать, ты знаешь, куда. Детям я сказала, что едем к обедне. Дальше объясню сама». Во дворце уже спрашивают, отчего Всеволод пропустил обычный урок."
		"family_warning:double_guard":
			state.facts["family_security"] = "new_guard"
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "palace_guard_replaced", "Вы потребовали заменить его людей во внутренних покоях после провала охраны.", {"respect": -2, "resentment": 3})
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "family_guarded", "Вы оставили семью рядом, но полностью сменили внутреннюю охрану.", {"trust": 2})
			return "Дарен сменил караул прямо во дворе. Один из отстранённых выложил из карманов северное серебро. «В карты выиграл, спросите денщика». Всеволод дождался, пока во дворе стихнут голоса, и спросил, кто теперь будет стоять у его двери."
		"family_warning:bait":
			state.facts["family_security"] = "child_bait"
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "son_used_as_bait", "Вы сознательно оставили сына приманкой для человека, проникшего во дворец.", {"trust": -10, "affection": -5, "resentment": 7})
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "nursery_trap", "Вы позволили ему устроить ловушку во внутренних покоях.", {"trust": 3})
			return "Ночью у детской Дарен задержал дворцовую прачку. Она пришла за воском. «Мне велел человек с пристани. У Вардана мой сын на лодках, так он сказал, что мальчика выгонят, если я приду без воска». Дарен записал её слова, но пока не знает, кто её послал.\n\nАдела дождалась, пока прачку уведут. «Всеволод спросил, надо ли ему и завтра делать вид, что он спит. Ответь ему сам»."
		"tikhon_pump:field_test":
			state.state_treasury -= 3
			state.facts["tikhon_pump"] = "field_tested"
			var inventor := state.characters["tikhon"] as CharacterState
			var prepared := bool(state.facts.get("tikhon_trial_prepared", false))
			var reluctant := inventor.trust < 0
			var health_gain := 1 if reluctant else 3
			var mapped_wells: bool = state.facts.get("fever_recovery") == "well_watch"
			if prepared:
				health_gain = 5
			elif mapped_wells and not reluctant:
				health_gain = 4
			state.public_health = mini(100, state.public_health + health_gain)
			inventor.remember(state.calendar.cycle, "first_trial", "Вы дали ему людей и позволили проверить несовершенную машину там, где она нужна.", {"trust": 5, "respect": 4})
			if prepared:
				return "Когда насос заклинило, лекари остановили подачу и проверили оба ведра, как договорились в школе. Тихон исправил забор воды до открытия бака, и к вечеру чистой воды хватило и на соседний двор."
			if reluctant:
				return "Тихон привёз насос по приказу, но не стал спорить, когда помощники поставили забор слишком низко. Лекари вовремя заметили грязь. Насос переставили, однако большую часть дня вода так и не поступала."
			if mapped_wells:
				return "Лекари привели Тихона туда, где после обхода закрыли колодец. Пока он менял клапан, воду привезли с верхней улицы. К вечеру из насоса брали воду уже два двора."
			return "За первый день насос дважды заклинило, зато вода в верхнем баке осталась чистой. Тихон сам признал поломки и предложил заменить кожаные клапаны; лекари просят продолжить наблюдение."
		"tikhon_pump:workshop":
			state.state_treasury -= 8
			state.facts["tikhon_pump"] = "workshop_funded"
			(state.characters["tikhon"] as CharacterState).remember(state.calendar.cycle, "own_workshop", "Вы дали ему мастерскую и время исправить машину до публичного испытания.", {"trust": 7, "respect": 5})
			return "Тихон получил ключ от литейной и трёх подмастерьев. «Месяц. Если зайдёте раньше, покажу дырку в трубе, она у меня уже отлично получается». До испытания Лада оставляет у красильни подвоз воды."
		"tikhon_pump:dismiss":
			state.facts["tikhon_pump"] = "dismissed"
			(state.characters["tikhon"] as CharacterState).remember(state.calendar.cycle, "machine_dismissed", "Вы отказались испытывать его насос и велели полагаться на лекарей.", {"trust": -5, "respect": -3, "resentment": 3})
			return "Тихон собирает листы, один поднимает с пола. «Этот мой. Загиб видите?» Он забирает чертежи. Лекари просят помощников носить воду и освобождать койки. Насос к реке так и не повезли."
		"fathers_ledger:publish":
			state.facts["fathers_ledger"] = "published"
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "ledger_disclosed", "Вы добровольно открыли суду доказательства тайных сделок собственной семьи.", {"respect": 8, "trust": 5})
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, -7, "Князь открыл суду тайные платежи прежнего правителя и влиятельных домов.")
			return "Судьи получили расходную книгу, Мирон прочёл первые записи на площади. Два знатных дома прислали своих людей просить закрытого заседания. Теперь старые выплаты можно разбирать при судьях. Чья рука стоит за нынешними приказами, книга сама по себе не объясняет."
		"fathers_ledger:inner_circle":
			state.facts["fathers_ledger"] = "inner_circle"
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "ledger_confidence", "Вы включили его в узкий круг, решающий судьбу старой сети.", {"trust": 4})
			if _family_away(state):
				return "Радомир остановил палец на знакомом имени. «С ним я у брода пил из одной фляги. Я тогда ещё удивлялся, почему он нас пропустил». Марек составляет список получателей. Аделину копию он запирает в столе: посыльный мог бы выдать, где она с детьми."
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "ledger_confidence", "Вы доверили ей опасную правду о наследии отца.", {"trust": 5})
			return "Адела положила рядом календарь речных пошлин. «На этих трёх датах Вардан ездил на север. Может, совпало. Вот эту проверьте первой». Радомир узнал в книге офицера, которого встречал на прошлой войне. Марек записал оба имени на отдельном листе."
		"fathers_ledger:continue_scheme":
			state.facts["fathers_ledger"] = "network_reactivated"
			state.state_treasury = maxi(0, state.state_treasury - 6)
			if COURT_AUTHORITY.is_present(state, "borin"):
				(state.characters["borin"] as CharacterState).remember(state.calendar.cycle, "secret_fund", "Вы поручили ему возобновить скрытые выплаты из старой книги.", {"trust": 5, "respect": 3})
			var clerk := "Борин" if COURT_AUTHORITY.is_present(state, "borin") else "Дежурный писец"
			return "%s отправил шесть монет старым путём. Перевозчик подтвердил, что снова будет держать лодки для княжеских людей, если его имя останется в тайне. Марек кладёт расписку рядом с отцовской книгой. В этот раз под расходом ваша подпись." % clerk
		"aglaia_invitation:attend":
			state.facts["aglaia_evening"] = "attended"
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "private_evening", "Вы приняли риск и пришли лично слушать людей Вардана.", {"trust": 5, "affection": 3})
			if _family_away(state):
				return "Управляющий Вардана за игрой велел соседу не уезжать до сигнала из Ардена: его ждёт обоз на севере. Аглая вывела вас через кухню. Утром Марек сообщил, что у двора уже знают, откуда вы ехали. Адела с детьми в отъезде."
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "night_absence", "Она узнала о вашем вечере в доме Аглаи от дворцовых слуг.", {"trust": -5, "resentment": 3})
			return "Управляющий Вардана за игрой проговорился: обоз на севере ждёт сигнала из Ардена. Аглая вывела вас через кухню. Утром Адела дождалась, пока дети выйдут. «Мне сказали, где ты был. Я хочу услышать от тебя, зачем»."
		"aglaia_invitation:agent":
			state.facts["aglaia_evening"] = "agent_sent"
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "agent_received", "Вы не пришли сами, но доверили ей принять вашего наблюдателя.", {"respect": 3})
			return "Посланник Марека расслышал за дверью слова про склад и звон колоколов. Когда спросил у купцов, с какого берега придёт обоз, один переставил стул подальше. Аглая велела гостю уйти через кухню. «Хватит. Теперь они запомнили его в лицо»."
		"aglaia_invitation:decline":
			state.facts["aglaia_evening"] = "family_evening"
			(state.characters["aglaia"] as CharacterState).remember(state.calendar.cycle, "invitation_declined", "Вы прямо отказались от личного визита, не пытаясь использовать её дом.", {"respect": 2})
			if str(state.facts.get("family_security", "")) in ["country_cloister", "breached"]:
				(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "letter_to_family", "Вместо визита к Аглае вы написали ей и детям.", {"trust": 2})
				return "Вы отказались от вечера и написали Аделе и детям. Письмо оставили у сестры: ей известен безопасный путь передачи. Люди Вардана тем временем закончили встречу без ваших свидетелей."
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "family_evening", "Вы остались дома и выслушали её после ужина.", {"trust": 4, "affection": 4})
			return "Всеволод оставил вам место за столом. После ужина Адела попросила задержаться: «Он мне рассказал, что слуга спрашивал его, когда меняются караульные. Я хочу, чтобы ты сам с ним поговорил». В доме Аглаи людей Вардана в этот вечер никто от вас не слышал."
		"vardan_offer:accept":
			state.facts["vardan_stance"] = "inside_council"
			state.facts["second_seal_custody"] = "crown"
			state.facts.erase("second_seal_holder")
			(state.characters["vardan"] as CharacterState).remember(state.calendar.cycle, "council_bargain", "Вы дали ему место в совете и обещали не преследовать лодочников за прежние перевозки.", {"respect": 8, "trust": 3})
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, "vardan_accepted", "Вы дали Вардану место в совете. Я всё ещё хочу знать, как к нему попала печать.", {"trust": -7, "resentment": 5})
			var handover := "Вардан передал печать Мареку при свидетелях и получил место в совете. Марек записал ваше обещание не преследовать лодочников за прежние рейсы. Дарен отправил на причал смену проверять новые накладные. "
			if state.facts.has("vardan_relief_leverage"):
				return handover + "Гаврила принёс новому советнику просьбу о следующем грузе. «Я с ним уже возил, — объяснил он вашему писцу. — Мне к нему проще»."
			return handover + "У пристани лодочники оставили телеги пустыми. К вечеру у нового советника уже ждали трое просителей. Один весь день стоял у вашей двери и теперь говорит, что здесь ему ответят быстрее."
		"vardan_offer:counterfeit":
			state.facts["vardan_stance"] = "false_bargain"
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "vardan_trap", "Вы доверили ему тайную подготовку задержания Вардана.", {"trust": 4})
			return "Вардан через посыльного назначил встречу. Дарен дождался, пока тот уйдёт. «Я его возьму, если будет основание держать. До встречи сведите меня с тем, кто слышал про обоз, или дайте судье бумаги по поддельным приказам»."
		"vardan_offer:refuse":
			state.facts["vardan_stance"] = "open_enemy"
			(state.characters["vardan"] as CharacterState).remember(state.calendar.cycle, "declared_enemy", "Вы отвергли сделку и публично назвали его врагом княжества.", {"resentment": 10, "grievance": 10})
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "vardan_refused", "Вы отказались узаконить власть Вардана ценой прекращения кризиса.", {"respect": 3})
			var result := "Глашатай назвал Вардана врагом княжества. Дарен прислал с пристани записку. «Ключи у меня. Вардановы люди ушли до караула»."
			if state.facts.has("vardan_relief_leverage"):
				result += " Гаврила пришёл к Ладе: «Весной мне отвечали его лодочники. Кому теперь писать, если снова останемся без муки?»"
			if _savva_can_testify(state):
				result += " Савва дожидается, пока Марек прочтёт записку. «Значит, про Илью он больше ничего не скажет. Вы позовите меня, когда надо будет говорить о печати. Только скажите заранее»."
			return result
		"divided_command:radomir":
			state.facts["command_structure"] = "military"
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "supreme_command", "Вы подчинили ему и войско, и городскую стражу на время угрозы.", {"trust": 5, "respect": 4})
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "command_removed", "Вы передали его стражу военному командиру, не знающему городских связей.", {"trust": -5, "resentment": 5})
			return "Радомир разослал один приказ и один пароль всем постам. Дарен передал воеводе список смен. «Мои люди ваши приказы выполнят. А кто на какой улице прячет груз, теперь спрашивайте у них сами»."
		"divided_command:daren":
			state.facts["command_structure"] = "split"
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "capital_command", "Вы сохранили за ним самостоятельное командование городской стражей.", {"trust": 4, "respect": 3})
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "split_command", "Вы оставили ему войско и границу, но не дали власти над столицей.", {"respect": 2})
			return "Дарен забрал книгу городских постов, Радомир свернул карту дорог. У двери Дарен оглянулся. «Если мне понадобятся ваши люди у ворот, я посылаю к вам или к князю?» Посыльным велели везти такие просьбы во дворец."
		"divided_command:joint":
			state.facts["command_structure"] = "joint"
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "joint_staff", "Вы заставили его сверять общие приказы с городской стражей.", {"respect": 2})
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "joint_staff", "Вы дали ему равную подпись в совместном штабе.", {"respect": 3, "trust": 2})
			return "Первый посыльный дождался подписей обоих и повёз к воротам один приказ. Дарен придержал его у двери. «Если в следующий раз будет только одна подпись, верни бумагу. Хоть я сам тебе её дам»."
		"night_of_second_seal:capital":
			state.facts["second_seal_crisis"] = "capital_held"
			state.public_order = mini(100, state.public_order + 4)
			(state.characters["radomir"] as CharacterState).remember(state.calendar.cycle, "border_command", "Вы доверили ему самостоятельно удержать северную границу, пока спасали столицу.", {"trust": 6, "respect": 4})
			if bool(state.facts.get("radomir_handover_ready", false)):
				return "К рассвету склады отбиты. Связные Радомира предупредили обоз на северной дороге. Возчики успели вывести груз под прикрытие гарнизона."
			if state.facts.get("market_watch") == "inspectors":
				return "Вечерняя смена Дарена остановила первые телеги у рынка и вернула зерно под охрану. Радомир держит северные ворота, пока городская стража проверяет склады."
			return "К рассвету склады отбиты. Смотритель оставил Мареку грамоту, по которой его смене велели уйти. Пока вы возвращали караулы на посты, Радомир удерживал городские ворота без новых подкреплений."
		"night_of_second_seal:border":
			state.facts["second_seal_crisis"] = "border_held"
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "capital_command", "Вы доверили ему охрану столицы, пока сами отправились к воротам.", {"trust": 6, "respect": 5})
			if bool(state.facts.get("radomir_handover_ready", false)):
				state.resources["grain"] = maxi(0, int(state.resources.get("grain", 0)) - 4)
				return "Северный обоз остановлен у ворот. Один из связных Радомира успел предупредить Дарена о поддельном приказе. Прежде чем загорелся речной склад, стража успела вывезти большую часть зерна."
			if state.facts.get("command_structure") == "joint" or state.facts.get("aglaia_evening") in ["attended", "agent_sent"]:
				state.resources["grain"] = maxi(0, int(state.resources.get("grain", 0)) - 7)
				if state.facts.get("command_structure") == "joint":
					return "Пока вы удерживали ворота, общий штаб остановил подмену караула: в спорной грамоте не оказалось подписи Дарена. Один склад всё же загорелся, соседний успели отстоять."
				return "Сведения из дома Аглаи пригодились. Когда зазвонили колокола, Дарен уже ждал телеги у склада и вернул часть увезённых мешков. Городские ворота остались закрыты для чужого обоза."
			state.resources["grain"] = maxi(0, int(state.resources.get("grain", 0)) - 10)
			return "Ваше появление остановило колебание гарнизона, и северный обоз не прошёл ворота. Дарен удержал дворец, но заговорщики сожгли речной склад и увели часть зерна."
		"night_of_second_seal:expose":
			state.facts["second_seal_crisis"] = "false_orders_rejected"
			if bool(state.facts.get("miron_public_witnesses", false)):
				state.public_order = mini(100, state.public_order + 8)
				return "Мирон привёл на площадь двух цеховых старшин. Они показали, какие распоряжения получали раньше, и при всех сверили их с ночными приказами. Даже те, кто не поверил княжескому глашатаю, отнесли ложные грамоты старшинам и оставили склады под охраной."
			var miron := state.characters["miron"] as CharacterState
			var miron_support := miron.respect >= 8 and miron.grievance < 8
			if miron_support:
				state.public_order = mini(100, state.public_order + 8)
				if not _has_full_ledger(state):
					return "Мирон потребовал принести ночные грамоты на площадь. Горожане сравнили их с теми, что получали накануне, и цеховые старшины вернули охрану на склады. Об отцовских выплатах Мирон пока просит говорить только то, что подтверждается уцелевшими листами."
				return "Мирон показал на грамоту, которую возчики принесли к складу. «До рассвета ни одна телега по ней не уедет. Пойдите и сами скажите своим людям». Старшины разошлись по складам, и караул остался на месте."
			if bool(state.facts.get("second_seal_order_proof", false)):
				state.public_order = mini(100, state.public_order + 2)
				var account := "Марек показал старшинам, как однажды подменили грамоту с настоящим номером. Старшины попросили караул остаться у складов до проверки ночных бумаг."
				if state.facts.get("marek_copy_saved", false):
					account += " Получатель ночного приказа оставил грамоту Мареку. У того сохранилась копия реестра, по которой можно её проверить."
				return account + " О старых платежах княжеского дома спорят до утра."
			if state.facts.get("market_watch") == "neighbors":
				state.public_order = mini(100, state.public_order + 2)
				return "Лавочники привели на площадь знакомого возчика. Он показал грамоту, полученную уже после закрытия склада. Старшины велели подождать со всеми ночными вывозами до сверки. Спор о роли вашего отца продолжался до утра."
			state.public_order = maxi(0, state.public_order - 5)
			if not _has_full_ledger(state):
				return "Глашатай зачитал ночные грамоты и уцелевшие бумаги из архива. Часть горожан вернула караулу ключи, другие говорят, что без утраченных страниц им снова предлагают поверить на слово. Склады удержали, но площадь не разошлась до утра."
			return "Глашатай велел не исполнять ночные грамоты. Одни горожане вернули ключи караулу, другие подняли шум: «Когда князь сам велит, как мы отличим?» Телеги остались у складов. Площадь не разошлась до утра."
		"new_rule:law":
			state.facts["new_rule"] = "public_law"
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 3, "Цеховые старшины получили право сверять княжеские приказы с открытой книгой суда.")
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, -2, "Знатные дома просят защитить от огласки старые платежи, которые теперь могут проверить судьи.")
			var miron := state.characters["miron"] as CharacterState
			if miron.grievance >= 8 or miron.trust < 0:
				miron.remember(state.calendar.cycle, "public_registry", "Вы учредили открытые слушания. Он запросил место для свидетелей от рынка.", {"respect": 4})
				return "Марек открыл реестр при городских судьях. Отныне караул может сверить номер приказа и подпись. Мирон согласился привести свидетелей с рынка. «Я войду той же дверью, что и они. Ключ от книги пусть останется у судей»."
			miron.remember(state.calendar.cycle, "public_registry", "Вы согласились ограничить собственный приказ открытым реестром и судом.", {"trust": 8, "respect": 8})
			return "Марек открыл реестр при городских судьях. Первым туда внесли ваш приказ о самом реестре. Караул уже сверяет номер и подпись. Мирон отнёс старшинам первую копию. «Когда дойдёт до людей вашего отца, им пришлют такие же повестки, как всем остальным»."
		"new_rule:mercy":
			state.facts["new_rule"] = "conditional_amnesty"
			state.public_order = mini(100, state.public_order + 5)
			(state.factions["clergy"] as FactionState).react(state.calendar.cycle, 2, "Лука поддержал порядок, при котором исполнители могут прийти к судьям с показаниями и вернуть похищенное.")
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2, "Старосты просят записать, что вернули пострадавшим, и отдельно разобрать приказы зачинщиков.")
			return "Глашатай объявил условия. У исполнителей три дня, чтобы вернуть похищенное и назвать тех, кто их нанял. Первые люди уже пришли к судьям, Лука предложил их выслушать. Старосты ждут у дверей. «Пусть писец скажет, что вернули людям. А кто ответит за сам приказ?»"
		"new_rule:purge":
			state.facts["new_rule"] = "secret_purge"
			state.public_order = mini(100, state.public_order + 2)
			(state.characters["daren"] as CharacterState).remember(state.calendar.cycle, "secret_purge", "Вы дали ему право без открытого суда удалить подозрительных людей из дворца и служб.", {"trust": 7, "respect": 4})
			(state.characters["miron"] as CharacterState).remember(state.calendar.cycle, "secret_purge", "После победы вы заменили поддельные приказы закрытыми списками задержаний.", {"trust": -8, "grievance": 6})
			(state.factions["military"] as FactionState).react(state.calendar.cycle, -2, "Офицеры хотят узнать, почему двоих из их товарищей сняли со службы без открытого разбора.")
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -3, "Хозяева складов не могут узнать, на каком основании стража забрала их кладовщиков.")
			return "Дарен задержал подозреваемых писцов, кладовщиков и двух офицеров. Их сменили люди, которые исполняют распоряжения его канцелярии. Офицеры и хозяева складов просят показать, на каком основании забрали их людей. Списки остались у Дарена."
	return "Распоряжение принято. Его последствия станут понятны позже."

func _set_northern_terms(state: WorldState, choice_id: String) -> String:
	state.facts["northern_terms"] = choice_id
	var adjustment: int = {"joint_ledger": 4, "sealed_manifests": 2, "refused_access": -1}[choice_id]
	var standing := int(state.diplomacy.relations["north_march"])
	state.diplomacy.relations["north_march"] = clampi(standing + adjustment, -100, 100)
	match choice_id:
		"joint_ledger":
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -2, "Купцы недовольны, что обоим писцам видны имена получателей крупных грузов.")
			return "Илва дождалась первого обоза. Писцы подтвердили груз по двум половинам расколотой бирки, одну привёз возчик, другую прислал склад. Оба подписывают запись после осмотра. «Вес сошёлся, — сказал возчик. — Только зачем вы ему и имя покупателя назвали?»"
		"sealed_manifests":
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Договор о списках не требует предъявлять обеим сторонам купеческие накладные.")
			return "Послы обменялись первыми запечатанными списками. Писцы ведут каждый свою книгу и сверяют её с полученными именами. Перепроверять груз на другом берегу им не разрешено."
	(state.factions["military"] as FactionState).react(state.calendar.cycle, 2, "Пограничники сохранили право проверять обозы без участия чужих чиновников.")
	return "Илва передала, что чужих писцов не пустят. Обещание Отмара держать своё войско за переправой остаётся в силе. Дальше о возах докладывают только караулы со своего берега."

func _settle_grain_debt(state: WorldState, choice_id: String) -> String:
	state.facts["grain_debt_verdict"] = choice_id
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	match choice_id:
		"split":
			rural.react(state.calendar.cycle, 2, "Деревни получили три меры из старого обоза.")
			guilds.react(state.calendar.cycle, 1, "Хозяин склада принял три меры и подписал, что счёт за помол закрыт.")
			return "Судьи сняли печать. Мельник принял три меры и расписался, что счёт за помол закрыт. Гаврила забрал остальные три. «На всех не хватит. Сначала повезу тем, у кого уже пусто»."
		"villages":
			state.state_treasury -= choice_gold_cost("grain_debt_hearing", choice_id)
			rural.react(state.calendar.cycle, 4, "Старосты получили все шесть мер, которые нашли на складе.")
			guilds.react(state.calendar.cycle, 2, "Казна оплатила подтверждённую работу мельника.")
			return "Мельник получил четыре монеты из казны и вернул расписку о долге. Лада взвесила все шесть мер при старостах. Гаврила расписался за груз. Писарь внёс плату за помол и выдачу зерна в разные строки."
	rural.react(state.calendar.cycle, -4, "Весь груз отдали в счёт долга двора, а деревни остались без найденного зерна.")
	guilds.react(state.calendar.cycle, 3, "Двор заплатил зерном на условиях, на которые ссылался мельник.")
	var followup := "В следующем периоде Лада приведёт Гаврилу с просьбой о помощи из княжеского запаса."
	if state.calendar.cycle == deadline_cycle("grain_debt_hearing"):
		followup = "Летние выдачи заканчиваются. Княжеский запас Гаврила сможет попросить только осенью."
	return "Мельник получил все шесть мер и подтвердил при судье, что за помол ему больше ничего не должны. Старосты оставили возражение. Гаврила забрал копию решения. «Эту бумагу я дома покажу. Только хлеба в ней нет».\n\n" + followup

func outcome(event_id: String) -> String:
	return str((resolved.get(event_id, {}) as Dictionary).get("outcome", ""))

func to_data() -> Dictionary:
	return {"resolved": resolved.duplicate(true), "reports": reports.duplicate(true)}

func load_data(data: Dictionary) -> void:
	resolved = (data.get("resolved", {}) as Dictionary).duplicate(true)
	reports.assign(data.get("reports", []))
