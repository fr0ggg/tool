-- RISATA CONTAGIOSA (stella M, aura): la nuvola di risate che fa rotolare per terra resta. In piu' la tua
-- risata prende forma: dalla bocca saltano fuori delle LETTERE GIGANTI "HA" che rimbalzano fino al nemico.
-- Prima una ("HA!"), poi la risata contagia e ne arrivano due ai suoi lati ("HA HA!"), ognuna sul suo
-- cerchio. Alla fine una "HA" enorme si pianta dietro di lui, trema dal ridere "AHAHAHA!"... e gli crolla
-- addosso lunga distesa: "TONF!", e lui si rotola per terra dalle risate.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 220, 50)
	local PINK = Color3.fromRGB(255, 120, 180)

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
	local function fade(bits)
		for i = 1, #bits do
			if bits[i][1].Parent then
				S.fade(bits[i][1], 0.3)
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
		local mouth = G.pos(u) + UP * 4
		local made = {}
		-- una "HA" che salta dalla tua bocca fino a "to" e atterra in piedi, girata verso di te
		local function jump(bits, to, time, arc, done)
			S.anim(time, function(a)
				local p = mouth:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
				place(bits, S.face(p, -d) * CFrame.Angles(0, (1 - a) * 6, 0))
			end, done)
		end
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
					local bits = makeHA(0.8, (j == 2) and cP or cY, 3.6)
					made[#made + 1] = bits
					S.warn(to, 3, 0.7, c)
					jump(bits, to, 0.7, 6, function()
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
		-- la "HA" gigante: si pianta dietro di lui, ride, e gli cade addosso
		local Q = S.ground(P + d * 4)
		local big = makeHA(2, cY, 3.6)
		made[#made + 1] = big
		local st = { tip = 0, wob = 0, up = false }
		G.after(1.3, function()
			if not u.alive then
				return
			end
			jump(big, Q, 0.6, 9, function()
				st.up = true
				S.fx("thud", { pos = Q, r = 3 })
				S.show("bubble", Q + UP * 7, { tx = "AHAHAHA!", c = cY })
				S.warn(P + d * 1, 4.5, 0.8, c)
			end)
		end, "risata gigante")
		S.loop(function(dt, t)
			if not big[1][1].Parent then
				return false
			end
			if st.up then
				local cf = S.face(Q, -d) * CFrame.Angles(st.tip, 0, math.sin(t * 28) * 0.08 * st.wob)
				place(big, cf)
			end
			return true
		end, 3.6)
		S.seq({
			{ 1.9, function()
				st.wob = 1
			end },
			{ 2.5, function()
				st.wob = 0
				S.anim(0.2, function(a)
					st.tip = -a * a * math.pi / 2
				end)
			end },
			{ 2.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TONF!", c = cP, size = 1.4 })
				S.show("glyphs", P + UP * 3, { tx = "HA", c = cY, n = 6, mode = "rise" })
				S.shake(P, 0.7)
				local _, list = S.hit(u, P + d * 1, 4.5, 8 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 1.8, 1, u)
				end
			end },
			{ 3.2, function()
				for i = 1, #made do
					fade(made[i])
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
