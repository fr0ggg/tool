-- SOLLETICO (stella D, arma): i grattini normali restano. Ogni settimo colpo "CUCI CUCI!": ai lati del
-- nemico spuntano due mani con una piuma (cerchio verde = avviso). Se e' ancora li', le mani gli fanno il
-- solletico sotto le ascelle: ride a crepapelle ("AHAHA BASTA!", tanti "HA" che saltano fuori), si
-- contorce confuso e alla fine non sta piu' in piedi e cade a terra sfinito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(255, 215, 180)
	local LAUGH = Color3.fromRGB(255, 240, 90)

	local function tickle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(120, 220, 120))
		local feather = item.colors[2] or Color3.new(1, 1, 1)
		local aimAt = (ps.aim and ps.aim.pos) or S.front(u, 10)
		local t = G.nearestEnemy(u.team, aimAt, 14) or S.enemy(u, 18)
		if not t then
			return
		end
		local at = S.ground(G.pos(t))
		S.say(u.model, "CUCI CUCI!", c, 0.8)
		S.warn(at, 4, 0.6, c)
		-- due mani con la piuma, ai lati del bersaglio
		local hands, plumes = {}, {}
		for i = 1, 2 do
			hands[i] = S.part({ size = Vector3.new(0.9, 0.5, 1.1), color = SKIN, life = 3 })
			plumes[i] = S.part({ shape = "Wedge", size = Vector3.new(0.15, 0.5, 1.8), color = feather, life = 3 })
		end
		local victim = nil
		S.anim(2.6, function(a)
			local o = victim or t
			local base = (o and o.alive) and G.pos(o) or at + UP * 3
			local f = S.dir(u, ps.aim)
			local side = Vector3.new(-f.Z, 0, f.X)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local wig = math.sin(a * 60 + i) * 0.35
				local p = base + side * s * (1.6 + wig) + UP * (0.6 + wig)
				if hands[i].Parent then
					hands[i].CFrame = CFrame.lookAt(p, base)
					plumes[i].CFrame = CFrame.lookAt(p, base) * CFrame.new(0, 0.3, -0.9) * CFrame.Angles(0, 0, wig * 2)
				end
			end
		end, function()
			for i = 1, 2 do
				if hands[i].Parent then
					S.fade(hands[i], 0.3)
					S.fade(plumes[i], 0.3)
				end
			end
		end)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				local n, list = S.hit(u, at, 4, 3 * k, { knock = 0, fx = item.fx, bag = w })
				victim = list[1] and list[1].u
				if not victim then
					return
				end
				S.status(victim, "confuse", 2, 1, u)
				S.show("bubble", victim, { tx = "AHAHA BASTA!", c = LAUGH })
				S.show("glyphs", victim, { tx = "HA", mode = "burst", n = 8, c = LAUGH, dur = 1.6 })
				-- si contorce: piccoli scossoni e risatine
				for i = 1, 3 do
					G.after(i * 0.4, function()
						if victim.alive and u.alive then
							G.knock(victim, Vector3.new(math.random(-12, 12), 8, math.random(-12, 12)))
							S.hitOne(u, victim, 2 * k, { knock = 0, bag = w })
						end
					end, "solletico")
				end
			end },
			-- sfinito, cade a terra
			{ 2.2, function()
				if victim and victim.alive and u.alive then
					S.show("label", G.pos(victim) + UP * 4, { tx = "SFINITO!", c = LAUGH })
					S.fx("thud", { pos = S.ground(G.pos(victim)), r = 3 })
					S.hitOne(u, victim, 4 * k, { knock = 0, stun = 1, bag = w })
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 0) % 7 == 0 then
				tickle(ps, item, w)
			end
		end,
	}
end
