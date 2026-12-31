extends RefCounted
const Session := preload("res://scripts/architect/archive_operation.gd")
const Book := Session.Book
const RESULTS := {
	"proof":"The signed diversion order and dispatch audio agree.\nThe council names Director Saye. Eastbank gets a criminal inquiry.",
	"order":"The register proves Saye ordered the diversion.\nThe city reopens the inquiry. The voices stay private.",
	"voices":"The city hears the buses redirected.\nWithout the register, the author of the order remains disputed.",
	"inquiry":"The missing minutes are public. The city retracts the malfunction finding.\nNo surviving proof names the official who gave the order."
}


static func confrontation(s: Session) -> Array[String]:
	var scenes: Array[String] = [
		"23:46   /   MERIDIAN TERRACE\nThe last broadcast",
		"Adrian   /   “The relay signs everything it sends.\nEven the things you thought you’d erased.”",
		"Mara   /   “You booked the booth. You knew I’d stay.”" if s.knows("mara","invite") else ("Mara   /   “Venn. You sent that message.”" if s.mail_for_mara() else "Mara   /   “You went straight to the press. You let me sign blind.”"),
		"Nia   /   “You used my father to get me here.”",
		"Adrian   /   “My client told me the buses never came.\nI told him to take the settlement.”",
		"Adrian   /   “I had the register preserved. It matches my copy.\nSaye moved the buses to the Exchange.”" if s.knows("adrian","order") else "Adrian   /   “I kept my copy private. Without that register,\nI can’t prove who signed it.”",
		"Nia   /   “I’m putting the voices on air.”" if s.editorial=="publish" else "Nia   /   “I’m telling them what we can prove. That’s enough.”",
		"Mara   /   “I’ll stand beside you.”" if s.knows("mara","father") else "Mara   /   “You can use my name. Just ask me first.”",
		"Elias   /   “You needed the relay.”",
		"Adrian   /   “We needed you to open it.”\nHe turns the key. Venn’s authority is revoked.",
		"Nia   /   “Your name goes out with the story.”" if s.release=="open" else "Adrian   /   “The audit goes to the court. You’ll answer to them.”",
		"Elias   /   “My name was all I had left.”",
		"Mara   /   “Elias. Step away from the edge.”",
		"Nia   /   “Wait!”",
		"The parapet is empty.\nBelow, a light goes out.",
		"00:01   /   VESPER BROADCAST\nElias Venn is presumed dead.",
		RESULTS[s.ending],
		"Nia   /   “Dad, I wish you could hear this.”" if s.knows("nia","recording") else "Nia   /   “There’s still a tape out there. I’m going to find it.”",
		"Adrian   /   “We have the relay now.\nNobody gets to choose for us again.”"
	]
	return scenes


static func after_credits(s: Session) -> Array[String]:
	var scenes: Array[String] = [
		"00:06   /   SERVICE LEVEL",
		"Lift   /   Manual override" if s.route=="lift" else "Cradle   /   Brake engaged",
		"Elias   /   “They took the relay.”",
		"“I gave them a reason to take it. I didn’t expect Adrian to revoke my name.”",
		"“The moment they turned on me, the story became theirs.”"
	]
	return scenes
