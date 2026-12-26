extends Node
## Static game content for RESTORE BAY. All numbers live here so the game is
## easy to tune without touching the gameplay code.

const TITLE := "RESTORE BAY"
const SUBTITLE := "DETAIL MASTER"
const VERSION := "1.2.0"

## Cleaning tools. `layer` is the dirt layer the tool works on, `mode` says if it
## removes dirt, adds foam/polish or is a tap action.
const TOOLS := {
	"hand": {
		"name": "Hands",
		"icon": "res://assets/ui/tool_hand.svg",
		"layer": "",
		"mode": "grab",
		"radius": 0.1,
		"power": 1.0,
		"sound": "",
		"particle": "",
		"hint": "Drag the rubbish into the bin.",
	},
	"vacuum": {
		"name": "Vacuum",
		"icon": "res://assets/ui/tool_vacuum.svg",
		"layer": "mud",
		"mode": "remove",
		"radius": 0.085,
		"power": 0.62,
		"sound": "vacuum",
		"particle": "dust",
		"hint": "Sweep the vacuum over the dirty seats and carpet.",
	},
	"sponge": {
		"name": "Sponge",
		"icon": "res://assets/ui/tool_sponge.svg",
		"layer": "rust",
		"mode": "remove",
		"radius": 0.07,
		"power": 0.5,
		"sound": "scrub",
		"particle": "bubble",
		"hint": "Scrub the stains out of the upholstery.",
	},
	"foam": {
		"name": "Foam Cannon",
		"icon": "res://assets/ui/tool_foam.svg",
		"layer": "foam",
		"mode": "add",
		"radius": 0.115,
		"power": 0.85,
		"sound": "foam",
		"particle": "foam",
		"hint": "Cover the whole body in thick foam.",
	},
	"washer": {
		"name": "Pressure Washer",
		"icon": "res://assets/ui/tool_washer.svg",
		"layer": "mud",
		"mode": "remove",
		"radius": 0.09,
		"power": 0.9,
		"sound": "spray",
		"particle": "water",
		"hint": "Blast the foam and mud away.",
	},
	"rust": {
		"name": "Rust Scrubber",
		"icon": "res://assets/ui/tool_rust.svg",
		"layer": "rust",
		"mode": "remove",
		"radius": 0.065,
		"power": 0.55,
		"sound": "scrub",
		"particle": "dust",
		"hint": "Work the scrubber on the corroded spots.",
	},
	"wrench": {
		"name": "Repair Kit",
		"icon": "res://assets/ui/tool_wrench.svg",
		"layer": "",
		"mode": "tap",
		"radius": 0.1,
		"power": 1.0,
		"sound": "",
		"particle": "",
		"hint": "Tap the damaged part to repair it.",
	},
	"polish": {
		"name": "Ceramic Polish",
		"icon": "res://assets/ui/tool_polish.svg",
		"layer": "polish",
		"mode": "add",
		"radius": 0.1,
		"power": 0.55,
		"sound": "polish",
		"particle": "spark",
		"hint": "Buff the paint until it glows.",
	},
}

const TOOL_ORDER := ["hand", "vacuum", "sponge", "foam", "washer", "rust", "wrench", "polish"]

## Tool upgrades: cost in coins, radius and power multipliers.
const UPGRADES := [
	{"radius": 1.0, "power": 1.0, "cost": 0},
	{"radius": 1.18, "power": 1.2, "cost": 260},
	{"radius": 1.34, "power": 1.45, "cost": 520},
	{"radius": 1.5, "power": 1.75, "cost": 900},
]

# Glass centre, lamp, door and wheel arch in the baked 3:2 frame.
const ANCHORS := {
	"hatch": [Vector2(.44,.25), Vector2(.39,.53), Vector2(.72,.52), Vector2(.57,.53)],
	"van": [Vector2(.35,.30), Vector2(.36,.59), Vector2(.74,.50), Vector2(.51,.60)],
	"pickup": [Vector2(.39,.22), Vector2(.38,.47), Vector2(.7,.42), Vector2(.51,.51)],
	"sedan": [Vector2(.48,.27), Vector2(.36,.53), Vector2(.7,.48), Vector2(.54,.47)],
	"coupe": [Vector2(.48,.26), Vector2(.39,.53), Vector2(.73,.5), Vector2(.56,.45)],
	"classic": [Vector2(.51,.29), Vector2(.38,.52), Vector2(.72,.51), Vector2(.52,.49)],
	"suv": [Vector2(.45,.23), Vector2(.35,.43), Vector2(.71,.44), Vector2(.51,.5)],
	"exotic": [Vector2(.42,.33), Vector2(.37,.54), Vector2(.73,.51), Vector2(.56,.45)],
}

