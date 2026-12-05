extends Node

# In order to live, the plant will require each of these variables to be specific to the variables set here

var requirements_dict = { 
	1: {"times_waterered_per_day": 3, # how many times during a day plant needs to be watered
		"actual_hint_dialogue": "to quench thirst, remember that the third time is the charm",
		"villager_with_the_item": "",
		"panic_affect_percent": 5.0},
		
	2: {"necessary_resource_for_plant": "Magic Compost", # a specific item that needs to be added to the plant at some point during growth
		"actual_hint_dialogue": "don't be embarrassed to soil the soil",
		"villager_with_the_item": "",
		"panic_affect_percent": 2.5},
		
	3: {"carnivorous_feeding": "Cider", # a specific item that needs to be added to the plant at some point during growth
		"actual_hint_dialogue": "a peculiar plant isn't picky about its drink at supper",
		"villager_with_the_item": "",
		"panic_affect_percent": 2.5},
		
	4: {"carnivorous_feeding": "Cider", # a specific item that needs to be added to the plant at some point during growth
		"actual_hint_dialogue": "it would be wise to take advantage of the luck that a relic brings to your plant",
		"villager_with_the_item": "",
		"panic_affect_percent": 2.5},
}

# At some point it will grow a carnivorous plant head, and you will have to get it teeth from some grandma.
# After you get the teeth you have to get some specific food for it every few days, always something different.
# Get a grow lamp for every 5th night
# Go to the blacksmith and forge together a bell and a taco, then trade it to a cow for fertilizer
# At some point it will get small parasites and you'll have to get a monkey to pick them all out.
# A thorny plant will start growing over it, and you'll have to get gloves and shears to get rid of it.
# Have to put up a tent during a storm.
# Have to pet the plan when it is down.
# You would have to get the mole trousers so it stops digging under your plant.
