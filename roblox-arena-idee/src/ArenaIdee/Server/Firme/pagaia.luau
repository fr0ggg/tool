-- PAGAIA (stella I, mischia): le pagaiate a destra e a sinistra restano. Al primo colpo e poi ogni quarto
-- "VOGA!": fra te e il nemico si stende un canale d'acqua e dietro di lui spunta una pagaia gigante che
-- rema da sola, "UNO! DUE! TRE!": a ogni palata (cerchio = avviso) lo pesca da dietro e lo tira verso di te
-- come fosse acqua. Alla fine la pala si gira di piatto e gli arriva in testa: "SCIAFF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(70, 170, 230)
	local FOAM = Color3.fromRGB(230, 250, 255)
	local YEL = Color3.fromRGB(255, 210, 40)
	local BLACK = Color3.fromRGB(30, 30, 35)

	local function row(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		local e = S.enemy(u, 40)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 22)
		local from = S.ground(G.pos(u))
		local d = G.flatDir(from, P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local len = math.max(6, (P - from).Magnitude + 4)
		-- il canale d'acqua
		S.part({ size = Vector3.new(4, 0.1, len), cf = S.face(from + d * (len / 2) + UP * 0.06, d), color = c, mat = "Glass", transp = 0.4, life = 2.9 })
		local shaft = S.part({ shape = "Cylinder", size = Vector3.new(9, 0.5, 0.5), color = BLACK, life = 2.9 })
		local blade = S.part({ size = Vector3.new(0.3, 3.2, 2), color = item.colors[1] or YEL, life = 2.9 })
		local st = { at = P, swing = 0, flat = 0 }
		local function put()
			if not shaft.Parent then
				return
			end
			-- la pala va da dietro il nemico (swing 0) verso di te (swing 1), il manico in alto a lato
			local bp = st.at + d * (2.5 - 5 * st.swing) + UP * (1.6 + 2.5 * math.sin(st.swing * math.pi) * (1 - st.flat))
			local top = bp + side * 3 + UP * 7
			shaft.CFrame = CFrame.lookAt((bp + top) / 2, top) * CFrame.Angles(0, math.rad(90), 0)
			blade.CFrame = CFrame.lookAt(bp, bp + d) * CFrame.Angles(0, 0, st.flat * math.pi / 2)
		end
		put()
		S.say(u.model, "VOGA!", FOAM, 0.6)
		local words = { "UNO!", "DUE!", "TRE!" }
		for i = 1, 3 do
			local t0 = 0.25 + (i - 1) * 0.6
			G.after(t0, function()
				if not (u.alive and shaft.Parent) then
					return
				end
				local tt = S.enemy(u, 40)
				if tt then
					st.at = S.ground(G.pos(tt))
				end
				st.swing = 0
				put()
				S.warn(st.at, 3, 0.5, c)
				S.show("label", st.at + UP * 6, { tx = words[i], c = FOAM, size = 0.8 + i * 0.15 })
			end, "pagaia avviso")
			G.after(t0 + 0.4, function()
				if not (u.alive and shaft.Parent) then
					return
				end
				local at = st.at
				S.anim(0.18, function(a)
					st.swing = a
					put()
				end)
				G.after(0.1, function()
					if not u.alive then
						return
					end
					S.show("smoke", at + UP, { c = FOAM, n = 3 })
					local _, list = S.hit(u, at, 3, 4 * k, { knock = 0, fx = item.fx, bag = w })
					for j = 1, #list do
						local t = list[j].u
						G.knock(t, G.flatDir(G.pos(t), G.pos(u)) * 32 + UP * 8)
					end
				end, "pagaia palata")
			end, "pagaia remata")
		end
		-- SCIAFF: la pala di piatto in testa
		G.after(1.95, function()
			if not (u.alive and shaft.Parent) then
				return
			end
			local tt = S.enemy(u, 40)
			if tt then
				st.at = S.ground(G.pos(tt))
			end
			st.swing = 0.5
			S.anim(0.3, function(a)
				st.flat = a
				put()
			end)
			S.warn(st.at, 3.5, 0.6, YEL)
			S.say(st.at + UP * 6, "E ADESSO...", FOAM, 0.5)
		end, "pagaia piatto")
		G.after(2.55, function()
			if not (u.alive and shaft.Parent) then
				return
			end
			local at = st.at
			blade.CFrame = CFrame.new(at + UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2)
			S.show("label", at + UP * 5, { tx = "SCIAFF!", c = YEL, size = 1.3 })
			S.fx("geyser", { c = c, pos = at, r = 3.5 })
			S.hit(u, at, 3.5, 6 * k, { knock = 30, up = 10, fx = item.fx, bag = w })
			S.fade(blade, 0.4)
			S.fade(shaft, 0.4)
		end, "pagaia sciaff")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.vogaBusy or 0) then
				return
			end
			w.vogaBusy = G.now() + 2.9
			row(ps, item, w)
		end,
	}
end
