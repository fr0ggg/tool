-- RISATA CONTAGIOSA (stella M, aura): la nuvola di risate che fa rotolare per terra resta. In piu' la tua
-- risata prende forma: dalla bocca saltano fuori delle LETTERE "HA" che rimbalzano fino al nemico, prima una
-- e poi due ("HA HA!"), ognuna sul suo cerchio. Poi la risata contagia perfino l'alfabeto: una H GIGANTE con
-- gli occhietti si mette a camminare sulle sue due gambe, "HA! HA! HA!" a ogni passo, fino a lui, e con
-- l'ultimo saltello gli pesta il posto (il cerchio avvisa): "HAAA!", e lui resta confuso dal ridere.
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

		-- la H gigante: due gambe, la stanghetta in mezzo e due occhietti
		local cH = cP
		local legL = S.part({ size = Vector3.new(0.9, 5, 0.9), color = cH, life = 3.4, transp = 1 })
		local legR = S.part({ size = Vector3.new(0.9, 5, 0.9), color = cH, life = 3.4, transp = 1 })
		local bar = S.part({ size = Vector3.new(2.4, 0.9, 0.8), color = cH, life = 3.4, transp = 1 })
		local eyes = {}
		for j = 1, 2 do
			eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = Color3.fromRGB(30, 30, 40), life = 3.4, transp = 1 })
		end
		local hp = { on = false, pos = G.pos(u) + d * 2, ph = 0, sw = 0, y = 0, tilt = 0 }
		S.loop(function()
			if not legL.Parent then
				return false
			end
			if not hp.on then
				return true
			end
			local base = S.ground(hp.pos) + UP * hp.y
			local cf = CFrame.lookAt(base, base - d) * CFrame.Angles(0, 0, hp.tilt)
			local a = math.sin(hp.ph) * hp.sw
			legL.CFrame = cf * CFrame.new(-1.3, 2.5 + math.max(0, a) * 0.8, a * 1.2)
			legR.CFrame = cf * CFrame.new(1.3, 2.5 + math.max(0, -a) * 0.8, -a * 1.2)
			bar.CFrame = cf * CFrame.new(0, 2.8, 0)
			eyes[1].CFrame = cf * CFrame.new(-0.45, 2.85, -0.45)
			eyes[2].CFrame = cf * CFrame.new(0.45, 2.85, -0.45)
			return true
		end, 3.6)
		local Hparts = { legL, legR, bar, eyes[1], eyes[2] }
		local start = G.pos(u) + d * 2
		local stop = P - d * 3.5
		S.seq({
			{ 1.3, function()
				if not u.alive then
					return
				end
				hp.on = true
				for j = 1, #Hparts do
					Hparts[j].Transparency = 0
				end
				S.say(u.model, "ANCHE LA H RIDE!", cP, 0.7)
				hp.sw = 1
				-- tre passi: la H ondeggia di qua e di la' e a ogni passo ride
				S.anim(1.2, function(a)
					hp.pos = start:Lerp(stop, a)
					hp.ph = a * math.pi * 3
					hp.tilt = math.sin(hp.ph) * 0.18
				end)
				for s = 1, 3 do
					G.after((s - 0.5) * 0.4, function()
						if not u.alive then
							return
						end
						local q = S.ground(start:Lerp(stop, (s - 0.5) / 3))
						S.show("label", q + UP * 7, { tx = "HA!", c = cY, size = 0.7 + s * 0.1 })
						S.fx("thud", { pos = q, r = 1.5 })
					end, "risata passo")
				end
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.warn(P, 3.8, 0.85, c)
			end },
			{ 2.5, function()
				if not u.alive then
					return
				end
				-- l'ultimo saltello: su in alto e giu' sul suo posto
				hp.sw = 0
				hp.tilt = 0
				S.anim(0.35, function(a)
					hp.pos = stop:Lerp(P, a)
					hp.y = 6 * 4 * a * (1 - a)
				end)
			end },
			{ 2.85, function()
				if not u.alive then
					return
				end
				hp.y = 0
				S.show("label", P + UP * 7, { tx = "HAAA!", c = cP, size = 1.4 })
				S.show("glyphs", P + UP * 3, { tx = "HA", c = cY, n = 6, mode = "rise" })
				S.shake(P, 0.5)
				local _, list = S.hit(u, P, 3.8, 9 * k, { knock = 20, up = 8, fx = item.fx, bag = bag })
				for n = 1, #(list or {}) do
					S.status(list[n].u, "confuse", 1.8, 1, u)
				end
			end },
			{ 3.1, function()
				for j = 1, #Hparts do
					S.fade(Hparts[j], 0.3)
				end
				for j = 1, #all do
					if all[j].Parent then
						S.fade(all[j], 0.3)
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
