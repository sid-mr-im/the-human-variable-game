extends RefCounted
## Journal of accepted world interactions. The same validator reconstructs a save.
const AREAS := {
	"home":["Elias","Apartment overlooking the tower","17:58",1],
	"hall":["Elias","Reception    ·    Staff break room","18:18",1],
	"floor":["Elias","Archive    ·    Public inspection aisle","18:32",1],
	"cart":["Mara","Transfer floor    ·    Last load","18:45",1],
	"return":["Elias","Reception    ·    Van departure","18:46",1],
	"press":["Nia","Press gallery    ·    Listening booth","18:51",1],
	"records":["Nia","Records desk    ·    Redaction file","19:30",2],
	"law":["Adrian","Legal office    ·    Settlement file","20:40",3],
	"studio":["Nia","Broadcast studio    ·    Right of reply","22:50",4],
	"roof":["Nia","Service landing    ·    Tower terrace","23:48",5],
	"end":["Nia","Tower","23:59",5]
}
const CHAPTERS := ["Prologue","The Dispatcher","The Editor","The Advocate","The Architect","Checkmate"]
var area := "home"
var logbook: Array = []
var flags := {}
var receipts := {}
var sites := {}
var arrival := ""
var clock := ""
var line := ""

func _init() -> void:
	_build()

func actor() -> String:
	return AREAS[area][0]

func has(id: String) -> bool:
	return flags.has(id)

func _site(id: String, x: float, z: float, label: String, words: String, need := "", why := "", to := "") -> void:
	sites[id] = {"at":Vector3(x,0,z),"title":label,"words":words,"need":need,"why":why,"to":to}

func allowed(id: String) -> bool:
	if not sites.has(id): return false
	if id=="file" and not has(id) and clock>="18:40": return false
	for clause: String in sites[id].need.split(" ",false):
		var valid := false
		for option: String in clause.split("|"):
			if has(option): valid = true
		if not valid: return false
	return true

func commit(id: String) -> bool:
	if not allowed(id): return false
	var spot: Dictionary = sites[id]
	if has(id) and spot.to=="":
		line = spot.words
		return false
	var owner := actor()
	var old := area
	var words: String = spot.words
	if not receipts.has(owner): receipts[owner] = []
	receipts[owner].append([spot.title,words])
	logbook.append(id)
	flags[id] = true
	_effect(id)
	area = spot.to if spot.to!="" else area
	_build()
	line = words
	if old!=area: line = arrival
	return true

func encode() -> String:
	return JSON.stringify({"format":"field-1","events":logbook})

static func restore(raw: String):
	if raw.length()>32768: return null
	var parser := JSON.new()
	if parser.parse(raw)!=OK: return null
	var data: Variant = parser.data
	if not data is Dictionary or data.get("format")!="field-1" or not data.get("events") is Array or data.events.size()>120: return null
	var replay = load("res://scripts/architect/field.gd").new()
	for event: Variant in data.events:
		if not event is String or not replay.commit(event): return null
	return replay

func _effect(id: String) -> void:
	match id:
		"clerk":
			if backup() or has("listen"): flags.attested = true
		"send":
			if not has("protect") and (has("listen") or (has("log") and backup())): flags.calder = true
		"post":
			if editor_proof(): flags.ward = true
		"confess": flags.holt = true
		"broadcast":
			if saye_proof(): flags.saye = true
		"strike": flags.excluded = true

