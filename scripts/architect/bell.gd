extends RefCounted
## Legal inputs are the save format. No saved assertion of evidence is trusted.
const TITLES := ["The Second Bell","The Necessary Lie","The Cost of Knowing","The Human Variable","Checkmate"]
const ENTRY := ["kitchen","cart","press","test","roof"]
var scene := "kitchen"
var logbook: Array = []
var mark := {}
var choices := {}
var picture := 0
var actor := ""
var place := ""
var speaker := ""
var line := ""
var chapter := 0
var draft := -1
var picks := 0

func has(id: String) -> bool:
	return mark.has(id)

func show(frame: int, who: String, where: String, voice: String, words: String) -> void:
	picture = frame
	actor = who
	place = where
	speaker = voice
	line = words

func offer(id: String, label: String, dest: String) -> void:
	choices[id] = [label,dest]

func go(dest: String, label := "Continue") -> void:
	offer("to_"+dest,label,dest)

func play(id: String) -> bool:
	if checks().has(id):
		logbook.append(id)
		mark[id] = true
		page()
		return true
	if not choices.has(id):
		return false
	var next: String = choices[id][1]
	logbook.append(id)
	if scene == "walk":
		picks += 1
	if scene == "arrange" and draft<0:
		draft = logbook.size()-1
	mark[id] = true
	scene = next
	page()
	return true

func revise() -> bool:
	if draft<0 or scene not in ["material","reserve","condition","fallback"]: return false
	while logbook.size()>draft:
		mark.erase(logbook.pop_back())
	scene = "arrange"
	draft = -1
	page()
	return true

func restore(data: Variant, stop := -1) -> bool:
	if not data is Array or data.size()>100 or not logbook.is_empty():
		return false
	page()
	for id: Variant in data:
		if chapter == stop:
			return true
		# Pre-009 history went directly from the phone call to the minutes.
		if scene=="conflict" and id=="to_confront":
			scene="copy"
			page()
		if not id is String or not play(id):
			return false
	return stop < 0 or chapter == stop

func encode() -> String:
	var body := JSON.stringify(logbook)
	return "B1."+body.sha256_text()+"."+body

func decode(raw: String) -> bool:
	var body := raw.substr(68)
	return raw.length()<8192 and raw.begins_with("B1."+body.sha256_text()+".") and restore(JSON.parse_string(body))

func page() -> void:
	choices.clear()
	if scene in ENTRY:
		chapter = ENTRY.find(scene)
	match chapter:
		0: family()
		1: transfer()
		2: press()
		3: audit()
		4: finish()

func family() -> void:
	match scene:
		"kitchen":
			show(0,"Nia","Eastbank   /   Seven years ago     17:20","Nia Reyes","Dad. The little holes. That’s where the sound goes in. I need ten seconds for my radio audition. Try to sound employed.")
			go("toast","Hold the cassette lid shut")
		"toast":
			show(0,"Nia","The Reyes kitchen    ·    Student radio audition","Tomas   ·   Dad","Good evening, Vesper. The last ferry leaves at six. The captain would like to apologise for the weather.")
			offer("joke","Keep his joke in the audition","bell")
			offer("trim","Wind past it. He’ll just make me laugh.","bell")
		"bell":
			show(0,"Nia","Two bells from the harbour","Tomas",("You cut my best line." if has("trim") else "If they give me your job, I’m giving it back.")+" Hear that second bell? Someone’s still on the pier. Means the captain’s coming back for them.")
			go("call","Slip his toast into his shirt pocket")
		"call":
			show(0,"Nia","Municipal dispatch   ·   incoming call","Ruth Calder   ·   shift supervisor","Tom, I need you back on the bus desk. The river’s over the wall. Jo’s taking people into the school till we can get them uphill.")
			go("school")
		"school":
			show(1,"Jo","Eastbank school    18:11","Jo Venn   ·   caretaker","Mr Hall, lean on me. Leave the pushchair, love. I’ve got six already. My brother Elias promised me we’d get buses up the back road.")
			go("child","Pass the child upstairs and come back for Mr Hall")
			offer("signal","Put a torch in the window for the driver","torch")
		"torch":
			show(1,"Jo","Eastbank    ·    The driver flashes twice","Jo Venn","There. He’s seen us. Mr Hall, give me your other hand.")
			go("child")
		"child":
			show(1,"Jo","18:12    ·    The bus slows","Child","Mum, that's our bus.")
			go("dark")
		"dark":
			show(1,"Jo","18:12    ·    The lights go out","Mother on the steps","That bus saw us. Why’s he taking the bridge? Jo, the underpass is full. We can’t get out that way!")
			go("dispatch")
		"dispatch":
			show(9,"Tomas","Dispatch    18:13    ·    The tower recorder turns","Tomas",("My driver saw a torch at that window. " if has("signal") else "They’re trapped in the school. ")+"Ruth, you’re telling me all six go across the bridge? Read me that order again.")
			go("keys","Hold the line open")
		"keys":
			show(3,"Elias","Relief hall    ·    The next morning","Relief volunteer","Jo Venn. They found her downstairs with Mr Hall. They both drowned. I’m so sorry. Are you family?")
			go("cat","Take the keys from her coat")
		"cat":
			show(3,"Elias","Eastbank relief hall","Elias Venn","I’m her brother. Did anyone feed her cat? Sorry. Can you get the bag open? My hands won’t…")
			go("hearing")
		"hearing":
			show(2,"Nia","Public inquiry    ·    Six months later","Celia Ward   ·   city records","A fault redirected the buses. Mr Reyes was the last operator. We supplied everything we could recover.")
			go("father","Turn Dad’s microphone towards him")
		"father":
			show(2,"Nia","Public inquiry","Nia","Dad, tell them what you told me.")
			go("gap")
		"gap":
			show(2,"Nia","City transcript    18:12 → 18:21","Tomas","I asked twice. Play it back. Nine minutes of my shift just disappeared.")
			go("union")
		"union":
			show(2,"Nia","The drivers’ union table","Adrian Holt   ·   Dad’s lawyer","Sign and they leave your crew’s pensions alone. You give up the appeal. Nia, his notebook has home numbers in it. Keep it between you two.")
			offer("photo","Photograph the public gap for the paper","winter")
			offer("pad","Keep Dad’s private times to find his call","winter")
		"winter":
			show(12,"Elias","Seven months ago    ·    Archive meeting","Inez Bell   ·   press desk","The radio tower recorded a second copy of every dispatch call. When it closes, those tapes go off site. If someone disputes a box I keep that one here. The rest go. Who’s asking?")
			go("minutes","Sign the minutes • ask for a written rule under my name")
			offer("challenge_record","Ask why the union allows a disputed box to travel","rule")
		"rule":
			show(12,"Elias","Seven months ago    ·    Adrian stops writing","Adrian Holt","We don’t. Give me the pen. I’ll put it in the minutes myself. The driver goes. The box stays. Now, sir, I’ll have your name.")
			go("minutes","Leave Adrian’s signed promise in the public record")
		"minutes":
			show(12,"Elias","Adrian keeps writing after you sit down","Adrian","Elias Venn. You built the bus allocator. If you challenge your own contract, I’ll have to get an independent witness. I won’t let another driver take the blame.")
			go("morning")
		"morning":
			show(10,"Elias","Today    06:00    ·    Jo’s keys beside your laptop","Elias   ·   thought","They’re renewing my system tomorrow. Here’s the test I signed. Protect the Exchange first. Eastbank gets zero buses. I saw that zero before Jo died.")
			go("paper","Compare the renewal with my signed test")
			offer("logs","Check who signed the emergency override","signature")
		"signature":
			show(10,"Elias","Tender appendix   ·   Dispatch authority","Elias   ·   thought","The author’s name is blacked out. But the council left a serial number in the margin. The duty book should have its twin.")
			go("paper","Give Nia the serial number alone")
		"paper":
			show(5,"Elias","Vesper newsroom    17:35","Nia   ·   investigations","They claim every district passed. Dad died two years ago still trying to clear his name. Get me the tower recording and I’ll find out what really went down that line.")
			go("gate","Show her the missing test page")
		"gate":
			show(5,"Elias","Objections close at midnight","Eva Lin   ·   editor","An independent witness and that test could freeze renewal. The tape could prove they used it. The van leaves at six forty-six. After that we wait weeks.")
			go("promise","Give Nia the transfer notice")
		"promise":
			show(5,"Elias","Nia takes the transfer notice","Nia","They blamed Dad. I want to hear what he actually said.")
			go("cart","Cross to the tower before the transfer")


