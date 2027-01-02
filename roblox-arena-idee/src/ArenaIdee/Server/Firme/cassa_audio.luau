-- CASSA AUDIO (stella R, force): i bassi a tutto volume che spazzano via restano. Al primo colpo (poi ogni 6
-- secondi) ai due lati del nemico cadono due casse gemelle e una voce annuncia la PROVA CANALI, come prima
-- di un concerto. "CANALE SINISTRO!": suona solo la cassa di sinistra e lo spinge a destra. "CANALE
-- DESTRO!": suona quella di destra e lo rispedisce indietro. "STEREO!": suonano tutte e due insieme e lo
-- schiacciano in mezzo, sparandolo in aria. Ogni volta il cerchio avvisa da che parte arriva.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 34)
	local GREY = Color3.fromRGB(80, 80, 90)
	local LEFT = Color3.fromRGB(80, 170, 255)
	local RIGHT = Color3.fromRGB(255, 90, 90)

	local function test(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or BLACK
		local cG = item.colors[2] or GREY
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 230, 120))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local spk = {}
		local spots = { P - side * 6, P + side * 6 }
		local cols = { LEFT, RIGHT }
		for i = 1, 2 do
			spk[i] = S.prop("appliance", "speaker", { cK, cG, cols[i] }, 3.5)
			S.remove(spk[i], L)
		end
		-- y: caduta dall'alto; pump[i]: la cassa che "spinge"
		local st = { y = 16, pump = { 0, 0 } }
		S.loop(function(dt, t)
			if not (spk[1].Parent or spk[2].Parent) then
				return false
			end
			for i = 1, 2 do
				if spk[i].Parent then
					local Q = S.ground(spots[i]) + UP * st.y
					local look = (i == 1) and side or -side
					S.place(spk[i], S.face(Q - look * 0.6 * st.pump[i], look) * CFrame.Angles(0.15 * st.pump[i], 0, 0))
				end
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = 16 * (1 - S.ease.bounce(a))
		end)
		S.say(P + UP * 9, "PROVA CANALI...", c, 0.8)
		local function blast(i, dmg, opts)
			S.anim(0.3, function(a)
				st.pump[i] = math.sin(a * math.pi)
			end)
			local look = (i == 1) and side or -side
			S.show("ring", spots[i] + UP * 2, { c = cols[i], r = 4 })
			S.fx("cone", { c = cols[i], dir = look, from = spots[i] + UP * 2, range = 9 })
			if u.alive then
				S.hit(u, P - look * 2, 4.5, dmg, opts)
			end
		end
		S.seq({
			{ 0.4, function()
				S.say(spk[1], "CANALE SINISTRO!", LEFT, 0.7)
				S.warn(P - side * 1.5, 4, 0.6, LEFT)
			end },
			{ 1.0, function()
				blast(1, 3 * k, { knock = 16, fx = item.fx, bag = bag })
				S.show("label", P + UP * 5, { tx = "BUM-->", c = LEFT, size = 0.9 })
				S.say(spk[2], "CANALE DESTRO!", RIGHT, 0.7)
				S.warn(P + side * 1.5, 4, 0.6, RIGHT)
			end },
			{ 1.6, function()
				blast(2, 3 * k, { knock = 16, fx = item.fx, bag = bag })
				S.show("label", P + UP * 5, { tx = "<--BUM", c = RIGHT, size = 0.9 })
				S.say(P + UP * 9, "STEREO!", c, 0.8)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.35, function()
				for i = 1, 2 do
					S.anim(0.35, function(a)
						st.pump[i] = math.sin(a * math.pi) * 1.5
					end)
					S.show("ring", spots[i] + UP * 2, { c = cols[i], r = 6 })
				end
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "STEREOOO!", c = c, size = 1.4 })
				S.fx("nova", { c = c, pos = P + UP, r = 4.5 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 7 * k, { knock = 0, up = 24, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 2.9, function()
				for i = 1, 2 do
					if spk[i].Parent then
						S.fade(spk[i], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.stereoT or 0) then
				return
			end
			w.stereoT = G.now() + 6
			G.after(0.1, function()
				test(ps, item, w)
			end, "cassa_audio")
		end,
	}
end
