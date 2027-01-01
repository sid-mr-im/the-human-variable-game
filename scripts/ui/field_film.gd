extends RefCounted
## Panel, time/place, source, subtitle, optional cue. Never wait for a voice asset.
const SHEETS := [preload("res://assets/bell_history.png"),preload("res://assets/bell_present.png"),preload("res://assets/bell_winter.png"),preload("res://assets/bell_roof.png"),preload("res://assets/flood.png"),preload("res://assets/tower.png")]
const HISTORY := [
[0,"VESPER    /    Eastbank waterfront     •     Seven years ago, 17:20","Nia Reyes    ·    audition tape","This is Vesper. Three million people on the coast and my father’s the only one still hanging out washing.","deck"],
[0,"At home    •    Take two","Tomas Reyes","Weather forecast. The harbour will be coming indoors. Bring a towel."],
[0,"At home    •    The ferry sounds twice","Nia","Dad, it’s an audition for the radio. Can I have ten seconds without you eating toast?"],
[0,"At home    •    The ferry sounds twice","Tomas","That second bell means they’ll come back for you. Give me the burnt half. I’m late for dispatch."],
[16,"Across the harbour    •    An hour earlier","Jo Venn","My little brother designs the city’s evacuation system and this is the best bus he can afford?"],
[16,"Jo’s kitchen","Elias Venn","It seats six biscuits. Look, I ran the school route again. Cut four minutes off the walk for Mr Hall."],
[16,"Jo’s kitchen","Jo","He’ll use them to tell you about his hip. You’re coming to supper?"],
[16,"Jo’s kitchen","Elias","Of course. You, me and that highly qualified cat."],
[1,"Eastbank Primary    •    18:07","Emergency radio","The storm has breached Eastbank’s flood barriers. Severe flooding. Assemble at the school for evacuation uphill.","phone"],
[1,"School steps    •    18:10","Jo    ·    phone","We’ve got the whole street in here. I can see the buses. They’re coming for us, aren’t they?"],
[1,"School steps    •    18:10","Elias","Six buses. I’m looking at them now. I promise, Jo. I’ll get you out."],
[1,"School steps    •    18:11","Jo","I know you will. Come on, Mr Hall. He’s seen us. Look, he flashed twice."],
[17,"18:12    •    Eastbank loses power in the flood","Child at the window","Mum? Why’s our bus turning onto the bridge?"],
[9,"Dispatch    •    18:13","Ruth Calder    ·    operations","All six across to the Exchange. Saye invoked the guarantee. The system gives the financial district priority."],
[18,"City recorder    /    Independent tower recorder    •    Both running","Tomas","I object. Put that on the record. Leave one for the school, Ruth. They can’t walk out now.","deck"],
[19,"Emergency desk    •    18:14","Elias","Send one back. I designed the allocation system. Let me take control."],
[-1,"OVERRIDE REQUEST    /    EASTBANK","City dispatch terminal","MANUAL INTERVENTION DISABLED\nAuthorization: E. VENN"],
[1,"Eastbank Primary    •    Last connection","Jo    ·    phone","The water’s coming under the classroom door.","phone"],
[1,"Eastbank Primary","Elias","Get upstairs."],
[-1,"Eastbank Primary","Jo","We are upstairs."],
[-1,"18:16","Telephone","[Connection lost]"],
[3,"Relief hall    •    Next morning","Volunteer","Jo Venn? She drowned trying to get Mr Hall out. These were in her coat. Do you recognize the keys?"],
[3,"Relief hall","Elias","I’m her brother. Did anyone feed her cat? Sorry. Can you get the bag open? My hands won’t…"],
[2,"Public inquiry    •    Six months later","Celia Ward    ·    city records","The city submits the complete transcript. Mr Reyes was the last dispatcher. The finding is failure to intervene."],
[2,"Public inquiry","Adrian Holt    ·    counsel for Tomas","Complete? It jumps from 18:12 to 18:21. Where are those nine minutes?"],
[2,"Public inquiry","Tomas","That’s when I told them to turn back. My daughter’s sitting right there. Play it for her."],
[8,"After the finding    •    Union table","Adrian","They’ll leave your crew’s pensions alone if you sign. You’d have to give up the appeal."],
[19,"Private line    •    After the inquiry","Corin Saye","They’ve blamed the dispatcher, Elias. Your name won’t come up. I’ll see to that.","phone"],
[19,"Acceptance test    •    Exchange priority","Elias    ·    thought","I knew the guarantee could leave Eastbank with nothing. I approved removing the manual override. He’s protecting my signature."],
[19,"Simulation closed    •    A fresh page","Elias    ·    writing","Ruth needs her crew safe. Celia needs a clean record. Adrian needs a settlement. Saye needs the guarantee."],
[19,"Below the four names","Elias    ·    writing","Elias Venn. Needs someone else to have made the decision."],
[12,"Seven months ago    •    Tower archive meeting","Inez Bell    ·    press desk","Elias, you installed our dispatch link. Tell them what happens to the evidence when that last van leaves."],
[12,"Tower archive meeting","Elias","It leaves with the driver. Unless someone objects. Adrian, would you put your rule in the minutes?"],
[12,"Tower archive meeting","Adrian","A disputed box stays. The van goes. And if I sign a hold, I can’t certify my own evidence."],
[10,"Seven years after the flood    •    Today, 17:55","Harbour News","Tomorrow at six the city will reactivate the evacuation system with the same Exchange guarantee. Public objections close tonight at midnight."],
[10,"Elias’s apartment    •    Across from the tower","Elias    ·    thought","Seven years collecting signatures. Someone finally wants mine again."]
]

static func panel(id: int) -> AtlasTexture:
	var tex := AtlasTexture.new()
	tex.atlas = SHEETS[id/4]
	var half := tex.atlas.get_size()/2.0
	tex.region = Rect2(Vector2(id%2,(id%4)/2)*half+Vector2.ONE*5,half-Vector2.ONE*10)
	return tex

static func seconds(line: String) -> float:
	return maxf(2.6,0.95+0.36*line.split(" ",false).size()+0.22*line.count(".")+0.48*line.count("…"))
