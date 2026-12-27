extends Node

# Complete bilingual game data for Chacha's Happy Buddy (Godot 4)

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
	"鬆": "松", "唸": "念",
}

const MEMORY_ITEM_POOL: Array[String] = [
	"apple", "banana", "carrot", "cookie", "fish", "milk", "ball", "hat",
	"shoes", "dress", "car", "tree", "flower", "star", "sun", "moon",
	"cake", "strawberry", "watermelon", "pizza", "bike", "rocket", "umbrella", "gift",
]

const UI_STRINGS := {
	"app_kicker": {"en": "For little helpers", "zh": "給小小好幫手"},
	"app_title": {"en": "Chacha's Happy Buddy", "zh": "茶茶的快樂夥伴"},
	"pick_mode_hint": {"en": "Tap a mode to play!", "zh": "點一個模式開始玩！"},
	"first_play_today": {"en": "First play today", "zh": "今天第一次玩"},
	"streak_fmt": {"en": "%d-day streak", "zh": "連續玩了 %d 天"},
	"mode_daily": {"en": "Daily Play", "zh": "每日挑戰"},
	"mode_daily_desc": {"en": "%d questions · unlock prizes", "zh": "%d 題闖關 · 解鎖貼紙歌曲"},
	"mode_practice": {"en": "Practice", "zh": "自由練習"},
	"mode_practice_desc": {"en": "Free play · no limit", "zh": "輕鬆玩 · 隨時換主題"},
	"mode_find": {"en": "Find It", "zh": "找東西"},
	"mode_find_desc": {"en": "%d questions · find in room", "zh": "%d 題探險 · 房間裡找一找"},
	"mode_memory": {"en": "Memory", "zh": "記憶配對"},
	"memory_title": {"en": "Memory Match", "zh": "記憶配對"},
	"memory_sub_fmt": {"en": "Tap two cards to match! %d/%d", "zh": "翻兩張找一樣的！已配對 %d/%d"},
	"memory_hint": {"en": "Medium & Big boards unlock a sticker or song!", "zh": "中等和進階配對成功可以解鎖新貼紙或歌曲！"},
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
	"lvl1_desc": {"en": "2 big choices", "zh": "2 個大選項"},
	"lvl1_find_desc": {"en": "4 items in room", "zh": "房間裡 4 個東西"},
	"lvl2_name": {"en": "Medium", "zh": "中等"},
	"lvl2_desc": {"en": "3 choices", "zh": "3 個選項"},
	"lvl2_find_desc": {"en": "6 items in room", "zh": "房間裡 6 個東西"},
	"lvl3_name": {"en": "Advanced", "zh": "進階"},
	"lvl3_desc": {"en": "4 choices + hard", "zh": "4 個選項 + 進階題"},
	"lvl3_find_desc": {"en": "All 8 items", "zh": "房間裡全部 8 個"},
	"prac_friend": {"en": "Friend", "zh": "換夥伴"},
	"prac_topic": {"en": "Topic", "zh": "換主題"},
	"prac_level": {"en": "Level", "zh": "換難度"},
	"practice_done": {"en": "Played", "zh": "已玩"},
	"try_again": {"en": "Try again!", "zh": "再試一次喔！"},
	"all_done": {"en": "All done! Great job!", "zh": "太棒了！全部完成！"},
	"great_friend": {"en": "You're a super helper!", "zh": "你是最棒的小幫手！"},
	"new_sticker": {"en": "New sticker unlocked!", "zh": "解鎖新貼紙啦！"},
	"new_song": {"en": "New song unlocked!", "zh": "解鎖新歌曲啦！"},
	"tap_open_gift": {"en": "Tap the gift box to open!", "zh": "點一點打開驚喜禮物盒！"},
	"village_hint": {"en": "Tap a friend or a toy house!", "zh": "點一隻毛氈夥伴，或走進小屋玩！"},
	"start_play": {"en": "Let's Go!", "zh": "出發去玩！"},
	"drag_hint": {"en": "Tap or drag a toy to your buddy!", "zh": "點一點，或拖給夥伴玩！"},
	"quiet_book_play": {"en": "Sticker Canvas", "zh": "自由貼貼樂"},
	"quiet_book_album": {"en": "Sticker Album", "zh": "貼紙收藏冊"},
	"canvas_empty": {"en": "Tap any unlocked sticker below to stick it here!", "zh": "點下面的貼紙貼到草地上，還能拖來拖去喔！"},
	"canvas_clear": {"en": "Clear", "zh": "清空畫布"},
	"dance_party_title": {"en": "Music Box Party", "zh": "毛氈音樂派對"},
	"dance_party_hint": {"en": "Tap a yarn disc to spin & dance!", "zh": "點一張彩色唱片放上去，大家一起跳舞！"},
	"choose_level_short": {"en": "Difficulty", "zh": "選難度"},
	"choose_topic_short": {"en": "Topic", "zh": "選主題"},
	"choose_room_short": {"en": "Room", "zh": "選房間"},
	"keep_trying_prize": {"en": "Get %d+ right to unlock a new prize!", "zh": "答對 %d 題以上就能解鎖新獎品喔！"},
	"all_prizes_done": {"en": "You unlocked every sticker and song!", "zh": "所有貼紙和歌曲都收集完啦！"},
	"btn_play_again": {"en": "Play Again", "zh": "再玩一次"},
	"btn_new_friend": {"en": "New Friend", "zh": "換新夥伴"},
	"btn_home": {"en": "Home", "zh": "回首頁"},
	"sticker_book_title": {"en": "Sticker Book", "zh": "貼紙簿"},
	"sticker_hint": {"en": "Finish Daily Play or Find It to unlock stickers!", "zh": "完成每日挑戰或找東西，就能收集貼紙喔！"},
	"song_book_title": {"en": "Song Book", "zh": "歌曲庫"},
	"bg_music_section": {"en": "Background Music (Free)", "zh": "背景音樂（隨時聽）"},
	"unlock_music_section": {"en": "Unlockable Songs", "zh": "解鎖歌曲"},
	"song_hint": {"en": "Tap an unlocked song to play or stop!", "zh": "點已解鎖的歌曲就能播放或停止！"},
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
	"set_speak_style": {"en": "Speak Style", "zh": "語音朗讀方式"},
	"speak_sentence": {"en": "Full sentence", "zh": "完整句子"},
	"speak_word": {"en": "Word only", "zh": "只唸單字"},
	"set_parent_gate": {"en": "Parent Lock (1-2-3)", "zh": "家長安全鎖 (1-2-3)"},
	"gate_on": {"en": "Lock Settings", "zh": "鎖定設定頁"},
	"gate_off": {"en": "Open freely", "zh": "自由開啟"},
	"set_reset": {"en": "Reset Progress", "zh": "重置進度"},
	"reset_stickers": {"en": "Reset Stickers", "zh": "重置貼紙"},
	"reset_songs": {"en": "Reset Songs", "zh": "重置歌曲"},
	"gate_kicker": {"en": "Grown-ups only", "zh": "大人專用確認"},
	"gate_title": {"en": "Tap 1, 2, 3 in order", "zh": "請依序點 1、2、3"},
	"gate_cancel": {"en": "Cancel", "zh": "取消"},
	"close": {"en": "Close", "zh": "關閉"},
	"questions_fmt": {"en": "%d Q", "zh": "%d 題"},
	"correct_fmt": {"en": "%d+ right", "zh": "答對 %d 題"},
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

func get_find_scene(scene_id: String) -> Dictionary:
	for s in FIND_SCENES:
		if s["id"] == scene_id:
			return s
	return FIND_SCENES[0]

func get_item(item_id: String) -> Dictionary:
	return ITEMS.get(item_id, {"id": item_id, "en": item_id.capitalize(), "zh": item_id, "type": "word"})

func all_stickers() -> Array:
	var out: Array = []
	for b in STICKER_BOOKS:
		for s in b["stickers"]:
			out.append(s)
	return out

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
	if not r.has("feeling"):
		r["feeling"] = "happy"
	ROUNDS.append(r)

func _init_rounds() -> void:
	ROUNDS.clear()

	# ==================== 1. FOOD ====================
	var food_direct := [
		["apple", "Find the apple!", "找出蘋果！", "Apple! Crunch crunch!", "蘋果！咔嚓咔嚓！", ["banana", "cookie", "carrot", "bread"]],
		["banana", "Find the banana!", "找出香蕉！", "Banana! Yellow and yummy!", "香蕉！黃黃甜甜的！", ["apple", "carrot", "cookie", "grape"]],
		["carrot", "Find the carrot!", "找出紅蘿蔔！", "Carrot! Crunchy!", "紅蘿蔔！脆脆的！", ["cookie", "bone", "ball", "apple"]],
		["cookie", "{name} wants a cookie!", "{name}想吃餅乾！", "Cookie! Sweet treat!", "餅乾！香香甜甜！", ["soap", "ball", "shoes", "milk"]],
		["milk", "{name} wants milk. Find milk!", "{name}想喝牛奶，找牛奶！", "Milk! White and yummy!", "牛奶！好好喝！", ["water", "cookie", "ball", "apple"]],
		["water", "{name} is thirsty! Find water!", "{name}渴了！找出水！", "Water! Fresh and cool!", "水！清涼解渴！", ["milk", "cookie", "hat", "bread"]],
		["bread", "Find the bread!", "找出麵包！", "Bread! Soft and yummy!", "麵包！軟綿綿！", ["ball", "phone", "door", "apple"]],
		["ice-cream", "{name} wants a cold treat! Find ice cream!", "{name}想吃冰涼點心！找冰淇淋！", "Ice cream! Yummy cold!", "冰淇淋！冰冰甜甜！", ["bread", "soap", "hat", "milk"]],
		["orange", "Find the orange!", "找出橘子！", "Orange! Juicy!", "橘子！多汁又甜！", ["apple", "banana", "pear", "grape"]],
		["watermelon", "Find the watermelon!", "找出西瓜！", "Watermelon! Sweet!", "西瓜！好消暑！", ["strawberry", "orange", "apple", "pear"]],
		["strawberry", "Find the sweet strawberry!", "找出甜甜的草莓！", "Strawberry! Yum!", "草莓！酸酸甜甜！", ["grape", "banana", "orange", "cookie"]],
		["grape", "Find the purple grapes!", "找出紫色的葡萄！", "Grapes! So yummy!", "葡萄！一串一串！", ["strawberry", "apple", "pear", "cake"]],
		["pear", "Find the pear!", "找出梨子！", "Pear! Juicy crunch!", "梨子！清甜多汁！", ["apple", "orange", "banana", "egg"]],
		["egg", "Find the egg!", "找出雞蛋！", "Egg! Good breakfast!", "雞蛋！營養滿滿！", ["bread", "milk", "rice", "cake"]],
		["rice", "Find the warm rice!", "找出香噴噴的米飯！", "Rice! Yummy!", "米飯！吃飽飽！", ["pizza", "cake", "cookie", "apple"]],
		["pizza", "Find the pizza!", "找出披薩！", "Pizza! Cheesy yummy!", "披薩！起司好香！", ["cake", "bread", "rice", "egg"]],
		["cake", "Party time! Find the birthday cake!", "派對時間！找生日蛋糕！", "Cake! Happy party!", "蛋糕！祝你開心！", ["cookie", "pizza", "ice-cream", "bread"]],
		["juice", "{name} wants sweet fruit juice!", "{name}想喝甜甜的果汁！", "Juice! Sip sip!", "果汁！吸一口！", ["milk", "water", "cup", "cookie"]],
		["cup", "What do we pour drinks into? Find the cup!", "倒水喝要用什麼？找杯子！", "A cup! Great!", "杯子！拿穩喔！", ["apple", "bread", "ball", "shoes"]],
	]
	for fd in food_direct:
		var wrongs: Array = []
		for w in fd[5]:
			if ITEMS.has(w):
				wrongs.append(w)
		_add_round({
			"id": "food-" + fd[0], "category": "food", "feeling": "hungry" if fd[0] != "water" and fd[0] != "milk" and fd[0] != "juice" else "thirsty",
			"prompt_en": fd[1], "prompt_zh": fd[2], "praise_en": fd[3], "praise_zh": fd[4],
			"correct": [fd[0]], "wrong": wrongs
		})
	_add_round({
		"id": "food-hungry-any", "category": "food", "feeling": "hungry",
		"prompt_en": "{name} is hungry! Give food!", "prompt_zh": "{name}肚子餓了！給食物吃！",
		"praise_en": "Yum yum! {name} loves that!", "praise_zh": "啊嗚！{name}最愛吃了！",
		"correct": ["banana", "apple", "carrot", "cookie"], "wrong": ["ball", "bed", "soap", "shoes"]
	})
	_add_round({
		"id": "food-thirsty-any", "category": "food", "feeling": "thirsty",
		"prompt_en": "{name} is thirsty! Give a drink!", "prompt_zh": "{name}口渴了！給飲料喝！",
		"praise_en": "Sip sip! So good!", "praise_zh": "咕嚕咕嚕！好好喝！",
		"correct": ["milk", "water", "juice"], "wrong": ["cookie", "ball", "bed", "hat"]
	})
	_add_round({
		"id": "food-adv-red-crunchy", "category": "food", "feeling": "hungry", "min_level": 3,
		"prompt_en": "A shiny red crunchy fruit for {name}!", "prompt_zh": "紅通通又脆脆的水果是什麼？",
		"praise_en": "Apple! Crunch crunch!", "praise_zh": "蘋果！咔嚓咔嚓！",
		"correct": ["apple"], "wrong": ["banana", "grape", "milk", "bread"]
	})

	# ==================== 2. FEELINGS ====================
	_add_round({
		"id": "feel-sad-hug", "category": "feelings", "feeling": "sad",
		"prompt_en": "{name} is sad. Give a big hug!", "prompt_zh": "{name}很難過，給一個大抱抱！",
		"praise_en": "Aww, big hug! {name} feels better!", "praise_zh": "溫暖抱抱！{name}開心多了！",
		"correct": ["hug"], "wrong": ["apple", "ball", "soap", "shoes"]
	})
	_add_round({
		"id": "feel-sleepy-bed", "category": "feelings", "feeling": "sleepy",
		"prompt_en": "{name} is sleepy. Time for bed!", "prompt_zh": "{name}好睏喔，該上床睡覺了！",
		"praise_en": "Night night, {name}!", "praise_zh": "晚安好夢，{name}！",
		"correct": ["bed"], "wrong": ["banana", "ball", "cookie", "sun"]
	})
	_add_round({
		"id": "feel-happy-play", "category": "feelings", "feeling": "happy",
		"prompt_en": "{name} is happy! Let's play!", "prompt_zh": "{name}好開心！一起玩玩具吧！",
		"praise_en": "Yay! {name} loves to play!", "praise_zh": "耶！{name}最喜歡玩了！",
		"correct": ["ball", "toy"], "wrong": ["bed", "soap", "brush", "clock"]
	})
	_add_round({
		"id": "feel-angry-hug", "category": "feelings", "feeling": "angry",
		"prompt_en": "{name} is angry. Give a hug to calm down!", "prompt_zh": "{name}生氣了，給抱抱安撫一下！",
		"praise_en": "Hug helps! Feeling calmer!", "praise_zh": "抱抱真有用！不生氣了！",
		"correct": ["hug"], "wrong": ["soap", "car", "tv", "shoes"]
	})
	_add_round({
		"id": "feel-scared-hug", "category": "feelings", "feeling": "scared",
		"prompt_en": "{name} is scared. Give a comforting hug!", "prompt_zh": "{name}好害怕，快給安全抱抱！",
		"praise_en": "Safe hug! Brave buddy!", "praise_zh": "安全抱抱！不怕不怕！",
		"correct": ["hug"], "wrong": ["ball", "cookie", "slide", "phone"]
	})
	_add_round({
		"id": "feel-love-flower", "category": "feelings", "feeling": "love",
		"prompt_en": "{name} loves you! Give a pretty flower!", "prompt_zh": "{name}好愛你！送一朵漂亮的花！",
		"praise_en": "A sweet flower! So much love!", "praise_zh": "香香的花朵！滿滿的愛！",
		"correct": ["flower"], "wrong": ["soap", "shoes", "truck", "lamp"]
	})
	var feel_quizzes := [
		["feel-q-happy", "happy", "{name} is smiling! How does {name} feel?", "{name}笑咪咪的！{name}感覺怎麼樣？", "Yes! Happy!", "答對了！是開心！", "feel-happy", ["feel-sad", "feel-sleepy", "feel-angry"]],
		["feel-q-sad", "sad", "{name} dropped the ice cream! How does {name} feel?", "{name}冰淇淋掉地上了！感覺怎麼樣？", "Yes! Sad. Let's hug!", "難過！我們抱抱！", "feel-sad", ["feel-happy", "feel-sleepy", "feel-hungry"]],
		["feel-q-hungry", "hungry", "{name}'s tummy is rumbling! How does {name} feel?", "{name}肚子咕嚕叫！感覺怎麼樣？", "Yes! Hungry!", "答對了！是餓了！", "feel-hungry", ["feel-sleepy", "feel-thirsty", "feel-sad"]],
		["feel-q-thirsty", "thirsty", "{name} ran fast and wants water! How does {name} feel?", "{name}跑了好久想喝水！感覺怎麼樣？", "Yes! Thirsty!", "答對了！是渴了！", "feel-thirsty", ["feel-hungry", "feel-sleepy", "feel-angry"]],
		["feel-q-sleepy", "sleepy", "Yawn! {name}'s eyes are closing! How does {name} feel?", "哈欠！{name}眼皮要閉起來了！感覺怎麼樣？", "Yes! Sleepy!", "答對了！是睏了！", "feel-sleepy", ["feel-happy", "feel-thirsty", "feel-surprised"]],
		["feel-q-angry", "angry", "{name} is grumpy! How does {name} feel?", "{name}氣呼呼的！感覺怎麼樣？", "Yes! Angry! Deep breath!", "生氣！深呼吸一下！", "feel-angry", ["feel-happy", "feel-sleepy", "feel-love"]],
		["feel-q-scared", "scared", "Boom! Loud thunder! How does {name} feel?", "轟隆！外面打雷了！{name}感覺怎麼樣？", "Yes! Scared! It's okay!", "害怕！不怕不怕！", "feel-scared", ["feel-happy", "feel-hungry", "feel-sleepy"]],
		["feel-q-surprised", "surprised", "Whoa! A surprise gift! How does {name} feel?", "哇！打開驚喜禮物盒！感覺怎麼樣？", "Yes! Surprised!", "答對了！好驚訝！", "feel-surprised", ["feel-sleepy", "feel-sad", "feel-angry"]],
		["feel-q-love", "love", "{name} gets a sweet cuddle! How does {name} feel?", "{name}得到大抱抱！感覺怎麼樣？", "Yes! Full of love!", "滿滿的愛心！好溫暖！", "feel-love", ["feel-angry", "feel-scared", "feel-sleepy"]],
	]
	for fq in feel_quizzes:
		_add_round({
			"id": fq[0], "category": "feelings", "feeling": fq[1],
			"prompt_en": fq[2], "prompt_zh": fq[3], "praise_en": fq[4], "praise_zh": fq[5],
			"correct": [fq[6]], "wrong": fq[7]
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
		_add_round({
			"id": "col-find-" + cd[0], "category": "colors",
			"prompt_en": "Find the color %s!" % cd[1], "prompt_zh": "找出%s！" % cd[2],
			"praise_en": "Yes! %s!" % cd[1], "praise_zh": "對了！是%s！" % cd[2],
			"correct": [cd[0]], "wrong": wrongs.slice(0, 4)
		})
		_add_round({
			"id": "col-riddle-" + cd[0], "category": "colors", "min_level": 2 if i >= 6 else 1,
			"prompt_en": cd[3], "prompt_zh": cd[4],
			"praise_en": "%s! Great eyes!" % cd[1], "praise_zh": "答對了！是%s！" % cd[2],
			"correct": [cd[0]], "wrong": wrongs.slice(0, 4)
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
		_add_round({
			"id": "num-find-%d" % n, "category": "numbers", "min_level": 1 if n <= 10 else 2,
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
		_add_round({
			"id": "math-count-%d" % cnt, "category": "numbers", "min_level": 2 if cnt > 8 else 1,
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
		_add_round({
			"id": "math-add-%d-%d" % [a, b], "category": "numbers", "min_level": 2 if ans > 6 else 1,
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
		_add_round({
			"id": "math-sub-%d-%d" % [tot, tk], "category": "numbers", "min_level": 2,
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
		_add_round({
			"id": "math-clock-%d" % hr, "category": "numbers", "min_level": 2,
			"prompt_en": "Look at the clock! What o'clock is it?", "prompt_zh": "看時鐘！現在是幾點鐘？",
			"praise_en": "It is %d o'clock!" % hr, "praise_zh": "現在是 %d 點鐘！" % hr,
			"correct": ["num-%d" % hr], "wrong": wrongs,
			"visual": {"type": "clock", "hour": hr}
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
		_add_round({
			"id": "ani-find-" + ar[0], "category": "animals",
			"prompt_en": "Find the %s!" % it["en"], "prompt_zh": "找出%s！" % it["zh"],
			"praise_en": ar[3], "praise_zh": ar[4],
			"correct": [ar[0]], "wrong": wrongs.slice(0, 4)
		})
		_add_round({
			"id": "ani-riddle-" + ar[0], "category": "animals",
			"prompt_en": ar[1], "prompt_zh": ar[2],
			"praise_en": ar[3], "praise_zh": ar[4],
			"correct": [ar[0]], "wrong": wrongs.slice(0, 4)
		})

	# ==================== 6. SHAPES & PATTERNS ====================
	var shape_defs := [
		["shape-circle", "Circle", "圓形", "Round like a wheel and a ball!", "圓滾滾像輪子和球！", "ball"],
		["shape-square", "Square", "正方形", "Four equal sides like a gift box!", "四條一樣長的邊像禮物盒！", "gift"],
		["shape-triangle", "Triangle", "三角形", "Three corners like a pizza slice!", "三個尖尖的角像披薩！", "pizza"],
		["shape-rectangle", "Rectangle", "長方形", "Long like a door or book!", "長長方方像門和書本！", "door"],
		["shape-star", "Star", "星形", "Twinkle shape in the night sky!", "夜空亮晶晶的形狀！", "star"],
		["shape-heart", "Heart", "愛心", "The sweet shape of love!", "代表愛心的形狀！", "flower"],
		["shape-oval", "Oval", "橢圓形", "Shaped like a breakfast egg!", "像雞蛋一樣的形狀！", "egg"],
		["shape-diamond", "Diamond", "菱形", "Four points like a flying kite!", "像風箏一樣的形狀！", ""],
	]
	var all_shape_ids := ["shape-circle", "shape-square", "shape-triangle", "shape-rectangle", "shape-star", "shape-heart", "shape-oval", "shape-diamond"]
	for sd in shape_defs:
		var wrongs: Array = []
		for sid in all_shape_ids:
			if sid != sd[0]:
				wrongs.append(sid)
		wrongs.shuffle()
		_add_round({
			"id": "shp-find-" + sd[0], "category": "shapes",
			"prompt_en": "Find the %s!" % sd[1], "prompt_zh": "找出%s！" % sd[2],
			"praise_en": "%s! Great shape!" % sd[1], "praise_zh": "對了！這是%s！" % sd[2],
			"correct": [sd[0]], "wrong": wrongs.slice(0, 4)
		})
		var r_dict := {
			"id": "shp-riddle-" + sd[0], "category": "shapes",
			"prompt_en": sd[3] + " Find the %s!" % sd[1], "prompt_zh": sd[4] + " 找出%s！" % sd[2],
			"praise_en": "Yes! %s!" % sd[1], "praise_zh": "答對了！是%s！" % sd[2],
			"correct": [sd[0]], "wrong": wrongs.slice(0, 4)
		}
		if sd[5] != "":
			r_dict["visual"] = {"type": "picture", "item_id": sd[5]}
		_add_round(r_dict)

	var patterns := [
		[["apple", "banana", "apple", "banana"], "apple", ["banana", "cookie", "car"]],
		[["sun", "moon", "sun", "moon"], "sun", ["moon", "star", "cloud"]],
		[["car", "bus", "car", "bus"], "car", ["bus", "bike", "plane"]],
		[["shape-circle", "shape-square", "shape-circle", "shape-square"], "shape-circle", ["shape-square", "shape-triangle", "shape-star"]],
		[["color-red", "color-blue", "color-red", "color-blue"], "color-red", ["color-blue", "color-yellow", "color-green"]],
		[["ani-lion", "ani-frog", "ani-lion", "ani-frog"], "ani-lion", ["ani-frog", "ani-duck", "ani-panda"]],
	]
	for i in range(patterns.size()):
		var pt = patterns[i]
		_add_round({
			"id": "pat-%d" % i, "category": "shapes", "min_level": 2 if i >= 3 else 1,
			"prompt_en": "What comes next in the pattern?", "prompt_zh": "看規律！下一個應該是什麼？",
			"praise_en": "You solved the pattern!", "praise_zh": "你找到規律啦！好棒！",
			"correct": [pt[1]], "wrong": pt[2],
			"visual": {"type": "pattern", "seq": pt[0]}
		})

	# ==================== 7. HOME ====================
	var home_items := [
		["chair", "Where do we sit? Find the chair!", "我們坐在哪裡？找椅子！", "Chair! Sit nicely!", "椅子！坐好好！", ["bed", "ball", "door", "tree"]],
		["tv", "Cartoon time! Find the TV!", "看卡通囉！找電視！", "TV! Watch watch!", "電視！看動畫片！", ["book", "window", "ball", "soap"]],
		["door", "Knock knock! Find the door!", "咚咚咚！找出門！", "Door! Open close!", "門！請進！", ["window", "chair", "hat", "moon"]],
		["window", "Look outside! Find the window!", "看看外面！找窗戶！", "Window! Peek-a-boo!", "窗戶！躲貓貓！", ["door", "tv", "bed", "cookie"]],
		["lamp", "It is dark! What gives bright light?", "暗暗的！什麼會發光？", "Lamp! Bright light!", "檯燈！亮晶晶！", ["moon", "bed", "soap", "car"]],
		["phone", "Ring ring! Find the phone!", "叮鈴鈴！找電話！", "Phone! Hello!", "電話！喂，你好！", ["book", "ball", "apple", "door"]],
		["book", "Story time! Find the book!", "說故事時間！找書本！", "Book! Read read!", "書本！講故事！", ["tv", "cookie", "shoes", "car"]],
		["soap", "Wash muddy hands with soap!", "用肥皂把小手洗乾淨！", "Soap! Bubbly clean!", "肥皂！泡泡真乾淨！", ["cookie", "milk", "toy", "moon"]],
		["brush", "Time to brush teeth!", "早上起來要刷牙！找牙刷！", "Toothbrush! Sparkly teeth!", "牙刷！牙齒白白亮亮！", ["banana", "ball", "hat", "bed"]],
		["clock", "Tick tock! What tells the time?", "嘀嗒嘀嗒！什麼看時間？", "The clock! Tick tock!", "時鐘！嘀嗒嘀嗒！", ["lamp", "book", "apple", "hat"]],
		["key", "Unlock the door! Find the key!", "打開門鎖需要什麼？找鑰匙！", "The key! Click open!", "鑰匙！咔嗒開門！", ["cup", "clock", "ball", "milk"]],
		["bag", "Pack your snacks in the bag!", "出門裝零食玩具！找包包！", "A bag! Ready to go!", "包包！裝好出發！", ["bed", "tv", "window", "clock"]],
		["camera", "Say cheese! Snap a picture!", "笑一個！拍照用什麼？", "A camera! Click smile!", "相機！咔嚓真可愛！", ["phone", "lamp", "cup", "key"]],
		["gift", "A pretty box with a ribbon!", "繫著蝴蝶結的驚喜盒子！", "A gift! What a surprise!", "禮物！好驚喜！", ["chair", "soap", "clock", "door"]],
	]
	for hi in home_items:
		_add_round({
			"id": "home-" + hi[0], "category": "home",
			"prompt_en": hi[1], "prompt_zh": hi[2], "praise_en": hi[3], "praise_zh": hi[4],
			"correct": [hi[0]], "wrong": hi[5]
		})

	# ==================== 8. PLAYGROUND & VEHICLES ====================
	var play_items := [
		["carousel", "Spin around! Find the merry-go-round!", "轉呀轉！找旋轉木馬！", "Merry-go-round! Wheee!", "旋轉木馬！轉呀轉！", ["bed", "chair", "soap", "moon"]],
		["slide", "Whoosh down! Find the slide!", "咻一下滑下來！找溜滑梯！", "Slide! So fun!", "溜滑梯！好好玩！", ["chair", "tv", "bed", "brush"]],
		["swing", "Swing high! Find the swing!", "盪高高！找盪鞦韆！", "Swing swing! Higher!", "盪鞦韆！飛高高！", ["door", "milk", "slide", "bone"]],
		["park", "Let's go outside! Find the park!", "去外面跑跑！找公園！", "Park! Play time!", "公園！真好玩！", ["bed", "tv", "chair", "soap"]],
		["tree", "Green and tall! Find the tree!", "高高綠綠的！找大樹！", "Tree! Shady leaves!", "大樹！綠油油！", ["car", "lamp", "cookie", "phone"]],
		["car", "Beep beep! Find the car!", "叭叭！找小汽車！", "Car! Vroom vroom!", "汽車！出發囉！", ["bed", "tree", "milk", "book"]],
		["bus", "A big bus for lots of friends!", "載好多小朋友的車！找巴士！", "Bus! Beep beep!", "巴士！滴滴出發！", ["bike", "rocket", "ship", "apple"]],
		["train", "Choo choo! Runs on tracks!", "嗚嗚咔嚓！找火車！", "Train! Choo choo!", "火車！嗚嗚咔嚓！", ["bike", "ship", "plane", "taxi"]],
		["plane", "Big wings flying in the sky!", "在天空飛的！找飛機！", "Plane! Zoom high!", "飛機！飛得真高！", ["ship", "bus", "bike", "train"]],
		["ship", "Sails across the big blue ocean!", "在大海航行！找大船！", "Ship! Sail away!", "大船！乘風破浪！", ["plane", "car", "truck", "rocket"]],
		["bike", "Two wheels you pedal with your feet!", "用腳踩的兩輪車！找腳踏車！", "Bike! Ring ring!", "腳踏車！叮鈴鈴！", ["bus", "truck", "plane", "train"]],
		["rocket", "3, 2, 1, blast off to space!", "三、二、一！飛向太空的火箭！", "Rocket! Blast off!", "火箭！發射！", ["bus", "car", "ship", "bike"]],
		["truck", "Big strong vehicle carrying boxes!", "載大箱子的大力士！找卡車！", "Truck! Vroom vroom!", "卡車！好有力氣！", ["bike", "plane", "ship", "taxi"]],
		["helicopter", "Spinning blades on top!", "頭頂有螺旋槳！找直升機！", "Helicopter! Whir whir!", "直升機！嗡嗡飛！", ["train", "truck", "ship", "car"]],
		["taxi", "Bright yellow city car!", "黃色計程車在哪裡？", "Taxi! Hop in!", "計程車！上車吧！", ["ship", "train", "bike", "rocket"]],
	]
	for pi in play_items:
		_add_round({
			"id": "play-" + pi[0], "category": "playground",
			"prompt_en": pi[1], "prompt_zh": pi[2], "praise_en": pi[3], "praise_zh": pi[4],
			"correct": [pi[0]], "wrong": pi[5]
		})

	# ==================== 9. CLOTHES ====================
	var cloth_items := [
		["hat", "Put a hat on your head!", "戴在頭上的！找帽子！", "Hat! Looking cool!", "帽子！真帥氣！", ["boots", "shorts", "socks", "pants"]],
		["shoes", "Put on shoes to go outside!", "出門穿在腳上的！找鞋子！", "Shoes on! Let's go!", "鞋子！準備出門！", ["bed", "hat", "soap", "gloves"]],
		["dress", "Spin and twirl in a pretty dress!", "漂亮的裙子在哪裡？", "Dress! Pretty twirl!", "裙子！轉圈真漂亮！", ["boots", "gloves", "cap", "pants"]],
		["shirt", "Put on your shirt!", "穿在身上的上衣在哪裡？", "Shirt! Dressed and ready!", "上衣！穿好囉！", ["shoes", "socks", "hat", "glasses"]],
		["pants", "Long comfy pants for both legs!", "穿在腿上的褲子在哪裡？", "Pants! Pull them on!", "褲子！穿好啦！", ["hat", "shirt", "glasses", "gloves"]],
		["coat", "Brr! It is cold. Put on a jacket!", "好冷喔！穿上暖暖的外套！", "Jacket on! Cozy!", "外套！暖呼呼！", ["shorts", "glasses", "socks", "cap"]],
		["socks", "Soft warm socks before shoes!", "穿鞋前先穿在腳上！找襪子！", "Socks! Cozy toes!", "襪子！腳丫暖暖的！", ["gloves", "hat", "glasses", "coat"]],
		["gloves", "Keep ten fingers warm in snow!", "天冷戴在手上保暖！找手套！", "Gloves! Warm hands!", "手套！小手暖呼呼！", ["socks", "shorts", "boots", "dress"]],
		["scarf", "Wrap around your neck when chilly!", "圍在脖子上的！找圍巾！", "Scarf! Cozy neck!", "圍巾！脖子暖暖的！", ["shoes", "cap", "shorts", "glasses"]],
		["shorts", "Summer is hot! Wear cool shorts!", "夏天穿什麼最涼快？找短褲！", "Shorts! Cool summer!", "短褲！好涼快！", ["coat", "scarf", "gloves", "boots"]],
		["cap", "Block the bright sun on your head!", "大太陽遮陽戴什麼？找鴨舌帽！", "Cap! Cool shade!", "鴨舌帽！不怕曬！", ["socks", "shoes", "pants", "scarf"]],
		["boots", "Splash in puddles with dry feet!", "下雨踩水坑穿什麼？找靴子！", "Boots! Splash splash!", "靴子！不怕濕！", ["gloves", "hat", "shirt", "scarf"]],
		["glasses", "Rest on your nose to see clearly!", "戴在眼睛上看清楚！找眼鏡！", "Glasses! So clear!", "眼鏡！看得好清楚！", ["hat", "shoes", "socks", "pants"]],
	]
	for ci in cloth_items:
		_add_round({
			"id": "cloth-" + ci[0], "category": "clothes",
			"prompt_en": ci[1], "prompt_zh": ci[2], "praise_en": ci[3], "praise_zh": ci[4],
			"correct": [ci[0]], "wrong": ci[5]
		})

	# ==================== 10. ANIMAL TREATS (ALL 7 BUDDIES!) ====================
	var treats := [
		["bunny", "carrot", "Bunny loves carrot! Find carrot!", "小兔最愛吃紅蘿蔔！找紅蘿蔔！", "Carrot for Bunny! Hop hop!", "給小兔吃紅蘿蔔！蹦蹦跳！", ["bone", "fish", "shoes", "clock"]],
		["bunny", "strawberry", "Bunny wants a sweet red berry!", "小兔想吃甜甜的小草莓！", "Sweet strawberry for Bunny!", "給小兔吃草莓！好甜！", ["bone", "soap", "boots", "tv"]],
		["cat", "fish", "Meow! Cat likes fish. Give fish!", "喵嗚！小貓最愛吃魚！給魚！", "Fish for Cat! Meow!", "給小貓吃魚！喵嗚！", ["bone", "ball", "cookie", "hat"]],
		["cat", "milk", "Meow! Cat wants yummy milk!", "喵嗚！小貓想喝白白的牛奶！", "Purr purr! Milk for Cat!", "呼嚕呼嚕！小貓愛喝牛奶！", ["bone", "carrot", "shoes", "bike"]],
		["dog", "bone", "Woof! Dog likes a bone. Give bone!", "汪汪！小狗喜歡骨頭！給骨頭！", "Bone for Dog! Woof!", "給小狗骨頭！汪汪！", ["fish", "hat", "soap", "apple"]],
		["dog", "ball", "Woof! Throw the ball for Dog!", "汪汪！扔個球讓小狗去撿！", "Good catch, Dog!", "接得好，小狗！", ["lamp", "book", "egg", "scarf"]],
		["dino", "water", "Axolotl loves to splash! Give water!", "六角恐龍最愛玩水！給清水！", "Splash splash! Happy Axolotl!", "嘩啦嘩啦！六角恐龍好開心！", ["boots", "coat", "bread", "tv"]],
		["dino", "ball", "Axolotl wants to play! Find the ball!", "六角恐龍想玩球！找球！", "Yay! Splashy fun!", "耶！玩球好開心！", ["bed", "soap", "moon", "chair"]],
		["shark", "fish", "Baby Shark is hungry! Find fish!", "小鯊魚餓了！找出大海裡的魚！", "Fish! Chomp chomp!", "魚！啊嗚啊嗚！", ["bone", "cookie", "hat", "chair"]],
		["shark", "water", "Baby Shark loves water! Find water!", "小鯊魚最愛大海的水！找水！", "Splash! Doo doo doo!", "噗通！嘟嘟嘟！", ["milk", "bed", "shoes", "tv"]],
		["bear", "cake", "Bear's party! Bring a sweet cake!", "小熊開派對啦！找生日蛋糕！", "Roar! Bear loves cake!", "吼！小熊最愛吃蛋糕！", ["brush", "soap", "key", "shoes"]],
		["bear", "bed", "Bear is sleepy! Time for bed!", "小熊想睡覺了！找床！", "Night night, Bear!", "晚安，小熊！", ["car", "slide", "ball", "tv"]],
		["pig", "apple", "Oink! Pig wants a crunchy apple!", "哼哼！小豬想吃脆脆的蘋果！", "Oink oink! Yummy apple!", "哼哼！蘋果好好吃！", ["soap", "shoes", "clock", "key"]],
		["pig", "ball", "Oink! Pig wants to play ball!", "哼哼！小豬想一起玩球！", "Bounce bounce! Happy Pig!", "跳呀跳！小豬好開心！", ["bed", "brush", "lamp", "door"]],
	]
	for tr in treats:
		_add_round({
			"id": "treat-%s-%s" % [tr[0], tr[1]], "category": "treats", "animals": [tr[0]],
			"feeling": "hungry" if tr[1] in ["carrot", "strawberry", "fish", "bone", "cake", "apple"] else "happy",
			"prompt_en": tr[2], "prompt_zh": tr[3], "praise_en": tr[4], "praise_zh": tr[5],
			"correct": [tr[1]], "wrong": tr[6]
		})

	# ==================== 11. BODY, WEATHER & HELPERS (WORLD) ====================
	var world_rounds := [
		["body-eye", "What do we use to SEE books and colors?", "我們用哪裡看顏色和繪本？", "Our eyes! Blink blink!", "眼睛！眨眨眼！", ["body-ear", "body-nose", "body-hand", "body-foot"]],
		["body-ear", "What do we use to HEAR music?", "我們用哪裡聽音樂和聲音？", "Our ears! Good listening!", "耳朵！聽得好清楚！", ["body-eye", "body-mouth", "body-foot", "body-nose"]],
		["body-nose", "What do we use to SMELL flowers?", "我們用哪裡聞香香的花？", "Our nose! Sniff sniff!", "鼻子！聞一聞！", ["body-eye", "body-ear", "body-hand", "body-foot"]],
		["body-mouth", "What do we use to EAT and SING?", "我們用哪裡吃飯和唱歌？", "Our mouth! La-la-la!", "嘴巴！吃飯唱歌都靠它！", ["body-ear", "body-nose", "body-foot", "body-eye"]],
		["body-hand", "What do we use to CLAP and WAVE?", "我們用哪裡拍拍手和揮手？", "Our hands! Clap clap!", "小手！拍拍手！", ["body-foot", "body-eye", "body-ear", "body-nose"]],
		["body-foot", "What goes inside socks and shoes?", "穿在襪子和鞋子裡走路的是？", "Our feet! Stomp stomp!", "小腳！走呀走！", ["body-hand", "body-mouth", "body-eye", "body-ear"]],
		["rainbow", "Colorful arch in the sky after rain!", "下完雨天空出現七彩拱橋是？", "A rainbow! So pretty!", "彩虹！好漂亮！", ["rain", "snow", "wind", "moon"]],
		["rain", "Water drops falling from clouds!", "雲朵掉下小水滴是什麼天氣？", "Rain! Grab an umbrella!", "下雨！記得帶雨傘！", ["sun", "rainbow", "snow", "star"]],
		["snow", "Cold white flakes falling in winter!", "冬天飄下冰冰白白一片片的是？", "Snow! Build a snowman!", "下雪！堆雪人囉！", ["sun", "rainbow", "rain", "flower"]],
		["sun", "Good morning! What shines in the day sky?", "早安！白天天空亮晶晶的是？", "The sun! Hello day!", "大太陽！早安！", ["moon", "rain", "snow", "bed"]],
		["moon", "Good night! What glows in the night sky?", "晚安！晚上天空彎彎亮亮的是？", "The moon! Sweet dreams!", "月亮！晚安好夢！", ["sun", "rainbow", "flower", "ball"]],
		["help-doctor", "Who helps you when you feel sick?", "生病不舒服時誰會幫我們看病？", "A doctor! Thank you!", "醫生！謝謝醫生！", ["help-chef", "help-firefighter", "help-astronaut", "help-teacher"]],
		["help-firefighter", "Who drives a red truck to put out fires?", "誰開消防車勇敢滅火？", "A firefighter! So brave!", "消防員！好勇敢！", ["help-doctor", "help-chef", "help-teacher", "help-astronaut"]],
		["help-chef", "Who cooks yummy food in a tall white hat?", "誰戴白帽子煮香噴噴料理？", "A chef! Delicious!", "廚師！煮得真好吃！", ["help-police", "help-doctor", "help-firefighter", "help-astronaut"]],
		["help-astronaut", "Who rides a rocket to space?", "誰坐火箭飛上太空？", "An astronaut! Blast off!", "太空人！飛向宇宙！", ["help-chef", "help-doctor", "help-teacher", "help-police"]],
	]
	for wr in world_rounds:
		_add_round({
			"id": "world-" + wr[0], "category": "world",
			"prompt_en": wr[1], "prompt_zh": wr[2], "praise_en": wr[3], "praise_zh": wr[4],
			"correct": [wr[0]], "wrong": wr[5]
		})

	# ==================== 12. LOGIC ====================
	var logic_rounds := [
		["logic-odd-fruit", "Which one is NOT a fruit?", "哪一個不是水果？", "Car is not a fruit!", "汽車不是水果！", "car", ["apple", "banana", "strawberry", "grape"], ""],
		["logic-odd-wear", "Which one can you NOT wear?", "哪一個不能穿在身上？", "Pizza is for eating!", "披薩是用來吃的！", "pizza", ["shirt", "dress", "hat", "shoes"], ""],
		["logic-odd-eat", "Which one should you NOT eat?", "哪一個不能吃？", "Silly! Don't eat shoes!", "哈哈！鞋子不能吃！", "shoes", ["apple", "cookie", "bread", "rice"], ""],
		["logic-fly", "Which one flies high in the sky?", "哪一個會在天上飛？", "Plane flies in the sky!", "飛機在天上飛！", "plane", ["bus", "car", "ship", "bike"], ""],
		["logic-ocean", "Which one sails on the ocean?", "哪一個在海面上航行？", "Ship floats on the ocean!", "大船在海面上航行！", "ship", ["train", "truck", "bike", "taxi"], ""],
		["logic-rain-pair", "What goes with RAIN?", "下雨天最適合配什麼？", "Rain and umbrella!", "下雨配雨傘！", "umbrella", ["ice-cream", "shorts", "bed", "tv"], "rain"],
		["logic-tooth-pair", "What goes with a TOOTH?", "牙齒要配什麼來刷乾淨？", "Tooth and toothbrush!", "牙齒配牙刷！", "brush", ["key", "ball", "hat", "car"], "body-tooth"],
		["logic-door-pair", "What unlocks a locked DOOR?", "鎖上的門要用什麼打開？", "Door and key!", "門配鑰匙！", "key", ["soap", "apple", "ball", "hat"], "door"],
		["logic-opp-day", "The opposite of DAY is NIGHT! Find it!", "白天的相反是晚上！找出代表晚上的！", "Moon for night!", "晚上有月亮！", "moon", ["sun", "flower", "ball", "bike"], "sun"],
		["logic-opp-hot", "The sun is HOT. Which treat is COLD?", "太陽熱呼呼，哪一樣冰冰涼涼？", "Ice cream is cold!", "冰淇淋冰冰涼涼！", "ice-cream", ["sun", "coat", "scarf", "gloves"], "sun"],
		["logic-slow", "A horse runs FAST. Which animal walks SLOW?", "馬跑得好快，哪隻動物走得慢慢的？", "Turtle walks slow!", "烏龜走得慢慢的！", "ani-turtle", ["ani-horse", "ani-lion", "ani-fox", "ani-monkey"], "ani-horse"],
		["logic-giant", "A bee is TINY. Which animal is GIANT?", "蜜蜂小小隻，哪隻動物超級大？", "Elephant is giant!", "大象超級大！", "ani-elephant", ["ani-bee", "ani-frog", "ani-butterfly", "ani-duck"], "ani-bee"],
	]
	for lr in logic_rounds:
		var d := {
			"id": lr[0], "category": "logic",
			"prompt_en": lr[1], "prompt_zh": lr[2], "praise_en": lr[3], "praise_zh": lr[4],
			"correct": [lr[5]], "wrong": lr[6]
		}
		if lr[7] != "":
			d["visual"] = {"type": "picture", "item_id": lr[7]}
		_add_round(d)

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
		_add_round({
			"id": "abc-start-" + pd[0], "category": "phonics",
			"prompt_en": "%s starts with which letter?" % pd[2],
			"prompt_zh": "%s（%s）的第一個英文字母是什麼？" % [pd[2], pd[3]],
			"praise_en": "%s is for %s!" % [pd[0], pd[2]],
			"praise_zh": "對了！%s 代表 %s！" % [pd[0], pd[2]],
			"correct": ["ltr-u-" + pd[0]], "wrong": u_wrongs,
			"visual": {"type": "picture", "item_id": pd[4]}
		})
		_add_round({
			"id": "abc-case-" + pd[0], "category": "phonics", "min_level": 2,
			"prompt_en": "Match big %s to little %s!" % [pd[0], pd[1]],
			"prompt_zh": "幫大寫 %s 找到小寫好朋友！" % pd[0],
			"praise_en": "Big %s and little %s!" % [pd[0], pd[1]],
			"praise_zh": "配對成功！%s 和 %s！" % [pd[0], pd[1]],
			"correct": ["ltr-l-" + pd[1]], "wrong": l_wrongs,
			"visual": {"type": "big-letter", "text": pd[0]}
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
		_add_round({
			"id": "read-" + wd[0].to_lower(), "category": "words", "min_level": 2 if wd[0].length() >= 4 else 1,
			"prompt_en": "Read the word! Tap %s!" % wd[0],
			"prompt_zh": "認一認英文單字：找出「%s」（%s）！" % [wd[0], wd[1]],
			"praise_en": "Yes! %s!" % wd[0], "praise_zh": "讀對啦！就是 %s！" % wd[0],
			"correct": ["word-" + wd[0].to_lower()], "wrong": wrongs,
			"visual": {"type": "picture", "item_id": wd[2]}
		})

func get_rounds_for(category_id: String, animal_id: String, level: int) -> Array:
	var pool: Array = []
	for r in ROUNDS:
		if int(r.get("min_level", 1)) > level:
			continue
		if r.has("animals") and not (animal_id in r["animals"]):
			continue
		if category_id != "all" and r.get("category", "") != category_id:
			continue
		pool.append(r)
	# Fallback if a specific buddy has few rounds in treats or level 1
	if pool.is_empty():
		for r in ROUNDS:
			if category_id == "all" or r.get("category", "") == category_id:
				pool.append(r)
	if pool.is_empty():
		pool = ROUNDS.duplicate()
	return pool
