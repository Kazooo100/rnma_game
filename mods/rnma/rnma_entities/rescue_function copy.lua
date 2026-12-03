function rescue_rightclick(self, player, capture_item)

    local player_name = player:get_player_name() 					
    local inv = player:get_inventory() 	
	local item = player:get_wielded_item()

	if item:get_name() == capture_item then
        if self.tamed == false then
        	inv:remove_item("main", capture_item) 
            self.tamed = true 
            self.owner = player_name
            mobs:force_capture(self, player)
           -- core.chat_send_player(player:get_player_name(), player:get_player_name() .. " rescued a " .. self.name .. " and got " .. meta:get_int("score:gscore"))
            core.chat_send_player(player_name, player_name .. " rescued a " .. self.name .. "!") 
           score.good_increase(player, 5)
        else
            inv:remove_item("main", capture_item) 
            mobs:force_capture(self, player)
        end
    end


    if not self.follow then return end
    if not self:follow_holding(player) then return end
    --self.food = (self.food or 0) + 1



    
    --[[
    	if self.hornytimer > HORNY_TIME then

		if self.hornytimer >= HORNY_TIME + HORNY_AGAIN_TIME then
			self.hornytimer = 0
			self.horny = false
		end

		self:update_tag() ; return



	end]]
    
    if (self._breed_countdown or 0) <= 0 then

                local pos = self.object:get_pos() ; if not pos then return end
	            mobs:effect({x = pos.x, y = pos.y + self.prop.collisionbox[5], z = pos.z}, 8,"mobs_heart_particle.png", 3, 4, 1, 0.1, 1, true)
   
    end
    
    self.HORNY_AGAIN_TIME = 60 * 5 
    self.hornytimer = 60 * 5 
    self._breed_countdown = 60 * 5 
    score.good_increase(player, 1)
    mobs:feed_tame(self, player, 1, false, false)

   --[[ local food = self.follow[item]
    if food then
        score.good_increase(player, 1)
        mobs:feed_tame(self, player, 1, false, false)
    end]]
end