-- CAMALEONTE (stella D, potere): diventi invisibile come sempre, ma restano visibili due occhioni che
-- girano ognuno per conto suo. Appena un nemico e' vicino, tutti e due gli occhi lo fissano: una riga
-- rosa e un cerchio lo segnano (avviso) e la lingua appiccicosa si srotola "SLURP!": lo colpisce, lo
-- tira verso di te e gli "ruba" l'arma, che resta inservibile per un paio di secondi ("ARMA RUBATA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 110, 150)
	local WHITE = Color3.fromRGB(245, 245, 230)
	local DARK = Color3.fromRGB(20, 20, 20)

	local function sneak(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = item.colors[1] or Color3.fromRGB(120, 220, 90)
		local tc = G.fxColor(item.fx, PINK)
		local eyes, pupils = {}, {}
		for i = 1, 2 do
			eyes[i] = S.part({ size = Vector3.new(0.8, 0.8, 0.8), shape = "Ball", color = c, life = 6.5 })
			pupils[i] = S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", color = DARK, life = 6.5 })
		end
		S.show("tint", u, { c = c, dur = 0.8 })
		local st = { look = nil, done = false }
		S.loop(function(dt, t)
			if not (u.alive and u.root) or t > 6 then
				for i = 1, 2 do
					S.remove(eyes[i])
					S.remove(pupils[i])
				end
				return false
			end
			local cf = u.root.CFrame
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local ep = (cf * CFrame.new(s * 0.45, 1.6, -0.5)).Position
				eyes[i].CFrame = CFrame.new(ep)
				local d
				if st.look then
					d = (st.look - ep).Unit
				else
					-- ogni occhio gira per conto suo
					local a = t * (2 + i * 1.3) + i * 2
					d = cf:VectorToWorldSpace(Vector3.new(math.cos(a), math.sin(a * 0.7) * 0.5, math.sin(a)).Unit)
				end
				pupils[i].CFrame = CFrame.new(ep + d * 0.3)
			end
			if not st.done and t > 1 then
				local e = S.enemy(u, 24)
				if e then
					st.done = true
					local spot = G.pos(e)
					st.look = spot
					S.say(u.model, "...!", tc, 0.6)
					S.fx("line", { from = u.root.Position + UP, to = spot, c = tc, w = 0.3 })
					S.warn(S.ground(spot), 2.6, 0.6, tc)
					G.after(0.6, function()
						if not (u.alive and u.root) then
							return
						end
						local from = u.root.Position + UP * 1.2
						local tongue = S.part({ size = Vector3.new(0.4, 0.3, 1), color = tc, life = 1 })
						local tip = S.part({ size = Vector3.new(0.9, 0.9, 0.9), shape = "Ball", color = tc, life = 1 })
						S.say(from, "SLURP!", tc, 0.7)
						S.anim(0.5, function(a)
							local e2 = a < 0.3 and a / 0.3 or (1 - (a - 0.3) / 0.7)
							local p = from:Lerp(spot, e2)
							local l = math.max(0.2, (p - from).Magnitude)
							tongue.Size = Vector3.new(0.4, 0.3, l)
							tongue.CFrame = CFrame.lookAt(from:Lerp(p, 0.5), p)
							tip.CFrame = CFrame.new(p)
						end, function()
							S.remove(tongue)
							S.remove(tip)
						end)
						local n, list = S.hit(u, spot, 2.6, 7 * k, { knock = 0, fx = item.fx, bag = bag })
						for j = 1, #list do
							local t2 = list[j].u
							G.knock(t2, G.flatDir(G.pos(t2), from) * 45 + UP * 12)
							local ps2 = t2.player and G.players[t2.player]
							local wi = ps2 and ps2.weapon and ps2.weapon.item
							if wi then
								wi.ready = math.max(wi.ready or 0, G.now() + 2.5)
							else
								t2.cool = math.max(t2.cool or 0, G.now() + 1.5)
							end
							S.show("label", t2, { tx = "ARMA RUBATA!", c = tc })
						end
					end, "lingua")
				end
			end
			return true
		end, 7)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sneak(ps, item)
		end,
	}
end
