extends RefCounted
const Session := preload("res://scripts/architect/archive_operation.gd")
const Book := Session.Book
const EXPOSURE := {
	"audit":"Nia   /   “I put both our names on the file. You kept yours off.”",
	"claim":"Nia   /   “I thought I was protecting her. You knew whose initials were on it.”",
	"witness":"Nia   /   “Mara heard him with me. That was mine to tell her.”",
	"desk":"Nia   /   “You got me to put my press card on the line. For him.”",
	"decline":"Nia   /   “I came for my father. You don’t get to decide what I hear.”"
}
const RESPONSE := {
	"proof":"Nia   /   “They read his name out. This time they said he tried to help.”",
	"order":"Nia   /   “They can see who signed it. Dad’s voice stays with me.”",
	"voices":"Nia   /   “They heard him ask for the buses. Now I need the signature.”",
	"inquiry":"Nia   /   “They’ve withdrawn the report. I still want the tape.”"
}
const RESULTS := {
	"proof":"The signed diversion order and dispatch audio agree.\nThe council names Director Saye. Eastbank gets a criminal inquiry.",
	"order":"The register proves Saye ordered the diversion.\nThe city reopens the inquiry. The voices stay private.",
	"voices":"The city hears the buses redirected.\nWithout the register, the author of the order remains disputed.",
	"inquiry":"The city acknowledges the missing minutes.\nThe malfunction finding is suspended. The order remains unverified."
}


static func confrontation(s: Session) -> Array[String]:
	var scenes: Array[String] = [
		"23:46   /   MERIDIAN TERRACE\nThe last broadcast",
		"Adrian   /   “I checked the signature on the relay.\nElias Venn. You could at least have used a pen name.”",
		"Mara   /   “You booked the booth. You knew I’d stay.”" if s.knows("mara","invite") else ("Mara   /   “Venn. You sent that message.”" if s.mail_for_mara() else "Mara   /   “You went straight to the press. I didn’t even know there was a tape.”"),
		EXPOSURE[s.decision],
		"Adrian   /   “Your father asked me to fight.\nI told him to take the settlement. I was afraid I’d lose.”",
		"Adrian   /   “The register matches my copy. Saye signed it.\nThey chose the Exchange over Eastbank.”" if s.knows("adrian","order") else "Adrian   /   “I kept my copy private. Without that register,\nI can’t prove who signed it.”",
		"Nia   /   “I’m putting the voices on air.”" if s.editorial=="publish" else "Nia   /   “I’m telling them what we can prove. That’s enough.”",
		"Mara   /   “I heard him too. Don’t let them tell you otherwise.”" if s.knows("mara","father") else "Mara   /   “Whatever happens, that transfer was my call.”",
		"Elias   /   “I gave you the only key.\nI see you’ve brought a lawyer.”",
		"Adrian   /   “I’m filing my own advice with the court.\nAnd I’ve revoked your access.”",
		"Nia   /   “Your name goes out with the story.”" if s.release=="open" else "Adrian   /   “The audit goes to the court. You’ll answer to them.”",
		"Elias   /   “You put your own name on it?”",
		"Mara   /   “Elias. Step away from the edge.”",
		"Nia   /   “Wait!”",
		"The parapet is empty.\nBelow, a light goes out.",
		"00:01   /   VESPER BROADCAST\nElias Venn is presumed dead.",
		RESULTS[s.ending],
		RESPONSE[s.ending],
		"Adrian   /   “They’ll have my licence for this.”\nNia   /   “Do you want me to leave your name out?”\nAdrian   /   “No.”"
	]
	return scenes


static func after_credits(s: Session) -> Array[String]:
	var scenes: Array[String] = [
		"00:06   /   SERVICE LEVEL",
		"Lift   /   Manual override" if s.route=="lift" else "Cradle   /   Brake engaged",
		"Elias   /   “They took the relay.”",
		"“I thought he’d keep his name out of it.”",
		"“They’re ready.”"
	]
	return scenes
