-- NUDIBRANCO (stella I, aura): la pozza tossica resta. In piu' la lumachina di mare ti scende accanto e fa
-- vedere il suo trucco: sulla schiena ha otto ciuffetti colorati dove tiene i PUNGIGLIONI RUBATI alle
-- meduse. Si accendono uno alla volta ("GNAM... CARICA!"), poi schizzano in aria e si piantano a terra in
-- cerchio attorno al nemico, lampeggiando fucsia e arancio come un cartello "PERICOLO!" (l'avviso).
-- "ZZAP!": tutti e otto scaricano insieme verso il centro e lo pungono col veleno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCSIA = Color3.fromRGB(255, 60, 200)
	local ORANGE = Color3.fromRGB(255, 150, 30)
	local N = 8
	local R = 4.5

	local function run(ps, item)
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
		local c1 = item.colors[1] or FUCSIA
		local c2 = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, c1)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local home = S.ground(G.pos(u) + side * 3)
		local slug = S.model(item, { height = 1.6 })
		S.remove(slug, 3.2)
		S.place(slug, S.face(home, d))
		S.grow(slug, 0.3, 1, 0.3)
		S.say(slug, "GNAM... CARICA!", c1, 0.9)
		-- gli otto ciuffi sulla schiena, in due file
		local cer = {}
		for i = 1, N do
			local row = (i % 2 == 0) and 0.5 or -0.5
			local along = -1 + math.floor((i - 1) / 2) * 0.7
			local p = home + side * row + d * along + UP * 2
			cer[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.3, 0.4, 0.4), color = (i % 2 == 0) and c2 or c1, transp = 0.7, life = 3,
				cf = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		for i = 1, N do
			G.after(0.05 + i * 0.07, function()
				if cer[i].Parent then
					cer[i].Transparency = 0
					cer[i].Material = Enum.Material.Neon
				end
			end, "nudibranco ciuffo")
		end
		local spots = {}
		for i = 1, N do
			spots[i] = S.ground(P + CFrame.Angles(0, i / N * math.pi * 2, 0):VectorToWorldSpace(d) * R) + UP * 0.6
		end
		S.seq({
			-- i ciuffi volano e si piantano in cerchio
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.warn(P, R, 1.0, c)
				for i = 1, N do
					local p = cer[i]
					if p.Parent then
						S.anim(0.45, function(a)
							if p.Parent then
								local q = (home + UP * 2):Lerp(spots[i], a) + UP * (6 * 4 * a * (1 - a))
								p.CFrame = CFrame.new(q) * CFrame.Angles(a * 6, 0, math.pi / 2 + a * 3)
							end
						end, function()
							if p.Parent then
								p.CFrame = CFrame.new(spots[i]) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
					end
				end
			end },
			-- PERICOLO: lampeggiano a colori d'allarme
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PERICOLO!", c = c2, size = 1 })
				S.anim(0.5, function(a)
					local on = math.floor(a * 8) % 2 == 0
					for i = 1, N do
						if cer[i].Parent then
							cer[i].Color = ((i % 2 == 0) == on) and c1 or c2
						end
					end
				end)
			end },
			-- ZZAP: scarica tutti insieme verso il centro
			{ 1.78, function()
				if not u.alive then
					return
				end
				for i = 1, N do
					if cer[i].Parent then
						S.fx("line", { c = c, from = spots[i] + UP * 0.6, to = P + UP * 2, w = 0.25 })
					end
				end
				S.show("label", P + UP * 5, { tx = "ZZAP!", c = c, size = 1.3 })
				S.fx("pulse", { c = c, pos = P + UP, r = R })
				S.hit(u, P, R, 9 * k, { knock = 10, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				for i = 1, N do
					if cer[i].Parent then
						S.fade(cer[i], 0.4)
					end
				end
				if slug.Parent then
					S.say(slug, "blep.", c1, 0.6)
					S.fade(slug, 0.6)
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
			run(ps, item)
		end,
	}
end
