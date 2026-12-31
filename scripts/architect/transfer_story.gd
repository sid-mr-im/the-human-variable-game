extends RefCounted
## Actor-facing text reads only personal mail or published desk procedure.
const Session := preload("res://scripts/architect/archive_operation.gd")
const Book := Session.Book


static func interaction(s: Session, station: String) -> String:
	if s.actor()=="adrian":
		if station=="file":
			return "My copy of the routing order. The inquiry called it a malfunction. I advised him to settle before they could put him on the stand. He never forgave me."
		if station=="notice" and s.knows("adrian","notice"):
			return Book.ENGINEER[s.transfer].notice + "\n\n" + adrian(s)
		return "The transfer board is ahead. I need to see what the archive has put on record."
	var mara := s.stage == Session.Stage.ENGINEER
	match station:
		"phone":
			var mail := s.mail()
			return "No new messages." if mail.is_empty() else "\n\n".join(mail)
		"board":
			if mara:
				return "Final cart, 18:46. Leon’s on the lift. My signature sends the whole lot downstairs. A recount keeps the desk open."
			return Book.ENGINEER[s.transfer].notice
		"index":
			if mara and s.knows("mara","cut"):
				return "The two dispatch indexes agree up to the blackout. The second skips nine minutes. I can file both copies under my name."
		"shelf":
			if mara and s.knows("mara","shelf"):
				return "The handwritten 6B matches the transfer label. I can seal this one before the cart goes."
		"deck":
			if not mara:
				if not s.authorized_press.is_empty():
					return "Mara is waiting beside the deck. She’ll hear everything I hear." if s.authorized_press=="witness" else "The reel is threaded. The nine missing minutes start at the white mark."
				return "The deck is empty. Inez can clear a reel for me." if s.press_choices().size()>1 else "No reel loaded. " + Book.ENGINEER[s.transfer].notice
		"decision":
			if mara:
				var line := "Leon   /   “Seven o’clock train. Apparently that’s a scheduling preference.”"
				if s.knows("mara","cut"):
					line += "\nMara   /   “The new index skips nine minutes. I could file both.”"
				if s.knows("mara","shelf"):
					line += "\nMara   /   “Hold on. I need to check 6B.”"
				if s.knows("mara","invite"):
					line += "\nLeon   /   “Booth Four’s booked. You staying?”"
				return line
			var lines := {
				"file":"“There’s a hearing. If you sign in, both names go on the public file.”",
				"seal":"“A sealed reel came down. I need the original claim slip.”",
				"host":"“Mara’s waiting in Four. She asked for an index or a shelf reference.”",
				"hold":"“They’re counting again. Give me a shelf number and your press card.”",
				"leave":"“The cart’s downstairs. I’m sorry, Nia. I can’t bring it back.”"
			}
			if not s.authorized_press.is_empty():
				return "Inez   /   “It’s ready. Booth Four. Take your time.”"
			var personal := "Nia   /   “Seven years. I still hate seeing his name on that report.”"
			if s.knows("nia","slip"):
				personal = "Nia   /   “There are initials on the back. I’ll keep them off the record.”"
			elif s.knows("nia","invite") and s.transfer=="host":
				personal = "Nia   /   “I wonder if Mara will recognise his voice.”" if s.knows("nia","cut") else "Nia   /   “I’ll have to tell her why I’m here.”"
			return "Inez   /   " + lines[s.transfer] + "\n" + personal
	return "Nothing here I can use."


static func transfer_reaction(s: Session) -> String:
	var lines := {
		"file":"Leon   /   “All right. I’ll put your signed report on the board.”",
		"seal":"Leon   /   “One reel stays. I’ll take the rest.”",
		"host":"Leon   /   “I’ll drive. You’ve got someone waiting in Four.”",
		"hold":"Leon   /   “Again? … Fine. Start at the top.”",
		"leave":"Leon   /   “Thanks, Mara. I’ll close the desk.”"
	}
	return lines[s.transfer]


static func conclusion(s: Session) -> String:
	if not s.knows("nia","recording"):
		return "Nia   /   “I can’t do this tonight.”\nThe reel stays silent." if not s.authorized_press.is_empty() else "Nia   /   “Leave my name off the register.”\nThe deck falls silent."
	var lines := {
		"audit":"Nia   /   “That’s Dad. And now both our names are on the file.”",
		"claim":"Nia   /   “Dad … I’d forgotten how tired you sounded.”",
		"witness":"Nia   /   “That’s my father.”\nMara   /   “The one asking about Eastbank?”\nNia   /   “Yes.”",
		"desk":"Nia   /   “Dad. You were still asking for the buses.”"
	}
	return lines[s.decision]


static func adrian(s: Session) -> String:
	# Counsel has his own file and the public board. The press log stays private.
	var lead := "Adrian   /   “I represented Nia’s father. I let them call it a malfunction.”"
	if s.transfer == "file":
		return lead + "\n“A public discrepancy. The register could authenticate my copy of the routing order.”"
	if s.transfer == "leave":
		return lead + "\n“The cart’s gone. If they keep the register, I can still check the routing order.”"
	return lead + "\n“My copy of the routing order names Saye. I need the register to prove it.”"
