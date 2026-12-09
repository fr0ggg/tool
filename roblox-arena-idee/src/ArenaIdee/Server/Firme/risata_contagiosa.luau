-- RISATA CONTAGIOSA (stella M, aura): la nuvola di risate che fa rotolare per terra resta. In piu' la tua
-- risata prende forma: dalla bocca saltano fuori delle LETTERE "HA" che rimbalzano fino al nemico, prima una
-- e poi due ("HA HA!"), ognuna sul suo cerchio. Poi ti scappa la risata lunga: dalla bocca si srotola una
-- LINGUA DI SUOCERA a strisce, "AHAHAHAH!", lunga fino a lui (la striscia avvisa), che lo colpisce: "BOP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local PINK = Color3.fromRGB(255, 120, 180)
	local NT = 10

	-- una scritta "HA" fatta di 6 blocchi: { parte, posizione rispetto al piede della scritta }
	local function makeHA(s, color, life)
		local bits = {}
		local function add(size, cf)
			bits[#bits + 1] = { S.part({ size = size * s, color = color, life = life }), cf }
		end
		add(Vector3.new(0.5, 3, 0.5), CFrame.new(-1.7 * s, 1.5 * s, 0))
		add(Vector3.new(0.5, 3, 0.5), CFrame.new(-0.5 * s, 1.5 * s, 0))
		add(Vector3.new(1.2, 0.45, 0.5), CFrame.new(-1.1 * s, 1.5 * s, 0))
		add(Vector3.new(0.5, 3.1, 0.5), CFrame.new(0.65 * s, 1.5 * s, 0) * CFrame.Angles(0, 0, -0.3))
		add(Vector3.new(0.5, 3.1, 0.5), CFrame.new(1.55 * s, 1.5 * s, 0) * CFrame.Angles(0, 0, 0.3))
		add(Vector3.new(0.9, 0.4, 0.5), CFrame.new(1.1 * s, 1.1 * s, 0))
		return bits
	end
	local function place(bits, cf)
		for i = 1, #bits do
			if bits[i][1].Parent then
				bits[i][1].CFrame = cf * bits[i][2]
			end
		end
	end

	local function laugh(ps, item)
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
		local cY = item.colors[1] or YELLOW
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local mouth = G.pos(u) + UP * 1.5
		local all = {}
		S.say(u.model, "AH... AH... AHAHAH!", cY, 0.8)
		local small = { { 0.1, { P }, "HA!" }, { 0.6, { P + side * 2.6, P - side * 2.6 }, "HA HA!" } }
		for w = 1, #small do
			local wave = small[w]
			G.after(wave[1], function()
				if not u.alive then
					return
				end
				for j = 1, #wave[2] do
					local to = S.ground(wave[2][j])
					local bits = makeHA(0.8, (j == 2) and cP or cY, 2.6)
					for b = 1, #bits do
						all[#all + 1] = bits[b][1]
					end
					S.warn(to, 3, 0.7, c)
					S.anim(0.7, function(a)
						local p = mouth:Lerp(to, a) + UP * (24 * a * (1 - a))
						place(bits, S.face(p, -d) * CFrame.Angles(0, (1 - a) * 6, 0))
					end, function()
						if not u.alive then
							return
						end
						S.show("label", to + UP * 5, { tx = wave[3], c = cY, size = 0.9 })
						S.fx("pop", { c = cY, pos = to + UP, r = 2 })
						S.hit(u, to, 3, 3 * k, { knock = 6, up = 4, fx = item.fx, bag = bag })
					end)
				end
			end, "risata ondata")
		end
		-- la lingua di suocera: NT tubetti a strisce, arrotolati a spirale che si stendono verso il nemico
		local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(mouth.X, 0, mouth.Z)).Magnitude
		local seg = math.clamp((dist - 0.5) / NT, 0.8, 4)
		local tube = {}
		local st = { f = 0, on = false }
		G.after(1.4, function()
			if not u.alive then
				return
			end
			for i = 1, NT do
				tube[i] = S.part({ shape = "Cylinder", size = Vector3.new(seg + 0.1, 0.7, 0.7), color = (i % 2 == 0) and cP or cY, life = 2 })
			end
			tube[NT + 1] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cP, life = 2 })
			st.on = true
			S.say(u.model, "TRUUU...", cP, 0.6)
			local m = (mouth + P) / 2
			S.part({ size = Vector3.new(1.6, 0.1, dist), color = c, neon = true, transp = 0.55, life = 0.8, cf = CFrame.lookAt(Vector3.new(m.X, P.Y + 0.15, m.Z), Vector3.new(P.X, P.Y + 0.15, P.Z)) })
			S.warn(P, 3.5, 0.8, c)
		end, "risata lingua")
		S.loop(function()
			if not st.on then
				return u.alive
			end
			if not tube[1].Parent then
				return false
			end
			local p, ang = G.pos(u) + UP * 1.5, 0
			local curl = (1 - st.f) * 1.25
			for i = 1, NT do
				ang = ang + curl
				local dd = d * math.cos(ang) + UP * math.sin(ang)
				local q = p + dd * seg
				tube[i].CFrame = CFrame.lookAt((p + q) / 2, q) * CFrame.Angles(0, math.pi / 2, 0)
				p = q
			end
			tube[NT + 1].CFrame = CFrame.new(p)
			return true
		end, 3.6)
		S.seq({
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.f = a
				end)
				S.show("label", G.pos(u) + d * (dist / 2) + UP * 5, { tx = "AHAHAHAH!", c = cY, size = 1.2 })
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "BOP!", c = cP, size = 1.4 })
				S.show("glyphs", P + UP * 3, { tx = "HA", c = cY, n = 6, mode = "rise" })
				local _, list = S.hit(u, P, 3.5, 9 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 1.8, 1, u)
				end
				S.anim(0.4, function(a)
					st.f = 1 - a
				end)
			end },
			{ 3, function()
				for i = 1, #tube do
					S.fade(tube[i], 0.3)
				end
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.3)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				laugh(ps, item)
			end, "risata contagiosa")
		end,
	}
end
