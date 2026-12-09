-- MAIS CANDITO (stella R, shoot): le raffiche di caramelle a punta che incollano i piedi restano. Al primo
-- colpo e poi ogni sei, sopra il nemico gira un MAIS CANDITO gigante a punta in giu', giallo, arancio e bianco:
-- "TRE STRATI!". Poi si smonta e si rimonta attorno a lui, uno strato alla volta (ogni strato ha il suo
-- cerchio): "GIALLO!" la base larga gli si posa ai piedi, "ARANCIO!" sopra, e "PUNTA!" la punta bianca gli
-- cade in testa come un cappellino. Lui resta incollato dentro il dolcetto finche' "POP!" si sbriciola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 205, 40)
	local ORANGE = Color3.fromRGB(255, 130, 30)
	local WHITE = Color3.fromRGB(252, 250, 240)
	-- diametro, altezza, quota finale attorno al nemico, nome
	local LAY = { { 6.4, 1.6, 0.8, "GIALLO!" }, { 4.6, 1.6, 2.4, "ARANCIO!" }, { 2.6, 1.8, 4.1, "PUNTA!" } }

	local function layers(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.stratiT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or YELLOW, item.colors[2] or ORANGE, item.colors[3] or WHITE }
		local c = G.fxColor(item.fx, ORANGE)
		local P = S.ground(G.pos(e))
		local L = 3.1
		local parts = {}
		for i = 1, 3 do
			parts[i] = S.part({ shape = "Cylinder", size = Vector3.new(LAY[i][2], LAY[i][1], LAY[i][1]), color = cols[i], life = L })
		end
		-- pos[i] = dove sta lo strato i (nil = ancora sul mais che gira in alto), spin = rotazione
		local st = { pos = {}, spin = 0, hang = 13 }
		S.loop(function(dt, t)
			if st.done or not parts[1].Parent then
				return false
			end
			st.spin = st.spin + dt * 4
			for i = 1, 3 do
				local p = st.pos[i]
				if not p then
					-- a punta in giu': la punta bianca in basso, la base gialla in alto
					p = P + UP * (st.hang + (3 - i) * 1.7)
				end
				parts[i].CFrame = CFrame.new(p) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return u.alive
		end, L)
		S.say(P + UP * 19, "TRE STRATI!", cols[2], 0.8)
		S.warn(P, 3.4, 0.85, c)
		for i = 1, 3 do
			S.seq({
				{ 0.4 + (i - 1) * 0.45, function()
					local from = P + UP * (st.hang + (3 - i) * 1.7)
					local to = P + UP * LAY[i][3]
					S.anim(0.45, function(a)
						st.pos[i] = from:Lerp(to, a * a)
					end)
				end },
				{ 0.85 + (i - 1) * 0.45, function()
					S.show("label", P + UP * (LAY[i][3] + 3), { tx = LAY[i][4], c = cols[i], size = 0.8 + i * 0.15 })
					if i < 3 then
						S.warn(P, 3.4, 0.55, c)
					end
					if not u.alive then
						return
					end
					local dmg = (i == 3) and 5 or 3
					local _, list = S.hit(u, P, 3.4, dmg * k, { knock = 0, fx = item.fx, bag = bag })
					if i == 3 then
						for j = 1, #list do
							S.status(list[j].u, "glue", 1.2, 1, u)
						end
						S.show("glyphs", P + UP * 5, { tx = "?!", c = cols[3], n = 4, mode = "orbit", r = 2 })
					end
				end },
			})
		end
		S.seq({
			{ 2.6, function()
				st.done = true
				S.show("label", P + UP * 7, { tx = "POP!", c = cols[2], size = 1.1 })
				S.show("props", P + UP * 2, { c = cols[1], c2 = cols[2], n = 10, mode = "wedge" })
				for i = 1, 3 do
					local a = i * 2.1
					S.fly(parts[i], parts[i].Position, P + Vector3.new(math.cos(a), 0, math.sin(a)) * 6 + UP * 0.5, 0.4, 2, function()
						S.fade(parts[i], 0.1)
					end, 1)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 or G.now() < (w.stratiT or 0) then
				return
			end
			layers(ps, item, w)
		end,
	}
end
