-- PANICO (stella K, buff): "AAAH!" e corri come un matto, come sempre. In piu' nel panico ti si svuotano
-- le tasche: mentre scappi lanci all'indietro, senza guardare, tutto quello che hai addosso. Una padella,
-- una scarpa, una sveglia che suona e una paperella di gomma volano ad arco verso il nemico, e dove
-- atterreranno si accende prima un cerchio: "BONK!" "PLOF!" "DRIIIN!" "QUA!". L'ultima lo lascia stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 40)
	local RED = Color3.fromRGB(240, 60, 50)
	local STUFF = {
		{ "pan", "pan", Color3.fromRGB(70, 70, 75), "BONK!" },
		{ "shoe", "sneaker", Color3.fromRGB(80, 140, 230), "PLOF!" },
		{ "clock", "alarm", Color3.fromRGB(230, 70, 60), "DRIIIN!" },
		{ "toy", "duck", Color3.fromRGB(255, 215, 40), "QUA!" },
	}
	local CRIES = { "AAAH!", "AIUTO!", "NOOO!", "MAMMA!" }

	local function pockets(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		S.show("glyphs", u.model, { tx = "!?", c = item.colors[1] or YELLOW, n = 10 })
		for i = 1, #STUFF do
			local s = STUFF[i]
			local t0 = 0.35 * (i - 1)
			G.after(t0, function()
				if not (u.alive and u.root) then
					return
				end
				local e = S.enemy(u, 50)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local side = G.flatDir(G.pos(u), P)
				side = Vector3.new(-side.Z, 0, side.X)
				local off = (i == 2 and 2) or (i == 3 and -2) or 0
				local T = P + side * off
				S.say(u.model, CRIES[i], YELLOW, 0.35)
				S.warn(T, 3, 0.55 + 0.1, c)
				G.after(0.1, function()
					if not u.alive then
						return
					end
					local ok, m = pcall(S.prop, s[1], s[2], { s[3], Color3.new(1, 1, 1) }, 1.6)
					local obj = ok and m or S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = s[3] })
					S.remove(obj, 1.6)
					S.fly(obj, G.pos(u) + UP * 2.5, T + UP * 0.8, 0.55, 7, function()
						S.remove(obj, 0.4)
						if not u.alive then
							return
						end
						S.show("label", T + UP * 4, { tx = s[4], c = s[3], size = 1 + 0.1 * i })
						S.fx("pop", { c = s[3], pos = T + UP, r = 2.5 })
						local last = i == #STUFF
						S.hit(u, T, 3, (last and 6 or 4) * k, { knock = last and 18 or 8, up = 6, stun = last and 0.7 or nil, fx = item.fx, bag = bag })
					end, 2)
				end, "panico")
			end, "panico")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				pockets(ps, item)
			end, "panico")
		end,
	}
end