const ROWS := ["arrange","material","reserve","condition","fallback"]

func draft_options() -> Dictionary:
	var menu := {}
	var probe: Variant = get_script().new()
	probe.mark = mark.duplicate()
	for key: String in ROWS:
		probe.scene = key
		probe.chapter = 1
		probe.page()
		menu[key] = probe.choices.duplicate(true)
		menu[key].erase("early_meeting")
		menu[key].erase("copy_nia")
	return menu

func submit_plan(items: Dictionary, early: bool, copy: bool) -> bool:
	if scene!="arrange" or items.size()!=ROWS.size(): return false
	var options := draft_options()
	for row: String in ROWS:
		if not items.has(row) or not options[row].has(items[row]): return false
	if copy and items.material=="paystub": return false
	if early and not has("early_meeting"): play("early_meeting")
	if copy and not has("copy_nia"): play("copy_nia")
	for row: String in ROWS: play(items[row])
	return scene=="counter"

func blocked() -> bool:
	return has("public") and not has("witness") and not diverted()

func diverted() -> bool:
	return has("summon") and has("desk") and (not has("public") or has("early_meeting"))

func transfer() -> void:
	match scene:
		"cart":
			show(4,"Elias","II    The Necessary Lie    ·    Loading apron    18:12","Leon Park   ·   porter","Pound for our driver’s retirement? You can take change. Just leave more than you take. Mara, you’re signing the card. I can’t spell his name.")
			go("walk","Step inside the loading bay with Mara")
		"walk":
			show(4,"Elias","18:%02d    ·    The crew break ends at 18:35" % (15+picks*10),"Mara Vale   ·   archive engineer","I sign for every box. Give me a reason to keep one that’ll stand up in an audit. You’ve time for two stops before I seal the cart.")
			if not has("shift"): offer("shift","Left desk · Leon’s pay slip","pay")
			if not has("index"): offer("index","Right desk · Compare manifests","lists")
			if not has("desk"): offer("desk","By the cart · Overhear Adrian","lawyer")
		"pay":
			show(4,"Elias","Pay window","Leon","Last late cart cost me a shift. Mara covered the rent herself. My sister’s got my boy till seven. If I miss that train I’m sleeping on her stairs.")
			go("walk" if picks<2 else "arrange","Return to the apron")
		"lists":
			show(4,"Elias","Transfer carbon    ·    6B","Elias   ·   thought","City index starts at 18:21. The tower’s starts at 18:12. Same box. If that goes on the van the only surviving copy goes with it.")
			go("walk" if picks<2 else "arrange","Photograph both timestamps")
		"lawyer":
			show(8,"Elias","Union desk","Adrian","The city wants me on their legal team. One more allegation about that settlement and I lose the job. Any questions about my advice come directly to me.")
			go("walk" if picks<2 else "arrange","Note when he leaves the desk")
		"arrange":
			show(4,"Elias","Meridian Terrace    18:35    ·    One meeting before the van","Elias   ·   thought","I need Mara to separate one box. I can bring one person to her bench before they seal the load. Who can give her a reason to act?")
			if has("shift"): offer("porter","Bring Leon • he can vouch for a private claim","material")
			if has("desk"): offer("summon","Call Adrian upstairs to defend his settlement","material")
			if has("index"): offer("clerk","Bring Inez • she can identify the disputed reel","material")
			if not has("early_meeting"): offer("early_meeting","Hold meeting before filing","arrange")
			if not has("copy_nia"): offer("copy_nia","Copy Nia on the filing","arrange")
		"material":
			show(4,"Elias","Meeting draft    ·    Choose what goes on record","Elias   ·   thought","My name on a public dispute forces a check. Adrian can block a hearing. A private handover gives Mara room to refuse.")
			if has("index"): offer("public","File the conflicting times under my name","reserve")
			if has("shift") and not has("copy_nia"): offer("paystub","Leave the wage claim privately with Mara","reserve")
			offer("private","Give Mara my signed test in confidence","reserve")
		"reserve":
			show(4,"Elias","18:40    ·    One independent witness available","Inez","I’ve got one clerk till seven. At the cart they can answer a challenge. At records they can witness a preservation request for the original order.")
			offer("witness","Send the clerk to the cart","condition")
			offer("records","Keep the clerk for the order","condition")
		"condition":
			show(4,"Elias","Nia is waiting for an appointment","Elias   ·   thought","I can hold the press slot until a notice appears. If no one posts, she’ll need somewhere else to go. I won’t know what Mara decides inside.")
			offer("notice","Book the booth only on a public exception","fallback")
			offer("time","Bring Nia to the desk at 18:51 either way","fallback")
		"fallback":
			show(4,"Elias","If no public exception appears by 18:49","Elias   ·   thought","Who should get my spare appointment? Once I send the invitations I can’t take them back.")
			offer("law","Reserve Adrian’s time to preserve the duty book","counter")
			offer("source","Reserve Ruth’s time to check the instruction","counter")
		"counter":
			var response := "The clerk saw my signature. I’m staying for the hearing." if has("witness") else "Nobody independent here. I’m freezing press access. Leave that box in the building until we settle this."
			if not has("public"):
				response = "I’ll answer Venn upstairs. Keep his name off the settlement file." if diverted() else "There’s no public challenge. Get that van away on time."
			elif diverted():
				response = "They filed after I left? Don’t touch the box. I’ll have the clerk pull the meeting log."
			elif has("summon"):
				response = "Venn wants me upstairs? Send my assistant. "+response
			show(8,"Adrian","Union desk    18:43","Adrian",response)
			go("turn","Follow the cart to the transfer floor")
		"turn":
			show(4,"Mara","Transfer floor    18:45","Mara","Leon, give me a minute. Once I sign, the cart goes.")
			go("mara","Take the manifest from him")
		"mara":
			var concern := "That’s Venn’s signature on a zero-seat test. If I log it his name goes public." if has("private") else ("There’s my pay slip. Please don’t put me on that form." if has("paystub") else "Two different starting times. They’ll blame us for that.")
			show(4,"Mara","Transfer floor    18:46","Leon",concern+" Whoever signs as witness has to stay.")
			if has("clerk"):
				offer("recount","Inez can check the seal • delay the whole shift","outside")
			if not blocked():
				offer("file","Sign an exception • "+("Leon misses the train" if has("porter") and not has("witness") else "I answer to the auditors"),"outside")
				offer("release","Release the load • protect the shift, lose the reel","outside")
			else:
				offer("appeal","Post Adrian’s hold • put his objection on record","outside")
			offer("seal","Seal it privately • I take responsibility","outside")
		"outside":
			show(7,"Elias","Outside    18:48","Elias   ·   thought","The van’s gone. I couldn’t see inside. I have a minute to change the follow-up. The meeting and the clerk are already spoken for.")
			offer("board","Walk to the notice board","read")
			offer("ring","Call Mara instead • risk missing a public notice","read")


		"read":
			var outcome := "Nothing posted. That tells me nothing about the box."
			if has("ring"):
				outcome = "Mara sent me to voicemail."
				if has("seal") and (has("porter") or diverted() or has("clerk") and has("index")):
					outcome = "Mara gave me a private claim. She wants the crew kept out of print."
					mark.claim = true
			elif has("file") or has("appeal") or has("recount"):
				mark.posted = true
				outcome = "The board says 6B stayed. "+("Adrian blocked press access. He’s just preserved the reel for us." if blocked() else "Nia can use this number.")
			show(7,"Elias","18:49    ·    "+("Press appointment confirmed" if has("posted") or has("time") else "Press booking lapsed"),"Elias   ·   thought",outcome)
			if has("posted") or has("claim"):
				offer("share","Pass the reference to Nia • expose my involvement","press")
			if not has("posted"):
				offer("keep","Keep the fallback with "+("Ruth" if has("source") else "Adrian"),"press")
				offer("swap","Move the unused slot to "+("Adrian" if has("source") else "Ruth"),"press")
			offer("cancel","Cancel the follow-up • protect my contacts","press")

