-- ALIENO GRIGIO (stella G, potere): l'aura che manda in tilt resta. In piu' sotto il nemico l'alieno
-- disegna i CERCHI NEL GRANO: un grande anello, tre righe e tre cerchietti si incidono a terra uno dopo
-- l'altro attorno a lui ("BIP... BIP...": e' l'avviso). Quando il disegno e' finito si accende tutto e
-- dal cielo cala un raggio: "CONTATTO!", chi sta nel disegno resta stordito e poi gira come una trottola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(140, 255, 120)
	local DARK = Color3.fromRGB(70, 110, 50)

	local function crop(ps, item)
		local u = ps.unit
		if not (u and u.alive) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, GREEN)
		local e = S.enemy(u, 60)
		local P = e and S.ground(G.pos(e)) or S.front(u, 16, ps.aim)
		local R = 6.5 * math.clamp(item.size or 1, 0.9, 1.3)
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		S.say(u.model, "BIP... BIP...", c, 1)
		S.warn(P, R, 1.1, c)
		-- il disegno: pezzi piatti che compaiono uno alla volta
		local pieces = {}
		local function add(size, cf, col, shape)
			local p = S.part({ shape = shape, size = size, cf = cf, color = col, transp = 1, life = 2.6 })
			pieces[#pieces + 1] = p
			return p
		end
		add(Vector3.new(0.1, R * 2, R * 2), CFrame.new(P + UP * 0.08) * flat, c, "Cylinder")
		add(Vector3.new(0.12, R * 1.7, R * 1.7), CFrame.new(P + UP * 0.1) * flat, DARK, "Cylinder")
		for i = 1, 3 do
			local a = i * math.pi * 2 / 3
			local dir = Vector3.new(math.cos(a), 0, math.sin(a))
			add(Vector3.new(0.5, 0.12, R * 1.6), CFrame.lookAt(P + dir * (R * 0.8) + UP * 0.14, P + dir * R * 2 + UP * 0.14), c)
			add(Vector3.new(0.12, 2.4, 2.4), CFrame.new(P + dir * (R * 1.6) + UP * 0.12) * flat, c, "Cylinder")
		end
		for i = 1, #pieces do
			G.after(0.12 * (i - 1), function()
				local p = pieces[i]
				if p.Parent then
					p.Transparency = 0.3
					S.show("sparkle", p.Position, { c = c, n = 3 })
				end
			end, "cerchi nel grano")
		end
		S.seq({
			{ 1.1, function()
				if not u.alive then
					return
				end
				for i = 1, #pieces do
					if pieces[i].Parent then
						pieces[i].Material = Enum.Material.Neon
					end
				end
				S.fx("line", { big = true, c = c, from = P + UP * 45, to = P, w = R })
				S.show("spot", P, { c = c, r = R, dur = 0.7 })
				S.show("label", P + UP * 7, { tx = "CONTATTO!", c = c, size = 1.3 })
				local _, list = S.hit(u, P, R, 9 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
				for j = 1, #(list or {}) do
					local tgt = list[j].u
					G.after(0.6, function()
						S.status(tgt, "confuse", 1.5, 1, u)
						S.show("glyphs", tgt, { tx = "?!", c = c, mode = "spin", dur = 1.5 })
					end, "alieno trottola")
				end
				-- il disegno gira e sparisce
				local rel = {}
				for i = 1, #pieces do
					rel[i] = CFrame.new(-P) * pieces[i].CFrame
				end
				S.anim(1.2, function(a)
					local rot = CFrame.new(P) * CFrame.Angles(0, a * a * 5, 0)
					for i = 1, #pieces do
						local p = pieces[i]
						if p.Parent then
							p.CFrame = rot * rel[i]
							p.Transparency = 0.3 + 0.7 * a
						end
					end
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			crop(ps, item)
		end,
	}
end
