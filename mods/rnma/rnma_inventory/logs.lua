rnma_inventory.register_page({
    title = "Welcome",
    text = [[Welcome to the game! 
    In this game your goal is to rescue animals and defeat enemies.]]
})

rnma_inventory.register_page({
    id = "animals",
    title = "Animals",
    category = "Animals",
    image = "rnma_help_animals.png",
    scroll_height = 9,
    text = [[
There are many animals in the game. 
You can rescue them by right clicking. 
Rescuing animals awards points based on how difficult they are to rescue. 
Some animals will protect you, others will let you ride them. If they die protecting you it will decrease your score. (TBA)
Killing animals takes away lots of points.
]]
})

rnma_inventory.register_page({
    title = "Animal Types",
    category = "Animals",
    scroll_height = 12,
    content =
        "hypertext[0,0;8.7,12;ht_animals;<global color=#d96b14 size=16>"..
      --  "<b>Farm Animals</b>\n" ..
       -- "<item name=rnma_entities:chicken><item name=rnma_entities:pig><item name=rnma_entities:sheep><item name=rnma_entities:cow>" ..
        "\n<b>Rideable</b>\n<item name=rnma_entities:horse>" ..
       -- "<item name=rnma_entities:pig><item name=rnma_entities:sheep><item name=rnma_entities:cow>" ..
        "\n<b>Produces Things</b>\n" ..
        "<item name=rnma_entities:chicken><item name=rnma_entities:cat><item name=rnma_entities:mooshroom>" ..
        "\n<b>Protects You</b>\n" ..
        "<item name=rnma_entities:coyote><item name=rnma_entities:dog><item name=rnma_entities:polarbear>]"
})

rnma_inventory.register_page({
    title = "Food",
--    category = "Items",
    scroll_height = 8,
    content =
        "hypertext[0,0;8.7,8;ht_food;<global color=#d96b14 size=16><b>Food</b>\n" ..
        "You can get food from crops and the fridge at base.\n" ..
        "Enemies sometimes drop food.\n\n" ..
        "If you're really desperate you can eat meat, this will remove some score.\n(TBA)]"
})

rnma_inventory.register_page({
    title = "Weapons",
--    category = "Items",
    scroll_height = 9,
    content =
        "hypertext[0,0;8.7,9;ht_weapons;<global color=#d96b14 size=16><b>Weapons</b>\n" ..
        "You will most likely need weapons to fight enemies.\n" ..
        "You can buy weapons with coins from the Weapon Shop NPC. <item name=rnma_npcs:npc_weapon>\n" ..
        "<item name=rnma_npcs:coin>You can get coins from killing enemies.\n" ..
        "You can also find some weapons in the map.]"
        --"<item name=rnma_entities:chicken><item name=rnma_entities:pig><item name=rnma_entities:sheep><item name=rnma_entities:cow>]"
})
