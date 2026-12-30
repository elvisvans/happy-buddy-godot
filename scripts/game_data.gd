extends Node

# Complete bilingual game data for Happy Buddy (Godot 4)

const ANIMALS := [
	{"id": "bunny", "en": "Bunny", "zh": "小兔", "icon": "res://assets/animals/bunny.svg", "color": Color("#ffd6e7")},
	{"id": "cat", "en": "Cat", "zh": "小貓", "icon": "res://assets/animals/cat.svg", "color": Color("#ffe5b4")},
	{"id": "dog", "en": "Dog", "zh": "小狗", "icon": "res://assets/animals/dog.svg", "color": Color("#d6ecff")},
	{"id": "dino", "en": "Axolotl", "zh": "六角恐龍", "icon": "res://assets/animals/axolotl.jpg", "icon_happy": "res://assets/animals/axolotl-happy.jpg", "color": Color("#ffd8ea")},
	{"id": "shark", "en": "Baby Shark", "zh": "小鯊魚", "icon": "res://assets/animals/shark.svg", "color": Color("#c8ecff")},
	{"id": "bear", "en": "Bear", "zh": "小熊", "icon": "res://assets/animals/bear.svg", "color": Color("#f3dcc4")},
	{"id": "pig", "en": "Pig", "zh": "小豬", "icon": "res://assets/animals/pig.svg", "color": Color("#ffd4dc")},
]

const CATEGORIES := [
	{"id": "all", "en": "All", "zh": "全部主題", "icon": "res://assets/ui/sparkles.svg", "color": Color("#fff0a8")},
	{"id": "food", "en": "Food", "zh": "食物", "icon": "res://assets/items/apple.svg", "color": Color("#ffd6c9")},
	{"id": "feelings", "en": "Feelings", "zh": "情緒", "icon": "res://assets/items/happy.svg", "color": Color("#ffe5a3")},
	{"id": "colors", "en": "Colors", "zh": "顏色", "icon": "res://assets/ui/palette.svg", "color": Color("#ffd4ea")},
	{"id": "numbers", "en": "Numbers 1-20", "zh": "數字數數", "icon": "res://assets/ui/numbers.svg", "color": Color("#cde8ff")},
	{"id": "animals", "en": "Animals", "zh": "動物世界", "icon": "res://assets/items/ani-lion.svg", "color": Color("#ffe1b5")},
	{"id": "shapes", "en": "Shapes", "zh": "形狀規律", "icon": "res://assets/ui/shapes.svg", "color": Color("#d8f3c6")},
	{"id": "home", "en": "Home", "zh": "家裡物品", "icon": "res://assets/ui/home.svg", "color": Color("#f7dfc2")},
	{"id": "playground", "en": "Playground", "zh": "遊樂場", "icon": "res://assets/items/carousel.svg", "color": Color("#d0f0e4")},
	{"id": "clothes", "en": "Clothes", "zh": "穿衣服", "icon": "res://assets/items/tshirt.svg", "color": Color("#e3d4ff")},
	{"id": "treats", "en": "Animal Treats", "zh": "夥伴點心", "icon": "res://assets/items/bone.svg", "color": Color("#ffdede")},
	{"id": "world", "en": "Body & Sky", "zh": "身體與天氣", "icon": "res://assets/items/rainbow.svg", "color": Color("#c9f0ff")},
	{"id": "logic", "en": "Logic", "zh": "腦筋急轉彎", "icon": "res://assets/ui/brain.svg", "color": Color("#f5d6ff")},
	{"id": "phonics", "en": "ABC Phonics", "zh": "ABC 字母", "icon": "res://assets/ui/abc.svg", "color": Color("#d6f5d6")},
	{"id": "words", "en": "Read Words", "zh": "英文單字", "icon": "res://assets/items/book.svg", "color": Color("#fff2bd")},
]

const FIND_SCENES := [
	{
		"id": "home", "en": "Home", "zh": "家裡", "icon": "res://assets/ui/home.svg",
		"bg": "res://assets/rooms/find-home.svg", "color": Color("#f9e3c6"),
		"props": ["clock", "lamp", "book", "door", "bed", "chair", "toy", "ball"]
	},
	{
		"id": "playground", "en": "Playground", "zh": "遊樂場", "icon": "res://assets/items/carousel.svg",
		"bg": "res://assets/rooms/find-playground.svg", "color": Color("#d3f2db"),
		"props": ["sun", "tree", "carousel", "swing", "slide", "flower", "ball", "bike"]
	},
	{
		"id": "kitchen", "en": "Kitchen", "zh": "廚房", "icon": "res://assets/ui/kitchen.svg",
		"bg": "res://assets/rooms/find-kitchen.svg", "color": Color("#ffe2c6"),
		"props": ["apple", "banana", "milk", "cup", "cookie", "cake", "bread", "juice"]
	},
	{
		"id": "closet", "en": "Closet", "zh": "衣櫃間", "icon": "res://assets/ui/closet.svg",
		"bg": "res://assets/rooms/find-closet.svg", "color": Color("#ebd9ff"),
		"props": ["hat", "glasses", "dress", "shirt", "coat", "scarf", "socks", "shoes"]
	},
	{
		"id": "street", "en": "Street", "zh": "街道", "icon": "res://assets/items/car.svg",
		"bg": "res://assets/rooms/find-street.svg", "color": Color("#d4eaff"),
		"props": ["plane", "helicopter", "sun", "cloud", "car", "bus", "truck", "taxi"]
	},
	{
		"id": "picnic", "en": "Picnic", "zh": "野餐", "icon": "res://assets/items/strawberry.svg",
		"bg": "res://assets/rooms/find-picnic.svg", "color": Color("#ffd8e0"),
		"props": ["watermelon", "strawberry", "grape", "orange", "pear", "pizza", "ice-cream", "gift"]
	},
	{
		"id": "weather", "en": "Weather", "zh": "天氣", "icon": "res://assets/items/rainbow.svg",
		"bg": "res://assets/rooms/find-weather.svg", "color": Color("#ccf2ff"),
		"props": ["sun", "cloud", "rainbow", "star", "rain", "snow", "umbrella", "moon"]
	},
	{
		"id": "classroom", "en": "Classroom", "zh": "教室", "icon": "res://assets/ui/classroom.svg",
		"bg": "res://assets/rooms/find-classroom.svg", "color": Color("#fff0be"),
		"props": ["clock", "book", "pencil", "star", "bag", "chair", "glasses", "apple"]
	},
	{
		"id": "zoo", "en": "Zoo", "zh": "動物園", "icon": "res://assets/items/ani-lion.svg",
		"bg": "res://assets/rooms/find-zoo.svg", "color": Color("#d9f5c8"),
		"props": ["ani-giraffe", "ani-owl", "ani-butterfly", "ani-monkey", "ani-lion", "ani-elephant", "ani-panda", "ani-frog"]
	},
]

const FEELING_INFO := {
	"happy": {"en": "Happy", "zh": "開心", "icon": "res://assets/items/happy.svg", "color": Color("#ffe27a")},
	"hungry": {"en": "Hungry", "zh": "餓了", "icon": "res://assets/items/hungry.svg", "color": Color("#ffc785")},
	"thirsty": {"en": "Thirsty", "zh": "渴了", "icon": "res://assets/items/thirsty.svg", "color": Color("#9fdcff")},
	"sleepy": {"en": "Sleepy", "zh": "睏了", "icon": "res://assets/items/sleepy.svg", "color": Color("#d5c2ff")},
	"sad": {"en": "Sad", "zh": "難過", "icon": "res://assets/items/sad.svg", "color": Color("#b7d4ff")},
	"angry": {"en": "Angry", "zh": "生氣", "icon": "res://assets/items/angry.svg", "color": Color("#ffb0b0")},
	"scared": {"en": "Scared", "zh": "害怕", "icon": "res://assets/items/scared.svg", "color": Color("#d9c8ff")},
	"love": {"en": "Love", "zh": "愛", "icon": "res://assets/items/love.svg", "color": Color("#ffb8d0")},
	"surprised": {"en": "Surprised", "zh": "驚訝", "icon": "res://assets/items/surprised.svg", "color": Color("#ffe599")},
}

const BASE_STICKERS := [
	{"id": "base-sun", "en": "Sunny", "zh": "大太陽", "src": "res://assets/felt/items/sun.png", "free": true},
	{"id": "base-rainbow", "en": "Rainbow", "zh": "彩虹", "src": "res://assets/felt/items/rainbow.png", "free": true},
	{"id": "base-flower", "en": "Flower", "zh": "小花", "src": "res://assets/felt/items/flower.png", "free": true},
	{"id": "base-star", "en": "Star", "zh": "星星", "src": "res://assets/felt/items/star-item.png", "free": true},
	{"id": "base-butterfly", "en": "Butterfly", "zh": "蝴蝶", "src": "res://assets/felt/items/ani-butterfly.png", "free": true},
	{"id": "base-tree", "en": "Tree", "zh": "大樹", "src": "res://assets/felt/items/tree.png", "free": true},
]

const COTTAGE_ZONES := [
	{"id": "bed",    "en": "Sleep Nook", "zh": "睡覺的地方", "icon": "res://assets/felt/items/bed.png",    "max_items": 2},
	{"id": "table",  "en": "Table",      "zh": "小桌子",     "icon": "res://assets/felt/items/lamp.png",   "max_items": 2},
	{"id": "window", "en": "Window",     "zh": "窗邊",       "icon": "res://assets/felt/items/window.png", "max_items": 2},
]

const COTTAGE_MILESTONES := [
	{"id": "grew_flower",      "en": "Grew a flower together",   "zh": "一起種出毛氈小花",   "icon": "res://assets/felt/items/flower.png"},
	{"id": "picked_outfit",    "en": "Wearing your chosen hat",  "zh": "戴上你選的可愛打扮", "icon": "res://assets/felt/items/hat.png"},
	{"id": "decorated_home",   "en": "Decorated cozy cottage",   "zh": "學會佈置溫暖小屋",   "icon": "res://assets/felt/items/lamp.png"},
	{"id": "shared_treat",     "en": "Shared a yummy treat",     "zh": "一起分享美味點心",   "icon": "res://assets/felt/items/cookie.png"},
	{"id": "bubble_play",      "en": "Sparkly bubble bath fun",  "zh": "開心的泡泡浴時光",   "icon": "res://assets/felt/toys/soap_bubble.png"},
	{"id": "shared_adventure", "en": "Explored an adventure",    "zh": "一起完成小冒險",     "icon": "res://assets/felt/items/star-item.png"},
]

const ADVENTURE_THEMES := [
	{
		"id": "picnic",
		"en": "Picnic Prep", "zh": "準備野餐",
		"icon": "res://assets/felt/items/strawberry.png",
		"story_en": "{name} is packing a yummy picnic!",
		"story_zh": "{name}想一起準備香噴噴的野餐！",
		"discover_cat": "food",
		"review_items": ["apple", "banana", "milk"],
		"new_items": ["strawberry", "watermelon", "grape", "pizza"],
		"step2": {"kind": "find", "scene_id": "picnic", "targets": ["strawberry", "watermelon", "grape"]},
		"stickers": ["p2-3", "base-sun", "base-flower"],
	},
	{
		"id": "rainy_day",
		"en": "Rainy Outing", "zh": "雨天出門",
		"icon": "res://assets/felt/items/umbrella.png",
		"story_en": "{name} hears raindrops! Let's get ready!",
		"story_zh": "{name}聽到滴答下雨聲，一起準備出門吧！",
		"discover_cat": "world",
		"review_items": ["sun", "hat", "shoes"],
		"new_items": ["rain", "umbrella", "rainbow", "coat"],
		"step2": {"kind": "flashlight", "scene_id": "weather", "targets": ["umbrella", "rainbow", "rain"]},
		"stickers": ["base-rainbow", "p2-5", "base-sun"],
	},
	{
		"id": "zoo_friends",
		"en": "Zoo Walk", "zh": "動物園散步",
		"icon": "res://assets/felt/items/ani-lion.png",
		"story_en": "{name} is visiting animal friends at the zoo!",
		"story_zh": "{name}要去動物園找好朋友玩囉！",
		"discover_cat": "animals",
		"review_items": ["ani-duck", "ani-lion", "ani-frog"],
		"new_items": ["ani-elephant", "ani-giraffe", "ani-panda", "ani-owl"],
		"step2": {"kind": "peekaboo", "scene_id": "zoo", "targets": ["ani-lion", "ani-elephant", "ani-panda"]},
		"stickers": ["base-butterfly", "base-tree", "p2-6"],
	},
	{
		"id": "bedtime_stars",
		"en": "Starry Bedtime", "zh": "晚安數星星",
		"icon": "res://assets/felt/items/moon.png",
		"story_en": "{name} is getting cozy for a starry bedtime!",
		"story_zh": "{name}準備好溫馨的晚安小睡時光囉！",
		"discover_cat": "home",
		"review_items": ["bed", "book", "lamp"],
		"new_items": ["moon", "star", "clock", "toy"],
		"step2": {"kind": "flashlight", "scene_id": "home", "targets": ["bed", "lamp", "book"]},
		"stickers": ["base-star", "p3-4", "p3-9"],
	},
	{
		"id": "kitchen_bake",
		"en": "Kitchen Treat", "zh": "小廚房點心",
		"icon": "res://assets/felt/items/cake.png",
		"story_en": "{name} is making a yummy kitchen treat!",
		"story_zh": "{name}要在小廚房準備美味小點心！",
		"discover_cat": "food",
		"review_items": ["cookie", "cake", "cup"],
		"new_items": ["bread", "juice", "banana", "apple"],
		"step2": {"kind": "find", "scene_id": "kitchen", "targets": ["cake", "cookie", "milk"]},
		"stickers": ["p1-1", "p2-1", "base-flower"],
	},
	{
		"id": "dress_up_park",
		"en": "Park Dress-Up", "zh": "公園穿新衣",
		"icon": "res://assets/felt/items/hat.png",
		"story_en": "{name} wants to dress up for the park!",
		"story_zh": "{name}想換好可愛衣服去公園玩！",
		"discover_cat": "clothes",
		"review_items": ["hat", "shoes", "shirt"],
		"new_items": ["dress", "coat", "scarf", "socks"],
		"step2": {"kind": "peekaboo", "scene_id": "closet", "targets": ["hat", "shoes", "dress"]},
		"stickers": ["p1-2", "base-flower", "base-rainbow"],
	},
	{
		"id": "playground_count",
		"en": "Sunny Park", "zh": "遊樂場數一數",
		"icon": "res://assets/felt/items/carousel.png",
		"story_en": "{name} is playing at the sunny playground!",
		"story_zh": "{name}要去陽光照耀的遊樂場玩囉！",
		"discover_cat": "playground",
		"review_items": ["ball", "slide", "swing"],
		"new_items": ["carousel", "bike", "tree", "flower"],
		"step2": {"kind": "count", "scene_id": "playground", "category": "numbers", "targets": []},
		"stickers": ["base-sun", "base-tree", "p2-9"],
	},
]

const STICKER_BOOKS := [
	{
		"id": 1, "en": "Book 1 · Friends", "zh": "第 1 本 · 好朋友",
		"stickers": [
			{"id": "p1-1", "en": "Anpanman", "zh": "麵包超人", "src": "res://assets/stickers/p1-1.png"},
			{"id": "p1-2", "en": "Melonpanna", "zh": "蜜瓜超人", "src": "res://assets/stickers/p1-2.webp"},
			{"id": "p1-3", "en": "Currypanman", "zh": "咖哩麵包超人", "src": "res://assets/stickers/p1-3.webp"},
			{"id": "p1-4", "en": "Creampanda", "zh": "奶油熊貓", "src": "res://assets/stickers/p1-4.webp"},
			{"id": "p1-5", "en": "Baikinman", "zh": "細菌人", "src": "res://assets/stickers/p1-5.webp"},
			{"id": "p1-6", "en": "Dokinchan", "zh": "紅精靈", "src": "res://assets/stickers/p1-6.webp"},
			{"id": "p1-7", "en": "Butterko", "zh": "奶油妹妹", "src": "res://assets/stickers/p1-7.webp"},
			{"id": "p1-8", "en": "Horrorman", "zh": "骷髏人", "src": "res://assets/stickers/p1-8.webp"},
			{"id": "p1-9", "en": "Shokupanman", "zh": "吐司超人", "src": "res://assets/stickers/p1-9.webp"},
		]
	},
	{
		"id": 2, "en": "Book 2 · Fun Day", "zh": "第 2 本 · 快樂一天",
		"stickers": [
			{"id": "p2-1", "en": "Jam Ojisan", "zh": "果醬爺爺", "src": "res://assets/stickers/p2-1.webp"},
			{"id": "p2-2", "en": "Kokinchan", "zh": "藍精靈", "src": "res://assets/stickers/p2-2.webp"},
			{"id": "p2-3", "en": "Dokin Basket", "zh": "紅精靈野餐籃", "src": "res://assets/stickers/p2-3.webp"},
			{"id": "p2-4", "en": "Creampanda Fun", "zh": "奶油熊貓驚喜", "src": "res://assets/stickers/p2-4.webp"},
			{"id": "p2-5", "en": "Blue Tears", "zh": "藍色小淚滴", "src": "res://assets/stickers/p2-5.webp"},
			{"id": "p2-6", "en": "Friends", "zh": "好朋友集合", "src": "res://assets/stickers/p2-6.webp"},
			{"id": "p2-7", "en": "Adventure 1", "zh": "大冒險 1", "src": "res://assets/stickers/p2-7.webp"},
			{"id": "p2-8", "en": "Adventure 2", "zh": "大冒險 2", "src": "res://assets/stickers/p2-8.webp"},
			{"id": "p2-9", "en": "All Friends", "zh": "大家一起玩", "src": "res://assets/stickers/p2-9.jpg"},
		]
	},
	{
		"id": 3, "en": "Book 3 · Seasons", "zh": "第 3 本 · 四季風景",
		"stickers": [
			{"id": "p3-1", "en": "Spring 2025", "zh": "2025 春天", "src": "res://assets/stickers/25spring_1920x1080.jpg"},
			{"id": "p3-2", "en": "Summer 2025", "zh": "2025 夏天", "src": "res://assets/stickers/25summer_1920x1080.jpg"},
			{"id": "p3-3", "en": "Autumn 2025", "zh": "2025 秋天", "src": "res://assets/stickers/25aut_1920x1080.jpg"},
			{"id": "p3-4", "en": "Winter 2025", "zh": "2025 冬天", "src": "res://assets/stickers/25winter_1920x1080.jpg"},
			{"id": "p3-5", "en": "Christmas 2025", "zh": "2025 聖誕節", "src": "res://assets/stickers/25xmas_1920x1080.jpg"},
			{"id": "p3-6", "en": "Spring 2026", "zh": "2026 春天", "src": "res://assets/stickers/26spring_1920x1080.jpg"},
			{"id": "p3-7", "en": "Summer 2026", "zh": "2026 夏天", "src": "res://assets/stickers/26summer_1920x1080.jpg"},
			{"id": "p3-8", "en": "Autumn 2024", "zh": "2024 秋天", "src": "res://assets/stickers/24aut_1920x1080.jpg"},
			{"id": "p3-9", "en": "Winter 2024", "zh": "2024 冬天", "src": "res://assets/stickers/24winter_1920x1080.jpg"},
			{"id": "p3-10", "en": "Christmas 2024", "zh": "2024 聖誕節", "src": "res://assets/stickers/24christmas_1920x1080.jpg"},
			{"id": "p3-11", "en": "Key Friends", "zh": "快樂大合照", "src": "res://assets/stickers/key_1920x1080.jpg"},
		]
	},
]

const BASE_MUSIC := [
	{"id": "bgm-50on", "web_src": "assets/music/01. Bgm 50on.mp3", "res_src": "res://assets/music/01. Bgm 50on.mp3", "en": "Bgm 50on", "zh": "輕快旋律 1", "free": true},
	{"id": "ad-06", "web_src": "assets/music/03. Ad 06 An Inst.mp3", "res_src": "res://assets/music/03. Ad 06 An Inst.mp3", "en": "Ad 06 Inst", "zh": "可愛配樂", "free": true},
	{"id": "bgm-block", "web_src": "assets/music/03. Bgm Block.mp3", "res_src": "res://assets/music/03. Bgm Block.mp3", "en": "Bgm Block", "zh": "積木樂園", "free": true},
	{"id": "bg-dokin", "web_src": "assets/music/07. Bg 04 Dokin.mp3", "res_src": "res://assets/music/07. Bg 04 Dokin.mp3", "en": "Bg Dokin", "zh": "紅精靈舞曲", "free": true},
	{"id": "rh-haru", "web_src": "assets/music/65. Rh 04 Haru.mp3", "res_src": "res://assets/music/65. Rh 04 Haru.mp3", "en": "Rh Haru", "zh": "春天散步", "free": true},
	{"id": "rh-musu", "web_src": "assets/music/66. Rh 05 Musu.mp3", "res_src": "res://assets/music/66. Rh 05 Musu.mp3", "en": "Rh Musu", "zh": "搖搖小手", "free": true},
]

