-- SQUADRA DA FALEGNAME (stella Q, melee): i due colpi ad angolo retto restano. Al primo colpo e poi ogni
-- quarto accanto al nemico si pianta una squadra di ferro gigante e lo controlla: trema, "MMH...",
-- "STORTO!". Allora lo raddrizza: prima una spinta di lato, "TAC!", poi la squadra gira di 90 gradi,
-- "90°!", e lo spinge dritto in avanti, "TOC!" (ogni colpo ha il suo cerchio). Alla fine: "A SQUADRA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BLACK = Color3.fromRGB(30, 30, 35)

	local function square(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.squadraT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SILVER
		local cK = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local life = 2.9
		local long = S.part({ size = Vector3.new(0.3, 9, 1.2), color = cS, mat = "Metal", life = life })
		local short = S.part({ size = Vector3.new(0.3, 1.2, 5.5), color = cS, mat = "Metal", life = life })
		local marks = {}
		for i = 1, 4 do
			marks[i] = S.part({ size = Vector3.new(0.34, 0.12, 0.6), color = cK, life = life })
		end
		-- corner = angolo della squadra, cf0 = orientamento (dove guarda il braccio corto)
		local st = { corner = P + side * 4 + UP * 14, face = -side, roll = 0, wob = 0 }
		S.loop(function(dt, t)
			if not long.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.corner, st.corner + st.face) * CFrame.Angles(0, 0, st.roll + math.sin(t * 25) * st.wob)
			long.CFrame = cf * CFrame.new(0, 4.5, 0)
			short.CFrame = cf * CFrame.new(0, 0.6, -2.75)
			for i = 1, 4 do
				marks[i].CFrame = cf * CFrame.new(0, 1.5 + i * 1.6, -0.3)
			end
			return true
		end, life)
		S.say(u.model, "VEDIAMO SE E' DRITTO...", cS, 0.7)
		local c0 = st.corner
		S.anim(0.3, function(a)
			st.corner = c0:Lerp(P + side * 4, S.ease.out(a))
		end, function()
			S.fx("thud", { pos = P + side * 4, r = 1.2 })
			st.wob = 0.06
			S.say(long, "MMH...", cK, 0.4)
		end)
		local P2
		S.seq({
			{ 0.55, function()
				if not (u.alive and long.Parent) then
					return
				end
				st.wob = 0
				S.show("label", P + UP * 7, { tx = "STORTO!", c = Color3.fromRGB(240, 70, 60), size = 1 })
				S.warn(P, 3.2, 0.6, c)
				local a0 = st.corner
				S.anim(0.25, function(a)
					st.corner = a0:Lerp(P - side * 5 + UP * 2, a)
					st.face = side
					st.roll = -math.pi / 2 * a
				end)
			end },
			{ 1.15, function()
				if not (u.alive and long.Parent) then
					return
				end
				local a0 = st.corner
				S.anim(0.1, function(a)
					st.corner = a0:Lerp(P - side * 1.6 + UP * 2, a)
				end)
				S.show("label", P + UP * 6, { tx = "TAC!", c = cS, size = 1 })
				S.hit(u, P - side * 1, 3.5, 4 * k, { knock = 22, stun = 0.4, fx = item.fx, bag = bag })
				P2 = S.ground(e.alive and G.pos(e) or (P + side * 3))
				S.warn(P2, 3.2, 0.6, c)
			end },
			{ 1.3, function()
				if not (u.alive and long.Parent and P2) then
					return
				end
				S.show("label", P2 + UP * 8, { tx = "90°!", c = cK, size = 0.9 })
				local a0 = st.corner
				local f0 = st.face
				S.anim(0.3, function(a)
					st.corner = a0:Lerp(P2 - d * 5 + UP * 2, a)
					st.face = f0:Lerp(d, a)
					if st.face.Magnitude < 0.05 then
						st.face = d
					end
				end)
			end },
			{ 1.75, function()
				if not (u.alive and long.Parent and P2) then
					return
				end
				local a0 = st.corner
				S.anim(0.1, function(a)
					st.corner = a0:Lerp(P2 - d * 1.6 + UP * 2, a)
				end)
				S.show("label", P2 + UP * 6, { tx = "TOC!", c = cS, size = 1.1 })
				S.hit(u, P2 - d * 1, 3.5, 7 * k, { knock = 26, up = 8, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 2.1, function()
				if not long.Parent then
					return
				end
				st.roll = 0
				S.say(long, "A SQUADRA!", cS, 0.6)
				S.show("sparkle", st.corner + UP * 4, { c = cS, c2 = cK, n = 8 })
			end },
			{ 2.5, function()
				S.fade(long, 0.3)
				S.fade(short, 0.3)
				for i = 1, 4 do
					S.fade(marks[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.squadraT or 0) then
				return
			end
			square(ps, item, w)
		end,
	}
end
