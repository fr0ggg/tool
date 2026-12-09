-- CUSCINO (stella D, arma): le cuscinate normali restano. Al primo colpo e poi ogni 6 gridi
-- "BATTAGLIA DI CUSCINI!": attorno al nemico spuntano cinque cuscini che girano in tondo (cerchio
-- celeste, l'avviso), poi lo bombardano uno dopo l'altro da tutti i lati: "PAF! PUF! PAF!". Le piume
-- volano dappertutto e chi c'e' in mezzo resta coperto di piume, confuso, e mena colpi a caso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local SKY = Color3.fromRGB(150, 200, 255)
	local WORDS = { "PAF!", "PUF!", "PAF!", "POF!", "PUF!" }

	local function battle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or WHITE
		local c2 = G.fxColor(item.fx, item.colors[2] or SKY)
		item.ready = math.max(item.ready or 0, G.now() + 1.8)
		local e = S.enemy(u, 30)
		local P = e and S.ground(G.pos(e)) or S.front(u, 12, ps.aim)
		S.say(u.model, "BATTAGLIA DI CUSCINI!", c2, 1)
		S.show("props", G.pos(u) + UP * 2, { c = WHITE, n = 8, mode = "wedge", size = 0.3 })
		S.warn(P, 4.5, 0.8, c2)
		local R = 6
		local pillows = {}
		for i = 1, 5 do
			pillows[i] = { p = S.part({ size = Vector3.new(2.2, 0.9, 1.5), color = (i % 2 == 0) and c2 or c1, life = 2.6 }), on = true }
		end
		-- girano in tondo attorno al nemico, poi uno alla volta piombano al centro
		S.anim(1.6, function(a)
			local tt = a * 1.6
			for i = 1, 5 do
				local pl = pillows[i]
				if pl.on and pl.p.Parent then
					local ang = tt * 4 + i * math.pi * 0.4
					local dive = math.clamp((tt - 0.8 - (i - 1) * 0.15) / 0.15, 0, 1)
					local rr = R * (1 - dive)
					local p = P + UP * (2.5 - dive) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rr
					pl.p.CFrame = CFrame.lookAt(p, P + UP * 1.5) * CFrame.Angles(0, 0, math.sin(tt * 9 + i) * 0.4)
					if dive >= 1 then
						pl.on = false
						S.show("props", P + UP * 2, { c = WHITE, n = 5, mode = "wedge", size = 0.25 })
						S.say(P + UP * (3 + i * 0.5), WORDS[i], c2, 0.5)
						if u.alive then
							S.hit(u, P, 4.5, 3 * k, { knock = 6, fx = item.fx, bag = w })
						end
						S.fade(pl.p, 0.25)
					end
				end
			end
		end, function()
			if not u.alive then
				return
			end
			-- finale: tutti coperti di piume e confusi
			S.show("glyphs", P + UP * 3, { tx = "~", c = WHITE, n = 14, mode = "rain", dur = 1.5 })
			local list = S.targets(u.team, P, 4.5)
			for i = 1, #list do
				local v = list[i].u
				S.status(v, "confuse", 1.6, 1, u)
				S.status(v, "slow", 2, 0.6, u)
				S.show("tint", v, { c = WHITE, dur = 2 })
				S.say(v.model, "PIUME OVUNQUE!", WHITE, 1)
			end
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return battle(ps, item, w)
		end,
	}
end
