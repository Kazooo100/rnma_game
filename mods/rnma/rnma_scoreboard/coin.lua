

core.register_node("rnma_scoreboard:coin", {
    description = "RNMA Score Coin Test",
    tiles = {"coin.png"},
    groups = {oddly_breakable_by_hand = 1},

    after_dig_node = function(pos, oldnode, oldmetadata, digger)
        score.change(digger, "gscore", 1)
    end,
})