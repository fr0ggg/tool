-- BIBITA (stella R, shoot): le bolle frizzanti che rimbalzano dappertutto restano. Al primo colpo e poi ogni
-- cinque, vicino al nemico cade una LATTINA gigante che trema da sola: "SHAKE! SHAKE!" e sale la barra della
-- PRESSIONE (il cerchio e' l'avviso). "PSSSHH!": la linguetta salta, la lattina cade di fianco e gira come una
-- trottola impazzita, con il getto di bibita che spazza tutto in tondo. Alla fine fa un saltello: "TOC!", vuota.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 40, 50)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local FIZZ = Color3.fromRGB(255, 235, 200)
	local JET = 8

	local function spinCan(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.lattinaT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cS = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, FIZZ)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(S.ground(G.pos(u)), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local C = P - d * 4
		local L = 3.3
		local body = S.part({ shape = "Cylinder", size = Vector3.new(3.6, 2.4, 2.4), color = cR, mat = "Metal", life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2), color = cS, mat = "Metal", life = L })
		local tab = S.part({ size = Vector3.new(0.15, 0.8, 0.5), color = cS, mat = "Metal", life = L })
		local spray = S.part({ size = Vector3.new(0.7, 0.7, JET), color = c, transp = 1, life = L })
		local foam = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = c, transp = 1, life = L })
		-- y = quota, lie = 0 in piedi / 1 di fianco, yaw = rotazione, shake = tremolio, jet = getto acceso
		local st = { y = 14, lie = 0, yaw = 0, shake = 0, jet = false, pop = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local jig = Vector3.new(math.sin(t * 53), 0, math.cos(t * 47)) * st.shake
			local p = C + UP * (st.y + 1.2) + jig
			local cf = CFrame.new(p) * CFrame.Angles(0, st.yaw, 0) * CFrame.Angles(0, 0, math.pi / 2 * (1 - st.lie))
			body.CFrame = cf
			lid.CFrame = cf * CFrame.new(1.9, 0, 0)
			tab.CFrame = cf * CFrame.new(2.1 + st.pop, 0.5, 0) * CFrame.Angles(0, 0, st.pop * 3)
			local ax = Vector3.new(math.cos(st.yaw), 0, -math.sin(st.yaw))
			spray.Transparency = st.jet and 0.25 or 1
			foam.Transparency = st.jet and 0.2 or 1
			local a = p + ax * 2
			spray.CFrame = CFrame.lookAt(a + ax * JET / 2, a + ax * JET)
			foam.CFrame = CFrame.new(a + ax * JET + UP * math.sin(t * 20) * 0.3)
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = 14 * (1 - a * a)
		end)
		S.warn(C, JET + 2, 1.15, c)
		S.seq({
			{ 0.35, function()
				S.shake(C, 0.6)
				S.say(C + UP * 5, "SHAKE! SHAKE!", cR, 0.8)
				S.show("meter", C + UP * 3, { tx = "PRESSIONE", c = cR, c2 = c, dur = 0.7 })
				S.anim(0.75, function(a)
					st.shake = 0.15 + 0.35 * a
				end)
			end },
			{ 1.15, function()
				st.shake = 0
				S.show("label", C + UP * 6, { tx = "PSSSHH!", c = c, size = 1.3 })
				S.anim(0.15, function(a)
					st.lie = a
					st.pop = a * 1.5
				end)
				st.jet = true
				local seen, last = {}, 0
				S.anim(1.2, function(a)
					st.yaw = a * math.pi * 6
					local ax = Vector3.new(math.cos(st.yaw), 0, -math.sin(st.yaw))
					local turn = math.floor(a * 3)
					if turn ~= last then
						last = turn
						seen = {}
					end
					if u.alive then
						local hits = S.sweep(u, C + ax * 2 + UP, C + ax * (JET + 2) + UP, 1.4, 4 * k, { knock = 9, fx = item.fx, bag = bag }, seen)
						if #hits > 0 then
							S.show("label", G.pos(hits[1]) + UP * 4, { tx = "SPLASH!", c = c, size = 0.8 })
						end
					end
				end, function()
					st.jet = false
				end)
			end },
			{ 2.45, function()
				S.anim(0.4, function(a)
					st.y = 3 * math.sin(a * math.pi)
					st.lie = 1 - a
				end)
				S.say(C + UP * 5, "TOC!", cS, 0.5)
			end },
			{ 3.0, function()
				for _, p in ipairs({ body, lid, tab }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.lattinaT or 0) then
				return
			end
			spinCan(ps, item, w)
		end,
	}
end