func press() -> void:
	var backup := not has("posted") and not has("cancel")
	var ruth := backup and (has("source") != has("swap"))
	var order_slot := backup and not ruth
	match scene:
		"press":
			show(5,"Nia","III    The Cost of Knowing    ·    Press gallery    18:51","Inez   ·   your first editor","Your dad fixed my recorder with a bread tie. I owe him. I can let you listen with a claim or a public number. Copying needs separate permission.")
			if has("share") and has("claim") and (not has("time") or blocked()):
				line += " Your booth booking expired. I can still verify the claim for a hearing."
				offer("hearing","Lodge the sealed claim without listening","answer")
			if has("share") and has("posted") and blocked():
				line += " Adrian’s hold won’t let you in. It does let us challenge the redaction."
				offer("appeal_hold","Use Adrian’s own hold to demand an answer","answer")
			if has("share") and not blocked() and (has("posted") or has("time")):
				offer("listen","Use the appointment • hear Dad’s call privately","before_booth")
			if has("pad") and has("seal") and not blocked() and has("time") and has("share"):
				offer("trace","Match Dad’s time privately with the sealed log","before_booth")
			if has("copy_nia"): offer("independent","Take Venn’s copy to records • put my name on an independent challenge","answer")
			if has("logs") or has("challenge_record"):
				offer("petition","Use the public record to request a second source","source_check")
			if has("photo"): offer("cite","File the public gap • force a records answer","answer")
			offer("ask","Ask Adrian to save the order • risk his refusal","adrian")
			if ruth: offer("meet","Use Ruth’s appointment off the record","ruth")
		"source_check":
			show(6,"Nia","Records office   ·   Celia turns off the photocopier","Celia Ward",("You have the order number. That only proves a form was issued." if has("logs") else "The union promised custody. It didn’t promise you a copy.")+" I’ve got the correction slip. You can print my reason for the cut or put another witness on record.")
			offer("context","Print the city’s explanation alongside Dad’s missing time","dispatch_note")
			offer("expose","Ask the shift supervisor to contradict her on record","dispatch_note")
		"dispatch_note":
			var response := "Name me. Leave the night crew out of it. I read a signed order at 18:13."
			if harmed(): response = "I saw the porter’s overtime report. You’ll have to go on without me."
			show(9,"Nia","Dispatch office    18:55","Ruth Calder",("I can confirm the addresses were there. Celia took out the order as well. Your editor owes us a correction." if has("context") else response))
			offer("withdraw","Withdraw the item • lose the evening edition","adrian")
			offer("run_item","Print what I can stand behind • sign with my own name","adrian")
		"before_booth":
			show(5,"Nia","The press window","Nia","I've spent seven years reading what they said he did. I'm afraid I'll hear them say it in his voice.")
			go("booth","Put on Dad’s headphones")
		"booth":
			show(5,"Nia","Booth Four    18:54","Tomas   ·   tower recording","Calder, confirm. All six to the Exchange? I can see the school from here. Ruth, they’re waving at the bus.")
			go("taps","Listen past the two taps")
		"taps":
			show(5,"Nia","The same pause as "+("the joke you kept" if has("joke") else "the joke you cut"),"Ruth   ·   recording","Confirmed. Run the allocation as signed. Tom, stay on the line with me.")
			offer("permission","Ask Ruth for a cleared excerpt • she’ll know I heard","listen_again")
			offer("quiet","Keep the voices private and seek the order","adrian")
		"listen_again":
			show(5,"Nia","Booth Four    ·    Tape runs out","Nia","Dad. I'd forgotten how tired you sounded.")
			go("ruth","Call Ruth")
		"answer":
			show(6,"Nia","Records desk","Celia Ward","I removed home addresses. If you want to accuse me of more than that, bring a witness. I’ll open the redaction ledger if you sign for the names.")
			if has("independent"):
				line = "I used to take those calls. One man came to my house. You can check the omissions in my office. No photographs. If you sign, your editor gets a copy of your undertaking."
			offer("ledger","Sign for the ledger • accept confidentiality","adrian")
			offer("refuse","Refuse • keep the right to publish the gap","adrian")
		"ruth":
			show(5,"Nia","Ruth Calder    ·    private line","Ruth","He asked twice so somebody would listen back. I’ll confirm the order if you keep the other operators out of this. Give me your word.")
			if has("permission") and has("file") and has("porter"):
				line = "You put a porter on a public form already. I won’t give you my shift list. Keep the voices off air and I’ll verify the instruction myself."
			offer("protect","Promise anonymity • no broadcast of voices","adrian")
			offer("deny","Decline • lose her testimony","adrian")
		"adrian":
			var access := has("petition") or order_slot or has("records") or has("cite") or has("independent") or has("hearing") or has("appeal_hold") or has("ask")
			show(8,"Adrian","Union legal desk    18:57","Duty clerk",("We can take your signed request. The city will see who reopened the settlement." if access else "Both witnesses are busy. Your own copy can start an inquiry but I can’t certify it.")+" Your job interview is tomorrow, isn’t it?")
			if access: offer("hold","Preserve the original • risk the city job","orderbook")
			offer("admit","Give Nia my settlement advice • expose myself","test")
			offer("bury","Close the file • deny Venn his proof","test")
		"orderbook":
			show(8,"Adrian","Legal desk    18:58","Adrian","My copy of the routing order names Saye. I need the register to prove it.")
			go("verify","Take the original to the custodian")
		"verify":
			show(8,"Adrian","Duty register    18:59","Duty clerk","The hold stops disposal. If you want the signature checked I need your authority to open the back page. Your advice to Tomas is on it.")
			offer("cert","Open both pages • send Nia a certified order","test")
			offer("closed","Keep the original sealed for the inquiry","test")

