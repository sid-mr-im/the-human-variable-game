extends RefCounted
const Session := preload("res://scripts/architect/archive_operation.gd")
const VERSION := 1


static func encode(session: Session, pose: Array) -> String:
	var payload := JSON.stringify({
		"version": VERSION, "operation": "last_transfer",
		"actions": session.actions, "pose": pose,
		"history": session.history(), "knowledge": session._knowledge,
		"actor": session.actor(), "ending": session.ending
	})
	return payload.sha256_text() + payload


static func decode(raw: String) -> Dictionary:
	if raw.length() > 32768 or raw.length() < 65:
		return {}
	var payload := raw.substr(64)
	if payload.sha256_text() != raw.left(64):
		return {}
	var data: Variant = JSON.parse_string(payload)
	if not data is Dictionary or data.get("version") != VERSION or data.get("operation") != "last_transfer":
		return {}
	var actions: Variant = data.get("actions")
	var pose: Variant = data.get("pose")
	if not actions is Array or actions.size() > 16 or not pose is Array or pose.size() != 4:
		return {}
	for number in pose:
		if not number is float or not is_finite(number) or absf(number) > 100:
			return {}
	if absf(pose[0]) > 6 or absf(pose[1]) > 8 or pose[3] < -1.02 or pose[3] > 0.52:
		return {}
	var candidate := Session.new()
	for action in actions:
		if not action is Array or action.size() != 2 or not action[0] is String:
			return {}
		var value: Variant = action[1]
		if action[0] == "execute":
			if not value is Array or value.size() != 3 or not value[0] is Array or not value[1] is String or not value[2] is String:
				return {}
			for lead in value[0]:
				if not lead is String:
					return {}
			if not candidate.execute(value[0],value[1],value[2]):
				return {}
		elif not value is String or not _apply(candidate,action[0],value):
			return {}
	if candidate.history() != data.get("history") or candidate._knowledge != data.get("knowledge"):
		return {}
	if candidate.actor() != data.get("actor") or candidate.ending != data.get("ending"):
		return {}
	return {"session":candidate,"pose":pose}


static func _apply(session: Session, command: String, id: String) -> bool:
	match command:
		"resolve_engineer": return session.resolve_engineer(id)
		"dispatch": return session.dispatch(id)
		"authorize_press": return session.authorize_press(id)
		"resolve_press": return session.resolve_press(id)
		"start_counsel": return session.start_counsel()
		"inspect_file": return session.inspect_file()
		"inspect_public_notice": return session.inspect_public_notice()
		"resolve_counsel": return session.resolve_counsel(id)
		"prepare_exit": return session.prepare_exit(id)
		"commit_broadcast": return session.commit_broadcast(id)
		"publish": return session.publish(id)
		"reveal": return session.reveal()
	return false
