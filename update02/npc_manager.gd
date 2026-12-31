extends Node
const FIRST = ["Ahmet","Ayşe","Mehmet","Fatma","Can","Zeynep","Ali","Elif","Burak","Selin","Emre","Derya","Kerem","Gül","Onur","Ece","Hakan","Nermin","Tolga","Ceren","Yusuf","Melis","Serkan","Aslı","Deniz","Hatice","Barış","Sevgi","Kaan","Pınar"]
const LAST = ["Yıldız","Kaya","Demir","Şahin","Çelik","Aydın","Öztürk","Arslan","Doğan","Kılıç","Aslan","Çetin","Kara","Koç","Kurt","Özkan","Şimşek","Polat","Korkmaz","Erdoğan"]
const JOBS = ["Öğrenci","Memur","Emekli","Bakkal","Garson","Şoför","Polis","Güvenlik"]
var npcs := {}  # id -> veri (ilişki ve hafıza burada)

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 34
	for i in 60:
		var job: String = JOBS[i % JOBS.size()]
		var age := rng.randi_range(25, 55)
		if job == "Öğrenci": age = rng.randi_range(18, 24)
		if job == "Emekli": age = rng.randi_range(62, 80)
		npcs["n%d" % i] = {
			"name": FIRST[i % 30] + " " + LAST[(i * 7) % 20], "job": job, "age": age,
			"shirt": Color.from_hsv(rng.randf(), 0.6, 0.8).to_html(),
			"pants": Color.from_hsv(rng.randf(), 0.4, 0.4).to_html(),
			"height": rng.randf_range(0.9, 1.1),
			"home": [rng.randf_range(-35, 35), rng.randf_range(6, 12)],
			"work": [rng.randf_range(-35, 35), rng.randf_range(-12, -6)],
			"rel": 0, "talks": 0}
	_special("n0", "Hasan Amca", "Bakkal", 68, -8)
	_special("n1", "Elif Aksoy", "Garson", 24, 4)
	_special("n2", "Murat Usta", "Şoför", 45, 16)

# Görev karakterleri bulunabilsin diye yerinde durur.
func _special(id: String, n: String, job: String, age: int, x: float) -> void:
	npcs[id].merge({"name": n, "job": job, "age": age, "home": [x, -5.0], "work": [x, -5.0]}, true)

func talk(id: String) -> String:
	var d: Dictionary = npcs[id]
	d.talks += 1
	if d.talks == 1:
		return "Merhaba, ben %s. %d yaşındayım, işim: %s." % [d.name, d.age, d.job]
	if d.rel >= 10:
		return "Seni görmek güzel Emir!"
	return "Yine karşılaştık. Kolay gelsin."
