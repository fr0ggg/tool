-- CARTA DA PARATI (stella N, throw): il rotolo che incarta a fiorellini resta. In piu' dietro al nemico
-- sale dal pavimento un MURO bianco; in cima compare un rotolo che si srotola giu' e gli scende addosso
-- una striscia di carta a fiori (il cerchio e' l'avviso): "AL MURO!". Una spazzola gigante la liscia,
-- "LISCIA... LISCIA!", e lo tiene appiccicato. Ma dove c'e' lui la carta fa una BOLLA: "C'E' UNA BOLLA!".
-- La spazzola prende la rincorsa e "PAF!": la bolla scoppia e lui viene sparato via dal muro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(245, 170, 190)
	local GREEN = Color3.fromRGB(110, 170, 100)
	local WALL = Color3.fromRGB(240, 238, 230)
	local BRUSH = Color3.fromRGB(150, 100, 60)
	local FLOW = { { -1, 8.5 }, { 1, 6.8 }, { -0.9, 5 }, { 1.1, 3.3 }, { -0.8, 1.6 } }

	-- colpisce chi sta entro r da center, ma lo spinge come se il colpo venisse da "from"
	local function push(u, center, r, from, dmg, opts)
		local R = (center - from).Magnitude + r
		local skip = {}
		local list = S.targets(u.team, from, R)
		for i = 1, #list do
			local t = list[i].u
			local tp = G.pos(t)
			if Vector3.new(tp.X - center.X, 0, tp.Z - center.Z).Magnitude - (t.radius or 0) > r then
				skip[t] = true
			end
		end
		opts.skip = skip
		return S.hit(u, from, R, dmg, opts)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or PINK
			local cG = item.colors[2] or GREEN
			local c = G.fxColor(item.fx, cP)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.6
				local st = { rise = 11, len = 0, by = 20, bz = 1.6, bub = 0 }
				local F = S.face(P - d * 0.9, d)
				local wall = S.part({ size = Vector3.new(8, 10.5, 0.6), color = WALL, mat = "Plaster", life = L })
				local roll = S.part({ shape = "Cylinder", size = Vector3.new(3.8, 1.2, 1.2), color = cP, transp = 1, life = L })
				local strip = S.part({ size = Vector3.new(3.6, 0.1, 0.1), color = cP, mat = "Fabric", transp = 1, life = L })
				local bubble = S.part({ shape = "Ball", size = Vector3.new(0.1, 0.1, 0.1), color = cP, mat = "Fabric", transp = 1, life = L })
				local head = S.part({ size = Vector3.new(4, 1, 0.8), color = BRUSH, mat = "Wood", life = L })
				local stick = S.part({ size = Vector3.new(0.4, 0.4, 4), color = BRUSH, mat = "Wood", life = L })
				local flo = {}
				for i = 1, #FLOW do
					flo[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cG, transp = 1, life = L })
				end
				S.loop(function()
					if not wall.Parent then
						return false
					end
					wall.CFrame = S.face(P + d * 1.8 + UP * (5.25 - st.rise), d)
					roll.CFrame = F * CFrame.new(0, 10.4, 0)
					strip.Size = Vector3.new(3.6, math.max(0.1, st.len), 0.1)
					strip.CFrame = F * CFrame.new(0, 10.4 - st.len / 2, 0)
					for i = 1, #FLOW do
						flo[i].CFrame = F * CFrame.new(FLOW[i][1], FLOW[i][2], 0.1)
						if not st["f" .. i] and st.len > 10.4 - FLOW[i][2] then
							st["f" .. i] = true
							flo[i].Transparency = 0
						end
					end
					if st.bub > 0.05 then
						bubble.Size = Vector3.new(st.bub, st.bub, st.bub)
						bubble.CFrame = F * CFrame.new(0, 3, 0.2)
						bubble.Transparency = 0
					end
					local hc = F * CFrame.new(0, st.by, st.bz)
					head.CFrame = hc
					stick.CFrame = hc * CFrame.new(0, 1, 2) * CFrame.Angles(0.5, 0, 0)
					return S.alive(rec)
				end, L)
				-- sale il muro, il rotolo si srotola
				S.warn(P, 3.5, 0.9, c)
				S.anim(0.4, function(a)
					st.rise = 11 * (1 - S.ease.out(a))
				end, function()
					roll.Transparency = 0
					strip.Transparency = 0
					S.anim(0.5, function(a)
						st.len = 10.4 * a
					end)
				end)
				G.after(0.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.say(P + UP * 11, "AL MURO!", c, 0.6)
					local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "sticky", 2, 1, u)
					end
				end, "parati muro")
				-- due passate di spazzola
				local passes = { { 0.95, "LISCIA..." }, { 1.5, "...LISCIA!" } }
				for n = 1, 2 do
					G.after(passes[n][1], function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P, 3.5, 0.5, c)
						S.say(P - d * 3 + UP * 6, passes[n][2], BRUSH, 0.45)
						S.anim(0.5, function(a)
							st.by = 9.5 - 8.5 * a
						end, function()
							if S.alive(rec) and u.alive then
								S.hit(u, P, 3.5, 2 * k, { knock = 0, stun = 0.5, fx = item.fx, bag = rec })
							end
						end)
					end, "parati liscia")
				end
				-- la bolla, la rincorsa e il PAF
				G.after(2.05, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 8, { tx = "C'E' UNA BOLLA!", c = c, size = 1 })
					S.warn(P, 4, 0.65, c)
					S.anim(0.3, function(a)
						st.bub = 3.6 * S.ease.back(a)
						st.by = 1 + 2 * a
						st.bz = 1.6 + 3.5 * a
					end)
				end, "parati bolla")
				G.after(2.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.08, function(a)
						st.bz = 5.1 - 3.6 * a
					end)
					S.show("label", P + UP * 7, { tx = "PAF!", c = c, size = 1.3 })
					S.fx("pop", { c = cP, pos = (F * CFrame.new(0, 3, 0)).Position, r = 4 })
					S.remove(bubble)
					push(u, P, 4, P + d * 4, 8 * k, { knock = 28, up = 14, fx = item.fx, bag = rec })
				end, "parati paf")
				G.after(3.1, function()
					S.fade(strip, 0.4)
					S.fade(roll, 0.4)
					S.fade(head, 0.4)
					S.fade(stick, 0.4)
					for i = 1, #FLOW do
						S.fade(flo[i], 0.3)
					end
					S.anim(0.45, function(a)
						st.rise = 11 * a
					end, function()
						S.remove(wall)
					end)
				end, "parati via")
			end, "parati")
		end,
	}
end