func audit() -> void:
	match scene:
		"test":
			show(5,"Elias","IV    The Human Variable    ·    Newsroom    20:10","Nia","You had a test where Eastbank got nothing. Tell me the machine broke. Please.")
			go("zero","Lay out the six bus tickets")
		"zero":
			show(5,"Elias","Priority trial    ·    Exchange guarantee requires six","Elias","I told myself the council would never switch it on. Saye knew what losing that insurance meant. Jo said to try living at the bottom of my list.")
			offer("break","Move one bus to the school • break the guarantee","reply")
			offer("obey","Run the signed allocation • abandon Eastbank","reply")
		"reply":
			show(13,"Elias","Corin Saye   ·   Emergency Director on speaker","Saye",("Which half of the repairs should we have gone without?" if has("break") else "Exactly what you signed. Don’t ask me to be ashamed alone.")+" I have your acceptance sheet. Pull your objection or I send it to every family.")
			offer("own","Publish my signed test first • surrender anonymity","conflict")
			offer("hide","Call his bluff • keep the test out of print","conflict")
		"conflict":
			show(8,"Adrian","Union office   20:32   ·   Tomorrow’s interview","Saye   ·   private call","My first job was driving the night bus. I still know half those families. I need counsel who can keep the depot open. Can you get Venn off this case before the morning?")
			offer("deal","Accept the interview • give Saye my findings","crosscheck")
			offer("recuse","Withdraw • let the union see my own advice","crosscheck")
		"crosscheck":
			show(8,"Adrian","Winter minutes open beside tonight’s diary","Adrian   ·   thought","Venn asked Inez what a complaint would save. I told him exactly how I’d interfere. If I stop him now, who benefits? I can get one witness before the night shift.")
			if has("public") or has("summon"):
				offer("minutes_check","Compare my original minutes with the signed booking","challenge")
			offer("crew_check","Ask Leon to verify the time on his card","challenge")
			offer("directory","Ask Celia for the source of the first enquiry","challenge")
		"challenge":
			var answer := "He kept my warning about the witness rule. Then he filed under his own name. He was counting on an objection." if has("public") else "He booked me upstairs during the only transfer I could challenge. That was deliberate."
			var person := "Adrian   ·   thought"
			if has("crew_check"):
				person = "Leon Park   ·   phone"
				answer = "I’ve missed bedtime twice this week. Find yourself another witness." if harmed() else "He asked where you’d be, not what the rules were. I kept the card. You can have it."
			elif has("directory"):
				person = "Celia Ward"
				answer = "A reporter signed for that ledger. I won’t give her name to your prospective employer." if has("ledger") and has("deal") else "My first boss made me keep both carbons. He said one was for when the director forgot. Venn asked about your shift in winter."
			show(8,"Adrian","Union office   21:05",""+person,answer)
			if verified_conflict():
				offer("disqualify","Challenge Venn’s standing • bar his submissions","judgment")
			offer("indemnity","Trade my case file for protection for the operators","judgment")
			offer("conceal","Keep the enquiry private • let the filing stand","judgment")
		"judgment":
			var words := "The complaints officer has no record of your objection. Venn keeps his standing."
			if has("disqualify"): words = "His contractor submissions are out. Independent evidence still counts. We’re opening a separate review of your advice."
			if has("indemnity"): words = "Saye agreed. Nobody on that shift can be sued. He wants your original file." if has("deal") else "Saye won’t sign. Ruth’s union is taking your file to outside counsel."
			show(8,"Adrian","Union desk   21:35","Duty clerk",words)
			go("coalition","Return Nia’s call")
		"coalition":
			show(4,"Adrian","21:41    ·    Mara calls from the union hall","Mara Vale",("Leon’s sister picked his boy up in her slippers. Elias knew about the train. He asked me how late she’d wait." if harmed() else "I got Leon home. There was a reporter at the station asking about the man who arranged his shift.")+" Ruth’s here. Can we meet before the broadcast?")
			offer("circle","Invite everyone involved • include Saye","meeting")
			offer("outside_counsel","Keep Saye out • ask the union to protect the crew","meeting")
		"meeting":
			show(9,"Adrian","21:56    ·    Dispatch break room","Ruth Calder",("Saye’s brought the acceptance sheet. Venn knew what the zero meant. He let Tom carry it for seven years." if has("circle") else "I won’t ask Saye to save us. Venn tested this town like a machine. Now he’s doing it to us. Tonight we take the keys back."))
			go("copy","Give Nia the minutes")
		"copy":
			show(5,"Elias","The winter minutes    22:10","Nia","I was behind the tea urn. Adrian wrote down your question and Inez’s promise. Then you booked people like seats. Did you ever ask what Leon wanted?")
			go("confront","Lay the winter minutes beside tonight’s bookings")
		"confront":
			show(5,"Elias","Nia closes the door","Nia","I came for my father. You don't get to decide what I hear.")
			go("reckon","Let her finish")
		"reckon":
			var reveal := "You knew he’d want the file buried. You made the union lawyer go upstairs." if diverted() else "Adrian sent over your signed complaint. You wanted him to hold the box." if blocked() else "I asked the staff for their appointment slips. Every time I rang, someone already knew I was coming."
			if has("independent"):
				reveal = "Your copy gave me a way around the booth. Celia made me sign the ledger. Now the city knows exactly who came looking."
			elif has("summon") and diverted() and has("public"):
				reveal = "The winter minutes. You heard Adrian promise to intervene. You got him upstairs first, then made Mara carry the risk."
			show(12,"Elias","The appointments line up with the shift changes","Nia",reveal+" You predicted where everyone would be. Where did you put me?")
			offer("truth","Show Nia her page • give her the list of appointments","design")
			offer("threaten","Keep it • let her believe I still control access","design")
		"design":
			show(7,"Elias","Farewell studio    22:45    ·    Custody agreement","Elias   ·   thought","One attachment. The test could stop tomorrow’s rollout. The orders could put Saye in front of the families. Jo would have wanted both.")
			offer("trial","Attach my failed test • seek suspension","prep")
			offer("names","Attach the chain of command • seek a public hearing","prep")
		"prep":
			show(11,"Elias","Service landing    23:10","Lift attendant","You’re the last one with kit up here, Mr Venn. Night shift wants the rigging cleared. What time can I give them?")
			go("exit","Write “after the first ferry” and initial the margin")
		"exit":
			show(11,"Elias","Service landing    ·    A spanner slips through the grating","Lift attendant","There goes my best… Oh. Hear that? Didn’t get far. I’ll fetch it in the morning.")
			go("letter","Fold the carbon copy into my cuff")
		"letter":
			show(10,"Elias","23:18    ·    An unsent letter addressed to Saye","Elias   ·   thought","Jo used to send Christmas cards to half these houses. If Saye thinks I’ll print the addresses, he’ll have to call me back.")
			offer("decoy","Threaten disclosure • seal the real list with Eva","catch")
			offer("risk","Show Saye the full list • make the threat credible","catch")
		"catch":
			show(11,"Elias","23:32    ·    A second set of initials in the margin","Elias   ·   thought","That ink’s still wet. I don’t want the only copy of my evidence in this building.")
			offer("editor","Trust Eva with the copy • risk publication","roof")
			offer("union","Trust the union • protect names, risk delay","roof")


