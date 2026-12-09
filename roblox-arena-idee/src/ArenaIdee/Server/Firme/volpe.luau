-- VOLPE (stella C, scatto): "HI HI HI!" sparisci in uno sbuffo arancione e attorno al nemico piu'
-- vicino compaiono tre volpi uguali che gli girano intorno come una giostra (lui si confonde: "?").
-- Una alla volta le volpi finte scattano verso di lui e scoppiano in fumo ("PUF!", piccola spinta,
-- cerchio prima). L'ultima volpe e' quella vera: sei tu. Riappari alle sue spalle, sotto di lui si
-- accende il cerchio e due file di denti bianchi si chiudono di scatto: "GNAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(240, 130, 40)
	local SMOKE = Color3.fromRGB(255, 190, 120)
	local TOOTH = Color3.fromRGB(250, 250, 245)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or FUR)
		local e = S.enemy(u, (item.p and item.p.dist) or 30)
		local center = e and G.pos(e) or S.ground(G.pos(u) + dir * 18)

		-- 1) sparisci: sbuffo arancione e invisibile finche' la giostra gira
		S.say(u.model, "HI HI HI!", c, 0.9)
		S.show("smoke", u, { c = SMOKE, n = 8 })
		S.fx("poof", { pos = G.pos(u), r = 3, c = SMOKE })
		G.buff(u, "invis", 1, 2.2)

		-- 2) la giostra delle tre volpi
		local foxes = {}
		local R = 7
		local ang0 = math.random() * math.pi * 2
		for i = 1, 3 do
			local m = S.model(item, { height = 2.2 * math.clamp(item.size or 1, 0.7, 1.6) })
			S.grow(m, 0.2, 1, 0.3)
			S.remove(m, 3.2)
			foxes[i] = { m = m, a = ang0 + (i - 1) * math.pi * 2 / 3, gone = false }
		end
		if e then
			S.show("label", G.pos(e) + UP * 4, { tx = "?", c = Color3.fromRGB(255, 240, 120) })
			S.status(e, "confuse", 1.2, 1, u)
		end
		local spin = 0
		S.loop(function(dt)
			if not S.alive(rec) then
				return false
			end
			if e and e.alive then
				center = G.pos(e)
			end
			spin = spin + dt * 2.6
			local any = false
			for i = 1, 3 do
				local f = foxes[i]
				if not f.gone and f.m.Parent then
					any = true
					local a = f.a + spin
					local p = S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * R)
					-- corre in tondo: guarda nel verso della corsa, zampe che vanno
					local way = Vector3.new(-math.sin(a), 0, math.cos(a))
					S.place(f.m, S.face(p + UP * (0.25 * math.abs(math.sin(spin * 6 + i))), way))
				end
			end
			return any
		end, 3)
		for i = 1, 3 do
			local f = foxes[i]
			for j, leg in ipairs({ "LegFL", "LegBR", "LegFR", "LegBL" }) do
				S.pose(f.m, leg, CFrame.Angles(math.rad((j % 2 == 0) and 35 or -35), 0, 0), 0.2)
			end
		end

		-- 3) le due finte scattano verso il nemico e scoppiano in fumo
		local function feint(i, t0)
			S.seq({
				{ t0, function()
					local f = foxes[i]
					if not (f.m.Parent and S.alive(rec)) then
						return
					end
					S.say(f.m, "HI HI!", c, 0.5)
					S.warn(S.ground(center), 3, 0.55, c)
				end },
				{ t0 + 0.55, function()
					local f = foxes[i]
					f.gone = true
					if not (f.m.Parent and S.alive(rec)) then
						S.remove(f.m)
						return
					end
					local from = S.cf(f.m).Position
					S.fly(f.m, from, center + UP, 0.2, 2, function()
						S.remove(f.m)
						S.fx("poof", { pos = center, r = 3, c = SMOKE })
						S.show("smoke", center, { c = SMOKE, n = 6 })
						S.show("label", center + UP * 4, { tx = "PUF!", c = c })
						if u.alive then
							S.hit(u, center, 3, 3 * k, { knock = 20, fx = item.fx, bag = rec })
						end
					end)
				end },
			})
		end
		feint(1, 0.45)
		feint(2, 1.1)

		-- 4) la volpe vera: sei tu, alle sue spalle, e GNAC!
		S.seq({
			{ 1.8, function()
				local f = foxes[3]
				if not (f.m.Parent and u.alive and u.root and S.alive(rec)) then
					return
				end
				S.say(f.m, "SONO IO!", c, 0.8)
				S.warn(S.ground(center), 3.5, 0.65, Color3.fromRGB(255, 70, 50))
			end },
			{ 2.25, function()
				local f = foxes[3]
				f.gone = true
				if not (u.alive and u.root and S.alive(rec)) then
					S.remove(f.m)
					return
				end
				local at = f.m.Parent and S.cf(f.m).Position or S.ground(center - dir * 4)
				S.remove(f.m)
				S.fx("poof", { pos = at, r = 2.5, c = SMOKE })
				local look = G.flatDir(at, center)
				local dest = S.ground(center - look * 3.5) + UP * 3
				S.fx("blink", { c = c, from = G.pos(u), to = dest })
				u.root.CFrame = CFrame.lookAt(dest, dest + look)
				-- le fauci: due file di denti che si chiudono
				local side = Vector3.new(-look.Z, 0, look.X)
				local jaws = {}
				for s = -1, 1, 2 do
					local row = S.part({ size = Vector3.new(3.2, 0.5, 0.5), color = TOOTH, life = 0.9 })
					local fang1 = S.part({ size = Vector3.new(0.5, 0.9, 0.5), shape = "Wedge", color = TOOTH, life = 0.9 })
					local fang2 = S.part({ size = Vector3.new(0.5, 0.9, 0.5), shape = "Wedge", color = TOOTH, life = 0.9 })
					jaws[#jaws + 1] = { row, fang1, fang2, s }
				end
				S.anim(0.25, function(a)
					local mid = center + UP * 1.5
					for i = 1, #jaws do
						local j = jaws[i]
						local s = j[4]
						local off = 2.2 * (1 - S.ease.inOut(a)) + 0.3
						local base = CFrame.lookAt(mid + UP * s * off, mid + UP * s * off + side)
						j[1].CFrame = base
						local flip = (s > 0) and CFrame.Angles(math.pi, 0, 0) or CFrame.new()
						j[2].CFrame = base * CFrame.new(-0.9, -s * 0.6, 0) * flip
						j[3].CFrame = base * CFrame.new(0.9, -s * 0.6, 0) * flip
					end
				end, function()
					for i = 1, #jaws do
						S.fade(jaws[i][1], 0.4)
						S.fade(jaws[i][2], 0.4)
						S.fade(jaws[i][3], 0.4)
					end
					if not u.alive then
						return
					end
					S.show("label", center + UP * 4, { tx = "GNAC!", c = TOOTH })
					S.shake(center, 0.6)
					S.hit(u, center, 3.5, 10 * k, { knock = 35, fx = item.fx, stun = 0.4, bag = rec })
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.2
			rec.expires = G.now() + 3.2
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end
