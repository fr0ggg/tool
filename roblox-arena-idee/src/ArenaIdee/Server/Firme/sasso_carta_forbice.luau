-- SASSO CARTA FORBICE (stella R, shoot): sasso, carta e forbice partono tutti insieme, come sempre. Al
-- primo tiro e poi ogni quattro, ai lati del nemico spuntano due MANONE di cartone: la tua e quella
-- dello sfidante. Si agitano insieme "SASSO! CARTA! FORBICE!" (il cerchio avvisa) e poi si mostrano...
-- e vinci sempre tu! Col SASSO il pugnone gli piomba in testa ("BONK!"), con la CARTA la mano piatta
-- lo incarta e lo blocca ("PAT!"), con la FORBICE due dita gli danno un buffetto che lo spedisce via ("TIC!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 150)
	local GREY = Color3.fromRGB(150, 150, 160)
	local CUFF = Color3.fromRGB(70, 130, 220)
	local NAMES = { "SASSO", "CARTA", "FORBICE" }
	local BEAT = { 3, 1, 2 } -- la mossa che batte quella dello sfidante: sasso>forbice, carta>sasso, forbice>carta

	-- lunghezza e inclinazione delle 4 dita per ogni forma (1 sasso, 2 carta, 3 forbice)
	local LEN = { { 0.5, 0.5, 0.5, 0.5 }, { 1.9, 2.1, 2, 1.7 }, { 0.5, 2, 2, 0.5 } }
	local TILT = { { 0, 0, 0, 0 }, { 0.1, 0.03, -0.03, -0.1 }, { 0, 0.3, -0.3, 0 } }

	local function hand(color, L)
		local h = { palm = S.part({ size = Vector3.new(2.2, 2.2, 1.1), color = color, life = L }), f = {}, len = { 0.5, 0.5, 0.5, 0.5 }, tilt = { 0, 0, 0, 0 }, shape = 1 }
		for i = 1, 4 do
			h.f[i] = S.part({ size = Vector3.new(0.5, 0.5, 0.55), color = color, life = L })
		end
		h.thumb = S.part({ size = Vector3.new(0.5, 1.1, 0.5), color = color, life = L })
		h.cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 2.3, 2.3), color = CUFF, life = L })
		return h
	end

	local function pose(h, H, dt)
		for i = 1, 4 do
			h.len[i] = h.len[i] + (LEN[h.shape][i] - h.len[i]) * math.min(1, dt * 14)
			h.tilt[i] = h.tilt[i] + (TILT[h.shape][i] - h.tilt[i]) * math.min(1, dt * 14)
			h.f[i].Size = Vector3.new(0.5, h.len[i], 0.55)
			h.f[i].CFrame = H * CFrame.new(-0.82 + (i - 1) * 0.55, 1.1, 0) * CFrame.Angles(0, 0, h.tilt[i]) * CFrame.new(0, h.len[i] / 2, 0)
		end
		h.palm.CFrame = H
		h.thumb.CFrame = H * CFrame.new(1.25, 0.1, -0.2) * CFrame.Angles(0, 0, -0.5)
		h.cuff.CFrame = H * CFrame.new(0, -1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
	end

	local function duel(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SKIN
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.8
		local me, rv = hand(cS, L), hand(cG, L)
		local rival = math.random(3)
		local mine = BEAT[rival]
		local st = { bob = 0, rise = 0, go = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and me.palm.Parent) then
				return false
			end
			local y = -4 * (1 - st.rise) + st.bob
			local Hr = CFrame.lookAt(P - side * 3.2 + UP * (4 + y), P + UP * (4 + y))
			local Hm0 = CFrame.lookAt(P + side * 3.2 + UP * (4 + y), P + UP * (4 + y))
			local Hm = Hm0
			if st.go > 0 then
				local g = st.go
				if mine == 1 then
					Hm = CFrame.new(Hm0.Position:Lerp(P + UP * (6.5 - 3.5 * g * g), math.min(1, g * 2))) * (Hm0 - Hm0.Position) * CFrame.Angles(math.pi * math.min(1, g * 2), 0, 0)
				elseif mine == 2 then
					-- mano piatta a palmo in giu', dita verso il nemico
					local pos = Hm0.Position:Lerp(P - d * 1.5 + UP * (6 - 3 * g * g), math.min(1, g * 2))
					Hm = CFrame.fromMatrix(pos, side, d)
				else
					Hm = Hm0 * CFrame.new(0, 0, -1.5 * g) * CFrame.Angles(0, 0, 1.4 * g)
				end
			end
			pose(rv, Hr, dt)
			pose(me, Hm, dt)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 3.8, 1.5, c)
		for i = 1, 3 do
			G.after(0.2 + (i - 1) * 0.3, function()
				S.anim(0.28, function(a)
					st.bob = math.sin(a * math.pi) * 1.2
				end)
				S.show("label", P + UP * (8 + i * 0.3), { tx = NAMES[i] .. "!", c = cS, size = 0.7 + i * 0.12 })
			end, "morra conta")
		end
		S.seq({
			{ 1.1, function()
				me.shape = mine
				rv.shape = rival
				S.say(P + side * 3.2 + UP * 9, NAMES[mine] .. "! VINCO IO!", cS, 0.9)
				S.say(P - side * 3.2 + UP * 8, "NOOO!", cG, 0.7)
				S.anim(0.4, function(a)
					st.go = a
				end)
			end },
			{ 1.55, function()
				if not u.alive then
					return
				end
				if mine == 1 then
					S.show("label", P + UP * 7, { tx = "BONK!", c = cS, size = 1.4 })
					S.fx("thud", { pos = P, r = 3.5 })
					S.hit(u, P, 3.8, 9 * k, { knock = 6, stun = 1, fx = item.fx, bag = bag })
				elseif mine == 2 then
					S.show("label", P + UP * 7, { tx = "PAT!", c = cS, size = 1.3 })
					local _, list = S.hit(u, P, 3.8, 7 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.4)
					end
				else
					S.show("label", P + UP * 7, { tx = "TIC!", c = cS, size = 1.3 })
					S.show("sparkle", P + UP * 3, { c = cS, n = 6, r = 2 })
					S.hit(u, P + side * 2, 4.5, 7 * k, { knock = 38, up = 10, fx = item.fx, bag = bag })
				end
			end },
			{ 2.1, function()
				st.on = false
				for _, h in ipairs({ me, rv }) do
					S.fade(h.palm, 0.4)
					S.fade(h.thumb, 0.4)
					S.fade(h.cuff, 0.4)
					for i = 1, 4 do
						S.fade(h.f[i], 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			G.after(0.1, function()
				duel(ps, item)
			end, "sasso_carta_forbice")
		end,
	}
end