func finish() -> void:
	match scene:
		"roof":
			show(7,"Nia","V    Checkmate    ·    Farewell studio    23:41","Eva",("Saye sent us the acceptance sheet." if has("hide") else "Venn beat Saye to it. He published his own test.")+" Elias signed the zero. And he used your father to bring us here. What can we prove before midnight?")
			if has("run_item") and has("expose") and not harmed():
				offer("calder","Read Ruth’s signed statement • name the supervisor","crew")
			if has("cert"): offer("order","Name Saye from the certified order","crew")
			if has("protect") or has("listen") or has("trace"): offer("voice","Report the instruction without the names","crew")
			if has("admit"): offer("advice","Read Adrian’s admission • challenge Dad’s settlement","crew")
			if has("ledger"): offer("edit","Confirm the redaction without disclosing addresses","crew")
			offer("gap","Demand an open inquiry into the missing interval","crew")
			offer("reply_right","Put Saye on the live line • give up the introduction","live")
		"live":
			show(13,"Nia","Live line   ·   Thirty seconds before handover","Corin Saye",("You’ve seen my signature. You know who authorised those buses." if has("cert") else "Your father shouldn’t have carried the blame alone.")+" Give me the first question. I’ll clear Tomas on air if you leave the contract out.")
			offer("amnesty","Take the correction for Dad • let the renewal go unchallenged on air","bargain")
			offer("interrupt","Read back the allocation • risk Saye cutting the feed","bargain")
		"bargain":
			var proof := has("cert") or (has("run_item") and not has("withdraw") and has("expose") and not harmed())
			show(5,"Nia","Control booth   ·   The on-air lamp goes dark","Eva",("I got him saying your father followed orders. Now they’ll quote us on that contract." if has("amnesty") else ("He cut us off. I have enough independent confirmation to carry the correction ourselves." if proof else "He pulled the line before the answer. Tomorrow’s front page is still blank.")))
			go("crew","Take the recording to the gallery")
		"crew":
			var loss := "Leon lost the shift. His boy waited up for him." if harmed() else "Leon got home. Now the city wants him to testify."
			show(4,"Mara","Transmission gallery    23:47","Mara Vale",loss+(" Saye brought a letter from Venn to the union." if has("circle") else " Saye just rang from downstairs.")+" Venn’s threatening to send our addresses to the families.")
			go("ward","Bring the crew to confront him")
		"ward":
			var personal := "I gave you the ledger because you promised to keep those people safe." if has("ledger") else "They think I hid nine minutes to protect Saye. I hid the addresses of the people who called."
			show(6,"Nia","Records booth    23:48","Celia Ward",personal+" I can hold the security feed on an empty roof. Get him away from that phone.")
			if has("context") and has("run_item"):
				line = "You printed my explanation. I’m returning the favour. I’ll leave the security feed running. Someone should see what they’re doing up there."
			go("pact","Follow Ruth out to the platform")
		"pact":
			show(14,"Nia","Maintenance platform    23:50","Ruth Calder",("He sent Saye my son’s address." if has("risk") else "He named my street. Saye says he has the rest.")+" Seven years I’ve watched him get away with that signature. A lockout won’t stop him walking out of here with a copy.")
			if has("protect"): line = "You kept your word about the crew. Get him off that platform, Nia. Saye’s been asking which switch drops the floor."
			go("threat")
		"threat":
			show(13,"Nia","The last group leaves the roof","Corin Saye","He’s standing on the old stage. Drop it. They’ll call it a demolition accident. If he walks away he’ll do this to the next family.")
			go("intent","Look to Adrian")
		"intent":
			show(8,"Adrian","The console needs three keys","Adrian",("I represented those people. He went after their children." if has("risk") else "If we stop him here nobody has to live behind a locked door.")+" I know what we’re about to do. I’m staying.")
			if has("recuse") or has("outside_counsel"):
				line = "I’ll revoke his pass. That’s all. I sold a good man’s silence once already. Nia, keep your microphone on."
			go("choice","Turn the union key")
		"choice":
			show(8,"Adrian","Emergency console    23:53","Celia Ward",("The camera’s still running. I’m sending the feed to Eva. Get Venn inside." if has("context") and has("run_item") else "I froze the camera. Our addresses are on his phone. Take his access away. I can’t watch this."))
			offer("joint","Sign the register as submitted • retain the attachment","switch")
			offer("veto","Strike Venn’s attachment • take personal responsibility","switch")
		"switch":
			show(14,"Nia","23:56    ·    Mara shuts the gate","Adrian",("I struck his file from the record." if has("veto") else "All three signatures. He’s locked out.")+" Nia, I told your father he could trust me. I can’t ask you to. Just step back.")
			if has("protect"): line += " Ruth won’t touch the switch. Saye’s moving towards it."
			offer("warn","Shout a warning • betray the others","edge")
			offer("stay","Take his phone away • leave him on the platform","edge")
		"edge":
			show(7,"Elias","The harbour below    23:58","Nia",("Elias! Move!" if has("warn") else "Look at me. I’ve got your phone.")+" You put me on a schedule. How much time did I get to miss my father?")
			if has("advice"): line = "I read out the advice Dad got. I never read the end. He asked Adrian to make sure you weren’t alone after Jo died."
			if has("amnesty"): line = "I gave up the story to clear Dad. Tell me you’d have done that for Jo."
			go("drop","Answer her")
		"drop":
			show(7,"Elias",("Saye reaches past Ruth" if has("protect") else "Ruth’s hand closes on the switch"),"Elias",("I gave you ten minutes. When they handed me Jo’s coat I sat there till dark." if has("truth") else "Ten minutes. I sat through the whole inquiry with Jo’s keys in my hand. I could’ve cleared him then."))
			if has("advice"): line = "He brought food round every Tuesday. I let him wash up. I couldn’t bring myself to tell him."
			if has("amnesty"): line = "I’d have given her anything. Except the one seat I knew she’d need."
			go("fall","Hold her gaze")
		"fall":
			show(15,"Nia","23:59    ·    The floor gives way","Nia","Give me your hand. Elias! Give me your hand!")
			go("black","Reach for his sleeve")
		"black":
			show(-1,"Nia","A metal crash. Then only the wind.","Nia","Elias?   …   Oh God. Where’s the light? Somebody get a light down there.")
			go("result")
		"result":
			show(5,"Nia","00:01    ·    Independent newsroom","Eva",verdict()+" "+("Saye’s signature is on air." if has("order") else ("We confirmed the diversion. The crew stay anonymous." if has("voice") else "The inquiry request is public.")))
			if has("amnesty"): line=verdict()+" Saye cleared your father. He’s already calling the silence on the contract an endorsement."
			if has("interrupt"): line=verdict()+(" Our correction ran without Saye." if has("cert") or (has("expose") and has("run_item") and not harmed()) else " No correction. Saye walked.")
			if has("calder"): line=verdict()+" Ruth’s been called in to answer for the instruction."
			go("reckoning","Read the night desk’s final correction")
		"reckoning":
			var family := "Ruth’s son has to move. Saye kept the addresses." if has("risk") else "Eva opened the sealed letter. There was never a public mailing."
			if has("advice"): family = "The union is reopening Tomas’s settlement. Adrian withdrew from the city job."
			if has("edit"): family = "Celia has released the redaction ledger. The addresses stay sealed."
			var decision := "Nia’s warning is on the studio mic. The police want the original." if has("warn") else "Nia turns over the phone. Her prints are on it."
			if has("context") and has("run_item"): decision = "Celia kept the camera on. The police have the whole thing."
			show(5,"Nia","00:02    ·    Before the last crossing","Eva",family+" "+decision)
			go("credits","Leave Dad’s cassette running")
		"credits":
			show(-1,"","THE HUMAN VARIABLE     •     PART I","The Second Bell","Created by Siddhant Sarthak\nOriginal illustrations and score · OpenAI tools\nBuilt with Godot   /   Full licences in the main menu")
			go("after","Finish credits")
		"after":
			show(11,"Elias","00:06    ·    Service landing    ·    Elias flexes a bleeding hand","Elias   ·   thought","I couldn’t make them stand together against Saye. I could make them stand together against me. "+("Adrian beat me. He cut my evidence out." if has("veto") or has("disqualify") else "I didn’t know who’d be standing at the switch."))
			go("receipt","Unfold the carbon inside my cuff")
		"receipt":
			var packet := "the zero-seat test" if has("trial") else "Saye’s chain of command"
			var status := "Three signatures transferred "+packet+" to an independent examiner."
			if has("disqualify") or has("veto"):
				status="Attachment excluded by counsel. "+("Eva’s copy survived outside the case." if has("editor") else "Union copy retained in confidence.")
			show(12,"Elias","The winter minutes    ·    Behind the tea urn","Elias   ·   thought","I filed "+packet+" where only a joint objection could move it. "+status)
			go("unknown","Check the other signature")
		"unknown":
			show(11,"Elias","Service exit    ·    The red light goes out","Elias   ·   thought","The spanner’s still here. My copy says first ferry. Someone changed the original to eleven fifty. Ten minutes before I fell.")
			go("last","Read the message")
		"last":
			show(-1,"","An incoming message   ·   The sender’s initials match","Unknown","You were supposed to die.")
			go("end","Put the phone away")
		"end":
			show(-1,"","","","THE HUMAN VARIABLE WILL RETURN.")

