-- ESTATE (stella J, aura): il caldo che toglie il fiato resta. In piu' "CHE CALDO... CANTATE!": tre cicale
-- volano dalle tue mani e si mettono a ronzare in triangolo attorno al nemico, con le ali che vibrano. Il
-- loro canto sale come un volume ("FRI... FRI..." e poi "FRINN!") e lo stordisce un po'; poi il cerchio
-- diventa rosso, "CRESCENDO...", e il concerto esplode in un "FRIIIIIN!" che lo sbalza via tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(110, 120, 60)
	local WING = Color3.fromRGB(220, 240, 230)
	local HEAT = Color3.fromRGB(255, 140, 40)
	local LOUD = Color3.fromRGB(255, 70, 50)

	local function concerto(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or HEAT)
		local P = S.ground(G.pos(e))
		local bugs = {}
		local st = { buzz = 0.2, on = true, r = 4.5, y = 3.5 }
		S.say(u.model, "CHE CALDO... CANTATE!", c, 0.9)
		for i = 1, 3 do
			local b = { S.part({ shape = "Ball", size = Vector3.new(0.8, 0.7, 1.6), color = item.colors[2] or BODY, life = 3.4 }) }
			for j = 1, 2 do
				b[j + 1] = S.part({ size = Vector3.new(1.2, 0.08, 1.6), color = WING, mat = "Glass", transp = 0.45, life = 3.4 })
			end
			bugs[i] = b
		end
		local start = u.root.Position + UP * 2
		S.loop(function(dt, t)
			if not (st.on and bugs[1][1].Parent) then
				return false
			end
			local fly = math.min(1, t / 0.5)
			for i = 1, 3 do
				local a = i * math.pi * 2 / 3 + t * 0.6
				local spot = P + Vector3.new(math.cos(a) * st.r, st.y + math.sin(t * 7 + i) * 0.3, math.sin(a) * st.r)
				local p = start:Lerp(spot, S.ease.out(fly))
				local cf = CFrame.lookAt(p, P + UP * st.y) * CFrame.new(math.sin(t * 60) * 0.06 * st.buzz * 4, 0, 0)
				local b = bugs[i]
				local flap = math.sin(t * 70) * 0.5 * st.buzz + 0.3
				b[1].CFrame = cf
				b[2].CFrame = cf * CFrame.new(-0.5, 0.35, 0.3) * CFrame.Angles(0, 0, flap)
				b[3].CFrame = cf * CFrame.new(0.5, 0.35, 0.3) * CFrame.Angles(0, 0, -flap)
			end
			return true
		end, 3.4)
		S.seq({
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.warn(P, 5, 0.6, c)
				S.say(P + UP * 7, "FRI... FRI...", BODY, 0.6)
				S.show("meter", P + UP * 8, { tx = "VOLUME", c = c, dur = 1.7 })
				S.anim(0.6, function(a)
					st.buzz = 0.2 + 0.5 * a
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRINN!", c = c, size = 0.9 })
				S.show("ring", P + UP * 3, { c = c, n = 2, r = 5 })
				local n, list = S.hit(u, P, 5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("tint", list[i].u, { c = c, dur = 0.8 })
				end
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.warn(P, 5.5, 0.6, LOUD)
				S.say(P + UP * 7, "CRESCENDO...", LOUD, 0.6)
				S.anim(0.6, function(a)
					st.buzz = 0.7 + 0.6 * a
					st.r = 4.5 - 1.5 * a
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FRIIIIIN!", c = LOUD, size = 1.5 })
				S.show("ring", P + UP * 3, { c = LOUD, n = 4, r = 8 })
				S.fx("pulse", { pos = P + UP * 2, r = 6, c = c })
				S.shake(P, 0.9)
				local n, list = S.hit(u, P, 5.5, 7 * k, { knock = 26, up = 8, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2)
				end
				-- le cicale se ne vanno contente
				S.anim(0.6, function(a)
					st.r = 3 + 12 * a
					st.y = 3.5 + 10 * a
				end, function()
					st.on = false
					for i = 1, 3 do
						for j = 1, 3 do
							S.fade(bugs[i][j], 0.3)
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			concerto(ps, item)
		end,
	}
end
