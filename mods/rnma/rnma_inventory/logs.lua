rnma_inventory.register_page({
    id = "animals",
    title = "Animals",
    text = [[
There are many animals in the game. 
You can rescue them by right clicking. 
Rescuing animals awards points based on how difficult they are to rescue. 
Killing animals takes away points.
]],
    image = "jui_close.png"
})


rnma_inventory.register_page({
    title = "Animals",
    scroll_height = 9,
    content =
        "image[0,0;4,4;cow.png]" ..
        "label[4.5,0;Cow]" ..

        "image[0,6;4,4;pig.png]" ..
        "label[4.5,6;Pig]" ..

        "image[0,12;4,4;chicken.png]" ..
        "label[4.5,12;Chicken]"
})