func verdict() -> String:
	if has("joint") and has("trial") and not has("disqualify"):
		return "The examiner has the test. Renewal is frozen."
	if has("editor") and has("trial") and (has("own") or has("cert")):
		return "Eva’s copy and independent evidence stopped the renewal."
	if has("joint") and not has("disqualify"):
		return "An examiner has the chain of command. Renewal goes ahead under review."
	return "No independent challenge in time. At six the same rules go back into effect."


func plan_label() -> String:
	if scene not in ["material","reserve","condition","fallback","outside","read"]: return ""
	var parts := PackedStringArray()
	for key: String in ["porter","summon","clerk","public","paystub","private","witness","records","notice","time","law","source"]:
		if has(key):
			parts.append({"porter":"Leon","summon":"Adrian","clerk":"Inez","public":"Public dispute","paystub":"Pay slip","private":"Private test","witness":"Cart clerk","records":"Records clerk","notice":"If posted","time":"18:51","law":"Counsel","source":"Ruth"}[key])
	return "    ›    ".join(parts)

func cinematic() -> bool:
	return choices.size()==1 and scene in ["call","torch","child","dark","dispatch","keys","cat","father","gap","minutes","promise","counter","turn","answer_wait","confront","ward","pact","threat","intent","edge","drop","fall","black","result","reckoning","after","unknown"]

