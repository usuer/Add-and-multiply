extends RefCounted

const FORMS := {
	"gold": ["монета", "монеты", "монет", "монету"],
	"grain": ["мера зерна", "меры зерна", "мер зерна", "меру зерна"],
	"wood": ["ед. древесины", "ед. древесины", "ед. древесины", "ед. древесины"],
	"stone": ["ед. камня", "ед. камня", "ед. камня", "ед. камня"]
}

static func caption(requirements: Dictionary) -> String:
	var parts := PackedStringArray()
	for resource: String in FORMS:
		var amount := int(requirements.get(resource, 0))
		if amount > 0:
			parts.append(_quantity(resource, amount, false))
	return " · ".join(parts)

static func shortfall(requirements: Dictionary, available: Dictionary) -> String:
	var parts := PackedStringArray()
	for resource: String in FORMS:
		var amount := int(requirements.get(resource, 0))
		var missing := amount - int(available.get(resource, 0))
		if amount > 0 and missing > 0:
			parts.append(_quantity(resource, missing, true))
	return "" if parts.is_empty() else "Нужно ещё %s." % " и ".join(parts)

static func _quantity(resource: String, amount: int, accusative: bool) -> String:
	var form := 2
	if amount % 100 not in [11, 12, 13, 14]:
		match amount % 10:
			1: form = 3 if accusative else 0
			2, 3, 4: form = 1
	return "%d %s" % [amount, FORMS[resource][form]]
