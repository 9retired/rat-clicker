extends Node

var clicks : int = 0

var money : int = 0
var money_per_click : int = 5



func increment_clicks():
	clicks += 1
	
	money += money_per_click