# Optional physical receipts share the existing legal input log. B1 histories
# without these entries still replay exactly as recorded.
const TASKS := {
	"mara":{"inspect_tag":"Cart   ·   Turn over the label","ask_leon":"Leon   ·   Who has to stay?"},
	"press":{"inspect_rights":"Wall register   ·   Check access","ask_inez":"Press desk   ·   Speak to Inez"},
	"before_booth":{"open_booth":"Slide the booth door","start_deck":"Enter Booth Four   ·   Press play"},
	"adrian":{"inspect_case":"Case file   ·   Read my advice","inspect_booking":"Register   ·   Compare bookings"}
}

func checks() -> Dictionary:
	var left: Dictionary = TASKS.get(scene,{}).duplicate()
	for id: String in left.keys():
		if has(id): left.erase(id)
	if left.has("open_booth"): left.erase("start_deck")
	return left

func inspection_text() -> Array:
	match scene:
		"mara":
			if has("inspect_tag"): return ["Mara   ·   under the paper label","Empty case, it says. Then why’s there a full reel in my hands? Leon signed the weight slip. I need to talk to him."]
			if has("ask_leon"): return ["Leon","They docked my pay for the last late van. If you’re keeping a box, check the weight against the label first."]
			return ["Mara","The driver’s got his coat on. If I sign without checking that cart, the next mistake goes on Leon’s pay slip."]
		"press":
			if has("inspect_rights"): return ["Visiting register",("Witness required. A filed hold can be challenged at records." if has("posted") and has("share") and blocked() else "Listening by appointment. No copies. Ask at the desk for supervised access.")]
			if has("ask_inez"): return ["Inez","I can help you listen. I can’t change the book. Check what they’ll make you sign first."]
			return ["Nia   ·   thought","Dad hated that press window. Now I need the woman behind it to let me hear his last shift."]
		"source_check":
			show(6,"Nia","Records office   ·   Celia turns off the photocopier","Celia Ward",("You have the order number. That only proves a form was issued." if has("logs") else "The union promised custody. It didn’t promise you a copy.")+" I’ve got the correction slip. You can print my reason for the cut or put another witness on record.")
			offer("context","Print the city’s explanation alongside Dad’s missing time","dispatch_note")
			offer("expose","Ask the shift supervisor to contradict her on record","dispatch_note")
		"dispatch_note":
			var response := "Name me. Leave the night crew out of it. I read a signed order at 18:13."
			if harmed(): response = "I saw the porter’s overtime report. You’ll have to go on without me."
			show(9,"Nia","Dispatch office    18:55","Ruth Calder",("I can confirm the addresses were there. Celia took out the order as well. Your editor owes us a correction." if has("context") else response))
			offer("withdraw","Withdraw the item • lose the evening edition","adrian")
			offer("run_item","Print what I can stand behind • sign with my own name","adrian")
		"before_booth":
			return ["Inez","I’ve released the lock. Slide the door, then use the blue key on the deck. I’ll stay out here." if not has("open_booth") else "You’ve got the room to yourself. Take your time."]
		"adrian":
			if has("inspect_case"): return ["Adrian   ·   private notes","My own handwriting. ‘Do not appeal.’ The city will pay me very well to leave this closed. Who booked the witnesses?"]
			if has("inspect_booking"): return ["Duty register","Venn’s name appears on both sides of the dispute." if has("public") else "No public complaint from the contractor. Check your own case before signing."]
			return ["Adrian Holt","Nia’s asking me to reopen the file that made my career. I have three minutes before they close the register."]
	return ["",""]

