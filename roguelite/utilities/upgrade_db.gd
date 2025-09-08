extends Node


const ICON_PATH = "res://assets/Upgrades/"
const UPGRADES = {
	"sword": {
		"icon": ICON_PATH + "sword.png",
		"name": "Sword",
		"details": "A sword is thrown at a random enemy",
		"level": "Level: 1",
		"prerequisite": [],
		"type": "weapon"
	},
	"swordAmount": {
		"icon": ICON_PATH + "sword.png",
		"name": "Sword",
		"details": "An addition Ice Spear is thorwn",
		"level": "Level: 2",
		"prerequisite": ["sword"],
		"type": "weapon"
	},
	"food": {
		"icon": ICON_PATH + "food.png",
		"name": "Food",
		"details": "Heals you for 20 health",
		"level": "N/A",
		"prerequisite": [],
		"type": "item"
	}
}
