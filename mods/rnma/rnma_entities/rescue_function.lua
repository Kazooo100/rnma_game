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


            local mob_name = self.nametag or self.name:gsub("rnma_entities:", "")
            local mob_Name = mob_name:gsub("^%l", string.upper)
           -- core.chat_send_player(player:get_player_name(), player:get_player_name() .. " rescued a " .. self.name .. " and got " .. meta:get_int("score:gscore"))
            core.chat_send_player(player_name, player_name .. " rescued a " .. mob_Name .. "!") 
           --score.good_increase(player, 5)
            score.change(player, "rescues",1)
            score.change(player, "gscore",5)
        else
            inv:remove_item("main", capture_item) 
            mobs:force_capture(self, player)
        end
    end


    --todo brushing
   --[[ if item:get_name() == "mobs:leather" then
        if (self._tame_countdown or 0) > 0 then return end
            self._tame_countdown = 300
        --timer never decreases might need custom times
            -- brushing reward
            score.good_increase(player, 2)
    end]]


    if not self.follow then return end
    if not self:follow_holding(player) then return end


    -- Already on cooldown?
    if self.hornytimer > 30 then
        return
    end

    local pos = self.object:get_pos()
    if pos then
        mobs:effect(
            {x = pos.x, y = pos.y + self.prop.collisionbox[5], z = pos.z},
            8,
            "mobs_heart_particle.png",
            3, 4, 1, 0.1, 1, true
        )
    end

    -- Put mob directly into post-breeding cooldown
    --score.good_increase(player, 1)
    score.change(player, "gscore",1)
    score.change(player, "animals_fed",1)
    mobs:feed_tame(self, player, 1, false, false)

    self.horny = false
    self.hornytimer = 31
    return true
end


function rescue_egg(eggname, capture_item)

    local old_on_place = core.registered_items[eggname].on_place

    core.override_item(eggname, {

    groups = {rescued_animals = 1},
    
    on_place = function(itemstack, placer, pointed_thing)

        local old_count = itemstack:get_count()

        local result =
            old_on_place(itemstack, placer, pointed_thing)

        result = result or itemstack

        -- Egg was actually used
        if result:get_count() < old_count then

            local inv = placer:get_inventory()

            if inv:room_for_item("main", capture_item) then
                inv:add_item("main", capture_item)
            else
                core.add_item(placer:get_pos(), capture_item)
            end
        end

        return result
    end
})
end

--[[override_rescue_egg("bc:cow_set", "mobs:saddle")
override_rescue_egg("bc:sheep_set", "mobs:saddle")
override_rescue_egg("bc:horse_set", "mobs:saddle")]]