func _build() -> void:
	sites.clear()
	clock = AREAS[area][2]
	arrival = ""
	match area:
		"home":
			arrival = "Elias|That red light across the water goes out tonight. They’re closing the tower. Inez from the press desk is calling."
			_site("keys",-3.6,2.0,"Jo’s keys and photograph","Elias|She put a blue thread through mine so I’d stop taking hers. Her cat still sleeps on that coat.")
			_site("test",-3.6,-0.6,"Run the acceptance test","Acceptance file   ·   E. Venn|Guarantee enabled. Exchange 6. Eastbank 0. Manual intervention removed at my request. I approved the result eight years ago.")
			_site("inquiry",-3.6,-3.3,"Open the inquiry binder","Elias|Celia certified the transcript. Adrian got Tomas a settlement. Nobody asked who made it impossible for him to intervene.")
			_site("officials",3.6,-3.3,"Study the seven-year wall","Elias|Saye signed the guarantee. Ruth relayed his order. Every year I asked for the original. Every year they sent me the same nine-minute hole.")
			_site("closure",3.6,2,"Unfold the closure notice","Tower notice|Last van 18:46. The originals leave for sealed storage. Named press appointments only. Personal addresses are recorded on these calls.")
			_site("phone",0,-4.5,"Answer Inez","Inez Bell   ·   phone|Remember the tower link you installed? The maintenance ledger lists a second recorder. Tonight’s van takes it at 18:46. You can’t hear it. A reporter can.")
			_site("nia",3.6,-0.6,"Open Nia’s investigation and call her","Elias   ·   calling Nia Reyes|Your byline lists this number. The tower may have your father’s objection. It could clear him and put my name on the order. Meet me before the van leaves.","phone","Elias|Nia’s published a new piece on her father. Let me hear what Inez has first.")
			_site("depart",0,5.6,"Leave for the tower","Elias|I can reach the lobby by ferry.","phone nia","Elias|I need a reporter who can request a hearing. Inez knows the restrictions. Nia’s number is on her article.","hall")
		"hall":
			arrival = "Nia Reyes   ·   tower reception|I came because you knew Dad. You sent the crew their home addresses with my appointment. Why? Get me a time at the desk. I’ll do my own digging."
			_site("family",-3.6,2,"Listen by the coffee urn","Leon   ·   talking to his sister|I’ll make the train. Tell my boy I’m bringing his boots. If I stay to sign a recount they cut another shift.")
			_site("shift",-3.6,-0.6,"Read the public rota correction","Union notice|A missing second signature costs the loader a shift. A union witness can sign instead. Leon Park’s correction is still pending.")
			_site("minutes",-3.6,-3.3,"Check winter meeting minutes","Adrian Holt   ·   signed minutes|My office holds disputed boxes before departure. A filed objection is public. Signing makes me a witness and bars me from certifying.")
			_site("book",3.6,2,"Reserve a supervised press seat","Inez|Nia Reyes, 18:51. Your timetable also lists my crew’s home numbers. Why? If you call in the union, there’s nobody left to sit in with her.")
			_site("witness",3.6,-0.6,"Call the union witness","Union steward   ·   phone|I’ll cover Leon’s signature. If he doesn’t need me, call back after departure. I can sit in with Nia instead.","family|shift","Elias|The union asks whose shift is at risk. The rota and the break room are across the lobby.")
			_site("copy",3.6,-3.3,"Request a duplicate receipt","Records clerk|If the box leaves, I’ll still have the dispatch times. Keep those home numbers off the public file.")
			_site("enter",0,-4.5,"Sign into the inspection aisle","Reception|Public copies only. The van closes at 18:46.","book|copy|witness|minutes","Nia|Ask reception for a seat or a receipt. If you know how to keep the box here, try that instead.","floor")
		"floor":
			var minutes := 32
			for check: String in ["load","presscopy","overhear","reserve","file","leave"]:
				if has(check): minutes += 2
			clock = "18:%02d"%minutes
			arrival = "Leon   ·   across the cart|Load sheet left, press copy right. Two minutes a check. Holt closes filing at 18:40. If you miss him, I can still weigh it."
			_site("load",-3.6,1.7,"Read the load sheet","Load sheet   ·   6B|Empty case. Dispatch time 18:21. Approved to leave without playback.")
			_site("presscopy",3.6,1.7,"Photograph the press copy","Press inventory   ·   6B|Full spool. Dispatch begins 18:12. Tower stamp. Crew contacts withheld.")
			_site("overhear",0.86,-2.13,"Ask Leon about the scale","Leon|The weight says full. They’re paying me for an empty case. If I refuse without another witness it’s my job.")
			_site("leave",-0.76,-1.68,"Tuck the weight slip under the label","Elias   ·   thought|Mara checks every seal. She’ll know where to look. She might still wave it through.","load|overhear presscopy|overhear","Elias|I need the scale reading from Leon or both desk copies before I touch the label.")
			_site("file",-3.45,4.0,"Sign the discrepancy at filing","Duty clerk|Both times entered. Holt has to stop the box now or concede the mismatch. Your signature stays on the public copy.","load presscopy minutes","Elias|I need both copies and the winter filing rule. I can still ask Leon about the weight.")
			if minutes>=40: sites.file.why = "Duty clerk|Holt’s desk closed at 18:40. Leave a slip on the cart or a duplicate with the union."
			_site("reserve",3.45,4.0,"Seal a copy for the union","Elias   ·   thought|If they strike my objection, the union can still challenge the time. The original stays with the tower.","presscopy","Elias|I need a photograph of their copy first.")
			_site("window",0,5.85,"Watch the cart cross the window","Elias|I’ll initial the time beside Nia’s name. The cart’s moving.","leave|file|reserve","Elias|No reason for anyone to stop it yet. The slip belongs on the cart. The filing trays are behind me.","cart")
		"cart":
			arrival = "Mara Vale   ·   receiving the cart|"+("Holt signed a legal hold. Now he’s a witness. I still have to account for the weight." if has("file") else ("Who tucked this slip under my seal? That’s Leon’s number. The van’s pulling out." if has("leave") else "A union copy just came through. If I sign off on a false weight it’s Leon they’ll sack."))
			_site("inspect_tag",-0.76,-1.68,"Turn the label and check the reel","Mara|Empty case, it says. Then why’s there a full reel in my hands? Leon signed the weight slip.")
			_site("ask_leon",0.86,-2.13,"Speak to Leon","Leon|"+("The union sent somebody. Let me go and they’ll cover the count." if has("witness") else "My son’s waiting. You can keep the reel, but please don’t put my name on the exception."))
			_site("consult",-3.6,1.7,"Check the chain of custody","Records desk|A sealed reel can stay under your own signature. A filed exception needs a second signature. The rest of the shipment can leave.")
			_site("secure",3.6,1.7,"Lock 6B in secure storage","Mara|My seal. My responsibility. Nobody plays this outside supervision.","inspect_tag","Mara|I can’t lock a box I haven’t checked.","return")
			_site("sign",-3.45,4.0,"Sign a weight exception","Mara|I’ll account for the difference. Get me the second signature.","inspect_tag ask_leon|consult","Mara|Check the label. Then I need Leon or the records desk to confirm the second signature.","return")
			_site("release",3.45,4.0,"Stamp the load for departure","Mara|The driver’s taking everything legally cleared.","ask_leon|consult","Mara|I need to know who’s responsible for this load. Ask Leon or check the desk.","return")
		"return":
			arrival = "Elias   ·   watching the van|The doors are shut. Same cart either way. Only the posted receipt will tell me what stayed."
			_site("receipt",-3.6,2,"Collect the public receipt","Transfer receipt|"+disposition())
			_site("fallback",3.6,2,"Revise the witness assignment","Union office|"+("Leon didn’t need a second signature. I can escort Nia to the booth after all. No clerk left for a written copy." if has("witness") and not has("sign") and retained() else "I can verify the written objection for her. That cancels any appointment. Nobody left to supervise the deck."),"receipt","Elias|First see what actually stayed.")
			_site("forward",0,-4.5,"Pass the receipt to Nia through the hatch","Elias|She has the public receipt. The rest is up to her.","receipt","Elias|I won’t send Nia a guess. The posted receipt is on the left.","press")
		"press":
			arrival = "Nia   ·   receipt from Elias|"+disposition()+" Dad asked for one bus. I want to hear him ask before anybody prints his name."
			_site("rights",3.6,1.7,"Read the visitor register","Press rules|A retained original needs a supervised appointment or a union attestation. Otherwise request the dispatcher’s written objection.")
			_site("inez",0.96,-1.93,"Present the receipt to Inez","Inez Bell|"+("Headphones only. No copies. The left handle opens the booth." if access() else "I can’t let you play it. Ruth’s number is by the phone. Ask for the written log or offer to protect her crew."))
			_site("protect",-3.6,1.7,"Offer source confidentiality by phone","Ruth   ·   phone|No home addresses. Promise me that and I’ll sign. Tomas objected. I passed on the order. The Exchange got all six.","rights|inez","Nia|First I need the terms from Inez or the visitor register.")
			_site("log",-3.45,4,"Request the written dispatch objection","Duty clerk|"+("The duplicate confirms Reyes objected. Ruth Calder acknowledged it. The audio stays sealed." if backup() else "Calder blocked the copy. The time is still on the filing stub. Her initials alone won’t establish what she said."),"rights|inez","Nia|Who can release a log? Check the register or ask Inez.")
			if access():
				_site("open_booth",-0.48,-3.5,"Slide the listening booth door","Nia|Same deck we used at home. Dad always tapped twice before he spoke.","inez","Nia|Inez needs to see the receipt.")
				_site("listen",0,-5.9,"Thread the tape and press play","Tower copy   ·   Tomas, then Ruth|I object. Leave one for the school. — I heard you, Tom. Saye’s order. I sent all six.","open_booth","Nia|The booth is locked.")
			_site("send",3.45,4,"Carry the dispatch file to records","Nia|What did the inquiry remove?","log|protect|listen","Nia|Without a hearing I can still call Ruth or ask for the written objection.","records")
		"records":
			arrival = "Nia|"+("Ruth’s order is on record." if has("calder") else "I can’t name Ruth publicly.")+" Celia signed the transcript. Did she cut the order or protect a source?"

			_site("privacy",-3.6,2,"Unseal the privacy schedule","Celia Ward   ·   margin note|My red pencil protects the families’ addresses. The dispatch order is on another channel. Look for the blue carbon.")
			_site("carbon",3.6,-0.6,"Lift the blue carbon","Nia|Same page number. The address column survived on this sheet. Someone cut across the instruction instead. I need a second source.")
			_site("clerk",-3.6,-3.3,"Interview the night clerk","Night clerk|"+("That’s my transfer stamp. Celia sent two cuts to the printer. Take my signed copy." if backup() or has("listen") else "A photograph won’t protect me. Bring me Celia’s request and I’ll confirm the page numbers."),"carbon|privacy","Nia|What exactly am I asking this woman to risk her job over? I should check the blue copy or the privacy schedule.")
			_site("petition",3.6,2,"Serve a narrow disclosure request","Celia   ·   reply|You can have the instruction index. I’m sealing the addresses. I struck the order too. Saye called it a security risk.","privacy","Nia|If I demand everything she can refuse on privacy grounds. I need the schedule.")
			if not has("quiet"): _site("post",-3.6,-0.6,"File the two pages with the editor","News desk|"+("Independent match. We’ll name Ward for cutting the order and keep the addresses out." if editor_proof() else "We can print the gap, not the allegation. The missing page alone doesn’t prove who cut it."),"carbon clerk|petition","Nia|I need the blue copy and either the night clerk or a reply from Celia.")
			if not has("post"): _site("quiet",3.6,-3.3,"Deposit sealed pages with the union","Union receipt|Addresses protected. Ward’s name stays off the broadcast. We’ll preserve the documents for a hearing.","privacy carbon","Nia|The union needs the privacy schedule with the carbon.")
			_site("appeal",0,-4.5,"Send the appeal packet to Holt","Nia|Dad gave up his appeal because the city said that transcript was complete.","post|quiet","Nia|I need a receipted filing. The editor can publish a supported claim. The union can hold it privately.","law")
		"law":
			arrival = "Adrian Holt   ·   incoming packet|"+("They’ve named Celia." if has("ward") else "Ward’s name stays sealed.")+" Nia wants me to reopen her father’s case. I told him to settle. The city decides whether to hire me tonight."
			_site("advice",-3.6,1.7,"Open Tomas’s settlement file","Adrian|My handwriting. Do not appeal. They tied every pension on that shift to one man’s signature.")
			_site("booking",0,-2.38,"Compare bookings against the public register","Adrian|"+("Venn filed both times under my rule. My signature held the reel and took me off certification. He arranged my conflict." if has("file") else "Venn asked for the rule in his own name. His timed request reached the only people who could invoke it. His evidence needs another sponsor."))
			_site("protect_worker",3.6,1.7,"Send a protection order to the union","Adrian|"+("Leon gets his shift back. The union can move without Venn." if has("sign") and not has("witness") else "No names from that shift. The union will stand behind its own account."),"advice","Adrian|I need the pension clause before I can bind the city.")
			_site("strike",-3.45,4,"Challenge Venn’s attachment","Adrian|"+("I can’t certify my own hold. The independent clerk accepted my conflict challenge. His attachment is out." if has("file") else "The register proves Venn arranged the evidence trail. I’ve excluded his attachment. The reporter can still use independent originals."),"booking","Adrian|A suspicion isn’t grounds. Check the booking register.","studio")
			_site("confess",3.45,4,"Sign and release my advice","Adrian|My signature goes on the record. The job goes with it. Reopen the appeal.","advice","Adrian|I should read my own advice before releasing it.","studio")
			_site("recuse",0,5.8,"Surrender the case to independent counsel","Adrian|The clerk gets the appointments. I’m protecting the crew and walking away from the job.","protect_worker booking","Adrian|I need a protection order and the booking record before another lawyer takes over.","studio")
		"studio":
			arrival = "Nia   ·   studio wire|"+legal_result()+" Saye’s holding on line two. Objections close at midnight."
			_site("offer",-3.6,2,"Pick up line two","Corin Saye   ·   private line|I can clear your father tonight. In writing. Give me the guarantee file and keep the allocation story off air. You know how long an appeal takes.")
			_site("contract",3.6,2,"Open the Exchange contract","Nia|If even one bus goes elsewhere, Saye loses the Exchange’s insurance guarantee. He had a financial reason to invoke it. That isn’t proof he did.")
			_site("authorization",-3.6,-0.6,"Compare original authorization sheets","Nia|Saye invoked the guarantee at 18:12. Venn approved the zero-seat test and removed manual control. My father couldn’t have intervened.")
			_site("verify",3.6,-0.6,"Request an independent signature","Union counsel|"+("We can authenticate the instruction without Venn. Our witness saw the original." if independent() else "Venn supplied the only copy. We can’t certify handwriting from that. Try the tower duty officer."),"authorization","Nia|I need the original sheet first.")
			_site("engineer",3.6,-3.3,"Call the tower duty officer","Duty officer|"+("The call and the contract agree. I’ll go on air and identify Saye’s authorization." if has("listen") or has("ward") or has("protect") else "I can explain the equipment. I never heard Saye speak. Don’t call me a witness."),"contract","Nia|I need to know which guarantee the operator was under.")
			_site("broadcast",-3.6,-3.3,"Put the verified findings on air","Nia   ·   live|"+broadcast_result(),"offer authorization contract verify|engineer","Producer|Read the contract and the authorizations. Hear Saye’s response and check with the union or the duty officer before we transmit.","roof")
			_site("deal",0,-4.5,"Countersign the correction and surrender the file","Nia|Dad’s name comes off the finding tonight. The contract stays out of the news. Tomorrow’s system still goes live.","offer","Nia|I need to know what Saye wants in return. Line two.","roof")
		"roof":
			arrival = "Nia   ·   service phone|"+(broadcast_result() if has("broadcast") else "The city cleared Dad. Saye gets his renewal.")+" Mara just sent me the appointment book. My name’s in it."

			_site("bookings",-3.6,2,"Unclip Mara’s appointment book","Mara   ·   handwritten|"+("He knew Leon would miss the train. He wrote down the price of his shift." if has("sign") and not has("witness") else "He timed your arrival against my van. Marked down which of us had somebody waiting.")+" My signature’s on his timetable.")
			_site("trace",3.6,2,"Compare the carbon with the tower log","Nia|My interview was pencilled in seven months ago. Even the question I’d ask Dad. Adrian signed underneath. The last ferry time’s been overwritten.")
			_site("ruth",-3.6,-0.6,"Answer Ruth’s call","Ruth Calder|"+("I gave you the order to save my crew. He’s attached our home numbers to a midnight release." if has("protect") else "He sent my crew their home addresses. Same list goes out at midnight. My son’s on it.")+" I’m going up there.")
			_site("celia",3.6,-0.6,"Open Celia’s sealed envelope","Celia Ward|"+("You were right about my cut. He kept the addresses too." if has("ward") else "The names I blacked out are on his list.")+" My key stops the transmitter. Saye wants the man stopped as well.")
			_site("joint",-3.6,-3.3,"Countersign the joint objection","Adrian   ·   on the line|I’ve got Mara and Ruth. Your signature makes three. I’ll send the objection outside the city. Let the police handle Venn.","bookings trace ruth|celia","Nia|I want both copies of that timetable and someone to confirm the danger before I sign.")
			_site("record",3.6,-3.3,"Patch the landing microphone to air","Studio producer|We’re live. If they go after him now, everyone hears it.","trace bookings","Nia|I need Mara’s original against the tower log before I put this on air.")
			_site("warn",0,5.7,"Ring the landing alarm","Nia|Elias! Get away from the rail!","joint|record ruth celia","Nia|Ruth’s phone and Celia’s envelope tell me what’s coming. I need the objection filed or a live witness.","end")
			_site("cut",1.3,-3.6,"Cut power to the landing transmitter","Nia|No list. No light on the steps either.","joint|record ruth celia","Nia|Before I pull the feed, I need both warnings and a record outside the tower.","end")
		"end": arrival = ""

