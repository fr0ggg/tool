-- LIBECCIO (stella K, forza): la sventola carica di spruzzi che ti libera lo spazio attorno resta. Al primo
-- colpo e poi ogni terzo, dalla parte del mare (sud-ovest) accanto al nemico sale un MURETTO DEL LUNGOMARE
-- con la ringhiera, e dietro arriva il mare: "MAREGGIATA!". Le onde corrono e si infrangono contro il
-- muretto, e lo spruzzo salta oltre la ringhiera fino a lui: "SPLASH!"... "SPLASH!!"... e la terza onda,
-- la piu' grossa, lo spazza via verso nord-est (il cerchio e' sempre l'avviso). Poi il muretto riaffonda.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(190, 180, 160)
	local RAIL = Color3.fromRGB(70, 110, 140)
	local SEA = Color3.fromRGB(40, 120, 190)
	local FOAM = Color3.fromRGB(235, 250, 255)
	-- il libeccio soffia da sud-ovest verso nord-est
	local WIND = Vector3.new(1, 0, -1).Unit
	local WAVES = { { r = 3, dmg = 3, knock = 10, tx = "SPLASH!" }, { r = 3.2, dmg = 3, knock = 14, tx = "SPLASH!!" }, { r = 5, dmg = 7, knock = 46, up = 12, tx = "MAREGGIATA!" } }

	local function storm(ps, item, w)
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
		local c1 = item.colors[1] or SEA
		local cS = G.fxColor(item.fx, FOAM)
		local P = S.ground(G.pos(e))
		local Q = P - WIND * 4
		local along = Vector3.new(-WIND.Z, 0, WIND.X)
		local L = 3.6
		local wall = S.part({ size = Vector3.new(9, 0.2, 1.2), color = STONE, mat = "Slate", life = L })
		local rail = S.part({ size = Vector3.new(9, 0.25, 0.25), color = RAIL, mat = "Metal", life = L })
		local posts = {}
		for i = 1, 3 do
			posts[i] = S.part({ size = Vector3.new(0.2, 1.2, 0.2), color = RAIL, mat = "Metal", life = L })
		end
		local sea = S.part({ size = Vector3.new(10, 0.15, 7), color = c1, transp = 0.25, cf = S.face(Q - WIND * 4 + UP * 0.08, WIND), life = L })
		local wave = S.part({ shape = "Wedge", size = Vector3.new(8, 1, 2), color = c1, transp = 1, life = L })
		local st = { h = 0, wx = -8, wh = 1 }
		local F = S.face(Q, WIND)
		S.loop(function()
			if not wall.Parent then
				return false
			end
			local h = math.max(0.2, 2.4 * st.h)
			wall.Size = Vector3.new(9, h, 1.2)
			wall.CFrame = F * CFrame.new(0, h / 2, 0)
			rail.CFrame = F * CFrame.new(0, h + 1.1, 0)
			for i = 1, 3 do
				posts[i].CFrame = F * CFrame.new((i - 2) * 4, h + 0.55, 0)
			end
			if st.wx > -7.5 and st.wx < 0 then
				wave.Transparency = 0.15
				wave.Size = Vector3.new(8, st.wh, 2.4)
				wave.CFrame = F * CFrame.new(0, st.wh / 2, -st.wx)
			else
				wave.Transparency = 1
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.h = S.ease.back(a)
		end)
		S.say(Q + UP * 5, "MAREGGIATA!", c1, 0.8)
		for i = 1, 3 do
			local W = WAVES[i]
			local T = 0.35 + (i - 1) * 0.75
			local Pi = P
			G.after(T, function()
				if not u.alive then
					return
				end
				if e.alive then
					Pi = S.ground(G.pos(e))
				end
				S.warn(Pi, W.r, 0.7, cS)
				S.anim(0.45, function(a)
					st.wx = -7.5 + 7.5 * a
					st.wh = (1 + i * 0.6) * (0.6 + 0.4 * a)
				end, function()
					st.wx = -8
				end)
			end, "libeccio onda")
			G.after(T + 0.45, function()
				if not u.alive then
					return
				end
				S.show("smoke", Q + UP * 2, { c = FOAM, n = 2 + i, r = 2 })
				S.fx("geyser", { c = cS, pos = Q + WIND * 0.5, r = 2 + i * 0.5 })
				local spray = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2) * (0.8 + i * 0.3), color = FOAM, transp = 0.3, life = 0.6 })
				S.fly(spray, Q + UP * 4, Pi + UP * 1.5, 0.25, 4, function()
					S.remove(spray)
					if not u.alive then
						return
					end
					S.show("label", Pi + UP * 5, { tx = W.tx, c = c1, size = 0.8 + i * 0.2 })
					S.show("props", Pi + UP * 2, { c = FOAM, c2 = c1, n = 4 + i * 3, mode = "ball", size = 0.35 })
					-- il colpo parte dal lato del mare: spinge verso nord-est
					S.hit(u, Pi - WIND * 1.5, W.r + 1.5, W.dmg * k, { knock = W.knock, up = W.up, slow = (i == 3) and 1.5 or nil, fx = item.fx, bag = bag })
				end)
			end, "libeccio spruzzo")
		end
		S.seq({
			{ 3.0, function()
				S.anim(0.4, function(a)
					st.h = 1 - a
				end, function()
					for _, p in ipairs({ wall, rail, posts[1], posts[2], posts[3], sea }) do
						S.fade(p, 0.2)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.stormBusy or 0) then
				return
			end
			w.stormBusy = G.now() + 3.4
			storm(ps, item, w)
		end,
	}
end
