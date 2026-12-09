-- BROCCOLO (stella D, potere): l'armatura normale "da albero" resta. Sopra la tua testa compare un
-- broccolone e attorno a te si accende un cerchio verde: i nemici vicini gridano "BLEAH!" e scappano
-- via disgustati. Tu invece lo mangi ("GNAM!"): ti spuntano due bicipiti verdi enormi. Poi il cerchio
-- si accende sotto il nemico piu' vicino, scatti verso di lui e PUGNO VERDE: per terra resta
-- un'impronta a forma di broccolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(80, 175, 60)
	local DARK = Color3.fromRGB(40, 110, 40)

	-- impronta a forma di broccolo (gambo + tre ciuffi) stampata per terra
	local function stamp(at, dir, c)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local ps = {}
		ps[1] = S.part({ size = Vector3.new(1.2, 0.12, 3), cf = S.face(at + UP * 0.06 - dir * 1.5, dir), color = DARK, life = 4 })
		local tufts = { at + dir * 1.2, at + dir * 0.6 + side * 1.6, at + dir * 0.6 - side * 1.6 }
		for i = 1, 3 do
			ps[#ps + 1] = S.part({ size = Vector3.new(0.14, 2.8, 2.8), shape = "Cylinder", cf = CFrame.new(tufts[i] + UP * 0.08) * flat, color = c, life = 4 })
		end
		G.after(2.5, function()
			for i = 1, #ps do
				if ps[i].Parent then
					S.fade(ps[i], 1.2)
				end
			end
		end, "broccolo")
	end

	local function feast(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or GREEN)
		local veg = S.model(item, { height = 2.6 })
		S.remove(veg, 2)
		S.say(u.model, "UN BROCCOLO!", c, 0.8)
		S.warn(S.ground(G.pos(u)), 16, 0.6, c)
		S.anim(0.6, function(a)
			if veg.Parent and u.root then
				S.place(veg, CFrame.new(G.pos(u) + UP * (4 + a)) * CFrame.Angles(0, a * 4, 0))
			end
		end)
		S.seq({
			-- i nemici vicini scappano disgustati (niente danni, solo una spinta)
			{ 0.6, function()
				if not (u.alive and u.root) then
					return
				end
				for _, e in ipairs(S.targets(u.team, G.pos(u), 16)) do
					local o = e.u
					S.say(G.pos(o) + UP * 3, "BLEAH!", c, 0.9)
					G.knock(o, G.flatDir(G.pos(u), G.pos(o)) * 45 + UP * 15)
				end
				-- lo mangi
				local top = G.pos(u) + UP * 5
				S.anim(0.4, function(a)
					if veg.Parent and u.root then
						S.place(veg, CFrame.new(top:Lerp(G.pos(u) + UP * 1.5, a)))
					end
				end, function()
					S.remove(veg)
					if u.alive then
						S.say(u.model, "GNAM! MUSCOLI!", c, 0.9)
						S.fx("buff", { c = c, model = u.model, stat = "armor", time = 2.4 })
					end
				end)
				-- due bicipiti verdi che seguono le spalle
				local arms = {}
				for i = 1, 2 do
					arms[i] = S.part({ size = Vector3.new(1.5, 1.5, 1.5), shape = "Ball", color = c, life = 3.2 })
				end
				S.anim(2.6, function(a)
					if not (u.alive and u.root) then
						return
					end
					local cf = u.root.CFrame
					local pump = 1 + 0.25 * math.abs(math.sin(a * 18))
					for i = 1, 2 do
						local s = (i == 1) and 1 or -1
						arms[i].Size = Vector3.new(1.5, 1.5, 1.5) * pump
						arms[i].CFrame = cf * CFrame.new(1.7 * s, 0.9, 0)
					end
				end, function()
					for i = 1, 2 do
						S.remove(arms[i])
					end
				end)
			end },
			-- il pugno verde
			{ 1.7, function()
				if not (u.alive and u.root) then
					return
				end
				local foe = S.enemy(u, 30)
				if not foe then
					S.say(u.model, "CHI VUOLE UN PUGNO?", c, 1)
					return
				end
				local spot = S.ground(G.pos(foe))
				local dir = G.flatDir(G.pos(u), spot)
				S.warn(spot, 4, 0.7, c)
				S.say(u.model, "PUGNO VERDE!", c, 0.8)
				G.after(0.55, function()
					if u.alive and u.root then
						G.motion(u, "dash", (spot - dir * 2.5 - G.pos(u)) / 0.15, 0.15)
					end
				end, "broccolo")
				G.after(0.7, function()
					if not u.alive then
						return
					end
					S.hit(u, spot, 4, 12 * k, { knock = 60, fx = item.fx, bag = bag })
					S.shake(spot, 1.5)
					S.fx("thud", { pos = spot, r = 4 })
					S.show("label", spot + UP * 4, { tx = "SBAM!", c = c })
					stamp(spot, dir, c)
				end, "broccolo")
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			feast(ps, item)
		end,
	}
end
