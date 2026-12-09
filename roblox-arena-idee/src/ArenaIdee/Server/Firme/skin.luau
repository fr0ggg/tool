-- SKIN (stella E, trasformazione): ti trasformi come sempre, ma prima sopra la testa gira il menu delle
-- skin "TIC-TIC-TIC": tre riquadri colorati che scorrono e rallentano finche' uno si ferma a caso, e
-- tutti vedono quale e' uscita. ROBOT CORAZZATO: un pugno d'acciaio vola nel cerchio, "CLANK!".
-- OMINO DI PIXEL: quadratini colorati piovono sul nemico a scatti, "BLIP BLIP". BANANA GIGANTE: tre
-- bucce volano ai piedi del nemico e chi ci passa sopra scivola per aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKINS = {
		{ name = "ROBOT CORAZZATO", c = Color3.fromRGB(150, 165, 185) },
		{ name = "OMINO DI PIXEL", c = Color3.fromRGB(60, 220, 255) },
		{ name = "BANANA GIGANTE", c = Color3.fromRGB(255, 225, 50) },
	}

	local function robot(u, item, bag, k, c, e)
		local p = e and S.ground(G.pos(e)) or S.front(u, 12)
		S.warn(p, 4, 0.7, c)
		S.say(u.model, "ARMATURA ON", c, 0.7)
		local fist = S.part({ size = Vector3.new(1.6, 1.6, 2.2), color = c, mat = "DiamondPlate", life = 1.6 })
		S.fly(fist, G.pos(u) + UP * 2, p + UP * 1.5, 0.7, 2, function()
			if u.alive then
				S.show("label", p + UP * 5, { tx = "CLANK!", c = c })
				S.fx("quake", { pos = p, r = 6 })
				S.hit(u, p, 4, 11 * k, { knock = 60, up = 20, fx = item.fx, bag = bag })
			end
			S.fade(fist, 0.4)
		end)
	end

	local function pixel(u, item, bag, k, c, e)
		G.buff(u, "speed", 1.5, 4)
		S.show("glitch", u, { c = c, dur = 0.8 })
		for i = 1, 4 do
			S.seq({ { (i - 1) * 0.3, function()
				if not (u.alive and e and e.alive) then
					return
				end
				local p = S.ground(G.pos(e))
				S.warn(p, 2.5, 0.55, c)
				local cube = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = (i % 2 == 0) and c or Color3.fromRGB(255, 80, 200), neon = true, life = 1.2 })
				S.fly(cube, p + UP * 14, p + UP * 0.7, 0.55, 0, function()
					if u.alive then
						S.show("label", p + UP * 3, { tx = "BLIP", c = c, size = 0.6 })
						S.hit(u, p, 2.5, 3 * k, { knock = 10, fx = item.fx, bag = bag })
					end
					S.fade(cube, 0.3)
				end)
			end } })
		end
	end

	local function banana(u, item, bag, k, c, e)
		local center = e and S.ground(G.pos(e)) or S.front(u, 12)
		for i = 1, 3 do
			local a = i / 3 * math.pi * 2
			local p = (i == 1) and center or S.ground(center + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.5)
			S.warn(p, 2.5, 0.7, c)
			local peel = S.part({ shape = "Wedge", size = Vector3.new(1.6, 0.5, 2), color = c, life = 3 })
			S.fly(peel, G.pos(u) + UP * 4, p + UP * 0.25, 0.7, 6, function()
				if not u.alive then
					return
				end
				local n, list = S.hit(u, p, 2.5, 4 * k, { knock = 0, up = 45, stun = 0.6, fx = item.fx, bag = bag })
				if n > 0 then
					S.show("label", p + UP * 4, { tx = "SCIVOLONE!", c = c })
				end
				S.fade(peel, 1.5)
			end, 2)
		end
	end

	local function roll(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local pick = math.random(1, 3)
		local tiles = {}
		for i = 1, 3 do
			tiles[i] = S.part({ size = Vector3.new(1.6, 1.6, 0.3), color = SKINS[i].c, neon = true, life = 1.6 })
		end
		local frame = S.part({ size = Vector3.new(2.1, 2.1, 0.2), color = Color3.fromRGB(255, 255, 255), transp = 0.5, life = 1.6 })
		S.say(u.model, "TIC-TIC-TIC", Color3.new(1, 1, 1), 1)
		-- i riquadri scorrono e rallentano: alla fine quello scelto e' al centro
		local total = 5 + pick
		S.anim(1.1, function(a)
			if not (u.alive and u.root) then
				return
			end
			local pos = total * S.ease.out(a)
			local head = u.root.CFrame * CFrame.new(0, 6, 0)
			frame.CFrame = head * CFrame.new(0, 0, 0.1)
			for i = 1, 3 do
				local x = ((i - 1 - pos) % 3)
				if x > 1.5 then
					x = x - 3
				end
				tiles[i].CFrame = head * CFrame.new(x * 1.9, 0, 0)
				tiles[i].Transparency = math.abs(x) > 0.6 and 0.6 or 0
			end
		end, function()
			for i = 1, 3 do
				if i ~= pick then
					S.remove(tiles[i])
				end
			end
			S.remove(frame)
			S.fade(tiles[pick], 0.5)
			if not (u.alive and u.root) then
				return
			end
			local sk = SKINS[pick]
			local c = G.fxColor(item.fx, sk.c)
			S.show("label", u, { tx = sk.name .. "!", c = c, size = 1.1 })
			S.show("confetti", G.pos(u) + UP * 5, { c = c, c2 = item.colors[1], n = 10 })
			local e = S.enemy(u, 45)
			if pick == 1 then
				robot(u, item, bag, k, c, e)
			elseif pick == 2 then
				pixel(u, item, bag, k, c, e)
			else
				banana(u, item, bag, k, c, e)
			end
		end)
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			roll(ps, item)
		end,
	}
end