const UNLOCK_MUSIC := [
	{"id": "u-courage", "web_src": "assets/unlock-music/01. Courage Ringing.mp3", "res_src": "res://assets/unlock-music/01. Courage Ringing.mp3", "en": "Courage Ringing", "zh": "勇氣之鈴", "free": false},
	{"id": "u-march", "web_src": "assets/unlock-music/02. March.mp3", "res_src": "res://assets/unlock-music/02. March.mp3", "en": "March", "zh": "進行曲", "free": false},
	{"id": "u-akhp", "web_src": "assets/unlock-music/03. Song Akhp.mp3", "res_src": "res://assets/unlock-music/03. Song Akhp.mp3", "en": "Song Akhp", "zh": "快樂歌唱 1", "free": false},
	{"id": "u-aond", "web_src": "assets/unlock-music/04. Song Aond.mp3", "res_src": "res://assets/unlock-music/04. Song Aond.mp3", "en": "Song Aond", "zh": "快樂歌唱 2", "free": false},
	{"id": "u-apts", "web_src": "assets/unlock-music/05. Song Apts.mp3", "res_src": "res://assets/unlock-music/05. Song Apts.mp3", "en": "Song Apts", "zh": "快樂歌唱 3", "free": false},
	{"id": "u-hige", "web_src": "assets/unlock-music/06. Song Hige.mp3", "res_src": "res://assets/unlock-music/06. Song Hige.mp3", "en": "Song Hige", "zh": "歡樂搖擺", "free": false},
	{"id": "u-tewo", "web_src": "assets/unlock-music/07. Song Tewo.mp3", "res_src": "res://assets/unlock-music/07. Song Tewo.mp3", "en": "Song Tewo", "zh": "拍拍小手", "free": false},
	{"id": "u-sunsun", "web_src": "assets/unlock-music/08. Sun Sun.mp3", "res_src": "res://assets/unlock-music/08. Sun Sun.mp3", "en": "Sun Sun", "zh": "太陽公公體操", "free": false},
]

const BASE_ACCESSORIES := [
	{"id": "acc_hat", "src": "res://assets/felt/items/hat.png", "slot": "head", "en": "Sun Hat", "zh": "遮陽帽", "free": true},
	{"id": "acc_flower", "src": "res://assets/felt/items/flower.png", "slot": "head", "en": "Flower Clip", "zh": "小花髮夾", "free": true},
]

const UNLOCK_ACCESSORIES := [
	{"id": "acc_star", "src": "res://assets/felt/items/star-item.png", "slot": "head", "en": "Star Crown", "zh": "星星皇冠", "free": false},
	{"id": "acc_glasses", "src": "res://assets/felt/items/eyeglasses.png", "slot": "face", "en": "Cozy Glasses", "zh": "可愛眼鏡", "free": false},
	{"id": "acc_scarf", "src": "res://assets/felt/items/scarf.png", "slot": "neck", "en": "Cozy Scarf", "zh": "暖暖圍巾", "free": false},
	{"id": "acc_cap", "src": "res://assets/felt/items/cap.png", "slot": "head", "en": "Sport Cap", "zh": "棒球帽", "free": false},
	{"id": "acc_rainbow", "src": "res://assets/felt/items/rainbow.png", "slot": "head", "en": "Rainbow Band", "zh": "彩虹髮箍", "free": false},
	{"id": "acc_heart", "src": "res://assets/felt/items/love.png", "slot": "face", "en": "Heart Cheek", "zh": "愛心貼貼", "free": false},
	{"id": "acc_tie", "src": "res://assets/felt/items/necktie.png", "slot": "neck", "en": "Party Tie", "zh": "派對領帶", "free": false},
	{"id": "acc_gift", "src": "res://assets/felt/items/gift.png", "slot": "neck", "en": "Ribbon Bow", "zh": "蝴蝶結", "free": false},
]

const TRAD_TO_SIMP := {
	"選": "选", "夥": "伙", "伴": "伴", "遊": "游", "樂": "乐", "場": "场",
	"練": "练", "習": "习", "東": "东", "貼": "贴", "紙": "纸", "書": "书",
	"設": "设", "語": "语", "體": "体", "繁": "繁", "簡": "简", "國": "国",
	"廣": "广", "話": "话", "開": "开", "關": "关", "題": "题", "難": "难",
	"進": "进", "階": "阶", "點": "点", "聽": "听", "說": "说", "讀": "读",
	"數": "数", "認": "认", "識": "识", "顏": "颜", "紅": "红", "藍": "蓝",
	"綠": "绿", "黃": "黄", "貓": "猫", "豬": "猪", "魚": "鱼", "鯊": "鲨",
	"龍": "龙", "裡": "里", "廚": "厨", "櫃": "柜", "園": "园", "氣": "气",
	"雲": "云", "傘": "伞", "餅": "饼", "乾": "干", "麵": "面", "飯": "饭",
	"雞": "鸡", "蘋": "苹", "蘿": "萝", "蔔": "卜", "襪": "袜", "褲": "裤",
	"圍": "围", "鏡": "镜", "門": "门", "燈": "灯", "電": "电", "視": "视",
	"鐘": "钟", "鑰": "钥", "飛": "飞", "機": "机", "車": "车", "輪": "轮",
	"貨": "货", "單": "单", "樹": "树", "禮": "礼", "愛": "爱", "餓": "饿",
	"睏": "困", "驚": "惊", "訝": "讶", "髒": "脏", "齒": "齿", "頭": "头",
	"臉": "脸", "腳": "脚", "動": "动", "獅": "狮", "頸": "颈", "鳥": "鸟",
	"鴨": "鸭", "龜": "龟", "鯨": "鲸", "馬": "马", "圓": "圆", "長": "长",
	"規": "规", "師": "师", "醫": "医", "鉛": "铅", "筆": "笔", "對": "对",
	"錯": "错", "試": "试", "個": "个", "們": "们", "還": "还", "這": "这",
	"來": "来", "給": "给", "買": "买", "邊": "边", "後": "后",
	"連": "连", "續": "续", "獎": "奖", "勵": "励", "鎖": "锁", "解": "解",
	"歡": "欢", "慶": "庆", "聖": "圣", "誕": "诞", "節": "节", "嗎": "吗",
	"麼": "么", "誰": "谁", "哪": "哪", "幾": "几", "響": "响", "聲": "声",
	"腦": "脑", "轉": "转", "彎": "弯", "詞": "词", "條": "条", "雙": "双",
	"隻": "只", "顆": "颗", "塊": "块", "減": "减", "總": "总", "極": "极",
	"厲": "厉", "聰": "聪", "熱": "热", "淨": "净", "讓": "让", "幫": "帮",
	"擁": "拥", "盪": "荡", "葉": "叶", "楓": "枫", "寫": "写", "畫": "画",
	"課": "课", "戰": "战", "備": "备", "準": "准", "實": "实", "寶": "宝",
	"配": "配", "翻": "翻", "張": "张", "兩": "两", "記": "记", "憶": "忆",
	"樣": "样", "步": "步", "成": "成", "功": "功", "找": "找", "牌": "牌",
	"發": "发", "陽": "阳", "薩": "萨",
	"冊": "册", "區": "区", "啟": "启", "圖": "图", "媽": "妈", "專": "专",
	"庫": "库", "換": "换", "時": "时", "氈": "毡", "確": "确", "與": "与",
	"調": "调", "請": "请", "輕": "轻", "閉": "闭", "間": "间", "闖": "闯",
	"隨": "随", "險": "险", "隱": "隐", "頁": "页", "項": "项", "顯": "显",
	"鬆": "松", "唸": "念", "覺": "觉", "聯": "联", "應": "应", "該": "该",
	"過": "过", "問": "问", "濕": "湿", "變": "变", "滾": "滚", "遠": "远",
	"溫": "温", "涼": "凉", "風": "风", "裝": "装", "護": "护", "鮮": "鲜",
	"學": "学", "為": "为", "現": "现", "當": "当", "會": "会", "從": "从",
	"緊": "紧", "滿": "满", "灑": "洒", "壞": "坏", "補": "补", "營": "营",
	"養": "养", "廳": "厅", "鍋": "锅", "盤": "盘", "擺": "摆", "載": "载",
	"運": "运", "島": "岛", "離": "离", "細": "细", "帶": "带", "級": "级",
	"組": "组", "凍": "冻", "藥": "药", "檢": "检", "講": "讲", "處": "处",
	"霧": "雾", "曬": "晒", "劃": "划", "掃": "扫", "無": "无", "賣": "卖",
	"願": "愿", "蠟": "蜡", "燭": "烛", "種": "种", "導": "导", "蟲": "虫",
	"獨": "独", "殼": "壳", "縮": "缩", "歸": "归", "強": "强", "悶": "闷",
	"濃": "浓", "煙": "烟", "滅": "灭", "燒": "烧", "結": "结", "傾": "倾",
	"趕": "赶", "囉": "啰", "線": "线", "搖": "摇", "躍": "跃", "髮": "发",
	"夾": "夹", "領": "领", "飾": "饰", "脫": "脱", "彈": "弹", "簾": "帘",
	"掀": "掀", "筒": "筒", "戲": "戏", "鬧": "闹",
	"傳": "传", "傷": "伤", "塗": "涂", "壓": "压", "壺": "壶", "壽": "寿",
	"捲": "卷", "採": "采", "撐": "撑", "檯": "台", "槳": "桨", "橢": "椭",
	"淚": "泪", "潛": "潜", "牆": "墙", "牠": "它", "皺": "皱", "繪": "绘",
	"繫": "系", "鞦": "秋", "韆": "千", "籃": "篮", "箏": "筝", "積": "积",
	"穩": "稳", "觸": "触", "訴": "诉", "謝": "谢", "轟": "轰", "農": "农",
	"達": "达", "遲": "迟", "醬": "酱", "鈴": "铃", "鐵": "铁", "靈": "灵",
	"靜": "静", "頂": "顶", "順": "顺", "須": "须", "飄": "飘", "飲": "饮",
	"飽": "饱", "騎": "骑", "髏": "髅", "鰭": "鳍", "鵝": "鹅", "鷹": "鹰",
	"齊": "齐", "烏": "乌", "爺": "爷", "綿": "绵", "織": "织", "緒": "绪",
	"兒": "儿", "員": "员", "嚇": "吓", "嚕": "噜", "帥": "帅", "揮": "挥",
	"撿": "捡", "狀": "状", "疊": "叠", "蓋": "盖", "見": "见", "計": "计",
	"許": "许", "軌": "轨", "軟": "软", "蔭": "荫", "著": "着",
	"屬": "属", "碼": "码", "暫": "暂", "餘": "余", "儲": "储", "輸": "输", "預": "预",
	"週": "周", "彙": "汇", "議": "议", "態": "态", "統": "统", "報": "报",
	"礎": "础", "獲": "获", "創": "创",
	"別": "别", "佈": "布", "繼": "继", "莊": "庄", "驟": "骤",
}

const MEMORY_ITEM_POOL: Array[String] = [
	"apple", "banana", "carrot", "cookie", "fish", "milk", "ball", "hat",
	"shoes", "dress", "car", "tree", "flower", "star", "sun", "moon",
	"cake", "strawberry", "watermelon", "pizza", "bike", "rocket", "umbrella", "gift",
]

