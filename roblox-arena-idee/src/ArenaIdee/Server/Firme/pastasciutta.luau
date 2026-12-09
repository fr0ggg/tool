-- PASTA (stella E, potere): la cura normale resta. In piu' ti compare davanti un piatto di pennette fumanti:
-- le penne volano una a una verso la bocca ("SLURP!") e un tovagliolo ti si annoda al collo. Per 6 s ogni
-- colpo che dai ti ridà un po' di vita (lifesteal). Per cominciare subito, una forchetta gigante cala sul
-- nemico piu' vicino (cerchio d'avviso), lo infilza e fa due giri come per arrotolare: "BUONA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTA = Color3.fromRGB(250, 220, 130)
	local SAUCE = Color3.fromRGB(220, 50, 35)
	local NAPKIN = Color3.fromRGB(250, 250, 250)
	local STEEL = Color3.fromRGB(200, 205, 215)

	local function fork(u, item, bag, land, k)
		local parts = {}
		local offs = {}
		local function add(size, off, shape)
			parts[#parts + 1] = S.part({ size = size, color = STEEL, mat = "Metal", shape = shape, life = 2.2 })
			offs[#offs + 1] = off
		end
		add(Vector3.new(6, 0.6, 0.6), CFrame.new(0, 5.3, 0) * CFrame.Angles(0, 0, math.pi / 2), "Cylinder")
		add(Vector3.new(2, 0.35, 0.4), CFrame.new(0, 2.3, 0))
		for i = -1, 1 do
			add(Vector3.new(0.25, 2.3, 0.25), CFrame.new(i * 0.8, 1.15, 0))
		end
		local function put(cf)
			for i = 1, #parts do
				if parts[i].Parent then
					parts[i].CFrame = cf * offs[i]
				end
			end
		end
		put(CFrame.new(land + UP * 16))
		S.warn(land, 3.5, 0.7, SAUCE)
		S.say(land + UP * 5, "A TAVOLA!", PASTA, 0.7)
		S.anim(0.85, function(a)
			local y = a < 0.8 and (16 - 4 * a) or (12.8 * (1 - (a - 0.8) / 0.2))
			put(CFrame.new(land + UP * y))
		end, function()
			if not u.alive then
				return
			end
			S.fx("thud", { pos = land, r = 3 })
			S.hit(u, land, 3.5, 8 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
			S.anim(0.6, function(a)
				put(CFrame.new(land) * CFrame.Angles(0, a * math.pi * 4, 0))
			end, function()
				S.show("label", land + UP * 5, { tx = "BUONA!", c = SAUCE })
				for i = 1, #parts do
					S.fade(parts[i], 0.4)
				end
			end)
		end)
	end

	local function eat(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = item.colors or {}
		local pasta = cols[1] or PASTA
		local dir = S.dir(u, ps.aim)
		local plate = S.model(item, { height = 1.2 })
		S.remove(plate, 1.4)
		local mouth = function()
			return G.pos(u) + UP * 1.5 + S.dir(u, nil) * 0.6
		end
		S.place(plate, CFrame.new(G.pos(u) + dir * 2.2 + UP * 0.3))
		S.show("smoke", plate, { c = NAPKIN, n = 4 })
		for i = 1, 5 do
			local penna = S.part({ shape = "Cylinder", size = Vector3.new(0.9, 0.3, 0.3), color = (i % 2 == 0) and (cols[2] or SAUCE) or pasta, life = 1.4 })
			S.seq({ { 0.1 + i * 0.12, function()
				if plate.Parent and u.alive then
					S.fly(penna, S.cf(plate).Position + UP * 0.6, mouth(), 0.3, 1.5, function()
						S.remove(penna)
					end, 2)
				end
			end } })
		end
		S.seq({ { 0.5, function()
			if u.alive then
				S.say(u.model, "SLURP!", pasta, 0.8)
			end
		end }, { 1.0, function()
			if not (u.alive and u.root) then
				return
			end
			S.fx("poof", { pos = S.cf(plate).Position, r = 1.5, c = NAPKIN })
			S.remove(plate)
			-- tovagliolo annodato al collo: 6 s di vita a ogni colpo
			G.buff(u, "lifesteal", 0.35, 6)
			S.show("label", u, { tx = "+VITA A OGNI COLPO", c = NAPKIN })
			local napkin = S.part({ shape = "Wedge", size = Vector3.new(1.6, 1.4, 0.15), color = NAPKIN, mat = "Fabric", life = 6 })
			local t0 = G.now()
			S.loop(function()
				if not (u.alive and u.root and napkin.Parent) or G.now() - t0 > 6 then
					S.remove(napkin)
					return false
				end
				napkin.CFrame = u.root.CFrame * CFrame.new(0, 0.8, -0.75) * CFrame.Angles(math.pi, 0, 0)
				return true
			end, 7)
			local e = S.enemy(u, 35)
			if e then
				fork(u, item, bag, S.ground(G.pos(e)), k)
			end
		end } })
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			eat(ps, item)
		end,
	}
end
