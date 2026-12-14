extends RefCounted

func apply(data: Dictionary, choice: String, option: Dictionary):
	if data.choices.has(choice):
		return
	data.choices[choice] = option.id
	if choice == "order":
		data.traits[option.id] += 1
		data.progress.ep01 = "accepted"
	for key in option.get("trust", {}):
		data.trust[key] += option.trust[key]
	for flag in option.get("flags", []):
		data.flags[flag] = true

func matches(data: Dictionary, condition: Dictionary) -> bool:
	for field in condition:
		var parts := str(field).split(".")
		if data[parts[0]].get(parts[1]) != condition[field]:
			return false
	return true
