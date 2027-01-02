-- BEATBOX (stella I, aura): l'onda di bassi fatta con la bocca resta. In piu' sotto il nemico si accende
-- un tappeto di quattro PAD luminosi, come quelli per fare le basi. Tu fai il ritmo con la bocca e i pad
-- si accendono a tempo: "BUM" (il pad si illumina, poi schiaccia), "TSS" (scintille leggere), "BUM", "TSS"...
-- Al quarto battito arriva il DROP: tutti i pad lampeggiano insieme, "BUM-CIA!", e il nemico salta in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(170, 70, 255)
	local DARK = Color3.fromRGB(30, 25, 40)
	local BEAT = 0.4
	local OFF = { Vector3.new(-1, 0, -1), Vector3.new(1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1) }

	local function groove(ps, item)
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
		local c1 = item.colors[1] or PURPLE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local half = 2.4 * math.clamp(item.size or 1, 0.9, 1.4)
		-- il tappeto: base scura + 4 pad
		local mat = S.part({ size = Vector3.new(half * 4.4, 0.25, half * 4.4), cf = CFrame.new(P + UP * 0.12), color = item.colors[2] or DARK, life = 3.6 })
		local pads = {}
		for i = 1, 4 do
			local p = S.part({ size = Vector3.new(half * 1.8, 0.35, half * 1.8), cf = CFrame.new(P + OFF[i] * half + UP * 0.3), color = c1, transp = 0.5, life = 3.6 })
			pads[i] = { p = p, pos = P + OFF[i] * half }
		end
		S.fx("spawn", { c = c, pos = P, r = half * 2 })
		S.say(u.model, "UN, DUE... BUM TSS!", c, 0.9)
		local function light(i, on)
			local pd = pads[i].p
			if pd.Parent then
				pd.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic
				pd.Transparency = on and 0.1 or 0.5
			end
		end
		local function press(i)
			local pd = pads[i].p
			S.anim(0.2, function(a)
				if pd.Parent then
					pd.CFrame = CFrame.new(pads[i].pos + UP * (0.3 - 0.2 * math.sin(a * math.pi)))
				end
			end, function()
				light(i, false)
			end)
		end
		-- quattro battiti: i pad "BUM" si accendono un battito e mezzo prima di schiacciare
		local steps = {}
		for b = 1, 4 do
			local i = b
			local t0 = 0.3 + (b - 1) * BEAT
			local kick = (b % 2 == 1)
			steps[#steps + 1] = { t0, function()
				if not u.alive then
					return
				end
				light(i, true)
				if kick then
					S.warn(pads[i].pos, half * 1.6, 0.6, c)
				end
			end }
			steps[#steps + 1] = { t0 + 0.6, function()
				if not u.alive then
					return
				end
				press(i)
				if kick then
					S.show("label", pads[i].pos + UP * 5, { tx = "BUM", c = c, size = 1 })
					S.show("ring", pads[i].pos + UP * 0.5, { c = c, r = half * 1.6 })
					S.hit(u, pads[i].pos, half * 1.6, 4 * k, { knock = 8, fx = item.fx, bag = bag })
				else
					S.show("label", pads[i].pos + UP * 4, { tx = "TSS", c = Color3.new(1, 1, 1), size = 0.7 })
					S.show("sparkle", pads[i].pos + UP, { c = c, n = 5 })
				end
			end }
		end
		-- il DROP
		steps[#steps + 1] = { 2.0, function()
			if not u.alive then
				return
			end
			for i = 1, 4 do
				light(i, true)
			end
			S.warn(P, half * 2.2, 0.7, c)
			S.show("count", P + UP * 6, { n = 2, tx = "DROP!", c = c })
		end }
		steps[#steps + 1] = { 2.7, function()
			if not u.alive then
				return
			end
			for i = 1, 4 do
				press(i)
			end
			S.show("label", P + UP * 7, { tx = "BUM-CIA!", c = c, size = 1.4 })
			S.fx("nova", { c = c, pos = P + UP, r = half * 2.4, big = true })
			S.shake(P, 0.8)
			S.hit(u, P, half * 2.2, 8 * k, { knock = 14, up = 32, fx = item.fx, bag = bag })
		end }
		steps[#steps + 1] = { 3.1, function()
			S.fade(mat, 0.4)
			for i = 1, 4 do
				S.fade(pads[i].p, 0.4)
			end
		end }
		S.seq(steps)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			groove(ps, item)
		end,
	}
end