func exposure() -> Dictionary:
	return {"Ruth":has("calder"),"Celia":has("ward"),"Adrian":has("holt"),"Saye":has("saye"),"Elias":has("record") or has("joint")}

func legal_result() -> String:
	if has("strike"): return "Holt kept Venn’s attachment out. We need another witness."
	if has("confess"): return "Holt published his advice. Dad’s appeal can reopen."
	return "Holt sent the bookings to outside counsel. The crew is protected."

func editor_proof() -> bool:
	return has("carbon") and (has("petition") or has("attested"))

func independent() -> bool:
	return has("protect_worker") or has("quiet") or has("reserve") or has("confess")

func saye_proof() -> bool:
	return (has("verify") and independent()) or (has("engineer") and (has("listen") or has("ward") or has("protect")))

func broadcast_result() -> String:
	if saye_proof(): return "We’ve verified Saye invoked the guarantee. Renewal suspended. The hearing will examine Venn’s test."
	return "We can prove the financial incentive, not who invoked it. Saye denies it. The renewal stands."

func retained() -> bool:
	return has("file") or has("secure") or has("sign")

func access() -> bool:
	return retained() and ((has("fallback") and has("witness") and not has("sign")) or (has("book") and not has("witness") and not has("fallback")))

func backup() -> bool:
	return has("copy") or has("reserve") or (has("fallback") and not access())

func disposition() -> String:
	var reason := "Holt’s legal hold stopped 6B." if has("file") else ("6B retained locally." if retained() else "6B departed. Only paperwork remains.")
	if has("sign"): reason += " Union countersigned." if has("witness") else " Leon held past shift."
	return reason
