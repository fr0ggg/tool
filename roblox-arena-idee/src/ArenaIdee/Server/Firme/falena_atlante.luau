-- FALENA ATLANTE (stella R, shield): le ali enormi aperte davanti a te come uno scudo restano. In piu' davanti
-- al nemico si posa una falena atlante gigante, e le punte delle sue ali si arricciano in due PUPAZZI con gli
-- occhi a bottone (proprio come le vere falene atlante, che hanno le punte delle ali a forma di testolina):
-- "SSS! SIAMO SERPENTI!". Fanno teatrino: TOC! di qua, TOC! di la' (cerchi d'avviso), poi litigano, "SEI TU
-- IL SERPENTE!" "NO, TU!", e finiscono per dargli una testata insieme: "CLAP!". "...SIAMO SOLO ALI."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RUST = Color3.fromRGB(180, 80, 40)
	local BEIGE = Color3.fromRGB(235, 205, 150)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLACK = Color3.fromRGB(20, 20, 20)

	local function puppets(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RUST
		local cB = item.colors[2] or BEIGE
		local c = G.fxColor(item.fx, cR)
		local L = 3.6
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = P - d * 4.5 + UP * 4
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.1, 1.1), color = cR, mat = "Fabric", life = L })
		local wings, heads, eyes, pupils = {}, {}, {}, {}
		for i = 1, 2 do
			wings[i] = S.part({ size = Vector3.new(5, 0.2, 3.6), color = cR, mat = "Fabric", life = L })
			heads[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cB, mat = "Fabric", life = L })
			for j = 1, 2 do
				eyes[#eyes + 1] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = WHITE, life = L })
				pupils[#pupils + 1] = S.part({ shape = "Ball", size = Vector3.new(0.28, 0.28, 0.28), color = BLACK, life = L })
			end
		end
		-- y = quota della falena, flap = battito, hp = dove sono le testoline (0 = in punta d'ala, 1 = sul nemico)
		local st = { y = 12, flap = 0, hp = { 0, 0 }, P = P }
		S.loop(function(dt, t)
			if not (body.Parent and u.alive) then
				return false
			end
			if e.alive then
				st.P = S.ground(G.pos(e))
			end
			local m = M + UP * st.y
			local cf = CFrame.lookAt(m, m + d)
			body.CFrame = cf * CFrame.Angles(0, math.pi / 2, 0)
			local fl = math.sin(t * 6) * 0.25 + st.flap
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local wc = cf * CFrame.Angles(0, 0, -s * fl) * CFrame.new(s * 3, 0, 0)
				wings[i].CFrame = wc
				local tip = (wc * CFrame.new(s * 2.6, 0.3, -1.6)).Position
				local tgt = st.P + UP * 2.5 - side * (s * 0.9)
				local hpos = tip:Lerp(tgt, st.hp[i]) + UP * math.sin(st.hp[i] * math.pi) * 1.5
				local look = (i == 1) and side or -side
				local hcf = CFrame.lookAt(hpos, hpos + (d + look * 0.6).Unit)
				heads[i].CFrame = hcf
				for j = 1, 2 do
					local n = (i - 1) * 2 + j
					local ex = (j == 1) and -0.35 or 0.35
					eyes[n].CFrame = hcf * CFrame.new(ex, 0.35, -0.6)
					pupils[n].CFrame = hcf * CFrame.new(ex + math.sin(t * 3) * 0.06, 0.35, -0.85)
				end
			end
			return true
		end, L)
		S.anim(0.5, function(a)
			st.y = 12 * (1 - S.ease.out(a))
		end)
		G.after(0.4, function()
			S.say(heads[1], "SSS!", cB, 0.5)
			S.say(heads[2], "SIAMO SERPENTI!", cB, 0.6)
		end, "falena sss")
		-- teatrino: una testolina per volta
		local lock = P
		local function bonk(i, tw, th)
			G.after(tw, function()
				if not u.alive then
					return
				end
				lock = st.P
				S.warn(lock, 2.8, th - tw, c)
			end, "falena avviso")
			G.after(th, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.hp[i] = a
				end, function()
					S.show("label", lock + UP * 5, { tx = "TOC!", c = cB, size = 0.9 })
					S.hit(u, lock, 2.8, 3 * k, { knock = 8, fx = item.fx, bag = bag })
					S.anim(0.25, function(a)
						st.hp[i] = 1 - a
					end)
				end)
			end, "falena toc")
		end
		bonk(1, 0.55, 1.1)
		bonk(2, 1.0, 1.55)
		G.after(1.95, function()
			if not u.alive then
				return
			end
			S.say(heads[1], "SEI TU IL SERPENTE!", cB, 0.5)
			lock = st.P
			S.warn(lock, 3.4, 0.7, c)
		end, "falena litigio")
		G.after(2.2, function()
			S.say(heads[2], "NO, TU!", cB, 0.4)
		end, "falena litigio2")
		G.after(2.65, function()
			if not u.alive then
				return
			end
			st.flap = 0.5
			S.anim(0.2, function(a)
				st.hp[1] = a
				st.hp[2] = a
			end, function()
				S.show("label", lock + UP * 5.5, { tx = "CLAP!", c = cR, size = 1.3 })
				S.fx("pulse", { c = cB, pos = lock + UP * 2, r = 3.4 })
				S.hit(u, lock, 3.4, 7 * k, { knock = 26, up = 6, stun = 0.5, fx = item.fx, bag = bag })
				S.anim(0.3, function(a)
					st.hp[1] = 1 - a
					st.hp[2] = 1 - a
					st.flap = 0.5 * (1 - a)
				end)
			end)
		end, "falena clap")
		G.after(3.2, function()
			S.say(body, "...SIAMO SOLO ALI.", cR, 0.5)
			for _, p in ipairs({ body, wings[1], wings[2], heads[1], heads[2] }) do
				S.fade(p, 0.35)
			end
			for n = 1, 4 do
				S.fade(eyes[n], 0.35)
				S.fade(pupils[n], 0.35)
			end
		end, "falena via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				puppets(ps, item)
			end, "falena_atlante")
		end,
	}
end