const UI_STRINGS := {
	"app_kicker": {"en": "For little helpers", "zh": "給小小好幫手"},
	"app_title": {"en": "Happy Buddy", "zh": "快樂夥伴"},
	"pick_mode_hint": {"en": "Tap a mode to play!", "zh": "點一個模式開始玩！"},
	"first_play_today": {"en": "Let's play today!", "zh": "今天一起玩吧"},
	"streak_fmt": {"en": "Played %d days", "zh": "一起玩了 %d 天"},
	"played_day_one": {"en": "Played 1 day", "zh": "一起玩了 1 天"},
	"welcome_back_fmt": {"en": "Welcome back! %d days", "zh": "歡迎回來！已玩 %d 天"},
	"mode_daily": {"en": "Daily Play", "zh": "每日挑戰"},
	"mode_daily_desc": {"en": "%d questions · collect prizes", "zh": "%d 題闖關 · 收集貼紙配件"},
	"mode_practice": {"en": "Practice", "zh": "自由練習"},
	"mode_practice_desc": {"en": "Free play · no limit", "zh": "輕鬆玩 · 隨時換主題"},
	"mode_find": {"en": "Find It", "zh": "找東西"},
	"mode_find_desc": {"en": "%d questions · find in room", "zh": "%d 題探險 · 房間裡找一找"},
	"mode_memory": {"en": "Memory", "zh": "記憶配對"},
	"memory_title": {"en": "Memory Match", "zh": "記憶配對"},
	"memory_sub_fmt": {"en": "Tap two cards to match! %d/%d", "zh": "翻兩張找一樣的！已配對 %d/%d"},
	"memory_hint": {"en": "Medium & Big boards unlock a sticker or dress-up!", "zh": "中等和進階配對成功可以收集新貼紙或配件！"},
	"memory_size_2": {"en": "2 Pairs", "zh": "2 對"},
	"memory_size_3": {"en": "3 Pairs", "zh": "3 對"},
	"memory_size_6": {"en": "6 Pairs", "zh": "6 對"},
	"memory_restart": {"en": "New Board", "zh": "重新發牌"},
	"memory_win_title": {"en": "All matched!", "zh": "全部配對成功！"},
	"memory_win_msg_fmt": {"en": "You matched all %d pairs in %d tries!", "zh": "你用了 %d 步完成全部 %d 對配對！"},
	"btn_stickers": {"en": "Stickers", "zh": "貼紙簿"},
	"btn_songs": {"en": "Songs", "zh": "歌曲庫"},
	"btn_music": {"en": "Music", "zh": "音樂"},
	"btn_music_on": {"en": "Music ON", "zh": "音樂開"},
	"btn_settings": {"en": "Settings", "zh": "大人設定"},
	"who_buddy": {"en": "Who is your buddy?", "zh": "選一個好夥伴！"},
	"tap_friend": {"en": "Tap a cute friend", "zh": "點一點想一起玩的動物"},
	"pick_topic": {"en": "Pick a topic", "zh": "選一個主題！"},
	"what_learn": {"en": "What do you want to play?", "zh": "今天想玩什麼主題呢？"},
	"where_look": {"en": "Where to look?", "zh": "要去哪裡找東西？"},
	"tap_room": {"en": "Tap a room to explore", "zh": "點一個房間開始探險"},
	"pick_level": {"en": "Pick a level", "zh": "選一個難度！"},
	"how_many_choices": {"en": "How many choices?", "zh": "選想要幾個選項"},
	"how_many_items": {"en": "How many items in room?", "zh": "選房間裡放幾個東西"},
	"lvl1_name": {"en": "Easy", "zh": "簡單"},
	"lvl1_desc": {"en": "3 choices · Direct", "zh": "3選項 · 直覺認識"},
	"lvl1_find_desc": {"en": "4 items · Easy", "zh": "4個物件 · 輕鬆找"},
	"lvl2_name": {"en": "Medium", "zh": "中等"},
	"lvl2_desc": {"en": "3 choices · Everyday", "zh": "3選項 · 生活聯想"},
	"lvl2_find_desc": {"en": "6 items · Look close", "zh": "6個物件 · 細心找"},
	"lvl3_name": {"en": "Advanced", "zh": "進階"},
	"lvl3_desc": {"en": "4 choices · Reasoning", "zh": "4選項 · 因果推理"},
	"lvl3_find_desc": {"en": "8 items · Challenge", "zh": "8個物件 · 大挑戰"},
	"step1_pick_level": {"en": "1. Pick Level", "zh": "1. 先選難度"},
	"step2_pick_topic": {"en": "2. Tap a topic to start!", "zh": "2. 再點一個主題出發！"},
	"step2_pick_room": {"en": "2. Tap a room to explore!", "zh": "2. 再點一個房間探險！"},
	"prac_friend": {"en": "Friend", "zh": "換夥伴"},
	"prac_topic": {"en": "Topic", "zh": "換主題"},
	"prac_level": {"en": "Level", "zh": "換難度"},
	"practice_done": {"en": "Played", "zh": "已玩"},
	"try_again": {"en": "Try again!", "zh": "再試一次喔！"},
	"all_done": {"en": "All done! Great job!", "zh": "太棒了！全部完成！"},
	"great_friend": {"en": "You're a super helper!", "zh": "你是最棒的小幫手！"},
	"new_sticker": {"en": "New sticker gift!", "zh": "獲得新貼紙啦！"},
	"new_song": {"en": "New song unlocked!", "zh": "解鎖新歌曲啦！"},
	"tap_open_gift": {"en": "Tap the gift box to open!", "zh": "點一點打開驚喜禮物盒！"},
	"pick_gift_prompt": {"en": "Pick 1 gift you like!", "zh": "選一個你最喜歡的禮物吧！"},
	"gift_tag_sticker": {"en": "Sticker", "zh": "貼紙"},
	"gift_tag_accessory": {"en": "Dress-Up", "zh": "變裝配件"},
	"btn_stick_now": {"en": "Put on Canvas!", "zh": "貼到畫布上！"},
	"sticker_book_base": {"en": "Starter · Felt", "zh": "基礎 · 毛氈貼紙"},
	"village_hint": {"en": "Tap a friend or a toy house!", "zh": "點一隻毛氈夥伴，或走進小屋玩！"},
	"start_play": {"en": "Let's Go!", "zh": "出發去玩！"},
	"drag_hint": {"en": "Tap or drag a toy to your buddy!", "zh": "點一點，或拖給夥伴玩！"},
	"micro_bubbles_title": {"en": "Pop the bubbles!", "zh": "戳破泡泡！"},
	"micro_balloon_title": {"en": "Tap to blow the balloon!", "zh": "點一點吹大氣球！"},
	"micro_horn_title": {"en": "Honk the horn!", "zh": "按喇叭出發囉！"},
	"micro_xylo_title": {"en": "Play the rainbow xylophone!", "zh": "彈彈彩虹木琴！"},
	"micro_peekbox_title": {"en": "Knock the surprise box!", "zh": "敲一敲驚喜箱！"},
	"micro_stars_title": {"en": "Catch the magic stars!", "zh": "點一點收集星星！"},
	"micro_horn_btn": {"en": "HONK!", "zh": "叭叭！"},
	"micro_pump_btn": {"en": "Pump!", "zh": "打氣！"},
	"micro_knock_btn": {"en": "Knock!", "zh": "敲一敲！"},
	"micro_peek_found_fmt": {"en": "Surprise! %s!", "zh": "哇！跳出%s啦！"},
	"micro_yay": {"en": "So much fun!", "zh": "太好玩啦！"},
	"love_full": {"en": "Full of love!", "zh": "愛心滿滿！"},
	"cameo_fmt": {"en": "%s came to play with %s!", "zh": "%s來找%s玩囉！"},
	"trick_bunny": {"en": "Carrot Hop-Hop-Hop!", "zh": "胡蘿蔔三連跳！"},
	"trick_cat": {"en": "Yarn Ball Chase!", "zh": "毛線球追追追！"},
	"trick_dog": {"en": "Happy Tail Spin!", "zh": "搖尾巴轉圈圈！"},
	"trick_dino": {"en": "Heart Bubble Rings!", "zh": "愛心水泡泡圈！"},
	"trick_shark": {"en": "Big Ocean Splash!", "zh": "海浪跳跳大水花！"},
	"trick_bear": {"en": "Sweet Honey Hug!", "zh": "甜甜蜂蜜大抱抱！"},
	"trick_pig": {"en": "Rainbow Bubble Roll!", "zh": "彩虹泡泡滾滾笑！"},
	"btn_wardrobe": {"en": "Dress Up", "zh": "變裝衣櫃"},
	"wardrobe_title": {"en": "Buddy Wardrobe", "zh": "夥伴變裝衣櫃"},
	"wardrobe_sub": {"en": "Tap wool accessories to dress up your buddy!", "zh": "點一點毛氈配件，幫夥伴打扮得超可愛！"},
	"wardrobe_clear": {"en": "Take Off", "zh": "全部脫下"},
	"wardrobe_locked_hint": {"en": "Finish a game and pick this gift!", "zh": "玩完遊戲就能自己選這個禮物喔！"},
	"gacha_prompt": {"en": "Pick 1 gift you like!", "zh": "選一個你最喜歡的禮物吧！"},
	"gacha_spin_btn": {"en": "Pick!", "zh": "選這個！"},
	"new_accessory": {"en": "New dress-up gift!", "zh": "獲得新變裝配件啦！"},
	"btn_wear_now": {"en": "Wear Now!", "zh": "立刻戴上！"},
	"peekaboo_fmt": {"en": "Peek-a-boo! %s!", "zh": "躲貓貓！找到%s啦！"},
	"find_sub_day": {"en": "Daytime Find", "zh": "白天找一找"},
	"find_sub_flashlight": {"en": "Flashlight", "zh": "魔法手電筒"},
	"find_sub_peekaboo": {"en": "Peek-a-Boo", "zh": "毛氈躲貓貓"},
	"flashlight_hint": {"en": "Drag the light to find %s!", "zh": "拖動手電筒照一照：%s在哪裡？"},
	"peekaboo_prompt_fmt": {"en": "Who's hiding? Find %s!", "zh": "誰躲在後面呢？找出%s！"},
	"peekaboo_praise_fmt": {"en": "Peek-a-boo! Found %s!", "zh": "哇！躲在這裡！找到%s啦！"},
	"peekaboo_wrong_fmt": {"en": "That's %s! Keep looking for %s!", "zh": "這是%s喔！再找找%s！"},
	"meadow_seed_hint": {"en": "Finish a game to grow flowers!", "zh": "玩完一局草地就會長出小花喔！"},
	"meadow_stage_fmt": {"en": "Meadow Lv.%d", "zh": "熱鬧草地 Lv.%d"},
	"reset_accessories": {"en": "Reset Wardrobe", "zh": "重置變裝配件"},
	"quiet_book_play": {"en": "Sticker Canvas", "zh": "自由貼貼樂"},
	"quiet_book_album": {"en": "Sticker Album", "zh": "貼紙收藏冊"},
	"canvas_empty": {"en": "Tap any sticker below to decorate your meadow!", "zh": "點下面的貼紙貼到草地上，還能拖來拖去喔！"},
	"canvas_full": {"en": "Your canvas is super full! Tap Clear to make a new one!", "zh": "畫布貼得好滿囉！點清空就能再創作一張喔！"},
	"canvas_clear": {"en": "Clear", "zh": "清空畫布"},
	"dance_party_title": {"en": "Music Box Party", "zh": "毛氈音樂派對"},
	"dance_party_hint": {"en": "Tap a yarn disc to spin & dance!", "zh": "點一張彩色唱片放上去，大家一起跳舞！"},
	"choose_level_short": {"en": "Difficulty", "zh": "選難度"},
	"choose_topic_short": {"en": "Topic", "zh": "選主題"},
	"choose_room_short": {"en": "Room", "zh": "選房間"},
	"keep_trying_prize": {"en": "Get %d+ right to pick a new gift!", "zh": "答對 %d 題以上就能挑選新禮物喔！"},
	"all_prizes_done": {"en": "You collected every sticker and dress-up!", "zh": "所有貼紙和配件都收集完啦！"},
	"btn_play_again": {"en": "Play Again", "zh": "再玩一次"},
	"btn_new_friend": {"en": "New Friend", "zh": "換新夥伴"},
	"btn_home": {"en": "Home", "zh": "回首頁"},
	"sticker_book_title": {"en": "Sticker Book", "zh": "貼紙簿"},
	"sticker_hint": {"en": "Finish a game to pick more sticker gifts!", "zh": "玩完遊戲就能自己挑選更多貼紙禮物喔！"},
	"song_book_title": {"en": "Song Book", "zh": "歌曲庫"},
	"bg_music_section": {"en": "Background Music (Free)", "zh": "背景音樂（隨時聽）"},
	"unlock_music_section": {"en": "Unlockable Songs", "zh": "解鎖歌曲"},
	"song_hint": {"en": "All 14 songs are ready! Tap a yarn disc to play!", "zh": "14 首歌曲全部開放！點一張唱片就能聽！"},
	"now_playing": {"en": "Playing", "zh": "播放中"},
	"locked": {"en": "Locked", "zh": "尚未解鎖"},
	"tap_to_play": {"en": "Play", "zh": "播放"},
	"tap_to_stop": {"en": "Stop", "zh": "停止"},
	"settings_title": {"en": "Settings", "zh": "大人設定"},
	"settings_sub": {"en": "For grown-ups", "zh": "爸爸媽媽調整區"},
	"set_length": {"en": "Play Length", "zh": "每次題數"},
	"set_unlock": {"en": "Prize Unlock Goal", "zh": "解鎖獎品門檻"},
	"set_labels": {"en": "Answer Word Labels", "zh": "圖片下方文字"},
	"hide_words": {"en": "Hide words (listen)", "zh": "隱藏文字（聽聲音選）"},
	"show_words": {"en": "Show words", "zh": "顯示文字"},
	"set_lang": {"en": "Language", "zh": "語言模式"},
	"set_zh_script": {"en": "Chinese Script & Voice", "zh": "中文繁簡與語音"},
	"set_en_voice": {"en": "Cute Girl English Voices", "zh": "可愛小女孩英文配音"},
	"voice_mode_buddy": {"en": "7 Buddy Girls", "zh": "7 隻夥伴專屬小女孩"},
	"voice_mode_random": {"en": "Surprise Mix", "zh": "隨機小女孩輪播"},
	"set_speak_style": {"en": "Speak Style", "zh": "語音朗讀方式"},
	"speak_sentence": {"en": "Full sentence", "zh": "完整句子"},
	"speak_word": {"en": "Word only", "zh": "只唸單字"},
	"set_parent_gate": {"en": "Parent Lock (Hold 3s + PIN)", "zh": "家長安全鎖（長按3秒＋密碼）"},
	"gate_on": {"en": "Lock Settings", "zh": "鎖定設定頁"},
	"gate_off": {"en": "Open freely", "zh": "自由開啟"},
	"set_reset": {"en": "Reset Progress", "zh": "重置進度"},
	"reset_stickers": {"en": "Reset Stickers", "zh": "重置貼紙"},
	"reset_songs": {"en": "Reset Songs", "zh": "重置歌曲"},
	"gate_kicker": {"en": "Grown-ups only", "zh": "大人專用確認"},
	"gate_title": {"en": "Hold 3 seconds to unlock", "zh": "請長按 3 秒進入大人區"},
	"gate_hold_btn": {"en": "Hold for 3s...", "zh": "長按這裡 3 秒..."},
	"gate_holding_fmt": {"en": "Keep holding... %.1fs", "zh": "繼續按住... %.1f 秒"},
	"gate_cancel": {"en": "Cancel", "zh": "取消"},
	"close": {"en": "Close", "zh": "關閉"},
	"questions_fmt": {"en": "%d Q", "zh": "%d 題"},
	"correct_fmt": {"en": "%d+ right", "zh": "答對 %d 題"},
	"set_play_lock": {"en": "Play-Time Lock (PIN)", "zh": "家長遊玩上鎖（密碼限制）"},
	"lock_status_off": {"en": "Lock is OFF", "zh": "目前未啟用遊玩限制"},
	"lock_status_on": {"en": "Protected · %s", "zh": "已上鎖保護中 · %s"},
	"lock_rounds_lbl": {"en": "Max Rounds", "zh": "限制遊玩局數"},
	"lock_time_lbl": {"en": "Max Play Time", "zh": "限制遊玩時間"},
	"lock_rest_lbl": {"en": "Lock Rest Time", "zh": "鎖住休息時間"},
	"lock_unlimited": {"en": "No Limit", "zh": "不限"},
	"lock_rounds_fmt": {"en": "%d rounds", "zh": "%d 局"},
	"lock_mins_fmt": {"en": "%d min", "zh": "%d 分鐘"},
	"lock_manual": {"en": "Until PIN", "zh": "手動解鎖"},
	"lock_btn_arm": {"en": "Enable Lock (PIN)", "zh": "輸入密碼並上鎖"},
	"lock_btn_now": {"en": "Lock Now (PIN)", "zh": "立即鎖住"},
	"lock_btn_disable": {"en": "Turn Off Lock (PIN)", "zh": "輸入密碼解除限制"},
	"lock_btn_pin": {"en": "Change PIN", "zh": "修改 4 位密碼"},
	"lock_need_rule": {"en": "Pick a round or time limit first!", "zh": "請先選一個局數或時間限制！"},
	"pin_title_unlock": {"en": "Enter Parent PIN", "zh": "請輸入 4 位數大人密碼"},
	"pin_title_arm": {"en": "Enter PIN to Lock", "zh": "輸入大人密碼以確認上鎖"},
	"pin_title_new1": {"en": "Set New 4-Digit PIN", "zh": "請輸入新的 4 位數密碼"},
	"pin_title_new2": {"en": "Re-enter New PIN", "zh": "請再輸入一次新密碼確認"},
	"pin_default_hint": {"en": "Default PIN: 1234", "zh": "預設密碼：1234"},
	"pin_wrong": {"en": "Wrong PIN, try again!", "zh": "密碼不正確，請再試一次！"},
	"pin_mismatch": {"en": "PINs did not match!", "zh": "兩次密碼不同，請重新輸入！"},
	"pin_saved": {"en": "New PIN saved!", "zh": "新密碼已儲存！"},
	"nap_title": {"en": "Buddy is taking a cozy nap!", "zh": "小夥伴累了，要休息午睡囉！"},
	"nap_sub": {"en": "Great play today! Come back after a little rest.", "zh": "今天玩得好開心！等休息時間結束就可以再一起玩喔～"},
	"nap_wait_fmt": {"en": "Ready again in %s", "zh": "還有 %s 就能再玩囉"},
	"nap_wait_manual": {"en": "Ask a grown-up to unlock", "zh": "請爸爸媽媽輸入密碼解鎖"},
	"nap_btn_unlock": {"en": "Parent Unlock (PIN)", "zh": "大人輸入密碼解鎖"},
	"lock_rem_rounds": {"en": "%d rounds left", "zh": "剩 %d 局"},
	"lock_rem_time": {"en": "%s left", "zh": "剩 %s"},
	"tab_settings": {"en": "Settings & Lock", "zh": "設定與上鎖"},
	"tab_progress": {"en": "Learning Progress", "zh": "本週學習進度"},
	"dash_card1_title": {"en": "Weekly Play Days & Time", "zh": "本週遊玩天數與時長"},
	"dash_days_fmt": {"en": "%d / 7 days", "zh": "本週玩了 %d / 7 天"},
	"dash_mins_fmt": {"en": "%d min total · %d rounds", "zh": "累計 %d 分鐘 · 完成 %d 局"},
	"dash_card2_title": {"en": "Weekly Vocabulary (By Language)", "zh": "本週詞彙掌握（分語言記錄）"},
	"dash_tier_seen": {"en": "Seen", "zh": "接觸過"},
	"dash_tier_prac": {"en": "Practicing", "zh": "練習中"},
	"dash_tier_mast": {"en": "Mastered", "zh": "較熟練"},
	"dash_no_words": {"en": "Play a round to start tracking words!", "zh": "玩完一局就會自動記錄詞彙喔！"},
	"dash_card3_title": {"en": "5 Learning Domains", "zh": "五領域學習進度"},
	"dash_card4_title": {"en": "Next Co-Play Suggestions", "zh": "下一步共玩建議"},
	"dash_try_now": {"en": "Play Together", "zh": "一起去玩"},
	"set_eyecare": {"en": "Eye Care & Safety", "zh": "護眼與安全設定"},
	"eye_warm_on": {"en": "Night Warm ON", "zh": "夜間暖色：開"},
	"eye_warm_off": {"en": "Night Warm OFF", "zh": "夜間暖色：關"},
	"eye_motion_on": {"en": "Reduce Motion ON", "zh": "減少動態：開"},
	"eye_motion_off": {"en": "Reduce Motion OFF", "zh": "減少動態：關"},
	"adv_title": {"en": "Today's Adventure", "zh": "今日小冒險"},
	"adv_step1": {"en": "Discover", "zh": "1. 發現"},
	"adv_step2": {"en": "Hands-On", "zh": "2. 動手"},
	"adv_step3": {"en": "Create & Goodnight", "zh": "3. 創作與道別"},
	"adv_start_btn": {"en": "Start 3-step adventure!", "zh": "出發！走三個腳印玩一玩"},
	"adv_continue_fmt": {"en": "Continue Step %d", "zh": "從第 %d 步繼續冒險"},
	"adv_done_today": {"en": "Adventure done today!", "zh": "今日小冒險完成囉！"},
	"adv_restart": {"en": "Play Again from Step 1", "zh": "從第 1 步重新玩"},
	"adv_step3_prompt": {"en": "Pick a sticker to decorate, then say goodnight!", "zh": "挑一張主題貼紙佈置草地，再跟夥伴道晚安！"},
	"adv_goodnight_btn": {"en": "Say Goodnight", "zh": "跟夥伴道晚安"},
	"adv_goodnight_title": {"en": "Sweet dreams, little friend!", "zh": "晚安！今天玩得好開心！"},
	"adv_goodnight_sub": {"en": "{name} is ready for a cozy rest. See you next time!", "zh": "{name}準備去休息囉，我們下次再一起冒險！"},
	"adv_goodnight_home": {"en": "Back to Village", "zh": "回毛氈村莊"},
	"btn_cottage": {"en": "Buddy Cottage", "zh": "夥伴小屋"},
	"cottage_title": {"en": "Buddy's Cozy Cottage", "zh": "夥伴溫暖小屋"},
	"cottage_hint": {"en": "Tap a zone & pick a sticker to decorate!", "zh": "選一個小角落，放上你喜歡的貼紙吧！"},
	"cottage_zone_full": {"en": "This spot has 2 items! Tap another zone or tap an item to swap.", "zh": "這個小角落放滿 2 個囉！可以換別的角落或點一下已放的東西交換。"},
	"cottage_remove_item": {"en": "Put Away", "zh": "收起來"},
	"cottage_btn_treat": {"en": "Treat", "zh": "小點心"},
	"cottage_btn_bubble": {"en": "Bubbles", "zh": "泡泡浴"},
	"cottage_btn_flower": {"en": "Flower", "zh": "種小花"},
	"cottage_btn_dress": {"en": "Dress Up", "zh": "穿衣服"},
	"cottage_skills_title": {"en": "Learned Together", "zh": "一起學會的事"},
	"cottage_skills_empty": {"en": "Play, decorate, or dress up to make happy memories!", "zh": "佈置小屋、種小花或幫夥伴穿衣，都會成為快樂記憶喔！"},
	"cottage_treat_say": {"en": "Yummy treat! Thank you!", "zh": "好好吃的小點心！謝謝你！"},
	"cottage_bubble_say": {"en": "Pop pop bubbles! So sparkly!", "zh": "亮晶晶泡泡浴！好開心！"},
	"cottage_flower_say": {"en": "Look! We grew a cozy flower together!", "zh": "哇！我們一起種出一朵毛氈小花啦！"},
	"cottage_buddy_switch": {"en": "Invite Buddy", "zh": "換夥伴來玩"},
}

var ITEMS: Dictionary = {}
var ROUNDS: Array = []

func _ready() -> void:
	_init_items()
	_init_rounds()

func fmt_zh(text: String, script: String = "trad") -> String:
	if script != "simp":
		return text
	var out := ""
	for i in range(text.length()):
		var ch := text.substr(i, 1)
		out += TRAD_TO_SIMP.get(ch, ch)
	return out

func t(key: String, lang: String = "zh", script: String = "trad") -> String:
	var entry: Dictionary = UI_STRINGS.get(key, {})
	if entry.is_empty():
		return key
	var en_str: String = entry.get("en", key)
	var zh_str: String = fmt_zh(entry.get("zh", en_str), script)
	if lang == "en":
		return en_str
	elif lang == "both":
		return zh_str + " / " + en_str
	return zh_str

func t_pair(en_str: String, zh_str: String, lang: String = "zh", script: String = "trad") -> String:
	var z := fmt_zh(zh_str, script)
	if lang == "en":
		return en_str
	elif lang == "both":
		if z == en_str:
			return en_str
		return z + " · " + en_str
	return z

func get_animal(animal_id: String) -> Dictionary:
	for a in ANIMALS:
		if a["id"] == animal_id:
			return a
	return ANIMALS[0]

func get_category(cat_id: String) -> Dictionary:
	for c in CATEGORIES:
		if c["id"] == cat_id:
			return c
	return CATEGORIES[0]

func all_accessories() -> Array:
	var out: Array = []
	for a in BASE_ACCESSORIES:
		out.append(a)
	for a in UNLOCK_ACCESSORIES:
		out.append(a)
	return out

func get_accessory(acc_id: String) -> Dictionary:
	for a in BASE_ACCESSORIES:
		if a["id"] == acc_id:
			return a
	for a in UNLOCK_ACCESSORIES:
		if a["id"] == acc_id:
			return a
	return {}

func get_find_scene(scene_id: String) -> Dictionary:
	for s in FIND_SCENES:
		if s["id"] == scene_id:
			return s
	return FIND_SCENES[0]

func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {"id": item_id, "en": item_id.capitalize(), "zh": item_id, "type": "word"})

func all_base_stickers() -> Array:
	return BASE_STICKERS.duplicate()

func all_unlock_stickers() -> Array:
	var out: Array = []
	for b in STICKER_BOOKS:
		for s in b["stickers"]:
			out.append(s)
	return out

func all_stickers() -> Array:
	var out: Array = []
	for s in BASE_STICKERS:
		out.append(s)
	for b in STICKER_BOOKS:
		for s in b["stickers"]:
			out.append(s)
	return out

func all_sticker_books() -> Array:
	var out: Array = [{
		"id": 0,
		"en": UI_STRINGS["sticker_book_base"]["en"],
		"zh": UI_STRINGS["sticker_book_base"]["zh"],
		"stickers": BASE_STICKERS,
	}]
	for b in STICKER_BOOKS:
		out.append(b)
	return out

func get_sticker(sid: String) -> Dictionary:
	for s in all_stickers():
		if s["id"] == sid:
			return s
	return {}

func get_adventure_theme(theme_id: String) -> Dictionary:
	for th in ADVENTURE_THEMES:
		if str(th["id"]) == theme_id:
			return th
	return ADVENTURE_THEMES[0]

func get_adventure_theme_by_index(idx: int) -> Dictionary:
	var n := ADVENTURE_THEMES.size()
	var safe_i := ((idx % n) + n) % n
	return ADVENTURE_THEMES[safe_i]

func get_cottage_zone(zone_id: String) -> Dictionary:
	for z in COTTAGE_ZONES:
		if str(z["id"]) == zone_id:
			return z
	return COTTAGE_ZONES[0]

func all_music() -> Array:
	var out: Array = []
	out.append_array(BASE_MUSIC)
	out.append_array(UNLOCK_MUSIC)
	return out

func get_music(track_id: String) -> Dictionary:
	for m in BASE_MUSIC:
		if m["id"] == track_id:
			return m
	for m in UNLOCK_MUSIC:
		if m["id"] == track_id:
			return m
	return BASE_MUSIC[0]

func _add_svg_item(id: String, en: String, zh: String, file_name: String = "") -> void:
	var f := file_name if file_name != "" else (id + ".svg")
	ITEMS[id] = {"id": id, "en": en, "zh": zh, "type": "svg", "icon": "res://assets/items/" + f}