func harmed() -> bool:
	return has("recount") or has("file") and has("porter") and not has("witness")

func verified_conflict() -> bool:
	return has("minutes_check") or (has("crew_check") and not harmed()) or (has("directory") and not (has("ledger") and has("deal")))

# These short exchanges play within the shot. Skipping them cannot make a decision.
func prelude() -> Array:
	match scene:
		"dark": return [["Mother","It is. Wave at him."],["Child","He saw us."]]
		"dispatch": return [["Tomas   ·   dispatch","Eastbank is still waiting."]]
		"booth": return [["Control   ·   radio","Keep the buses at the Exchange."]]
		"gap": return [["Inquiry chair","The recording is missing. We have the written log."]]
		"pay": return [["Leon Park","Seven o'clock train. Apparently that's a scheduling preference."]]
		"orderbook": return [["Adrian Holt","I represented Nia's father. I let them call it a malfunction."]]
		"before_booth": return [["Inez","It's ready. Booth Four. Take your time."]]
		"test":
			if has("cert"): return [["Adrian   ·   on speaker","The register matches my copy. Saye signed it. They chose the Exchange over Eastbank."]]
		"intent":
			if has("admit") or has("advice"): return [["Adrian   ·   to Nia","Your father asked me to fight. I told him to take the settlement. I was afraid I'd lose."]]
		"black": return []
		"school": return [["Child   ·   Eastbank, seven years ago","What's the second bell for?"],["Mother   ·   Eastbank","It means, I'm coming back."]]
	return []
