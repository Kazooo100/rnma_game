function rescue_rightclick(self, player,)

local player_name = clicker:get_player_name() 		-- make sure tamed horse is being clicked by owner only 					
local inv = clicker:get_inventory() 			
local tool = clicker:get_wielded_item() 			local item = tool:get_name()




If player held item = follow item then
mobs:feed_tame(self, clicker, 1, false, false)
Player.meta add gsvore 1
 


if self.tamed and self.owner == player_name then 
If self ~= tamed and ¥player has item then
player.meta add gsvore 5
Chat playername tesvued self
mobs:capture_mob(self, clicker, 0, 0, 0,
true, replacewith)
mobs:force_capture(self, clicker)



Elseif self== tamed  and player has item then

Print self has already been rescued
mobs:capture_mob(self, clicker, 0, 0, 0,
true, replacewith)
mobs:force_capture(self, clicker)

Else
Print player lacks carrier
End
local player_name = clicker:get_player_name() 		-- make sure tamed horse is being clicked by owner only 		
if self.tamed and self.owner == player_name then 			
local inv = clicker:get_inventory() 			
local tool = clicker:get_wielded_item() 			local item = tool:get_name()

If tool:get_name() == "mobs:saddle" then 				self.saddle = true 		
		self.order = "stand" 				self.object:set_properties({stepheight = 1.2}) 				-- take saddle from inventory 		
		inv:remove_item("main", "mobs:saddle") 				update_horse_texture(self) 			
	return 		

	end

local shoe = shoes[item] 		
local food = mobs.follow_item[item]

	if shoe then 
tool:take_item() 				clicker:set_wielded_item(tool) 				return 			end

ocal player_name = clicker:get_player_name()

local player_name = clicker:get_player_name()



-- make sure tamed horse is being clicked by owner only

if self.tamed and self.owner == player_name then



local inv = clicker:get_inventory()

local tool = clicker:get_wielded_item()

local item = tool:get_name()