func part_position(model: String, part: String) -> Vector2:
	return ANCHORS[model][["windshield", "headlight", "dent", "rusthole"].find(part)]

var VEHICLES := {
	"hatch": {
		"name": "Muddy Hatch",
		"model": "Micro hatch",
		"exterior": "res://assets/vehicles/hatch_exterior.svg",
		"interior": "res://assets/vehicles/hatch_interior.svg",
		"color": Color("#1f9e94"),
		"blurb": "A little city runabout that came back from a very muddy festival.",
	},
	"van": {
		"name": "Filthy Van",
		"model": "Work van",
		"exterior": "res://assets/vehicles/van_exterior.svg",
		"interior": "res://assets/vehicles/van_interior.svg",
		"color": Color("#c3ccd3"),
		"blurb": "Ten years of toolboxes, coffee cups and fast food.",
	},
	"pickup": {
		"name": "Rust Pickup",
		"model": "Pickup truck",
		"exterior": "res://assets/vehicles/pickup_exterior.svg",
		"interior": "res://assets/vehicles/pickup_interior.svg",
		"color": Color("#b8402f"),
		"blurb": "A farm truck with a healthy crop of rust.",
	},
	"sedan": {
		"name": "Night Sedan",
		"model": "Executive sedan",
		"exterior": "res://assets/vehicles/sedan_exterior.svg",
		"interior": "res://assets/vehicles/sedan_interior.svg",
		"color": Color("#252b33"),
		"blurb": "A black saloon that lost its shine in the city.",
	},
	"coupe": {
		"name": "Track Coupe",
		"model": "Sports coupe",
		"exterior": "res://assets/vehicles/coupe_exterior.svg",
		"interior": "res://assets/vehicles/coupe_interior.svg",
		"color": Color("#efc333"),
		"blurb": "Track day hero. Brake dust everywhere.",
	},
	"classic": {
		"name": "Heritage Cruiser",
		"model": "Classic cruiser",
		"exterior": "res://assets/vehicles/classic_exterior.svg",
		"interior": "res://assets/vehicles/classic_interior.svg",
		"color": Color("#eee4cc"),
		"blurb": "A family heirloom that deserves a full restoration.",
	},
	"suv": {"name": "Summit 4X", "model": "Trail SUV", "color": Color("#486343"), "blurb": "A river crossing left its mark."},
	"exotic": {"name": "Solar V12", "model": "Supercar", "color": Color("#ef6411"), "blurb": "A last-minute concours entry."},
}

func _ready() -> void:
	for model in VEHICLES:
		VEHICLES[model]["exterior"] = "res://assets/studio/%s.png" % model
		VEHICLES[model]["interior"] = "res://assets/studio/%s_cab.jpg" % model

## Keep original IDs for returning players.
const LEVELS := [
	{
		"id": "l1", "vehicle": "hatch", "name": "Festival Rescue",
		"par_time": 150.0, "pay": 130, "trash": 5, "grime": 0.72, "rust": 0.42,
		"repairs": [], "scene": "grass",
		"intro": "Weekend mud, sticky seats and a lot of rubbish.",
	},
	{
		"id": "l2", "vehicle": "van", "name": "Work Van Overhaul",
		"par_time": 175.0, "pay": 190, "trash": 7, "grime": 0.84, "rust": 0.6,
		"repairs": ["headlight"], "scene": "workshop",
		"intro": "A builder's van with a broken headlight.",
	},
	{
		"id": "l3", "vehicle": "pickup", "name": "Farmyard Revival",
		"par_time": 200.0, "pay": 260, "trash": 9, "grime": 0.92, "rust": 0.76,
		"repairs": ["windshield", "headlight"], "scene": "grass",
		"intro": "Clay, straw and a cracked windshield.",
	},
	{
		"id": "l4", "vehicle": "sedan", "name": "Executive Detail",
		"par_time": 220.0, "pay": 340, "trash": 10, "grime": 0.98, "rust": 0.88,
		"repairs": ["windshield", "dent"], "scene": "workshop",
		"intro": "A luxury saloon covered in road film and scuffs.",
	},
	{
		"id": "l5", "vehicle": "coupe", "name": "Track Day Comeback",
		"par_time": 240.0, "pay": 430, "trash": 12, "grime": 1.05, "rust": 0.96,
		"repairs": ["headlight", "windshield", "dent"], "scene": "workshop",
		"intro": "Brake dust, rubber marks and a dented fender.",
	},
	{
		"id": "l6", "vehicle": "classic", "name": "Heritage Restoration",
		"par_time": 270.0, "pay": 620, "trash": 14, "grime": 1.15, "rust": 1.1,
		"repairs": ["windshield", "headlight", "dent", "rusthole"], "scene": "grass",
		"intro": "Bring this classic back to life.",
	},
	{"id":"l7", "vehicle":"suv", "name":"River Crossing", "par_time":285.0, "pay":780, "trash":13, "grime":1.45, "rust":1.22, "repairs":["rusthole","dent","windshield"], "scene":"workshop", "intro":"Clear the trail mud and repair the arch."},
	{"id":"l8", "vehicle":"exotic", "name":"Concours Night", "par_time":210.0, "pay":1050, "trash":8, "grime":1.2, "rust":1.32, "repairs":["headlight","dent","windshield","rusthole"], "scene":"workshop", "intro":"Restore the show car before judging starts."},
]

