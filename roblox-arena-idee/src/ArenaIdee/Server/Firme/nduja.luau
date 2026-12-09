-- NDUJA (stella R, throw): il salame spalmabile lanciato resta. In piu' sotto il nemico spunta una fetta di
-- pane gigante e un coltello da burro ci spalma sopra la nduja rossa, "SPALMA SPALMA!" (la fetta e'
-- l'avviso). Chi ci sta sopra assaggia: "PICCANTE!", diventa tutto rosso, gli escono sbuffi di vapore dalle
-- orecchie e saltella confuso. Poi la fetta scatta su come una catapulta e lo lancia in aria: "PIZZICA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BREAD = Color3.fromRGB(225, 180, 110)
	local RED = Color3.fromRGB(200, 40, 25)
	local STEAM = Color3.fromRGB(250, 250, 250)

	-- piccante si', bollente no: niente fuoco negli effetti
	local function cool(item)
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		local c = {}
		for key, v in pairs(item) do
			c[key] = v
		end
		c.fx = fx
		return c
	end

	-- due sbuffi bianchi che escono dalle orecchie, a ripetizione
	local function steam(t)
		local puffs = {}
		for s = 1, 2 do
			puffs[s] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = STEAM, transp = 0.2, life = 1.4, cf = CFrame.new(G.pos(t)) })
		end
		S.show("tint", t.model, { c = RED, dur = 1.2 })
		S.anim(1.3, function(a)
			if not t.alive then
				return
			end
			local ph = (a * 4) % 1
			local look = t.root and t.root.CFrame or CFrame.new(G.pos(t))
			for s = 1, 2 do
				local sg = (s == 1) and 1 or -1
				local p = (look * CFrame.new(sg * (0.9 + ph * 1.2), 1.6 + ph * 1.5, 0)).Position
				local r = 0.5 + ph * 1.2
				puffs[s].Size = Vector3.new(r, r, r)
				puffs[s].CFrame = CFrame.new(p)
				puffs[s].Transparency = 0.15 + ph * 0.7
			end
		end, function()
			for s = 1, 2 do
				S.remove(puffs[s])
			end
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = cool(rec.item)
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or RED
				local c = G.fxColor(item.fx, cR)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.6
				local bread = S.part({ size = Vector3.new(7, 0.6, 5), color = BREAD, life = L })
				local spread = S.part({ size = Vector3.new(0.4, 0.15, 4.2), color = cR, life = L })
				local knife = S.part({ size = Vector3.new(0.8, 0.12, 2.6), color = Color3.fromRGB(210, 210, 215), mat = "Metal", life = 1.2 })
				-- st.tilt: la fetta che fa la catapulta (cardine sul lato vicino a te)
				local st = { y = -1, tilt = 0, w = 0.4 }
				local hinge = P - d * 2.5
				S.loop(function(dt, t)
					if not bread.Parent then
						return false
					end
					local f = CFrame.lookAt(hinge + UP * (st.y + 0.3), hinge + UP * (st.y + 0.3) + d) * CFrame.Angles(st.tilt, 0, 0) * CFrame.new(0, 0, -2.5)
					bread.CFrame = f * CFrame.Angles(0, math.pi / 2, 0)
					spread.Size = Vector3.new(st.w, 0.15, 4.2)
					spread.CFrame = f * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(-3.3 + st.w / 2, 0.36, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -1 + 1 * S.ease.back(a)
				end)
				S.say(P + UP * 4, "SPALMA SPALMA!", cR, 0.8)
				S.warn(P, 3.6, 1.0, c)
				S.anim(0.9, function(a)
					st.w = 0.4 + 6.2 * a
					local x = -3.3 + st.w
					knife.CFrame = CFrame.lookAt(P + UP * 0.9, P + UP * 0.9 + d) * CFrame.new(0, 0, 0) * CFrame.new(math.sin(a * math.pi * 6) * 0.4, 0, 0) + side * 0 + d * (x - 0) * 0 + Vector3.new(0, 0, 0)
					knife.CFrame = CFrame.new(P + UP * 0.9 + (-side) * 0 + d * 0) * CFrame.new(0, 0, 0)
					knife.CFrame = CFrame.lookAt(P + UP * 0.9 + side * (x * -1) * 0 + d * x * 0, P + UP * 0.9 + d) + d * (x - 0.5) * 0.5 + side * math.sin(a * math.pi * 6) * 1.5
				end, function()
					S.fade(knife, 0.2)
				end)
				S.seq({
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "PICCANTE!", c = cR, size = 1.3 })
						local n, list = S.hit(u, P, 3.6, 6 * k, { slow = 1.2, fx = item.fx, bag = rec })
						for i = 1, math.min(#list, 3) do
							local t = list[i].u
							steam(t)
							S.status(t, "confuse", 1.2)
						end
						S.show("smoke", P + UP * 3, { c = STEAM, n = 4 })
						S.warn(P, 3.6, 0.9, c)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.tilt = 0.9 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "PIZZICA!", c = cR, size = 1.2 })
						S.hit(u, P, 3.6, 7 * k, { knock = 8, up = 26, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						S.anim(0.3, function(a)
							st.tilt = 0.9 * (1 - a)
						end)
					end },
					{ 2.9, function()
						S.fade(bread, 0.4)
						S.fade(spread, 0.4)
					end },
				})
			end, "nduja")
		end,
	}
end