func _init_items() -> void:
	ITEMS.clear()
	# Everyday SVG items
	_add_svg_item("banana", "Banana", "香蕉")
	_add_svg_item("apple", "Apple", "蘋果")
	_add_svg_item("carrot", "Carrot", "紅蘿蔔")
	_add_svg_item("cookie", "Cookie", "餅乾")
	_add_svg_item("fish", "Fish", "魚")
	_add_svg_item("bone", "Bone", "骨頭")
	_add_svg_item("milk", "Milk", "牛奶")
	_add_svg_item("water", "Water", "水")
	_add_svg_item("bed", "Bed", "床")
	_add_svg_item("ball", "Ball", "球")
	_add_svg_item("hug", "Hug", "抱抱")
	_add_svg_item("soap", "Soap", "肥皂")
	_add_svg_item("brush", "Toothbrush", "牙刷")
	_add_svg_item("toy", "Toy", "玩具")
	_add_svg_item("sun", "Sun", "太陽")
	_add_svg_item("moon", "Moon", "月亮")
	_add_svg_item("hat", "Hat", "帽子")
	_add_svg_item("shoes", "Shoes", "鞋子")
	_add_svg_item("dress", "Dress", "裙子")
	_add_svg_item("pants", "Pants", "褲子", "jeans.svg")
	_add_svg_item("shirt", "Shirt", "上衣", "tshirt.svg")
	_add_svg_item("coat", "Jacket", "外套")
	_add_svg_item("socks", "Socks", "襪子")
	_add_svg_item("gloves", "Gloves", "手套")
	_add_svg_item("scarf", "Scarf", "圍巾")
	_add_svg_item("shorts", "Shorts", "短褲")
	_add_svg_item("cap", "Cap", "鴨舌帽")
	_add_svg_item("boots", "Boots", "靴子", "boot.svg")
	_add_svg_item("glasses", "Glasses", "眼鏡", "eyeglasses.svg")
	_add_svg_item("chair", "Chair", "椅子")
	_add_svg_item("tv", "TV", "電視")
	_add_svg_item("carousel", "Merry-go-round", "旋轉木馬")
	_add_svg_item("slide", "Slide", "溜滑梯")
	_add_svg_item("swing", "Swing", "盪鞦韆")
	_add_svg_item("tree", "Tree", "大樹")
	_add_svg_item("book", "Book", "書本")
	_add_svg_item("car", "Car", "汽車")
	_add_svg_item("park", "Park", "公園")
	_add_svg_item("ice-cream", "Ice Cream", "冰淇淋")
	_add_svg_item("bread", "Bread", "麵包")
	_add_svg_item("phone", "Phone", "電話")
	_add_svg_item("lamp", "Lamp", "檯燈")
	_add_svg_item("door", "Door", "門")
	_add_svg_item("window", "Window", "窗戶")
	_add_svg_item("orange", "Orange", "橘子")
	_add_svg_item("watermelon", "Watermelon", "西瓜")
	_add_svg_item("grape", "Grapes", "葡萄")
	_add_svg_item("strawberry", "Strawberry", "草莓")
	_add_svg_item("pear", "Pear", "梨子")
	_add_svg_item("egg", "Egg", "雞蛋")
	_add_svg_item("rice", "Rice", "米飯")
	_add_svg_item("pizza", "Pizza", "披薩")
	_add_svg_item("cake", "Cake", "蛋糕")
	_add_svg_item("juice", "Juice", "果汁")
	_add_svg_item("cup", "Cup", "杯子")
	_add_svg_item("plane", "Plane", "飛機")
	_add_svg_item("ship", "Ship", "大船")
	_add_svg_item("train", "Train", "火車")
	_add_svg_item("bus", "Bus", "巴士")
	_add_svg_item("bike", "Bike", "腳踏車")
	_add_svg_item("taxi", "Taxi", "計程車")
	_add_svg_item("truck", "Truck", "卡車")
	_add_svg_item("rocket", "Rocket", "火箭")
	_add_svg_item("helicopter", "Helicopter", "直升機")
	_add_svg_item("clock", "Clock", "時鐘")
	_add_svg_item("key", "Key", "鑰匙")
	_add_svg_item("bag", "Bag", "包包")
	_add_svg_item("umbrella", "Umbrella", "雨傘")
	_add_svg_item("flower", "Flower", "花朵")
	_add_svg_item("cloud", "Cloud", "白雲")
	_add_svg_item("star", "Star", "星星", "star-item.svg")
	_add_svg_item("gift", "Gift", "禮物")
	_add_svg_item("camera", "Camera", "相機")

	# Feeling choice items
	_add_svg_item("feel-happy", "Happy", "開心", "happy.svg")
	_add_svg_item("feel-hungry", "Hungry", "餓了", "hungry.svg")
	_add_svg_item("feel-thirsty", "Thirsty", "渴了", "thirsty.svg")
	_add_svg_item("feel-sleepy", "Sleepy", "睏了", "sleepy.svg")
	_add_svg_item("feel-sad", "Sad", "難過", "sad.svg")
	_add_svg_item("feel-angry", "Angry", "生氣", "angry.svg")
	_add_svg_item("feel-scared", "Scared", "害怕", "scared.svg")
	_add_svg_item("feel-love", "Love", "愛心", "love.svg")
	_add_svg_item("feel-surprised", "Surprised", "驚訝", "surprised.svg")

	# 20 Zoo Animals
	var animals_20 := [
		["ani-lion", "Lion", "獅子"], ["ani-elephant", "Elephant", "大象"],
		["ani-monkey", "Monkey", "猴子"], ["ani-giraffe", "Giraffe", "長頸鹿"],
		["ani-frog", "Frog", "青蛙"], ["ani-butterfly", "Butterfly", "蝴蝶"],
		["ani-bee", "Bee", "蜜蜂"], ["ani-duck", "Duck", "鴨子"],
		["ani-owl", "Owl", "貓頭鷹"], ["ani-whale", "Whale", "鯨魚"],
		["ani-turtle", "Turtle", "烏龜"], ["ani-penguin", "Penguin", "企鵝"],
		["ani-panda", "Panda", "熊貓"], ["ani-koala", "Koala", "無尾熊"],
		["ani-chicken", "Chicken", "小雞"], ["ani-cow", "Cow", "乳牛"],
		["ani-sheep", "Sheep", "綿羊"], ["ani-horse", "Horse", "馬"],
		["ani-fox", "Fox", "狐狸"], ["ani-octopus", "Octopus", "章魚"],
	]
	for a in animals_20:
		_add_svg_item(a[0], a[1], a[2])

	# Body, Weather, Helpers
	var world_items := [
		["body-eye", "Eyes", "眼睛"], ["body-ear", "Ear", "耳朵"],
		["body-nose", "Nose", "鼻子"], ["body-mouth", "Mouth", "嘴巴"],
		["body-hand", "Hand", "小手"], ["body-foot", "Foot", "小腳"],
		["body-tooth", "Tooth", "牙齒"], ["body-tongue", "Tongue", "舌頭"],
		["rainbow", "Rainbow", "彩虹"], ["rain", "Rain", "下雨"],
		["snow", "Snow", "下雪"], ["wind", "Wind", "吹風"],
		["leaf", "Leaf", "楓葉"], ["snowman", "Snowman", "雪人"],
		["pencil", "Pencil", "鉛筆"],
		["help-doctor", "Doctor", "醫生"], ["help-firefighter", "Firefighter", "消防員"],
		["help-chef", "Chef", "廚師"], ["help-teacher", "Teacher", "老師"],
		["help-astronaut", "Astronaut", "太空人"], ["help-police", "Police", "警察"],
	]
	for w in world_items:
		_add_svg_item(w[0], w[1], w[2])

	# 10 Colors
	var colors := [
		["color-red", "Red", "紅色", Color("#ff4d5a")],
		["color-blue", "Blue", "藍色", Color("#3b9eff")],
		["color-yellow", "Yellow", "黃色", Color("#ffd83b")],
		["color-green", "Green", "綠色", Color("#47c96b")],
		["color-orange", "Orange", "橘色", Color("#ff9436")],
		["color-pink", "Pink", "粉紅色", Color("#ff85b3")],
		["color-purple", "Purple", "紫色", Color("#9f6bff")],
		["color-brown", "Brown", "棕色", Color("#9c633b")],
		["color-black", "Black", "黑色", Color("#2e2b33")],
		["color-white", "White", "白色", Color("#ffffff")],
	]
	for c in colors:
		ITEMS[c[0]] = {"id": c[0], "en": c[1], "zh": c[2], "type": "color", "color": c[3]}

	# Numbers 1-20
	var num_en := ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
		"Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen", "Twenty"]
	var num_zh := ["", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十",
		"十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十"]
	for n in range(1, 21):
		var nid := "num-%d" % n
		ITEMS[nid] = {"id": nid, "en": num_en[n], "zh": num_zh[n], "type": "number", "value": n}

	# 8 Shapes
	var shapes := [
		["shape-circle", "Circle", "圓形", "circle", Color("#ff7b7b")],
		["shape-square", "Square", "正方形", "square", Color("#5aa9ff")],
		["shape-triangle", "Triangle", "三角形", "triangle", Color("#ffb84d")],
		["shape-rectangle", "Rectangle", "長方形", "rectangle", Color("#58c97e")],
		["shape-star", "Star", "星形", "star", Color("#ffd23f")],
		["shape-heart", "Heart", "愛心", "heart", Color("#ff6b9d")],
		["shape-oval", "Oval", "橢圓形", "oval", Color("#a57bff")],
		["shape-diamond", "Diamond", "菱形", "diamond", Color("#4dd0e1")],
	]
	for s in shapes:
		ITEMS[s[0]] = {"id": s[0], "en": s[1], "zh": s[2], "type": "shape", "shape": s[3], "color": s[4]}

func _add_round(r: Dictionary) -> void:
	if not r.has("min_level"):
		r["min_level"] = 1
	if not r.has("max_level"):
		r["max_level"] = 3
	if not r.has("feeling"):
		r["feeling"] = "happy"
	ROUNDS.append(r)