const REPAIR_PARTS := {
	"headlight": {"label": "Broken headlight", "pos": Vector2(0.21, 0.66), "reward": 60},
	"windshield": {"label": "Cracked windshield", "pos": Vector2(0.5, 0.34), "reward": 80},
	"dent": {"label": "Dented fender", "pos": Vector2(0.79, 0.6), "reward": 70},
	"rusthole": {"label": "Rusted arch", "pos": Vector2(0.17, 0.78), "reward": 90},
}

const TRASH_KINDS := ["bag", "bottle", "can", "box", "tire", "rag", "cup"]

const ACHIEVEMENTS := [
	{"id":"master_bay", "name":"Master Workshop", "desc":"Fully upgrade your bay.", "icon":"ic_garage"},
	{"id":"concours", "name":"Best in Show", "desc":"Earn three stars on Concours Night.", "icon":"ic_trophy"},
	{"id": "first_wash", "name": "First Sparkle", "desc": "Finish your first restoration.", "icon": "ic_star"},
	{"id": "three_stars", "name": "Perfectionist", "desc": "Earn 3 stars on any job.", "icon": "ic_trophy"},
	{"id": "trash_50", "name": "Clean Sweep", "desc": "Collect 50 pieces of rubbish.", "icon": "ic_check"},
	{"id": "coins_1000", "name": "Big Earner", "desc": "Earn 1,000 coins in total.", "icon": "ic_coin"},
	{"id": "all_cars", "name": "Full Collection", "desc": "Restore every vehicle.", "icon": "ic_garage"},
	{"id": "speed_run", "name": "Fast Hands", "desc": "Finish a job in under 90 seconds.", "icon": "ic_chart"},
	{"id": "upgrade", "name": "Tool Collector", "desc": "Upgrade any tool once.", "icon": "ic_shop"},
	{"id": "daily", "name": "Regular Customer", "desc": "Claim a daily bonus.", "icon": "ic_calendar"},
]

const BACKGROUNDS := {
	"grass": "res://assets/ai/bg_outdoor.png",
	"workshop": "res://assets/ai/bg_workshop.png",
}

const SHOP_ITEMS := [
	{"id": "vacuum", "name": "Vacuum", "desc": "Stronger suction and a wider nozzle."},
	{"id": "sponge", "name": "Sponge", "desc": "Lifts interior stains faster."},
	{"id": "foam", "name": "Foam Cannon", "desc": "Thicker foam, quicker coverage."},
	{"id": "washer", "name": "Pressure Washer", "desc": "More pressure, wider fan."},
	{"id": "rust", "name": "Rust Scrubber", "desc": "Cuts corrosion quicker."},
	{"id": "polish", "name": "Ceramic Polish", "desc": "Buffs a deeper shine."},
]

const DAILY_COINS := 120


func level(index: int) -> Dictionary:
	return LEVELS[clampi(index, 0, LEVELS.size() - 1)]


func level_by_id(id: String) -> Dictionary:
	for l in LEVELS:
		if l["id"] == id:
			return l
	return LEVELS[0]


func vehicle_for_level(index: int) -> Dictionary:
	return VEHICLES[level(index)["vehicle"]]


func tool(id: String) -> Dictionary:
	return TOOLS.get(id, TOOLS["hand"])


func upgrade_cost(tool_id: String, next_level: int) -> int:
	if next_level < 1 or next_level >= UPGRADES.size():
		return -1
	return int(UPGRADES[next_level]["cost"])


func star_for_score(score: int, level_index: int) -> int:
	var s := 3 if score >= 900 - level_index * 10 else (2 if score >= 720 else 1)
	return clampi(s, 1, 3)
