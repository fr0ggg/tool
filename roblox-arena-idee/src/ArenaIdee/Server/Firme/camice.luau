-- CAMICE (stella L, buff): il camice bianco che fa rimbalzare gli schizzi resta. In piu' dal camice escono
-- due maniche lunghissime: "RIMBOCCHIAMOCI LE MANICHE!". I risvolti si arrotolano, le maniche si allungano
-- fino al nemico (il cerchio a terra e' l'avviso), lo afferrano e lo agitano come una provetta:
-- "AGITARE PRIMA DELL'USO!". Poi lo rimettono giu' tutto frullato e confuso: "FRULLATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local GREY = Color3.fromRGB(190, 195, 205)
	local GLOVE = Color3.fromRGB(150, 220, 255)

	local function sleeves(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, GLOVE)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
		local R = 4.5
		local arms = {}
		for i = 1, 2 do
			arms[i] = {
				side = (i == 1) and -1 or 1,
				sleeve = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.9, 0.9), color = cW, mat = "Fabric", life = 3 }),
				cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 1.25, 1.25), color = cG, mat = "Fabric", life = 3 }),
				hand = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = c, mat = "SmoothPlastic", life = 3 }),
			}
		end
		local st = { ext = 0, roll = 0, shake = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and u.alive and u.root) then
				return false
			end
			for i = 1, 2 do
				local a = arms[i]
				if not a.sleeve.Parent then
					return false
				end
				local sh = (u.root.CFrame * CFrame.new(a.side * 1.3, 1.1, -0.4)).Position
				local grip = P + UP * 3.2 + Vector3.new(0, math.sin(t * 38) * 1.4 * st.shake, 0)
				local tip = sh:Lerp(grip + (sh - grip).Unit * 0.6, st.ext) + UP * 0.05
				if st.ext < 0.05 then
					tip = (u.root.CFrame * CFrame.new(a.side * 1.6, 0.6, -1)).Position
				end
				local len = math.max(0.6, (tip - sh).Magnitude)
				local look = CFrame.lookAt((sh + tip) / 2, tip)
				a.sleeve.Size = Vector3.new(len, 0.9, 0.9)
				a.sleeve.CFrame = look * CFrame.Angles(0, math.pi / 2, 0)
				local cuffCF = CFrame.lookAt(tip, tip + (tip - sh).Unit) * CFrame.new(0, 0, 0.2)
				a.cuff.CFrame = cuffCF * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(st.roll, 0, 0)
				a.hand.CFrame = cuffCF * CFrame.new(0, 0, -0.7)
			end
			return t < 3
		end, 3)
		S.say(u.model, "RIMBOCCHIAMOCI LE MANICHE!", cW, 1)
		-- i risvolti si arrotolano
		S.anim(0.4, function(a)
			st.roll = a * math.pi * 4
		end)
		S.seq({
			{ 0.4, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 0.75, c)
				S.anim(0.6, function(a)
					st.ext = S.ease.back(a)
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "PRESO!", c = c, size = 1.1 })
				local _, list = S.hit(u, P, R, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "lift", 0.8, 1, u)
				end
				S.warn(P, R, 0.75, c)
				S.say(P + UP * 6, "AGITARE PRIMA DELL'USO!", cW, 0.9)
				S.show("shake", P, { r = 18, size = 0.6 })
				S.show("glyphs", P + UP * 4, { tx = "oO", c = c, n = 8, mode = "burst" })
				S.anim(0.75, function(a)
					st.shake = math.sin(a * math.pi)
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "FRULLATO!", c = cW, size = 1.4 })
				S.show("smoke", P + UP * 2, { c = cW, n = 6, r = 3 })
				local _, list = S.hit(u, P, R, 9 * k, { knock = 18, up = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.6, 1, u)
				end
				S.anim(0.35, function(a)
					st.ext = 1 - a
				end)
			end },
			{ 2.35, function()
				st.on = false
				for i = 1, 2 do
					S.fade(arms[i].sleeve, 0.3)
					S.fade(arms[i].cuff, 0.3)
					S.fade(arms[i].hand, 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			sleeves(ps, item)
		end,
	}
end
