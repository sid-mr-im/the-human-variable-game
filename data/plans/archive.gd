extends RefCounted
## Authored catalogue for one operation. IDs, never button text, drive the rules.

const ID := "last_transfer"
const TIMES := ["18:42","18:46","18:48","18:51","18:54"]
const FIRST := ["cut_mara", "shelf_mara", "booth", "cut_nia", "shelf_nia"]
const LATER := ["case", "receipt", "cut_nia", "shelf_nia"]
const LEADS := {
	"cut_mara": {"label":"Mara    /    Altered index", "fact":"cut", "to":["mara"]},
	"shelf_mara": {"label":"Mara    /    Shelf reference", "fact":"shelf", "to":["mara"]},
	"booth": {"label":"Both    /    Book a listening booth", "fact":"invite", "to":["mara","nia"]},
	"cut_nia": {"label":"Nia       /    Altered index", "fact":"cut", "to":["nia"]},
	"shelf_nia": {"label":"Nia       /    Shelf reference", "fact":"shelf", "to":["nia"]},
	"case": {"label":"Case number   ·   if Mara files", "fact":"case", "to":["nia"], "requires":"file"},
	"receipt": {"label":"Claim slip   ·   if Mara seals a reel", "fact":"slip", "to":["nia"], "requires":"seal"},
}
# Public transfer procedure. Shared by the planner and the press desk.
const ROUTES := {
	"file":["audit","case","cut"], "seal":["claim","slip"],
	"host":["witness","cut","shelf"], "hold":["desk","shelf"],
}
const MAIL := {
	"cut":"Two versions of the dispatch index. Someone removed nine minutes from the second.",
	"shelf":"A transfer label from blackout night. Dispatch audio, shelf 6B.",
	"invite":"Booth 4 is reserved for Mara Vale and Nia. One engineer, one reporter.",
	"case":"A press review number for a newly reported discrepancy. The filing is signed.",
	"slip":"A bearer slip for one sealed reel. The issuer’s initials are on the back.",
}
# The public transfer board only shows procedure, never the underlying mail.
const ENGINEER := {
	"file": {
		"needs":"cut", "choice":"File a signed discrepancy",
		"cost":"Press can match the index or quote the case number. My name goes on record.",
		"notice":"A discrepancy was filed. Present the matching index or case number.",
		"event":"Mara signed a discrepancy report.",
	},
	"seal": {
		"needs":"shelf", "choice":"Seal the reel from 6B",
		"cost":"Hold it under my initials. Only the bearer of the claim slip can listen.",
		"notice":"One reel is sealed. A bearer slip is required.",
		"event":"Mara sealed reel 6B and issued a claim slip.",
	},
	"host": {
		"needs":"invite", "choice":"Stay for the appointment",
		"cost":"I can supervise playback if the reporter brings an index or a shelf reference.",
		"notice":"The engineer is in Booth 4. Bring an index or a shelf reference.",
		"event":"Mara stayed to supervise a listening session.",
	},
	"hold": {
		"choice":"Delay the whole transfer",
		"cost":"Call for a recount. Press requests by shelf stay open. I’ll have to explain the overtime.",
		"notice":"Recount in progress. The desk still accepts requests by shelf.",
		"event":"Mara delayed the full cart for a recount.",
	},
	"leave": {
		"choice":"Sign off on the transfer",
		"cost":"Let the cart go. The listening desk closes and my crew gets home.",
		"notice":"Transfer complete. The listening desk is closed for the night.",
		"event":"Mara released the cart. The desk closed.",
	},
}
const PRESS := {
	"audit": {
		"choice":"Request the discrepancy hearing", "cost":"My byline and the engineer’s signature will share a public file.",
		"event":"Nia heard the original through a public review. Both names are on record.",
	},
	"claim": {
		"choice":"Redeem the bearer slip", "cost":"I can listen alone. The initials could still identify my source.",
		"event":"Nia claimed the sealed reel. The slip can be traced to Mara.",
	},
	"witness": {
		"choice":"Listen together in Booth 4", "cost":"Two witnesses. If Dad is on the tape, I’ll tell her who he was.",
		"event":"Mara and Nia listened together. Nia identified her father to Mara.",
	},
	"desk": {
		"choice":"Call up 6B during the recount", "cost":"Use my press card. The request will lead back to me alone.",
		"event":"Nia retrieved 6B during the delay. Only her press card was logged.",
	},
	"decline": {
		"choice":"Leave the desk without a request", "cost":"Keep my contacts out of the register. I won’t hear the original tonight.",
		"event":"Nia left without filing a request. No recording obtained.",
	},
}
