class_name GrainCrisis
extends Resource

enum Stage { REPORTED, INVESTIGATING, FINDINGS_READY, RESOLVED }

const DELEGATES: Dictionary = {
	"steward": {
		"name": "Управляющий землями",
		"assignment": "Сверит, сколько зерна приняли и сколько выдали",
		"duration": 2,
		"finding": "В книгах амбара расходятся приход и выдача. Часть зерна исчезла ещё до неурожая."
	},
	"sister": {
		"name": "Лада, ваша сестра",
		"assignment": "Расспросит старост и жителей о запасах в деревнях",
		"duration": 2,
		"finding": "Несколько семей покинули деревни. Староста скрывает, насколько тяжело положение бедняков."
	},
	"captain": {
		"name": "Капитан гарнизона",
		"assignment": "Осмотрит мост, дороги и охрану склада",
		"duration": 1,
		"finding": "Плотники временно вернули настил, но разбитая дорога к мосту задержит обоз. Подъезд через мельницу суше. Охрана склада недостаточна."
	},
	"agent": {
		"name": "Агент тайной службы",
		"assignment": "Проследит, кто скупает зерно и куда его везут",
		"duration": 3,
		"finding": "Купцы скупали зерно через подставных людей и вывозили его ночью в соседнюю область."
	}
}

@export var stage: Stage = Stage.REPORTED
@export var delegate_id: String = ""
@export var assigned_cycle: int = 0
@export var due_cycle: int = 0
@export var findings: Array[String] = []

func assign(delegate: String, current_cycle: int) -> bool:
	if stage != Stage.REPORTED or not DELEGATES.has(delegate):
		return false
	delegate_id = delegate
	assigned_cycle = current_cycle
	due_cycle = current_cycle + int(DELEGATES[delegate]["duration"])
	stage = Stage.INVESTIGATING
	return true

func update(current_cycle: int) -> bool:
	if stage != Stage.INVESTIGATING or current_cycle < due_cycle:
		return false
	findings.append(str(DELEGATES[delegate_id]["finding"]))
	stage = Stage.FINDINGS_READY
	return true

func status_text(current_cycle: int) -> String:
	match stage:
		Stage.REPORTED:
			return "Старосты говорят, что в деревнях кончается зерно. Выберите, кому поручить проверку. Каждый начнёт со своей версии."
		Stage.INVESTIGATING:
			var delegate: Dictionary = DELEGATES.get(delegate_id, {})
			var name := str(delegate.get("name", "Назначенный помощник"))
			var remaining := due_cycle - current_cycle
			var wait := "Отчёт ещё не получен."
			if remaining == 1:
				wait = "Отчёт ожидается в следующем периоде."
			elif remaining > 1:
				wait = "Отчёт через %d периода." % remaining if remaining <= 4 else "Периодов до отчёта: %d." % remaining
			return "%s ведёт проверку. %s" % [name, wait]
		Stage.FINDINGS_READY:
			return findings.back()
		Stage.RESOLVED:
			return findings.back() if not findings.is_empty() else "Отчёт изучен."
	return ""

func to_data() -> Dictionary:
	return {
		"stage": int(stage), "delegate_id": delegate_id,
		"assigned_cycle": assigned_cycle, "due_cycle": due_cycle,
		"findings": findings.duplicate()
	}

func load_data(data: Dictionary) -> void:
	stage = clampi(int(data.get("stage", 0)), 0, Stage.size() - 1) as Stage
	delegate_id = str(data.get("delegate_id", ""))
	assigned_cycle = maxi(0, int(data.get("assigned_cycle", 0)))
	due_cycle = maxi(0, int(data.get("due_cycle", 0)))
	findings.assign(data.get("findings", []))