func _init_rounds() -> void:
	ROUNDS.clear()

	# ==========================================================================
	# 3-TIER PEDAGOGICAL DIFFICULTY SYSTEM:
	# - Level 1 (Easy / 簡單): Direct, concrete visual identification ("Find the apple!")
	# - Level 2 (Medium / 中等): Associative & everyday-context ("What do you bring in rain?", riddles, patterns)
	# - Level 3 (Advanced / 進階): Causal & reasoning ("Because... / If... then...", color mixing, word problems)
	# ==========================================================================

	# ==================== 1. FOOD ====================
	# Level 1: Direct, unmistakable identification
	var food_l1 := [
		["apple", "Find the apple!", "找出蘋果！", "Apple! Crunch crunch!", "蘋果！咔嚓咔嚓！", ["banana", "cookie", "carrot", "bread"]],
		["banana", "Find the banana!", "找出香蕉！", "Banana! Yellow and yummy!", "香蕉！黃黃甜甜的！", ["apple", "carrot", "cookie", "grape"]],
		["carrot", "Find the carrot!", "找出紅蘿蔔！", "Carrot! Crunchy!", "紅蘿蔔！脆脆的！", ["cookie", "bone", "ball", "apple"]],
		["cookie", "Find the cookie!", "找出餅乾！", "Cookie! Sweet treat!", "餅乾！香香甜甜！", ["soap", "ball", "shoes", "milk"]],
		["milk", "Find the milk!", "找出牛奶！", "Milk! White and yummy!", "牛奶！好好喝！", ["water", "cookie", "ball", "apple"]],
		["water", "Find the water!", "找出水！", "Water! Fresh and cool!", "水！清涼解渴！", ["milk", "cookie", "hat", "bread"]],
		["bread", "Find the bread!", "找出麵包！", "Bread! Soft and yummy!", "麵包！軟綿綿！", ["ball", "phone", "door", "apple"]],
		["ice-cream", "Find the ice cream!", "找出冰淇淋！", "Ice cream! Yummy cold!", "冰淇淋！冰冰甜甜！", ["bread", "soap", "hat", "milk"]],
		["orange", "Find the orange!", "找出橘子！", "Orange! Juicy!", "橘子！多汁又甜！", ["apple", "banana", "pear", "grape"]],
		["watermelon", "Find the watermelon!", "找出西瓜！", "Watermelon! Sweet!", "西瓜！好消暑！", ["strawberry", "orange", "apple", "pear"]],
		["strawberry", "Find the strawberry!", "找出草莓！", "Strawberry! Yum!", "草莓！酸酸甜甜！", ["grape", "banana", "orange", "cookie"]],
		["grape", "Find the grapes!", "找出葡萄！", "Grapes! So yummy!", "葡萄！一串一串！", ["strawberry", "apple", "pear", "cake"]],
		["pear", "Find the pear!", "找出梨子！", "Pear! Juicy crunch!", "梨子！清甜多汁！", ["apple", "orange", "banana", "egg"]],
		["egg", "Find the egg!", "找出雞蛋！", "Egg! Good breakfast!", "雞蛋！營養滿滿！", ["bread", "milk", "rice", "cake"]],
		["rice", "Find the rice!", "找出米飯！", "Rice! Yummy!", "米飯！吃飽飽！", ["pizza", "cake", "cookie", "apple"]],
		["pizza", "Find the pizza!", "找出披薩！", "Pizza! Cheesy yummy!", "披薩！起司好香！", ["cake", "bread", "rice", "egg"]],
		["cake", "Find the cake!", "找出蛋糕！", "Cake! Happy party!", "蛋糕！祝你開心！", ["cookie", "pizza", "ice-cream", "bread"]],
		["juice", "Find the juice!", "找出果汁！", "Juice! Sip sip!", "果汁！吸一口！", ["milk", "water", "cup", "cookie"]],
	]
	for fd in food_l1:
		_add_round({
			"id": "food-l1-" + fd[0], "category": "food", "min_level": 1, "max_level": 1,
			"feeling": "thirsty" if fd[0] in ["water", "milk", "juice"] else "hungry",
			"prompt_en": fd[1], "prompt_zh": fd[2], "praise_en": fd[3], "praise_zh": fd[4],
			"correct": [fd[0]], "wrong": fd[5]
		})
	# Level 2: Everyday needs & associative food prompts
	var food_l2 := [
		["food-hungry-any", "hungry", "{name} is hungry! Give something to eat!", "{name}肚子餓了！拿可以吃的食物給牠！", "Yum yum! {name} loves that!", "啊嗚！{name}最愛吃了！", ["banana", "apple", "carrot", "cookie"], ["ball", "bed", "soap", "shoes"]],
		["food-thirsty-any", "thirsty", "{name} is thirsty! Give something to drink!", "{name}口渴了！拿可以喝的飲料給牠！", "Sip sip! So good!", "咕嚕咕嚕！好好喝！", ["milk", "water", "juice"], ["cookie", "ball", "bed", "hat"]],
		["food-l2-cup", "thirsty", "What do we pour drinks into?", "倒水或牛奶喝要用什麼裝？", "A cup! Great!", "杯子！拿穩喔！", ["cup"], ["apple", "bread", "ball", "shoes"]],
		["food-l2-icecream", "hungry", "{name} wants a cold sweet treat! Which one?", "{name}想吃冰冰甜甜的點心，要選哪一個？", "Ice cream! Yummy cold!", "冰淇淋！冰冰甜甜！", ["ice-cream"], ["bread", "rice", "egg", "soap"]],
		["food-l2-cake", "happy", "It is party time! What treat has candles?", "生日派對到了！大家一起吃什麼慶祝？", "Birthday cake! Yay!", "生日蛋糕！祝你開心！", ["cake"], ["rice", "egg", "carrot", "soap"]],
		["food-l2-grape", "hungry", "Which purple fruit grows in a bunch?", "哪一種水果是紫色一串一串的？", "Purple grapes!", "答對了！是紫色的葡萄！", ["grape"], ["strawberry", "apple", "pear", "banana"]],
		["food-l2-banana", "hungry", "Which yellow fruit do we peel before eating?", "哪一種黃黃長長的水果要剝皮吃？", "Banana! Sweet!", "香蕉！黃黃甜甜的！", ["banana"], ["apple", "grape", "cookie", "milk"]],
		["food-l2-watermelon", "hungry", "Which big green fruit is juicy red inside?", "哪一種大水果外面綠綠、裡面紅紅好多汁？", "Watermelon! So juicy!", "西瓜！好消暑！", ["watermelon"], ["orange", "pear", "bread", "egg"]],
		["food-l2-milk", "thirsty", "Which white drink comes from a cow?", "哪一種白白營養的飲料是乳牛產的？", "Milk! White and yummy!", "牛奶！好好喝！", ["milk"], ["juice", "water", "bread", "apple"]],
	]
	for f2 in food_l2:
		_add_round({
			"id": f2[0], "category": "food", "min_level": 2, "max_level": 2, "feeling": f2[1],
			"prompt_en": f2[2], "prompt_zh": f2[3], "praise_en": f2[4], "praise_zh": f2[5],
			"correct": f2[6], "wrong": f2[7]
		})
	# Level 3: Causal food & dining reasoning
	var food_l3 := [
		["food-adv-red-crunchy", "hungry", "A shiny red crunchy fruit for {name}! Which one?", "紅通通又脆脆的水果是什麼？", "Apple! Crunch crunch!", "蘋果！咔嚓咔嚓！", ["apple"], ["banana", "grape", "milk", "bread"]],
		["food-l3-pour", "thirsty", "If we pour milk without this, it spills everywhere! What do we need first?", "如果倒牛奶沒有拿這一樣，會灑得到處都是，要先拿什麼？", "A cup holds the milk!", "先拿杯子裝才不會灑！", ["cup"], ["bread", "cookie", "apple", "ball"]],
		["food-l3-hotday", "hungry", "It is super hot in summer! Which icy treat helps cool down right away?", "夏天大太陽熱呼呼，吃哪一樣冰涼點心能馬上降溫？", "Ice cream cools us down!", "吃冰淇淋馬上變涼快！", ["ice-cream"], ["rice", "bread", "egg", "pizza"]],
		["food-l3-run-water", "thirsty", "{name} ran ten laps and is sweating! What is best to rehydrate?", "{name}跑了好久滿頭大汗、口乾舌燥，喝什麼最解渴補水？", "Fresh water is the best!", "喝白開水最解渴！", ["water"], ["cookie", "cake", "bread", "pizza"]],
		["food-l3-birthday", "happy", "Friends are singing Happy Birthday! What should we bring to blow out candles?", "大家正在唱生日快樂歌，要端出什麼讓壽星吹蠟燭許願？", "A birthday cake!", "端出生日蛋糕吹蠟燭！", ["cake"], ["carrot", "rice", "egg", "bread"]],
		["food-l3-breakfast", "hungry", "Before school, {name} needs warm food for energy. Which is a healthy breakfast?", "上學前肚子餓沒力氣，吃哪一樣營養食物能讓身體有力氣？", "Egg gives great energy!", "吃雞蛋營養滿滿有力氣！", ["egg"], ["ice-cream", "cookie", "ball", "soap"]],
		["food-l3-juice-fruit", "thirsty", "If we squeeze fresh sweet oranges, what yummy drink do we get?", "把新鮮水果壓出汁來，會變成哪一種好喝的飲料？", "Fruit juice! Yum!", "壓出來就變成果汁了！", ["juice"], ["milk", "bread", "cake", "egg"]],
		["food-l3-crunchy-snack", "hungry", "{name} wants a healthy crunchy veggie instead of candy. Which one?", "不想吃太甜的點心，想換成脆脆的健康蔬菜，應該選哪個？", "Crunchy carrot!", "選紅蘿蔔健康又脆脆！", ["carrot"], ["cake", "ice-cream", "cookie", "pizza"]],
	]
	for f3 in food_l3:
		_add_round({
			"id": f3[0], "category": "food", "min_level": 3, "max_level": 3, "feeling": f3[1],
			"prompt_en": f3[2], "prompt_zh": f3[3], "praise_en": f3[4], "praise_zh": f3[5],
			"correct": f3[6], "wrong": f3[7]
		})

	# ==================== 2. FEELINGS ====================
	# Level 1: Direct emotion recognition
	var feel_l1 := [
		["feel-l1-happy", "happy", "Find Happy!", "找出開心的表情！", "Yes! Happy!", "答對了！是開心！", "feel-happy", ["feel-sad", "feel-sleepy", "feel-angry"]],
		["feel-l1-sad", "sad", "Find Sad!", "找出難過的表情！", "Yes! Sad!", "答對了！是難過！", "feel-sad", ["feel-happy", "feel-sleepy", "feel-love"]],
		["feel-l1-sleepy", "sleepy", "Find Sleepy!", "找出睏了的表情！", "Yes! Sleepy!", "答對了！是睏了！", "feel-sleepy", ["feel-happy", "feel-angry", "feel-surprised"]],
		["feel-l1-hungry", "hungry", "Find Hungry!", "找出餓了的表情！", "Yes! Hungry!", "答對了！是餓了！", "feel-hungry", ["feel-sleepy", "feel-sad", "feel-scared"]],
		["feel-l1-thirsty", "thirsty", "Find Thirsty!", "找出渴了的表情！", "Yes! Thirsty!", "答對了！是渴了！", "feel-thirsty", ["feel-hungry", "feel-angry", "feel-sleepy"]],
		["feel-l1-angry", "angry", "Find Angry!", "找出生氣的表情！", "Yes! Angry!", "答對了！是生氣！", "feel-angry", ["feel-happy", "feel-love", "feel-sleepy"]],
		["feel-l1-scared", "scared", "Find Scared!", "找出害怕的表情！", "Yes! Scared!", "答對了！是害怕！", "feel-scared", ["feel-happy", "feel-love", "feel-hungry"]],
		["feel-l1-surprised", "surprised", "Find Surprised!", "找出驚訝的表情！", "Yes! Surprised!", "答對了！是驚訝！", "feel-surprised", ["feel-sleepy", "feel-sad", "feel-angry"]],
		["feel-l1-love", "love", "Find Love!", "找出愛心！", "Yes! Full of love!", "答對了！是愛心！", "feel-love", ["feel-angry", "feel-scared", "feel-sleepy"]],
	]
	for fl1 in feel_l1:
		_add_round({
			"id": fl1[0], "category": "feelings", "min_level": 1, "max_level": 1, "feeling": fl1[1],
			"prompt_en": fl1[2], "prompt_zh": fl1[3], "praise_en": fl1[4], "praise_zh": fl1[5],
			"correct": [fl1[6]], "wrong": fl1[7]
		})
	# Level 2: Everyday feeling cues & caring actions
	var feel_l2 := [
		["feel-sad-hug", "sad", "{name} is sad. Give a big hug!", "{name}很難過，給一個大抱抱！", "Aww, big hug! {name} feels better!", "溫暖抱抱！{name}開心多了！", ["hug"], ["apple", "ball", "soap", "shoes"]],
		["feel-sleepy-bed", "sleepy", "{name} is sleepy. Time for bed!", "{name}好睏喔，該去哪裡睡覺？", "Night night, {name}!", "晚安好夢，{name}！", ["bed"], ["banana", "ball", "cookie", "sun"]],
		["feel-happy-play", "happy", "{name} is happy! Let's play with a toy!", "{name}好開心！一起玩什麼最有趣？", "Yay! {name} loves to play!", "耶！{name}最喜歡玩了！", ["ball", "toy"], ["bed", "soap", "brush", "clock"]],
		["feel-q-happy", "happy", "{name} is smiling big! How does {name} feel?", "{name}笑咪咪的！{name}現在感覺怎麼樣？", "Yes! Happy!", "答對了！是開心！", ["feel-happy"], ["feel-sad", "feel-sleepy", "feel-angry"]],
		["feel-q-hungry", "hungry", "{name}'s tummy is rumbling! How does {name} feel?", "{name}肚子咕嚕咕嚕叫！感覺怎麼樣？", "Yes! Hungry!", "答對了！是餓了！", ["feel-hungry"], ["feel-sleepy", "feel-thirsty", "feel-sad"]],
		["feel-q-thirsty", "thirsty", "{name} ran fast and wants water! How does {name} feel?", "{name}跑了好久想喝水！感覺怎麼樣？", "Yes! Thirsty!", "答對了！是渴了！", ["feel-thirsty"], ["feel-hungry", "feel-sleepy", "feel-angry"]],
		["feel-q-sleepy", "sleepy", "Yawn! {name}'s eyes are closing! How does {name} feel?", "哈欠！{name}眼皮要閉起來了！感覺怎麼樣？", "Yes! Sleepy!", "答對了！是睏了！", ["feel-sleepy"], ["feel-happy", "feel-thirsty", "feel-surprised"]],
		["feel-q-angry", "angry", "{name} is frowning and grumpy! How does {name} feel?", "{name}眉頭皺皺氣呼呼的！感覺怎麼樣？", "Yes! Angry! Deep breath!", "生氣！深呼吸一下！", ["feel-angry"], ["feel-happy", "feel-sleepy", "feel-love"]],
		["feel-q-love", "love", "{name} gets a sweet cuddle! How does {name} feel?", "{name}得到大抱抱！心裡感覺怎麼樣？", "Yes! Full of love!", "滿滿的愛心！好溫暖！", ["feel-love"], ["feel-angry", "feel-scared", "feel-sleepy"]],
	]
	for fl2 in feel_l2:
		_add_round({
			"id": fl2[0], "category": "feelings", "min_level": 2, "max_level": 2, "feeling": fl2[1],
			"prompt_en": fl2[2], "prompt_zh": fl2[3], "praise_en": fl2[4], "praise_zh": fl2[5],
			"correct": fl2[6], "wrong": fl2[7]
		})
	# Level 3: Causal emotions & empathy problem-solving
	var feel_l3 := [
		["feel-q-sad", "sad", "{name} dropped the ice cream on the ground! How does {name} feel?", "{name}的冰淇淋掉地上了不能吃，所以心裡覺得怎麼樣？", "Yes! Sad. Let's hug!", "覺得難過！我們給抱抱！", ["feel-sad"], ["feel-happy", "feel-sleepy", "feel-hungry"]],
		["feel-q-scared", "scared", "Boom! Loud thunder outside! How does {name} feel?", "轟隆！外面突然打大雷嚇一跳，{name}覺得怎麼樣？", "Yes! Scared! It's okay!", "覺得害怕！不怕不怕！", ["feel-scared"], ["feel-happy", "feel-hungry", "feel-sleepy"]],
		["feel-q-surprised", "surprised", "Whoa! A secret gift popped open! How does {name} feel?", "哇！突然收到意想不到的驚喜禮物盒，感覺怎麼樣？", "Yes! Surprised!", "答對了！好驚訝！", ["feel-surprised"], ["feel-sleepy", "feel-sad", "feel-angry"]],
		["feel-angry-hug", "angry", "{name} is upset and angry. What gentle thing helps calm down?", "{name}生氣氣呼呼的，做什麼溫柔的事能讓心情平靜下來？", "A warm hug helps!", "給一個大抱抱就不生氣了！", ["hug"], ["soap", "car", "tv", "shoes"]],
		["feel-scared-hug", "scared", "Because it's dark and scary, what makes {name} feel safe again?", "因為打雷好害怕，做什麼能讓{name}馬上覺得安心不怕？", "Safe hug! Brave buddy!", "安全大抱抱！不怕不怕！", ["hug"], ["ball", "cookie", "slide", "phone"]],
		["feel-love-flower", "love", "A friend helped you today! What sweet gift shows thank you and love?", "好朋友今天幫了你的忙，送哪一樣漂亮東西最能表達謝謝和愛？", "A sweet flower! So much love!", "送香香的花朵表達愛意！", ["flower"], ["soap", "shoes", "truck", "lamp"]],
		["feel-l3-tired-rest", "sleepy", "{name} stayed up too late and keeps yawning. Where should {name} go to feel better?", "{name}晚上太晚睡一直打哈欠沒精神，現在最需要去哪裡休息？", "Rest in bed!", "上床好好睡一覺就有精神！", ["bed"], ["ball", "car", "cake", "shoes"]],
		["feel-l3-hungry-fix", "hungry", "{name} skipped breakfast so tummy hurts from hunger. What fixes that?", "{name}沒吃早餐肚子餓到沒力氣，給哪一樣才能解決肚子餓？", "Yummy food helps!", "吃蘋果補充滿滿元氣！", ["apple"], ["soap", "shoes", "key", "clock"]],
	]
	for fl3 in feel_l3:
		_add_round({
			"id": fl3[0], "category": "feelings", "min_level": 3, "max_level": 3, "feeling": fl3[1],
			"prompt_en": fl3[2], "prompt_zh": fl3[3], "praise_en": fl3[4], "praise_zh": fl3[5],
			"correct": fl3[6], "wrong": fl3[7]
		})

	# ==================== 3. COLORS ====================
	var color_direct := [
		["color-red", "Red", "紅色", "What color is a shiny red apple?", "紅蘋果是什麼顏色？"],
		["color-blue", "Blue", "藍色", "What color is the big blue ocean?", "大海是什麼顏色？"],
		["color-yellow", "Yellow", "黃色", "What color is a ripe banana?", "香蕉是什麼顏色？"],
		["color-green", "Green", "綠色", "What color are leaves on a tree?", "樹葉是什麼顏色？"],
		["color-orange", "Orange", "橘色", "What color is a crunchy carrot?", "紅蘿蔔是什麼顏色？"],
		["color-pink", "Pink", "粉紅色", "What color is a cute little pig?", "可愛小豬是什麼顏色？"],
		["color-purple", "Purple", "紫色", "What color are juicy grapes?", "葡萄是什麼顏色？"],
		["color-brown", "Brown", "棕色", "What color is a teddy bear?", "小熊是什麼顏色？"],
		["color-black", "Black", "黑色", "What color is the dark night sky?", "黑夜的天空是什麼顏色？"],
		["color-white", "White", "白色", "What color is fresh milk and clouds?", "牛奶和白雲是什麼顏色？"],
	]
	var all_color_ids := ["color-red", "color-blue", "color-yellow", "color-green", "color-orange", "color-pink", "color-purple", "color-brown", "color-black", "color-white"]
	for i in range(color_direct.size()):
		var cd = color_direct[i]
		var wrongs: Array = []
		for cid in all_color_ids:
			if cid != cd[0]:
				wrongs.append(cid)
		wrongs.shuffle()
		# Level 1: Direct color recognition
		_add_round({
			"id": "col-find-" + cd[0], "category": "colors", "min_level": 1, "max_level": 1,
			"prompt_en": "Find the color %s!" % cd[1], "prompt_zh": "找出%s！" % cd[2],
			"praise_en": "Yes! %s!" % cd[1], "praise_zh": "對了！是%s！" % cd[2],
			"correct": [cd[0]], "wrong": wrongs.slice(0, 4)
		})
		# Level 2: Everyday object-to-color association
		_add_round({
			"id": "col-riddle-" + cd[0], "category": "colors", "min_level": 2, "max_level": 2,
			"prompt_en": cd[3], "prompt_zh": cd[4],
			"praise_en": "%s! Great eyes!" % cd[1], "praise_zh": "答對了！是%s！" % cd[2],
			"correct": [cd[0]], "wrong": wrongs.slice(0, 4)
		})
	# Level 3: Causal color mixing & real-world color rules
	var color_l3 := [
		["col-l3-mix-orange", "If we mix RED and YELLOW paint together, what new color do we get?", "把紅色和黃色顏料混在一起，會變成哪一種新顏色？", "Red and yellow make orange!", "紅加黃會變成橘色！", "color-orange", ["color-blue", "color-purple", "color-green", "color-black"]],
		["col-l3-mix-green", "If we mix BLUE and YELLOW paint together, what leaf color do we get?", "把藍色和黃色顏料混在一起，會變成樹葉的哪種顏色？", "Blue and yellow make green!", "藍加黃會變成綠色！", "color-green", ["color-red", "color-pink", "color-purple", "color-orange"]],
		["col-l3-mix-purple", "If we mix RED and BLUE paint together, what grape color do we get?", "把紅色和藍色顏料混在一起，會變成葡萄的哪種顏色？", "Red and blue make purple!", "紅加藍會變成紫色！", "color-purple", ["color-yellow", "color-green", "color-orange", "color-white"]],
		["col-l3-mix-pink", "If we mix RED paint with lots of WHITE, what soft color do we get?", "把紅色顏料加上很多白色，會變成溫柔的哪種顏色？", "Red and white make pink!", "紅加白會變成粉紅色！", "color-pink", ["color-green", "color-black", "color-blue", "color-brown"]],
		["col-l3-traffic-go", "At a crosswalk, which traffic light color means it is safe to GO?", "過馬路時，紅綠燈亮起哪個顏色才代表可以安全通行？", "Green means go!", "綠燈才能安全過馬路！", "color-green", ["color-red", "color-purple", "color-pink", "color-brown"]],
		["col-l3-firetruck", "Fire trucks are painted a bright color so cars see them fast. Which color?", "消防車為了讓大家一眼看見趕快讓路，車身塗成什麼醒目的顏色？", "Bright red!", "消防車是醒目的紅色！", "color-red", ["color-white", "color-brown", "color-pink", "color-purple"]],
		["col-l3-night-dark", "When the sun sets and all lights turn off, what color does the sky become?", "太陽下山沒有陽光了，整片夜空會變成什麼顏色？", "Dark black night!", "沒有光線就變成黑色！", "color-black", ["color-yellow", "color-orange", "color-pink", "color-green"]],
		["col-l3-winter-snow", "When snow falls all winter and covers the ground, what color is the yard?", "冬天下了一整晚大雪覆蓋大地，院子會變成什麼顏色？", "Snowy white!", "積滿雪就會變成白色！", "color-white", ["color-black", "color-orange", "color-purple", "color-brown"]],
	]
	for c3 in color_l3:
		_add_round({
			"id": c3[0], "category": "colors", "min_level": 3, "max_level": 3,
			"prompt_en": c3[1], "prompt_zh": c3[2], "praise_en": c3[3], "praise_zh": c3[4],
			"correct": [c3[5]], "wrong": c3[6]
		})

	# ==================== 4. NUMBERS & MATH 1-20 ====================
	for n in range(1, 21):
		var nid := "num-%d" % n
		var item := get_item(nid)
		var wrongs: Array = []
		var pool_start := 1 if n <= 10 else 11
		var pool_end := 10 if n <= 10 else 20
		for k in range(pool_start, pool_end + 1):
			if k != n:
				wrongs.append("num-%d" % k)
		wrongs.shuffle()
		# Level 1: 1-10 direct number finding; Level 2: 11-20
		_add_round({
			"id": "num-find-%d" % n, "category": "numbers",
			"min_level": 1 if n <= 10 else 2, "max_level": 1 if n <= 10 else 2,
			"prompt_en": "Find number %s!" % item["en"], "prompt_zh": "找出數字 %d（%s）！" % [n, item["zh"]],
			"praise_en": "Yes! Number %d!" % n, "praise_zh": "對了！是數字 %d！" % n,
			"correct": [nid], "wrong": wrongs.slice(0, 4)
		})

	var count_specs := [
		[2, "apple", "apples", "蘋果"], [3, "star", "stars", "星星"], [4, "strawberry", "strawberries", "草莓"],
		[5, "flower", "flowers", "花朵"], [6, "cookie", "cookies", "餅乾"], [7, "ball", "balls", "球"],
		[8, "banana", "bananas", "香蕉"], [9, "car", "cars", "小汽車"], [10, "ani-duck", "ducks", "小鴨"],
		[12, "star", "stars", "星星"],
	]
	for cs in count_specs:
		var cnt: int = cs[0]
		var wrongs: Array = []
		for d in [-2, -1, 1, 2, 3]:
			var v: int = cnt + int(d)
			if v >= 1 and v <= 20 and v != cnt:
				wrongs.append("num-%d" % v)
		# Level 1: count 2..5; Level 2: count 6..12
		var c_lv := 1 if cnt <= 5 else 2
		_add_round({
			"id": "math-count-%d" % cnt, "category": "numbers", "min_level": c_lv, "max_level": c_lv,
			"prompt_en": "Count them! How many %s?" % cs[2], "prompt_zh": "數一數！一共有幾個%s？" % cs[3],
			"praise_en": "Yes! %d %s!" % [cnt, cs[2]], "praise_zh": "答對了！一共有 %d 個！" % cnt,
			"correct": ["num-%d" % cnt], "wrong": wrongs,
			"visual": {"type": "count", "count": cnt, "item_id": cs[1]}
		})

	var add_specs := [
		[1, 1, "apple"], [1, 2, "star"], [2, 2, "banana"], [3, 1, "strawberry"],
		[2, 3, "cookie"], [3, 3, "flower"], [4, 2, "ball"], [4, 3, "car"], [5, 3, "apple"], [5, 5, "star"]
	]
	for ad in add_specs:
		var a: int = ad[0]
		var b: int = ad[1]
		var ans := a + b
		var wrongs: Array = []
		for d in [-2, -1, 1, 2, 3]:
			var v: int = ans + int(d)
			if v >= 1 and v <= 20 and v != ans:
				wrongs.append("num-%d" % v)
		# Level 2: small sums <= 6; Level 3: bigger sums >= 7
		var add_lv := 2 if ans <= 6 else 3
		_add_round({
			"id": "math-add-%d-%d" % [a, b], "category": "numbers", "min_level": add_lv, "max_level": add_lv,
			"prompt_en": "%d plus %d makes how many?" % [a, b], "prompt_zh": "%d 加 %d 等於多少？" % [a, b],
			"praise_en": "%d plus %d is %d!" % [a, b, ans], "praise_zh": "對了！%d 加 %d 等於 %d！" % [a, b, ans],
			"correct": ["num-%d" % ans], "wrong": wrongs,
			"visual": {"type": "add", "a": a, "b": b, "item_id": ad[2]}
		})

	var sub_specs := [[3, 1, "apple"], [4, 2, "cookie"], [5, 2, "strawberry"], [6, 2, "star"], [7, 3, "ball"]]
	for sb in sub_specs:
		var tot: int = sb[0]
		var tk: int = sb[1]
		var ans := tot - tk
		var wrongs: Array = []
		for d in [-1, 1, 2, 3]:
			var v: int = ans + int(d)
			if v >= 1 and v <= 15 and v != ans:
				wrongs.append("num-%d" % v)
		# Level 3: causal subtraction ("had X, took Y away -> how many left?")
		_add_round({
			"id": "math-sub-%d-%d" % [tot, tk], "category": "numbers", "min_level": 3, "max_level": 3,
			"prompt_en": "%d take away %d. How many left?" % [tot, tk], "prompt_zh": "本來有 %d 個，拿走 %d 個，還剩幾個？" % [tot, tk],
			"praise_en": "%d left! Great math!" % ans, "praise_zh": "還剩 %d 個！好聰明！" % ans,
			"correct": ["num-%d" % ans], "wrong": wrongs,
			"visual": {"type": "sub", "total": tot, "take": tk, "item_id": sb[2]}
		})

	for hr in [1, 3, 5, 6, 8, 9, 10, 12]:
		var wrongs: Array = []
		for k in [2, 4, 7, 11, 1, 3, 6, 9]:
			if k != hr and wrongs.size() < 4:
				wrongs.append("num-%d" % k)
		var clk_lv := 2 if hr in [3, 6, 9, 12] else 3
		_add_round({
			"id": "math-clock-%d" % hr, "category": "numbers", "min_level": clk_lv, "max_level": clk_lv,
			"prompt_en": "Look at the clock! What o'clock is it?", "prompt_zh": "看時鐘！現在是幾點鐘？",
			"praise_en": "It is %d o'clock!" % hr, "praise_zh": "現在是 %d 點鐘！" % hr,
			"correct": ["num-%d" % hr], "wrong": wrongs,
			"visual": {"type": "clock", "hour": hr}
		})

	# Level 3 causal story word problems
	_add_round({
		"id": "math-l3-story-apple", "category": "numbers", "min_level": 3, "max_level": 3,
		"prompt_en": "{name} picked 3 apples and got 2 more! How many in total?",
		"prompt_zh": "{name}本來有 3 顆蘋果，又摘了 2 顆，現在一共有幾顆？",
		"praise_en": "5 apples in total!", "praise_zh": "一共有 5 顆蘋果！",
		"correct": ["num-5"], "wrong": ["num-3", "num-4", "num-6", "num-7"],
		"visual": {"type": "add", "a": 3, "b": 2, "item_id": "apple"}
	})
	_add_round({
		"id": "math-l3-story-cookie", "category": "numbers", "min_level": 3, "max_level": 3,
		"prompt_en": "There were 6 cookies and {name} ate 2! How many are left?",
		"prompt_zh": "盤子裡本來有 6 塊餅乾，被吃掉 2 塊後，還剩幾塊？",
		"praise_en": "4 cookies left!", "praise_zh": "還剩 4 塊餅乾！",
		"correct": ["num-4"], "wrong": ["num-2", "num-3", "num-5", "num-6"],
		"visual": {"type": "sub", "total": 6, "take": 2, "item_id": "cookie"}
	})

	# ==================== 5. ANIMALS ====================
	var ani_riddles := [
		["ani-lion", "Roar! Who is the king of the jungle?", "吼！誰是森林之王？", "Lion! Roar!", "獅子！吼！"],
		["ani-elephant", "Who has a super long trunk?", "誰有長長的鼻子？", "Elephant! Big trunk!", "大象！長鼻子！"],
		["ani-monkey", "Who loves bananas and climbing trees?", "誰最愛吃香蕉和爬樹？", "Monkey! Swing swing!", "猴子！爬樹好厲害！"],
		["ani-giraffe", "Who has the tallest neck?", "誰的脖子長長的？", "Giraffe! So tall!", "長頸鹿！好高呀！"],
		["ani-frog", "Ribbit ribbit! Who is green and hops?", "呱呱呱！誰綠綠的愛跳跳？", "Frog! Ribbit!", "青蛙！呱呱呱！"],
		["ani-butterfly", "Who has pretty colorful wings?", "誰有漂亮的彩色翅膀？", "Butterfly! Flutter!", "蝴蝶！翩翩飛舞！"],
		["ani-bee", "Buzz buzz! Who makes sweet honey?", "嗡嗡嗡！誰會做甜甜的蜂蜜？", "Busy bee! Buzz!", "蜜蜂！嗡嗡嗡！"],
		["ani-duck", "Quack quack! Who swims in the pond?", "嘎嘎嘎！誰在池塘游泳？", "Duck! Quack quack!", "鴨子！嘎嘎嘎！"],
		["ani-owl", "Hoot hoot! Which bird is awake at night?", "咕咕！哪隻鳥晚上不睡覺？", "Owl! Hoot hoot!", "貓頭鷹！咕咕叫！"],
		["ani-whale", "Who is the biggest animal in the ocean?", "大海裡最大的動物是誰？", "Whale! Big splash!", "大鯨魚！噴水啦！"],
		["ani-turtle", "Who walks slowly with a hard shell?", "誰慢慢走背著硬硬的殼？", "Turtle! Cozy shell!", "烏龜！背著小房子！"],
		["ani-penguin", "Who waddles on the snow and ice?", "誰在冰天雪地搖擺走路？", "Penguin! Waddle!", "企鵝！搖搖擺擺！"],
		["ani-panda", "Who is black and white and eats bamboo?", "誰黑白圓滾滾愛吃竹子？", "Panda! Cute bear!", "熊貓！好可愛！"],
		["ani-koala", "Who hugs trees and naps all day?", "誰最愛抱著大樹睡覺？", "Koala! Sleepy hug!", "無尾熊！抱抱樹！"],
		["ani-chicken", "Cluck cluck! Who lays eggs on the farm?", "咯咯咯！誰在農場生雞蛋？", "Chicken! Cluck!", "小雞！咯咯咯！"],
		["ani-cow", "Moo moo! Who gives us yummy milk?", "哞哞哞！誰給我們好喝的牛奶？", "Cow! Moo moo!", "乳牛！哞哞哞！"],
		["ani-sheep", "Baa baa! Who has fluffy white wool?", "咩咩咩！誰有軟綿綿白毛？", "Sheep! Baa baa!", "綿羊！咩咩咩！"],
		["ani-horse", "Neigh neigh! Who gallops fast?", "誰在草原上噠噠噠跑很快？", "Horse! Clip clop!", "馬兒！噠噠噠！"],
		["ani-fox", "Who has orange fur and a bushy tail?", "誰有橘色毛毛和蓬鬆大尾巴？", "Clever fox!", "聰明的小狐狸！"],
		["ani-octopus", "Who lives in the sea with eight arms?", "誰住在海裡有八隻觸手？", "Octopus! Eight arms!", "章魚！八隻腳！"],
	]
	var all_ani_ids: Array = []
	for ar in ani_riddles:
		all_ani_ids.append(ar[0])
	for i in range(ani_riddles.size()):
		var ar = ani_riddles[i]
		var it := get_item(ar[0])
		var wrongs: Array = []
		for oid in all_ani_ids:
			if oid != ar[0]:
				wrongs.append(oid)
		wrongs.shuffle()
		# Level 1: Direct animal identification
		_add_round({
			"id": "ani-find-" + ar[0], "category": "animals", "min_level": 1, "max_level": 1,
			"prompt_en": "Find the %s!" % it["en"], "prompt_zh": "找出%s！" % it["zh"],
			"praise_en": ar[3], "praise_zh": ar[4],
			"correct": [ar[0]], "wrong": wrongs.slice(0, 4)
		})
		# Level 2: Animal sound & trait riddles
		_add_round({
			"id": "ani-riddle-" + ar[0], "category": "animals", "min_level": 2, "max_level": 2,
			"prompt_en": ar[1], "prompt_zh": ar[2],
			"praise_en": ar[3], "praise_zh": ar[4],
			"correct": [ar[0]], "wrong": wrongs.slice(0, 4)
		})
	# Level 3: Causal animal adaptation & habitat reasoning
	var ani_l3 := [
		["ani-l3-giraffe", "Because its favorite leaves grow high on treetops, which animal grew a super tall neck?", "因為最愛吃的嫩葉長在高高樹梢，所以哪隻動物長出長長的脖子？", "Giraffe! Tall neck!", "長頸鹿脖子長才吃得到！", "ani-giraffe", ["ani-frog", "ani-turtle", "ani-duck", "ani-penguin"]],
		["ani-l3-turtle", "When danger comes, who pulls its head inside a hard shell to stay safe?", "遇到危險時，誰會把頭和腳縮進硬硬的殼裡保護自己？", "Turtle hides in its shell!", "烏龜縮進硬殼保護自己！", "ani-turtle", ["ani-lion", "ani-monkey", "ani-horse", "ani-fox"]],
		["ani-l3-bee", "Because it visits flowers to collect nectar, which insect makes sweet honey?", "因為會飛去花朵採花蜜，所以哪隻小昆蟲能做出甜甜的蜂蜜？", "Busy bee makes honey!", "蜜蜂採蜜做蜂蜜！", "ani-bee", ["ani-frog", "ani-duck", "ani-panda", "ani-chicken"]],
		["ani-l3-owl", "Because it sleeps all day and hunts in the dark, which bird has big night eyes?", "因為白天睡覺、晚上出來找食物，哪隻鳥晚上眼睛最亮？", "Owl! Night bird!", "貓頭鷹晚上最清醒！", "ani-owl", ["ani-chicken", "ani-duck", "ani-butterfly", "ani-sheep"]],
		["ani-l3-cow", "Because it eats green grass on the farm, who gives us fresh milk to drink?", "在農場吃青草長大，每天給大家新鮮牛奶喝的是哪隻動物？", "Cow gives us milk!", "乳牛給我們營養牛奶！", "ani-cow", ["ani-lion", "ani-fox", "ani-whale", "ani-octopus"]],
		["ani-l3-sheep", "Because its fluffy coat keeps people warm, whose wool is used to knit sweaters?", "因為身上長滿軟綿綿的白毛，剪下來可以織成溫暖毛衣的是誰？", "Fluffy sheep!", "綿羊的毛能做暖暖毛衣！", "ani-sheep", ["ani-frog", "ani-turtle", "ani-whale", "ani-octopus"]],
		["ani-l3-penguin", "Because it lives on freezing ice and dives for fish, which bird cannot fly in the sky?", "因為住在冰天雪地又會在海裡潛水抓魚，哪隻鳥不會飛上天？", "Penguin swims on ice!", "企鵝住在雪地很會游泳！", "ani-penguin", ["ani-owl", "ani-butterfly", "ani-bee", "ani-monkey"]],
		["ani-l3-elephant", "Because it needs to grab fruit and spray water, who uses a long trunk like a hand?", "因為需要捲起樹葉、吸水洗澡，哪隻大動物用長長鼻子當小手？", "Elephant uses its trunk!", "大象用長鼻子吸水拿東西！", "ani-elephant", ["ani-koala", "ani-panda", "ani-fox", "ani-duck"]],
	]
	for a3 in ani_l3:
		_add_round({
			"id": a3[0], "category": "animals", "min_level": 3, "max_level": 3,
			"prompt_en": a3[1], "prompt_zh": a3[2], "praise_en": a3[3], "praise_zh": a3[4],
			"correct": [a3[5]], "wrong": a3[6]
		})

	# ==================== 6. SHAPES & PATTERNS ====================
	var shape_defs := [
		["shape-circle", "Circle", "圓形", "Round like a wheel and a ball!", "圓滾滾像輪子和球的是哪種形狀？", "ball"],
		["shape-square", "Square", "正方形", "Four equal sides like a gift box!", "四條一樣長的邊像禮物盒的是哪種形狀？", "gift"],
		["shape-triangle", "Triangle", "三角形", "Three corners like a pizza slice!", "三個尖尖的角像披薩的是哪種形狀？", "pizza"],
		["shape-rectangle", "Rectangle", "長方形", "Long like a door or book!", "長長方方像門和書本的是哪種形狀？", "door"],
		["shape-star", "Star", "星形", "Twinkle shape in the night sky!", "夜空亮晶晶的形狀是哪一個？", "star"],
		["shape-heart", "Heart", "愛心", "The sweet shape of love!", "代表愛心的形狀是哪一個？", "flower"],
		["shape-oval", "Oval", "橢圓形", "Shaped like a breakfast egg!", "像雞蛋一樣長圓形的是哪一個？", "egg"],
		["shape-diamond", "Diamond", "菱形", "Four points like a flying kite!", "像風箏一樣四個尖角的是哪一個？", ""],
	]
	var all_shape_ids := ["shape-circle", "shape-square", "shape-triangle", "shape-rectangle", "shape-star", "shape-heart", "shape-oval", "shape-diamond"]
	for sd in shape_defs:
		var wrongs: Array = []
		for sid in all_shape_ids:
			if sid != sd[0]:
				wrongs.append(sid)
		wrongs.shuffle()
		# Level 1: Direct shape finding
		_add_round({
			"id": "shp-find-" + sd[0], "category": "shapes", "min_level": 1, "max_level": 1,
			"prompt_en": "Find the %s!" % sd[1], "prompt_zh": "找出%s！" % sd[2],
			"praise_en": "%s! Great shape!" % sd[1], "praise_zh": "對了！這是%s！" % sd[2],
			"correct": [sd[0]], "wrong": wrongs.slice(0, 4)
		})
		# Level 2: Real-world object-to-shape association
		var r_dict := {
			"id": "shp-riddle-" + sd[0], "category": "shapes", "min_level": 2, "max_level": 2,
			"prompt_en": sd[3], "prompt_zh": sd[4],
			"praise_en": "Yes! %s!" % sd[1], "praise_zh": "答對了！是%s！" % sd[2],
			"correct": [sd[0]], "wrong": wrongs.slice(0, 4)
		}
		if sd[5] != "":
			r_dict["visual"] = {"type": "picture", "item_id": sd[5]}
		_add_round(r_dict)

	var patterns := [
		[["apple", "banana", "apple", "banana"], "apple", ["banana", "cookie", "car"], 2],
		[["sun", "moon", "sun", "moon"], "sun", ["moon", "star", "cloud"], 2],
		[["car", "bus", "car", "bus"], "car", ["bus", "bike", "plane"], 2],
		[["shape-circle", "shape-square", "shape-circle", "shape-square"], "shape-circle", ["shape-square", "shape-triangle", "shape-star"], 3],
		[["color-red", "color-blue", "color-red", "color-blue"], "color-red", ["color-blue", "color-yellow", "color-green"], 3],
		[["ani-lion", "ani-frog", "ani-lion", "ani-frog"], "ani-lion", ["ani-frog", "ani-duck", "ani-panda"], 3],
		[["sun", "cloud", "star", "sun", "cloud"], "star", ["sun", "cloud", "moon"], 3],
	]
	for i in range(patterns.size()):
		var pt = patterns[i]
		_add_round({
			"id": "pat-%d" % i, "category": "shapes", "min_level": int(pt[3]), "max_level": int(pt[3]),
			"prompt_en": "What comes next in the pattern?", "prompt_zh": "看規律！下一個應該是什麼？",
			"praise_en": "You solved the pattern!", "praise_zh": "你找到規律啦！好棒！",
			"correct": [pt[1]], "wrong": pt[2],
			"visual": {"type": "pattern", "seq": pt[0]}
		})
	# Level 3: Causal shape properties
	var shape_l3 := [
		["shp-l3-wheel", "Why are car wheels made in this shape so they roll smoothly without getting stuck?", "汽車輪子要做成哪種形狀，才能順順滾動不會卡住？", "A circle rolls smoothly!", "圓形沒有角才能順順滾動！", "shape-circle", ["shape-square", "shape-triangle", "shape-star", "shape-diamond"]],
		["shp-l3-fold-tri", "If you fold a square paper corner-to-corner in half, what 3-corner shape appears?", "把正方形色紙斜對角對折成兩半，會變成有三個尖角的哪種形狀？", "A triangle with 3 corners!", "對折就變成三角形！", "shape-triangle", ["shape-circle", "shape-oval", "shape-heart", "shape-star"]],
		["shp-l3-square-frame", "Which shape has 4 equal sides so it stacks evenly like building blocks?", "哪種形狀四條邊都一樣長，堆疊積木時最整齊穩固？", "A square!", "正方形四邊一樣長最穩固！", "shape-square", ["shape-circle", "shape-oval", "shape-heart", "shape-star"]],
		["shp-l3-rect-door", "Doors are tall so people can walk through. Which long 4-sided shape is a door?", "為了讓大人小孩都能走過，門做得高高長長的是哪種形狀？", "A rectangle!", "門是高高長長的長方形！", "shape-rectangle", ["shape-circle", "shape-triangle", "shape-star", "shape-heart"]],
	]
	for s3 in shape_l3:
		_add_round({
			"id": s3[0], "category": "shapes", "min_level": 3, "max_level": 3,
			"prompt_en": s3[1], "prompt_zh": s3[2], "praise_en": s3[3], "praise_zh": s3[4],
			"correct": [s3[5]], "wrong": s3[6]
		})

	# ==================== 7. HOME ====================
	var home_items := [
		["chair", "Find the chair!", "找出椅子！", "Where do we sit down?", "我們累了要坐在哪裡休息？", "Chair! Sit nicely!", "椅子！坐好好！", ["bed", "ball", "door", "tree"]],
		["tv", "Find the TV!", "找出電視！", "What screen do we watch cartoons on?", "我們在客廳看卡通要用什麼？", "TV! Watch watch!", "電視！看動畫片！", ["book", "window", "ball", "soap"]],
		["door", "Find the door!", "找出門！", "Knock knock! What do we open to walk in?", "咚咚咚！進房間要打開什麼？", "Door! Open close!", "門！請進！", ["window", "chair", "hat", "moon"]],
		["window", "Find the window!", "找出窗戶！", "What do we look through to see the weather outside?", "從屋裡想看看外面天氣要看哪裡？", "Window! Peek-a-boo!", "窗戶！躲貓貓！", ["door", "tv", "bed", "cookie"]],
		["lamp", "Find the lamp!", "找出檯燈！", "It is getting dark! What gives bright light?", "房間暗暗的！打開什麼會發亮？", "Lamp! Bright light!", "檯燈！亮晶晶！", ["moon", "bed", "soap", "car"]],
		["phone", "Find the phone!", "找出電話！", "Ring ring! What do we use to call Grandpa?", "叮鈴鈴！想打給爺爺奶奶要用什麼？", "Phone! Hello!", "電話！喂，你好！", ["book", "ball", "apple", "door"]],
		["book", "Find the book!", "找出書本！", "Story time! What do we open to read stories?", "說故事時間！要打開什麼來看圖？", "Book! Read read!", "書本！講故事！", ["tv", "cookie", "shoes", "car"]],
		["soap", "Find the soap!", "找出肥皂！", "What makes bubbly foam to wash hands?", "洗手時什麼會搓出香香泡泡？", "Soap! Bubbly clean!", "肥皂！泡泡真乾淨！", ["cookie", "milk", "toy", "moon"]],
		["brush", "Find the toothbrush!", "找出牙刷！", "What do we use every morning to clean teeth?", "每天早上起床要拿什麼刷牙？", "Toothbrush! Sparkly teeth!", "牙刷！牙齒白白亮亮！", ["banana", "ball", "hat", "bed"]],
		["clock", "Find the clock!", "找出時鐘！", "Tick tock! What tells us the time?", "嘀嗒嘀嗒！什麼能告訴我們現在幾點？", "The clock! Tick tock!", "時鐘！嘀嗒嘀嗒！", ["lamp", "book", "apple", "hat"]],
		["key", "Find the key!", "找出鑰匙！", "What opens a locked door?", "打開門鎖需要用什麼？", "The key! Click open!", "鑰匙！咔嗒開門！", ["cup", "clock", "ball", "milk"]],
		["bag", "Find the bag!", "找出包包！", "Where do we pack snacks when going out?", "出門要把零食玩具裝在哪裡？", "A bag! Ready to go!", "包包！裝好出發！", ["bed", "tv", "window", "clock"]],
		["camera", "Find the camera!", "找出相機！", "Say cheese! What snaps a picture?", "笑一個！拍照留念要用什麼？", "A camera! Click smile!", "相機！咔嚓真可愛！", ["phone", "lamp", "cup", "key"]],
		["gift", "Find the gift!", "找出禮物！", "A pretty box wrapped with a ribbon!", "繫著漂亮蝴蝶結的驚喜盒子是什麼？", "A gift! What a surprise!", "禮物！好驚喜！", ["chair", "soap", "clock", "door"]],
	]
	for hi in home_items:
		# Level 1: Direct find
		_add_round({
			"id": "home-l1-" + hi[0], "category": "home", "min_level": 1, "max_level": 1,
			"prompt_en": hi[1], "prompt_zh": hi[2], "praise_en": hi[5], "praise_zh": hi[6],
			"correct": [hi[0]], "wrong": hi[7]
		})
		# Level 2: Everyday function association
		_add_round({
			"id": "home-" + hi[0], "category": "home", "min_level": 2, "max_level": 2,
			"prompt_en": hi[3], "prompt_zh": hi[4], "praise_en": hi[5], "praise_zh": hi[6],
			"correct": [hi[0]], "wrong": hi[7]
		})
	# Level 3: Causal household problem-solving
	var home_l3 := [
		["home-l3-soap", "After playing in the mud, hands are dirty. What must we use before eating so we don't get sick?", "剛玩完泥巴手髒髒的，吃飯前怕生病一定要先用什麼洗乾淨？", "Soap washes germs away!", "用肥皂把手洗乾淨就不怕生病！", "soap", ["cookie", "toy", "book", "chair"]],
		["home-l3-lamp", "It's night and too dark to see the storybook. What should we turn on first?", "天黑了房間一片漆黑，想看繪本但看不清楚，應該先打開什麼？", "Turn on the lamp!", "打開檯燈就看得清楚了！", "lamp", ["bed", "door", "chair", "bag"]],
		["home-l3-key", "We got home and the front door is locked tight. What do we need to get inside?", "回到家發現大門緊緊鎖著進不去，必須拿出什麼才能把門打開？", "Unlock it with a key!", "用鑰匙轉一轉就能開門！", "key", ["soap", "clock", "cup", "book"]],
		["home-l3-brush", "We ate sweet cake before bed. What keeps cavities away if we scrub with it?", "吃完甜甜的蛋糕怕蛀牙，睡覺前一定要拿什麼把牙齒刷乾淨？", "Brush teeth with a toothbrush!", "用牙刷刷牙才不會蛀牙！", "brush", ["soap", "key", "phone", "camera"]],
		["home-l3-clock", "We don't want to be late for school! What should we check to know the time?", "怕上學遲到了，想知道現在到底幾點鐘，應該看牆上的什麼？", "Check the clock!", "看時鐘就知道現在幾點！", "clock", ["tv", "lamp", "window", "door"]],
		["home-l3-bag", "If we carry snacks, water, and a toy in our hands, they might drop. Where should we pack them?", "出門帶水壺、點心和玩具用手拿會一直掉，裝進哪裡背著最方便？", "Pack them in a bag!", "裝進包包裡就不會弄丟！", "bag", ["chair", "bed", "clock", "tv"]],
		["home-l3-camera", "We want to remember this happy trip forever as a photo. What do we use?", "想把今天快樂出遊的樣子拍成照片永遠留作紀念，要用什麼？", "Snap a photo with a camera!", "用相機咔嚓拍下美好回憶！", "camera", ["lamp", "key", "soap", "chair"]],
	]
	for h3 in home_l3:
		_add_round({
			"id": h3[0], "category": "home", "min_level": 3, "max_level": 3,
			"prompt_en": h3[1], "prompt_zh": h3[2], "praise_en": h3[3], "praise_zh": h3[4],
			"correct": [h3[5]], "wrong": h3[6]
		})

	# ==================== 8. PLAYGROUND & VEHICLES ====================
	var play_items := [
		["carousel", "Find the merry-go-round!", "找出旋轉木馬！", "Which ride spins round and round with horses?", "哪一個遊樂設施有小馬轉呀轉？", "Merry-go-round! Wheee!", "旋轉木馬！轉呀轉！", ["bed", "chair", "soap", "moon"]],
		["slide", "Find the slide!", "找出溜滑梯！", "Climb up and whoosh down! Which toy?", "爬上去咻一下滑下來的是哪一個？", "Slide! So fun!", "溜滑梯！好好玩！", ["chair", "tv", "bed", "brush"]],
		["swing", "Find the swing!", "找出盪鞦韆！", "Kick your legs to fly back and forth!", "坐上去搖呀搖盪高高的是哪一個？", "Swing swing! Higher!", "盪鞦韆！飛高高！", ["door", "milk", "slide", "bone"]],
		["park", "Find the park!", "找出公園！", "Where can we run on grass and play outside?", "想去外面草地跑跑玩耍要去哪裡？", "Park! Play time!", "公園！真好玩！", ["bed", "tv", "chair", "soap"]],
		["tree", "Find the tree!", "找出大樹！", "Tall and green with shady leaves!", "高高綠綠能乘涼的是什麼？", "Tree! Shady leaves!", "大樹！綠油油！", ["car", "lamp", "cookie", "phone"]],
		["car", "Find the car!", "找出汽車！", "Beep beep! Four wheels on the road!", "叭叭！在馬路上開的小車子是？", "Car! Vroom vroom!", "汽車！出發囉！", ["bed", "tree", "milk", "book"]],
		["bus", "Find the bus!", "找出巴士！", "Which big vehicle carries lots of passengers?", "哪一台長長的車能載好多小朋友？", "Bus! Beep beep!", "巴士！滴滴出發！", ["bike", "rocket", "ship", "apple"]],
		["train", "Find the train!", "找出火車！", "Choo choo! Which vehicle runs on iron tracks?", "嗚嗚咔嚓！在鐵軌上跑的是什麼？", "Train! Choo choo!", "火車！嗚嗚咔嚓！", ["bike", "ship", "plane", "taxi"]],
		["plane", "Find the plane!", "找出飛機！", "Which vehicle has big wings to fly in the sky?", "哪一樣有大翅膀在天空高高飛？", "Plane! Zoom high!", "飛機！飛得真高！", ["ship", "bus", "bike", "train"]],
		["ship", "Find the ship!", "找出大船！", "Which vehicle sails across the blue ocean?", "哪一樣能在大海的水面上航行？", "Ship! Sail away!", "大船！乘風破浪！", ["plane", "car", "truck", "rocket"]],
		["bike", "Find the bike!", "找出腳踏車！", "Two wheels you pedal with your feet!", "用雙腳踩踏板前進的兩輪車是？", "Bike! Ring ring!", "腳踏車！叮鈴鈴！", ["bus", "truck", "plane", "train"]],
		["rocket", "Find the rocket!", "找出火箭！", "3, 2, 1! What blasts off to outer space?", "三、二、一！能飛向太空的是什麼？", "Rocket! Blast off!", "火箭！發射！", ["bus", "car", "ship", "bike"]],
		["truck", "Find the truck!", "找出卡車！", "Which big strong vehicle carries heavy boxes?", "哪一台大力士車專門載重重的大箱子？", "Truck! Vroom vroom!", "卡車！好有力氣！", ["bike", "plane", "ship", "taxi"]],
		["helicopter", "Find the helicopter!", "找出直升機！", "What flies with spinning blades on top?", "頭頂有螺旋槳嗡嗡飛的是什麼？", "Helicopter! Whir whir!", "直升機！嗡嗡飛！", ["train", "truck", "ship", "car"]],
		["taxi", "Find the taxi!", "找出計程車！", "Which yellow city car takes people places?", "路邊招手就能搭的黃色車子是？", "Taxi! Hop in!", "計程車！上車吧！", ["ship", "train", "bike", "rocket"]],
	]
	for pi in play_items:
		_add_round({
			"id": "play-l1-" + pi[0], "category": "playground", "min_level": 1, "max_level": 1,
			"prompt_en": pi[1], "prompt_zh": pi[2], "praise_en": pi[5], "praise_zh": pi[6],
			"correct": [pi[0]], "wrong": pi[7]
		})
		_add_round({
			"id": "play-" + pi[0], "category": "playground", "min_level": 2, "max_level": 2,
			"prompt_en": pi[3], "prompt_zh": pi[4], "praise_en": pi[5], "praise_zh": pi[6],
			"correct": [pi[0]], "wrong": pi[7]
		})
	# Level 3: Causal transport & travel problem-solving
	var play_l3 := [
		["play-l3-island", "We want to visit an island across the ocean with no roads. What should we ride?", "想去大海對面的小島玩，那裡沒有馬路只有水，應該搭什麼過去？", "Sail across on a ship!", "搭大船才能渡過大海！", "ship", ["car", "bus", "bike", "train"]],
		["play-l3-far-fast", "We want to travel to a faraway country across the world fast. What flies us there?", "想最快飛去很遠很遠的國家旅行，應該搭哪一種交通工具？", "Fly fast on a plane!", "搭飛機飛越雲端最快！", "plane", ["bike", "ship", "truck", "taxi"]],
		["play-l3-class-trip", "Twenty classmates are going on a field trip together, too many for a car! What fits everyone?", "全班二十個小朋友一起校外教學，小汽車坐不下，應該搭什麼？", "Everyone fits on the bus!", "大家一起搭大巴士出發！", "bus", ["bike", "taxi", "rocket", "swing"]],
		["play-l3-heavy-load", "Builders need to move huge heavy boxes that won't fit on a bike. What helps?", "工地要搬運好多重重的大箱子，腳踏車載不動，需要請誰幫忙？", "A strong truck!", "卡車最有力量載重物！", "truck", ["bike", "taxi", "slide", "swing"]],
		["play-l3-moon-trip", "An astronaut wants to leave Earth and visit the moon. What can reach space?", "太空人想離開地球去月球探險，必須坐什麼才能飛出太空？", "Blast off in a rocket!", "坐火箭才能飛向太空！", "rocket", ["plane", "bus", "ship", "train"]],
		["play-l3-exercise", "We want to go to the nearby park while exercising our legs with zero gas. What should we ride?", "想去附近公園又能邊踩邊運動、不用加油，應該騎哪一種車？", "Pedal a bike!", "騎腳踏車健康又環保！", "bike", ["plane", "truck", "ship", "rocket"]],
		["play-l3-shade", "The afternoon sun is too hot at the park. Where can we stand to get cool shade?", "公園裡大太陽曬得好熱，躲在什麼下面會有涼涼的樹蔭？", "Cool shade under the tree!", "大樹下最涼爽！", "tree", ["car", "slide", "swing", "taxi"]],
	]
	for p3 in play_l3:
		_add_round({
			"id": p3[0], "category": "playground", "min_level": 3, "max_level": 3,
			"prompt_en": p3[1], "prompt_zh": p3[2], "praise_en": p3[3], "praise_zh": p3[4],
			"correct": [p3[5]], "wrong": p3[6]
		})

	# ==================== 9. CLOTHES ====================
	var cloth_items := [
		["hat", "Find the hat!", "找出帽子！", "What do we put on top of our head?", "哪一樣是戴在頭上的？", "Hat! Looking cool!", "帽子！真帥氣！", ["boots", "shorts", "socks", "pants"]],
		["shoes", "Find the shoes!", "找出鞋子！", "What do we wear on our feet to walk outside?", "出門走路要穿在腳上的是什麼？", "Shoes on! Let's go!", "鞋子！準備出門！", ["bed", "hat", "soap", "gloves"]],
		["dress", "Find the dress!", "找出裙子！", "What pretty outfit twirls when you spin?", "轉圈圈會飄起來的漂亮衣服是？", "Dress! Pretty twirl!", "裙子！轉圈真漂亮！", ["boots", "gloves", "cap", "pants"]],
		["shirt", "Find the shirt!", "找出上衣！", "What do we put over our arms and tummy?", "穿在上半身的是哪一件？", "Shirt! Dressed and ready!", "上衣！穿好囉！", ["shoes", "socks", "hat", "glasses"]],
		["pants", "Find the pants!", "找出褲子！", "What long comfy clothes cover both legs?", "穿在兩條腿上的長褲是哪件？", "Pants! Pull them on!", "褲子！穿好啦！", ["hat", "shirt", "glasses", "gloves"]],
		["coat", "Find the jacket!", "找出外套！", "Brr! It is chilly outside. What keeps you cozy?", "外面涼涼的，要加穿哪一件保暖？", "Jacket on! Cozy!", "外套！暖呼呼！", ["shorts", "glasses", "socks", "cap"]],
		["socks", "Find the socks!", "找出襪子！", "What soft pair do we put on before shoes?", "穿鞋子之前要先穿在腳上的是？", "Socks! Cozy toes!", "襪子！腳丫暖暖的！", ["gloves", "hat", "glasses", "coat"]],
		["gloves", "Find the gloves!", "找出手套！", "What keeps ten fingers warm in winter?", "冬天戴在手上幫手指保暖的是？", "Gloves! Warm hands!", "手套！小手暖呼呼！", ["socks", "shorts", "boots", "dress"]],
		["scarf", "Find the scarf!", "找出圍巾！", "What soft cloth wraps around your neck?", "天冷圍在脖子上保暖的是什麼？", "Scarf! Cozy neck!", "圍巾！脖子暖暖的！", ["shoes", "cap", "shorts", "glasses"]],
		["shorts", "Find the shorts!", "找出短褲！", "Summer is hot! What keeps legs cool?", "夏天熱呼呼，穿哪一件最涼快？", "Shorts! Cool summer!", "短褲！好涼快！", ["coat", "scarf", "gloves", "boots"]],
		["cap", "Find the cap!", "找出鴨舌帽！", "What blocks bright sun from your eyes?", "大太陽出門遮陽要戴哪頂帽？", "Cap! Cool shade!", "鴨舌帽！不怕曬！", ["socks", "shoes", "pants", "scarf"]],
		["boots", "Find the boots!", "找出靴子！", "What keeps feet dry when splashing in puddles?", "下雨踩水坑穿什麼才不會濕？", "Boots! Splash splash!", "靴子！不怕濕！", ["gloves", "hat", "shirt", "scarf"]],
		["glasses", "Find the glasses!", "找出眼鏡！", "What rests on your nose to help see clearly?", "戴在眼睛前面幫忙看清楚的是？", "Glasses! So clear!", "眼鏡！看得好清楚！", ["hat", "shoes", "socks", "pants"]],
	]
	for ci in cloth_items:
		_add_round({
			"id": "cloth-l1-" + ci[0], "category": "clothes", "min_level": 1, "max_level": 1,
			"prompt_en": ci[1], "prompt_zh": ci[2], "praise_en": ci[5], "praise_zh": ci[6],
			"correct": [ci[0]], "wrong": ci[7]
		})
		_add_round({
			"id": "cloth-" + ci[0], "category": "clothes", "min_level": 2, "max_level": 2,
			"prompt_en": ci[3], "prompt_zh": ci[4], "praise_en": ci[5], "praise_zh": ci[6],
			"correct": [ci[0]], "wrong": ci[7]
		})
	# Level 3: Causal weather & protection dressing
	var cloth_l3 := [
		["cloth-l3-rain-boots", "It rained hard and puddles are everywhere! What keeps feet from getting soaked?", "外面下大雨地上都是水坑，穿布鞋會濕掉，換穿什麼腳才不會濕？", "Waterproof boots!", "穿靴子踩水坑也不怕濕！", "boots", ["socks", "shorts", "gloves", "scarf"]],
		["cloth-l3-snow-gloves", "We are building a snowman and our hands are freezing! What protects our fingers?", "冬天堆雪人小手凍得冰冰的，戴上什麼才不會凍傷？", "Warm gloves!", "戴上手套小手暖呼呼！", "gloves", ["shorts", "cap", "glasses", "dress"]],
		["cloth-l3-wind-scarf", "Cold winter wind is blowing hard. What wraps around our neck so we don't catch a cold?", "冬天吹強風好冷，怕脖子著涼感冒，出門前要圍上什麼？", "Wrap up with a scarf!", "圍上圍巾就不怕著涼！", "scarf", ["shorts", "shoes", "glasses", "cap"]],
		["cloth-l3-sun-cap", "The noon sun is shining straight into our eyes. What can we wear to block the glare?", "中午大太陽好刺眼，出門玩怕陽光直曬眼睛，可以戴什麼遮陽？", "A cap gives shade!", "戴鴨舌帽遮陽好舒服！", "cap", ["boots", "gloves", "socks", "scarf"]],
		["cloth-l3-socks-first", "Before putting on running shoes, what stops shoes from rubbing our feet?", "穿運動鞋去跑步前，為了不讓鞋子磨痛腳丫，一定要先穿什麼？", "Soft socks first!", "先穿襪子保護小腳丫！", "socks", ["hat", "glasses", "coat", "gloves"]],
		["cloth-l3-blurry-glasses", "The letters on the board look blurry from far away. What helps eyes see clearly?", "坐後面看黑板字霧霧的看不清楚，戴上什麼字就會變清楚？", "Glasses make it clear!", "戴上眼鏡馬上看得清清楚楚！", "glasses", ["hat", "coat", "boots", "scarf"]],
		["cloth-l3-freeze-coat", "It is snowing outside and a t-shirt is way too thin! What thick layer keeps us warm?", "外面下大雪好冷，只穿短袖會發抖，一定要加上哪件厚衣服？", "Put on a warm jacket!", "穿上厚外套暖呼呼！", "coat", ["shorts", "dress", "cap", "glasses"]],
	]
	for c3 in cloth_l3:
		_add_round({
			"id": c3[0], "category": "clothes", "min_level": 3, "max_level": 3,
			"prompt_en": c3[1], "prompt_zh": c3[2], "praise_en": c3[3], "praise_zh": c3[4],
			"correct": [c3[5]], "wrong": c3[6]
		})

	# ==================== 10. ANIMAL TREATS (ALL 7 BUDDIES · ALL 3 LEVELS!) ====================
	var treats := [
		# [animal, item, l1_en, l1_zh, l2_en, l2_zh, l3_en, l3_zh, praise_en, praise_zh, wrongs]
		["bunny", "carrot",
			"Bunny wants a carrot! Find carrot!", "小兔想吃紅蘿蔔！找紅蘿蔔！",
			"What crunchy orange veggie does Bunny love?", "小兔最愛吃哪一種脆脆的橘色蔬菜？",
			"Bunny hopped all morning and is starving! Give its favorite healthy veggie!", "小兔蹦蹦跳了一上午肚子好餓，給牠最愛吃又能保護眼睛的橘色蔬菜！",
			"Carrot for Bunny! Hop hop!", "給小兔吃紅蘿蔔！蹦蹦跳！", ["bone", "fish", "shoes", "clock"]],
		["bunny", "strawberry",
			"Bunny wants a strawberry! Find strawberry!", "小兔想吃草莓！找草莓！",
			"Bunny wants a sweet red berry! Which one?", "小兔想吃紅紅甜甜的小莓果，是哪一個？",
			"Bunny finished its veggies and wants a sweet red fruit dessert. Which one?", "小兔乖乖吃完飯想吃酸酸甜甜的紅色水果點心，應該選哪個？",
			"Sweet strawberry for Bunny!", "給小兔吃草莓！好甜！", ["bone", "soap", "boots", "tv"]],
		["cat", "fish",
			"Cat wants a fish! Find fish!", "小貓想吃魚！找魚！",
			"Meow! What swimming treat does Cat love most?", "喵嗚！小貓最喜歡吃哪種水裡游的點心？",
			"Cat smelled yummy seafood from the kitchen and ran over! What is it?", "小貓聞到廚房香噴噴的海鮮味就跑過來了，是牠最愛吃的什麼？",
			"Fish for Cat! Meow!", "給小貓吃魚！喵嗚！", ["bone", "ball", "cookie", "hat"]],
		["cat", "milk",
			"Cat wants milk! Find milk!", "小貓想喝牛奶！找牛奶！",
			"Meow! Cat is thirsty for a white creamy drink!", "喵嗚！小貓口渴想喝白白香香的飲料！",
			"Cat woke up from a nap with a dry throat. What warm white drink helps?", "小貓剛睡醒口乾乾的，倒哪一種白白營養的飲料給牠喝最開心？",
			"Purr purr! Milk for Cat!", "呼嚕呼嚕！小貓愛喝牛奶！", ["bone", "carrot", "shoes", "bike"]],
		["dog", "bone",
			"Dog wants a bone! Find bone!", "小狗想要骨頭！找骨頭！",
			"Woof! What crunchy treat does Dog love to chew?", "汪汪！小狗最愛咬哪一樣白白硬硬的點心？",
			"Dog guarded the house all day! What classic reward will make its tail wag?", "小狗今天幫忙看家好乖巧，獎勵牠最愛啃的什麼會讓牠猛搖尾巴？",
			"Bone for Dog! Woof!", "給小狗骨頭！汪汪！", ["fish", "hat", "soap", "apple"]],
		["dog", "ball",
			"Dog wants the ball! Find ball!", "小狗想玩球！找球！",
			"Woof! What round toy can we throw for Dog to fetch?", "汪汪！要丟哪一樣圓圓的玩具給小狗去追回來？",
			"Dog has lots of energy and wants to play fetch in the yard! What should we toss?", "小狗精力滿滿想在草地上玩你丟我撿，應該拿出什麼往外丟？",
			"Good catch, Dog!", "接得好，小狗！", ["lamp", "book", "egg", "scarf"]],
		["dino", "water",
			"Axolotl wants water! Find water!", "六角恐龍想要水！找水！",
			"Axolotl loves to splash! What does it need?", "六角恐龍最愛玩水游泳，最需要什麼？",
			"Because Axolotl lives underwater, what keeps its skin happy and moist?", "因為六角恐龍是水裡的小夥伴，沒有什麼會乾乾的不舒服？",
			"Splash splash! Happy Axolotl!", "嘩啦嘩啦！六角恐龍好開心！", ["boots", "coat", "bread", "tv"]],
		["dino", "ball",
			"Axolotl wants the ball! Find ball!", "六角恐龍想玩球！找球！",
			"Axolotl wants a bouncy round toy! Which one?", "六角恐龍想玩會彈跳的圓圓玩具，是哪個？",
			"Axolotl wants to play catch with friends in the pool! What floats and bounces?", "六角恐龍想跟大家在水裡玩傳接遊戲，哪一樣圓滾滾又能拍打？",
			"Yay! Splashy fun!", "耶！玩球好開心！", ["bed", "soap", "moon", "chair"]],
		["shark", "fish",
			"Baby Shark wants fish! Find fish!", "小鯊魚想吃魚！找魚！",
			"Baby Shark is hungry in the ocean! What does it eat?", "小鯊魚在大海裡肚子餓了，最想吃什麼？",
			"Baby Shark swam far across the reef and needs dinner! What ocean treat fits?", "小鯊魚游了很遠肚子咕嚕叫，大海裡哪一樣是牠最愛的晚餐？",
			"Fish! Chomp chomp!", "魚！啊嗚啊嗚！", ["bone", "cookie", "hat", "chair"]],
		["shark", "water",
			"Baby Shark wants water! Find water!", "小鯊魚想要水！找水！",
			"Where does Baby Shark love to swim and splash?", "小鯊魚最喜歡在什麼裡面游來游去？",
			"Because Baby Shark has fins for swimming, what does it always need to swim in?", "因為小鯊魚靠魚鰭游泳，一定要有哪一樣才能快樂游來游去？",
			"Splash! Doo doo doo!", "噗通！嘟嘟嘟！", ["milk", "bed", "shoes", "tv"]],
		["bear", "cake",
			"Bear wants cake! Find cake!", "小熊想吃蛋糕！找蛋糕！",
			"Bear's party! What sweet dessert should we bring?", "小熊開派對啦！要準備哪一樣甜甜的點心？",
			"It is Bear's birthday and all friends came over! What sweet treat has candles?", "今天是小熊生日，好朋友都來了，端出什麼一起吹蠟燭最熱鬧？",
			"Roar! Bear loves cake!", "吼！小熊最愛吃蛋糕！", ["brush", "soap", "key", "shoes"]],
		["bear", "bed",
			"Bear wants the bed! Find bed!", "小熊想找床！找床！",
			"Bear is yawning and sleepy! Where should Bear go?", "小熊一直打哈欠好想睡，應該去哪裡？",
			"Because winter is cold and Bear is super sleepy, where can Bear take a cozy nap?", "天氣冷呼呼小熊想冬眠睡個好覺，應該躺在哪裡最暖和舒服？",
			"Night night, Bear!", "晚安，小熊！", ["car", "slide", "ball", "tv"]],
		["pig", "apple",
			"Pig wants an apple! Find apple!", "小豬想吃蘋果！找蘋果！",
			"Oink! What shiny red crunchy fruit does Pig want?", "哼哼！小豬想吃紅紅脆脆的水果，是哪個？",
			"Pig wants a sweet crunchy snack picked right from an orchard tree! Which one?", "小豬剛在果園玩累了，想吃剛從樹上摘下來紅通通脆脆的水果！",
			"Oink oink! Yummy apple!", "哼哼！蘋果好好吃！", ["soap", "shoes", "clock", "key"]],
		["pig", "ball",
			"Pig wants the ball! Find ball!", "小豬想玩球！找球！",
			"Oink! What round bouncy toy does Pig want to kick?", "哼哼！小豬想在草地上踢哪一樣圓圓的玩具？",
			"Pig wants a playful game of kick-and-roll with friends! What should we bring?", "小豬想找好朋友在草地上一起踢來踢去玩遊戲，要帶什麼出去？",
			"Bounce bounce! Happy Pig!", "跳呀跳！小豬好開心！", ["bed", "brush", "lamp", "door"]],
	]
	for tr in treats:
		var fl := "hungry" if tr[1] in ["carrot", "strawberry", "fish", "bone", "cake", "apple"] else "happy"
		_add_round({
			"id": "treat-l1-%s-%s" % [tr[0], tr[1]], "category": "treats", "animals": [tr[0]],
			"min_level": 1, "max_level": 1, "feeling": fl,
			"prompt_en": tr[2], "prompt_zh": tr[3], "praise_en": tr[8], "praise_zh": tr[9],
			"correct": [tr[1]], "wrong": tr[10]
		})
		_add_round({
			"id": "treat-%s-%s" % [tr[0], tr[1]], "category": "treats", "animals": [tr[0]],
			"min_level": 2, "max_level": 2, "feeling": fl,
			"prompt_en": tr[4], "prompt_zh": tr[5], "praise_en": tr[8], "praise_zh": tr[9],
			"correct": [tr[1]], "wrong": tr[10]
		})
		_add_round({
			"id": "treat-l3-%s-%s" % [tr[0], tr[1]], "category": "treats", "animals": [tr[0]],
			"min_level": 3, "max_level": 3, "feeling": fl,
			"prompt_en": tr[6], "prompt_zh": tr[7], "praise_en": tr[8], "praise_zh": tr[9],
			"correct": [tr[1]], "wrong": tr[10]
		})

	# ==================== 11. BODY, WEATHER & HELPERS (WORLD) ====================
	var world_rounds := [
		["body-eye", "Find the eyes!", "找出眼睛！", "What do we use to SEE books and colors?", "我們用哪裡看顏色和繪本？", "Our eyes! Blink blink!", "眼睛！眨眨眼！", ["body-ear", "body-nose", "body-hand", "body-foot"]],
		["body-ear", "Find the ear!", "找出耳朵！", "What do we use to HEAR music?", "我們用哪裡聽音樂和聲音？", "Our ears! Good listening!", "耳朵！聽得好清楚！", ["body-eye", "body-mouth", "body-foot", "body-nose"]],
		["body-nose", "Find the nose!", "找出鼻子！", "What do we use to SMELL flowers?", "我們用哪裡聞香香的花？", "Our nose! Sniff sniff!", "鼻子！聞一聞！", ["body-eye", "body-ear", "body-hand", "body-foot"]],
		["body-mouth", "Find the mouth!", "找出嘴巴！", "What do we use to EAT and SING?", "我們用哪裡吃飯和唱歌？", "Our mouth! La-la-la!", "嘴巴！吃飯唱歌都靠它！", ["body-ear", "body-nose", "body-foot", "body-eye"]],
		["body-hand", "Find the hand!", "找出小手！", "What do we use to CLAP and WAVE?", "我們用哪裡拍拍手和揮手？", "Our hands! Clap clap!", "小手！拍拍手！", ["body-foot", "body-eye", "body-ear", "body-nose"]],
		["body-foot", "Find the foot!", "找出小腳！", "What goes inside socks and shoes?", "穿在襪子和鞋子裡走路的是？", "Our feet! Stomp stomp!", "小腳！走呀走！", ["body-hand", "body-mouth", "body-eye", "body-ear"]],
		["rainbow", "Find the rainbow!", "找出彩虹！", "Colorful arch in the sky after rain!", "下完雨天空出現的七彩拱橋是？", "A rainbow! So pretty!", "彩虹！好漂亮！", ["rain", "snow", "wind", "moon"]],
		["rain", "Find the rain!", "找出下雨！", "Water drops falling from clouds!", "雲朵掉下小水滴是什麼天氣？", "Rain! Grab an umbrella!", "下雨！記得帶雨傘！", ["sun", "rainbow", "snow", "star"]],
		["snow", "Find the snow!", "找出下雪！", "Cold white flakes falling in winter!", "冬天飄下冰冰白白一片片的是？", "Snow! Build a snowman!", "下雪！堆雪人囉！", ["sun", "rainbow", "rain", "flower"]],
		["sun", "Find the sun!", "找出太陽！", "Good morning! What shines in the day sky?", "早安！白天天空亮晶晶的是？", "The sun! Hello day!", "大太陽！早安！", ["moon", "rain", "snow", "bed"]],
		["moon", "Find the moon!", "找出月亮！", "Good night! What glows in the night sky?", "晚安！晚上天空彎彎亮亮的是？", "The moon! Sweet dreams!", "月亮！晚安好夢！", ["sun", "rainbow", "flower", "ball"]],
		["help-doctor", "Find the doctor!", "找出醫生！", "Who helps you when you feel sick?", "生病不舒服時誰會幫我們看病？", "A doctor! Thank you!", "醫生！謝謝醫生！", ["help-chef", "help-firefighter", "help-astronaut", "help-teacher"]],
		["help-firefighter", "Find the firefighter!", "找出消防員！", "Who drives a red truck to put out fires?", "誰開消防車勇敢滅火？", "A firefighter! So brave!", "消防員！好勇敢！", ["help-doctor", "help-chef", "help-teacher", "help-astronaut"]],
		["help-chef", "Find the chef!", "找出廚師！", "Who cooks yummy food in a tall white hat?", "誰戴白帽子煮香噴噴料理？", "A chef! Delicious!", "廚師！煮得真好吃！", ["help-police", "help-doctor", "help-firefighter", "help-astronaut"]],
		["help-astronaut", "Find the astronaut!", "找出太空人！", "Who rides a rocket to space?", "誰坐火箭飛上太空？", "An astronaut! Blast off!", "太空人！飛向宇宙！", ["help-chef", "help-doctor", "help-teacher", "help-police"]],
	]
	for wr in world_rounds:
		_add_round({
			"id": "world-l1-" + wr[0], "category": "world", "min_level": 1, "max_level": 1,
			"prompt_en": wr[1], "prompt_zh": wr[2], "praise_en": wr[5], "praise_zh": wr[6],
			"correct": [wr[0]], "wrong": wr[7]
		})
		_add_round({
			"id": "world-" + wr[0], "category": "world", "min_level": 2, "max_level": 2,
			"prompt_en": wr[3], "prompt_zh": wr[4], "praise_en": wr[5], "praise_zh": wr[6],
			"correct": [wr[0]], "wrong": wr[7]
		})
	# Level 3: Causal weather, senses & community helper reasoning
	var world_l3 := [
		["world-l3-rain-umb", "Dark clouds are dropping rain! What must we carry outside so we stay dry?", "外面烏雲密布開始滴答滴答下雨了，出門一定要帶什麼才不會淋濕？", "Umbrella keeps us dry!", "撐雨傘就不怕淋濕！", "umbrella", ["ice-cream", "shorts", "book", "ball"]],
		["world-l3-after-rain", "When the sun shines right through raindrops after a shower, what colorful arc appears?", "剛下完雨太陽公公馬上出來照耀水滴，天空常常會出現什麼？", "A beautiful rainbow!", "陽光穿過水滴就出現彩虹！", "rainbow", ["snow", "moon", "wind", "star"]],
		["world-l3-fire-call", "Oh no, a kitchen caught fire with smoke! Who rushes in to put it out safely?", "房子不小心冒出濃煙起火了，打求救電話後誰會立刻趕來滅火救人？", "Brave firefighter!", "消防員立刻趕來滅火！", "help-firefighter", ["help-chef", "help-teacher", "help-astronaut", "help-doctor"]],
		["world-l3-sick-help", "{name} has a fever and cough. Who can check {name} and help make it better?", "發燒咳嗽身體好不舒服，爸爸媽媽會帶我們去找誰檢查吃藥？", "A kind doctor!", "找醫生看病就能早日康復！", "help-doctor", ["help-astronaut", "help-firefighter", "help-chef", "help-police"]],
		["world-l3-smell-cake", "We smell warm cake baking in the next room before even seeing it! Which body part sensed it?", "還沒看到蛋糕，卻先聞到廚房飄來香噴噴味道，是哪個部位幫我們聞到的？", "Our nose smelled it!", "鼻子幫我們聞到香味！", "body-nose", ["body-ear", "body-foot", "body-hand", "body-eye"]],
		["world-l3-freezing-snow", "When the sky gets freezing cold in winter, falling rain turns into soft white flakes. What is it?", "冬天冷到零度以下，天空的水滴結成冰冰白白的結晶飄下來，是什麼？", "Snowflakes!", "水滴結冰變成雪花飄下來！", "snow", ["rainbow", "sun", "leaf", "wind"]],
		["world-l3-hear-music", "Even with eyes closed, we can still enjoy a happy song! Which body part listens?", "就算把眼睛閉起來，還是能聽見好聽的音樂，是靠哪個部位？", "Our ears listen!", "耳朵幫我們聽見美妙音樂！", "body-ear", ["body-nose", "body-foot", "body-eye", "body-hand"]],
		["world-l3-restaurant", "We walk into a restaurant feeling hungry. Who cooks the delicious meal in the kitchen?", "肚子好餓走進餐廳點餐，是誰在廚房裡用鍋子做出香噴噴的料理？", "The chef cooks it!", "廚師在廚房煮出美味料理！", "help-chef", ["help-police", "help-doctor", "help-astronaut", "help-firefighter"]],
	]
	for w3 in world_l3:
		_add_round({
			"id": w3[0], "category": "world", "min_level": 3, "max_level": 3,
			"prompt_en": w3[1], "prompt_zh": w3[2], "praise_en": w3[3], "praise_zh": w3[4],
			"correct": [w3[5]], "wrong": w3[6]
		})

	# ==================== 12. LOGIC ====================
	# Level 1: Direct, intuitive everyday grouping
	var logic_l1 := [
		["logic-l1-eat", "Which one can you EAT?", "哪一個可以吃？", "Apple is yummy to eat!", "蘋果可以吃！", "apple", ["shoes", "car", "ball", "hat"], ""],
		["logic-l1-wear", "Which one can you WEAR?", "哪一個可以穿在身上？", "We wear a shirt!", "上衣可以穿在身上！", "shirt", ["pizza", "apple", "milk", "ball"], ""],
		["logic-l1-drink", "Which one can you DRINK?", "哪一個可以喝？", "Milk is yummy to drink!", "牛奶可以喝！", "milk", ["shoes", "book", "chair", "hat"], ""],
		["logic-l1-fly", "Which one flies in the sky?", "哪一個會在天上飛？", "Plane flies in the sky!", "飛機在天上飛！", "plane", ["bus", "car", "ship", "bike"], ""],
		["logic-l1-ocean", "Which one sails on the ocean?", "哪一個在海面上航行？", "Ship floats on the ocean!", "大船在海面上航行！", "ship", ["train", "truck", "bike", "taxi"], ""],
		["logic-l1-fruit", "Which one is a FRUIT?", "哪一個是水果？", "Banana is a fruit!", "香蕉是水果！", "banana", ["car", "chair", "soap", "clock"], ""],
	]
	for lr1 in logic_l1:
		_add_round({
			"id": lr1[0], "category": "logic", "min_level": 1, "max_level": 1,
			"prompt_en": lr1[1], "prompt_zh": lr1[2], "praise_en": lr1[3], "praise_zh": lr1[4],
			"correct": [lr1[5]], "wrong": lr1[6]
		})
	# Level 2: Associative pairs & opposites (e.g. "下雨要帶什麼？")
	var logic_l2 := [
		["logic-rain-pair", "It is raining! What should you bring outside?", "下雨了！出門要帶什麼？", "Rain and umbrella!", "下雨要帶雨傘！", "umbrella", ["ice-cream", "shorts", "bed", "tv"], "rain"],
		["logic-tooth-pair", "What goes with a TOOTH to brush it clean?", "牙齒要配什麼來刷乾淨？", "Tooth and toothbrush!", "牙齒配牙刷！", "brush", ["key", "ball", "hat", "car"], "body-tooth"],
		["logic-door-pair", "What unlocks a locked DOOR?", "鎖上的門要用什麼打開？", "Door and key!", "門配鑰匙！", "key", ["soap", "apple", "ball", "hat"], "door"],
		["logic-opp-day", "The opposite of DAY is NIGHT! Which one shines at night?", "白天的相反是晚上！晚上天空有什麼？", "Moon for night!", "晚上有月亮！", "moon", ["sun", "flower", "ball", "bike"], "sun"],
		["logic-opp-hot", "The sun is HOT. Which treat is COLD?", "太陽熱呼呼，哪一樣冰冰涼涼？", "Ice cream is cold!", "冰淇淋冰冰涼涼！", "ice-cream", ["sun", "coat", "scarf", "gloves"], "sun"],
		["logic-slow", "A horse runs FAST. Which animal walks SLOW?", "馬跑得好快，哪隻動物走得慢慢的？", "Turtle walks slow!", "烏龜走得慢慢的！", "ani-turtle", ["ani-horse", "ani-lion", "ani-fox", "ani-monkey"], "ani-horse"],
		["logic-giant", "A bee is TINY. Which animal is GIANT?", "蜜蜂小小隻，哪隻動物超級大？", "Elephant is giant!", "大象超級大！", "ani-elephant", ["ani-bee", "ani-frog", "ani-butterfly", "ani-duck"], "ani-bee"],
		["logic-snow-coat", "It is snowing outside! What keeps you warm?", "外面下雪好冷！出門要穿什麼？", "A warm jacket!", "下雪要穿暖暖的外套！", "coat", ["shorts", "ice-cream", "ball", "cup"], "snow"],
	]
	for lr2 in logic_l2:
		var d2 := {
			"id": lr2[0], "category": "logic", "min_level": 2, "max_level": 2,
			"prompt_en": lr2[1], "prompt_zh": lr2[2], "praise_en": lr2[3], "praise_zh": lr2[4],
			"correct": [lr2[5]], "wrong": lr2[6]
		}
		if lr2[7] != "":
			d2["visual"] = {"type": "picture", "item_id": lr2[7]}
		_add_round(d2)
	# Level 3: Causal reasoning & negative/odd-one-out logic
	var logic_l3 := [
		["logic-odd-fruit", "Which one is NOT a fruit?", "下面哪一個「不是」水果？", "Car is not a fruit!", "汽車不是水果！", "car", ["apple", "banana", "strawberry", "grape"], ""],
		["logic-odd-wear", "Which one can you NOT wear on your body?", "下面哪一個「不能」穿在身上？", "Pizza is for eating!", "披薩是用來吃的！", "pizza", ["shirt", "dress", "hat", "shoes"], ""],
		["logic-odd-eat", "Which one should you NOT eat?", "下面哪一個「不能」吃進肚子？", "Silly! Don't eat shoes!", "哈哈！鞋子不能吃！", "shoes", ["apple", "cookie", "bread", "rice"], ""],
		["logic-l3-rain-wet", "If it starts pouring rain and you forget this, your clothes will get soaked! What is it?", "外面突然下起傾盆大雨，如果忘記帶這一樣東西，衣服頭髮都會淋濕，是什麼？", "Always pack an umbrella!", "記得帶雨傘才不會淋濕！", "umbrella", ["hat", "book", "ball", "bread"], "rain"],
		["logic-l3-dark-light", "The power went out and the room is pitch black! Turning on what lets you see again?", "房間突然停電變得黑漆漆看不見，打開哪一樣東西才能照亮房間？", "A lamp lights up the dark!", "打開檯燈就能照亮房間！", "lamp", ["clock", "chair", "bed", "bag"], ""],
		["logic-l3-mud-wash", "If you eat with muddy hands without using this first, germs could make your tummy ache!", "摸完泥巴手髒髒的，如果不先用這一樣洗手就直接吃飯，容易肚子痛！", "Wash with soap first!", "一定要先用肥皂洗乾淨！", "soap", ["cookie", "apple", "cup", "ball"], ""],
		["logic-l3-night-sleep", "The sun has gone down and the moon and stars are out. Where should everyone go next?", "太陽下山、月亮和星星都出來了，接下來大家應該去哪裡休息？", "Go to bed for sleep!", "天黑了應該上床睡覺！", "bed", ["slide", "bike", "car", "park"], "moon"],
		["logic-l3-lock-stuck", "The front door clicked shut and locked behind us! Without this, we cannot get back in!", "大門不小心反鎖起來了，沒有這一樣東西就進不了家門，是什麼？", "A key unlocks the door!", "需要鑰匙才能開門回家！", "key", ["book", "cup", "lamp", "soap"], "door"],
	]
	for lr3 in logic_l3:
		var d3 := {
			"id": lr3[0], "category": "logic", "min_level": 3, "max_level": 3,
			"prompt_en": lr3[1], "prompt_zh": lr3[2], "praise_en": lr3[3], "praise_zh": lr3[4],
			"correct": [lr3[5]], "wrong": lr3[6]
		}
		if lr3[7] != "":
			d3["visual"] = {"type": "picture", "item_id": lr3[7]}
		_add_round(d3)

	# ==================== 13. ABC PHONICS ====================
	var phonics_data := [
		["A", "a", "Apple", "蘋果", "apple"], ["B", "b", "Ball", "球", "ball"],
		["C", "c", "Car", "汽車", "car"], ["D", "d", "Duck", "鴨子", "ani-duck"],
		["E", "e", "Elephant", "大象", "ani-elephant"], ["F", "f", "Fish", "魚", "fish"],
		["G", "g", "Giraffe", "長頸鹿", "ani-giraffe"], ["H", "h", "Hat", "帽子", "hat"],
		["I", "i", "Ice cream", "冰淇淋", "ice-cream"], ["J", "j", "Juice", "果汁", "juice"],
		["K", "k", "Koala", "無尾熊", "ani-koala"], ["L", "l", "Lion", "獅子", "ani-lion"],
		["M", "m", "Monkey", "猴子", "ani-monkey"], ["N", "n", "Nose", "鼻子", "body-nose"],
		["O", "o", "Octopus", "章魚", "ani-octopus"], ["P", "p", "Panda", "熊貓", "ani-panda"],
		["R", "r", "Rainbow", "彩虹", "rainbow"], ["S", "s", "Sun", "太陽", "sun"],
		["T", "t", "Turtle", "烏龜", "ani-turtle"], ["U", "u", "Umbrella", "雨傘", "umbrella"],
		["W", "w", "Whale", "鯨魚", "ani-whale"],
	]
	for pd in phonics_data:
		var u_id: String = "ltr-u-" + str(pd[0])
		var l_id: String = "ltr-l-" + str(pd[1])
		ITEMS[u_id] = {"id": u_id, "en": pd[0], "zh": pd[0], "type": "letter", "text": pd[0]}
		ITEMS[l_id] = {"id": l_id, "en": pd[1], "zh": pd[1], "type": "letter", "text": pd[1]}
	for i in range(phonics_data.size()):
		var pd = phonics_data[i]
		var u_wrongs: Array = []
		var l_wrongs: Array = []
		for step in [3, 7, 11, 15]:
			var other = phonics_data[(i + step) % phonics_data.size()]
			if other[0] != pd[0]:
				u_wrongs.append("ltr-u-" + other[0])
				l_wrongs.append("ltr-l-" + other[1])
		# Level 1: Direct letter matching with visual big letter
		_add_round({
			"id": "abc-l1-" + pd[0], "category": "phonics", "min_level": 1, "max_level": 1,
			"prompt_en": "Find the letter %s!" % pd[0],
			"prompt_zh": "找出英文字母 %s！" % pd[0],
			"praise_en": "Yes! Letter %s!" % pd[0],
			"praise_zh": "對了！就是字母 %s！" % pd[0],
			"correct": ["ltr-u-" + pd[0]], "wrong": u_wrongs,
			"visual": {"type": "big-letter", "text": pd[0]}
		})
		# Level 2: Uppercase-to-lowercase matching
		_add_round({
			"id": "abc-case-" + pd[0], "category": "phonics", "min_level": 2, "max_level": 2,
			"prompt_en": "Match big %s to little %s!" % [pd[0], pd[1]],
			"prompt_zh": "幫大寫 %s 找到小寫好朋友！" % pd[0],
			"praise_en": "Big %s and little %s!" % [pd[0], pd[1]],
			"praise_zh": "配對成功！%s 和 %s！" % [pd[0], pd[1]],
			"correct": ["ltr-l-" + pd[1]], "wrong": l_wrongs,
			"visual": {"type": "big-letter", "text": pd[0]}
		})
		# Level 3: Beginning phonics letter from picture & sound
		_add_round({
			"id": "abc-start-" + pd[0], "category": "phonics", "min_level": 3, "max_level": 3,
			"prompt_en": "%s starts with which letter?" % pd[2],
			"prompt_zh": "%s（%s）的第一個英文字母是什麼？" % [pd[2], pd[3]],
			"praise_en": "%s is for %s!" % [pd[0], pd[2]],
			"praise_zh": "對了！%s 代表 %s！" % [pd[0], pd[2]],
			"correct": ["ltr-u-" + pd[0]], "wrong": u_wrongs,
			"visual": {"type": "picture", "item_id": pd[4]}
		})

	# ==================== 14. READ WORDS ====================
	var words_data := [
		["SUN", "太陽", "sun"], ["BED", "床", "bed"], ["HAT", "帽子", "hat"],
		["CUP", "杯子", "cup"], ["BUS", "巴士", "bus"], ["CAR", "汽車", "car"],
		["EGG", "雞蛋", "egg"], ["KEY", "鑰匙", "key"], ["BAG", "包包", "bag"],
		["TOY", "玩具", "toy"], ["BEE", "蜜蜂", "ani-bee"], ["COW", "乳牛", "ani-cow"],
		["OWL", "貓頭鷹", "ani-owl"], ["FOX", "狐狸", "ani-fox"],
		["FISH", "魚", "fish"], ["MILK", "牛奶", "milk"], ["CAKE", "蛋糕", "cake"],
		["BALL", "球", "ball"], ["BOOK", "書本", "book"], ["STAR", "星星", "star"],
		["TREE", "大樹", "tree"], ["MOON", "月亮", "moon"], ["BIKE", "腳踏車", "bike"],
		["FROG", "青蛙", "ani-frog"], ["DUCK", "鴨子", "ani-duck"], ["LION", "獅子", "ani-lion"],
	]
	for wd in words_data:
		var wid: String = "word-" + str(wd[0]).to_lower()
		ITEMS[wid] = {"id": wid, "en": wd[0], "zh": wd[0], "type": "word", "text": wd[0]}
	for i in range(words_data.size()):
		var wd = words_data[i]
		var wrongs: Array = []
		for step in [4, 9, 14, 19]:
			var other = words_data[(i + step) % words_data.size()]
			if other[0] != wd[0]:
				wrongs.append("word-" + other[0].to_lower())
		var is_short: bool = wd[0].length() <= 3
		# Level 1 (3-letter) & Level 2 (4-letter): Read & match displayed word
		_add_round({
			"id": "read-" + wd[0].to_lower(), "category": "words",
			"min_level": 1 if is_short else 2, "max_level": 1 if is_short else 2,
			"prompt_en": "Read the word! Tap %s!" % wd[0],
			"prompt_zh": "認一認英文單字：找出「%s」（%s）！" % [wd[0], wd[1]],
			"praise_en": "Yes! %s!" % wd[0], "praise_zh": "讀對啦！就是 %s！" % wd[0],
			"correct": ["word-" + wd[0].to_lower()], "wrong": wrongs,
			"visual": {"type": "picture", "item_id": wd[2]}
		})
		# Level 3: Picture-to-English-word reading WITHOUT printing the spelling in the prompt!
		_add_round({
			"id": "read-l3-" + wd[0].to_lower(), "category": "words", "min_level": 3, "max_level": 3,
			"prompt_en": "Look at the picture! Which word matches it?",
			"prompt_zh": "看圖片想一想！哪一個英文單字代表「%s」？" % wd[1],
			"praise_en": "Yes! That spells %s!" % wd[0], "praise_zh": "太厲害了！%s 就是 %s！" % [wd[1], wd[0]],
			"correct": ["word-" + wd[0].to_lower()], "wrong": wrongs,
			"visual": {"type": "picture", "item_id": wd[2]}
		})

func get_rounds_for(category_id: String, animal_id: String, level: int) -> Array:
	var exact: Array = []
	for r in ROUNDS:
		var mn: int = int(r.get("min_level", 1))
		var mx: int = int(r.get("max_level", 3))
		if level < mn or level > mx:
			continue
		if r.has("animals") and not (animal_id in r["animals"]):
			continue
		if category_id != "all" and r.get("category", "") != category_id:
			continue
		exact.append(r)
	if not exact.is_empty():
		return exact
	# Fallback: allow min_level <= level
	var pool: Array = []
	for r in ROUNDS:
		if int(r.get("min_level", 1)) > level:
			continue
		if r.has("animals") and not (animal_id in r["animals"]):
			continue
		if category_id != "all" and r.get("category", "") != category_id:
			continue
		pool.append(r)
	if pool.is_empty():
		for r in ROUNDS:
			if category_id == "all" or r.get("category", "") == category_id:
				pool.append(r)
	if pool.is_empty():
		pool = ROUNDS.duplicate()
	return pool
