-- METAL DETECTOR (stella Q, force): bip bip, la calamita che tira verso di te resta. In piu' il detector
-- trova tre cose sepolte attorno al nemico, mai un tesoro: ogni punto si accende col suo "?" (l'avviso) e
-- schizza fuori quello che c'era sotto. Un CUCCHIAIO che vola in alto ("UN CUCCHIAIO?"), una MACCHININA
-- che sfreccia di traverso ("BRUM!") e una vecchia MOLLA che lo fa rimbalzare in aria ("BOING!"). Alla
-- fine dall'ultima buca esce la cosa che cercavi davvero: "LE MIE CHIAVI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local CAR = Color3.fromRGB(230, 70, 60)
	local GOLDKEY = Color3.fromRGB(230, 190, 90)

	local function dig(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.digT = G.now() + 3.4
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 255, 160))
		local function where()
			return S.ground(e.alive and G.pos(e) or G.pos(u))
		end
		local function dirs(P)
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			return d, Vector3.new(-d.Z, 0, d.X)
		end
		local function beep(p, word)
			S.show("glyphs", p + UP * 2, { tx = "?", c = c, mode = "rise", n = 3 })
			S.show("label", p + UP * 4, { tx = word, c = c, size = 0.7 })
		end
		S.say(u.model, "BIP... BIP...", c, 0.6)
		-- 1: il cucchiaio (lo spot si fissa quando compare l'avviso)
		local S1 = where()
		S.warn(S1, 3.2, 0.7, c)
		beep(S1, "BIP!")
		G.after(0.7, function()
			if not u.alive then
				return
			end
			local sp = S.part({ size = Vector3.new(0.35, 0.15, 2.6), color = SILVER, mat = "Metal", life = 1.4 })
			local bowl = S.part({ shape = "Ball", size = Vector3.new(1.1, 0.4, 1.4), color = SILVER, mat = "Metal", life = 1.4 })
			S.anim(0.9, function(a)
				local p = S1 + UP * (1 + math.sin(a * math.pi) * 9)
				local cf = CFrame.new(p) * CFrame.Angles(a * 14, a * 4, 0)
				sp.CFrame = cf
				bowl.CFrame = cf * CFrame.new(0, 0, -1.5)
			end, function()
				S.fade(sp, 0.2)
				S.fade(bowl, 0.2)
			end)
			S.say(S1 + UP * 6, "UN CUCCHIAIO?", SILVER, 0.7)
			S.hit(u, S1, 3.2, 3 * k, { knock = 2, up = 10, fx = item.fx, bag = bag })
		end, "detector cucchiaio")
		-- 2: la macchinina che attraversa sotto di lui
		G.after(0.6, function()
			if not u.alive then
				return
			end
			local P = where()
			local _, side = dirs(P)
			local a0, a1 = P - side * 6, P + side * 7
			local lane = S.part({ size = Vector3.new(2.6, 0.12, 13), color = c, neon = true, transp = 0.6, cf = S.face((a0 + a1) / 2 + UP * 0.06, side), life = 1.1 })
			beep(a0, "BIP BIP!")
			G.after(0.65, function()
				S.remove(lane)
				if not u.alive then
					return
				end
				local body = S.part({ size = Vector3.new(1.6, 0.8, 2.8), color = CAR, life = 0.9 })
				local cab = S.part({ size = Vector3.new(1.3, 0.6, 1.3), color = Color3.fromRGB(170, 220, 255), mat = "Glass", life = 0.9 })
				local wheels = S.part({ shape = "Cylinder", size = Vector3.new(1.9, 0.7, 0.7), color = Color3.fromRGB(30, 30, 30), life = 0.9 })
				local seen = {}
				local prev = a0
				S.show("label", P + UP * 5, { tx = "BRUM!", c = CAR, size = 1 })
				S.anim(0.4, function(a)
					local p = a0:Lerp(a1, a)
					local cf = S.face(p + UP * 0.8, side)
					body.CFrame = cf
					cab.CFrame = cf * CFrame.new(0, 0.7, 0.2)
					wheels.CFrame = cf * CFrame.new(0, -0.35, -0.8)
					if u.alive then
						S.sweep(u, prev + UP, p + UP, 2.2, 4 * k, { knock = 14, fx = item.fx, bag = bag }, seen)
					end
					prev = p
				end, function()
					S.fade(body, 0.2)
					S.fade(cab, 0.2)
					S.fade(wheels, 0.2)
				end)
			end, "detector macchinina")
		end, "detector corsia")
		-- 3: la molla del letto, poi le chiavi
		G.after(1.35, function()
			if not u.alive then
				return
			end
			local P = where()
			S.warn(P, 3.6, 0.75, c)
			beep(P, "BIPBIPBIP!")
			G.after(0.75, function()
				if not u.alive then
					return
				end
				local coils = {}
				for i = 1, 3 do
					coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.4, 2.4), color = SILVER, mat = "Metal", life = 1.4 })
				end
				S.anim(0.3, function(a)
					local h = S.ease.elastic(a)
					for i = 1, 3 do
						coils[i].CFrame = CFrame.new(P + UP * (0.3 + i * 1.3 * h)) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					for i = 1, 3 do
						S.fade(coils[i], 0.6)
					end
				end)
				S.show("label", P + UP * 6, { tx = "BOING!", c = SILVER, size = 1.3 })
				S.hit(u, P, 3.6, 6 * k, { knock = 4, up = 22, fx = item.fx, bag = bag })
				local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = GOLDKEY, mat = "Metal", life = 1.6 })
				local shaft = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = GOLDKEY, mat = "Metal", life = 1.6 })
				S.anim(0.9, function(a)
					local p = P + UP * (1 + 4 * S.ease.out(a))
					ring.CFrame = CFrame.new(p + UP * 0.9) * CFrame.Angles(0, a * 6, 0)
					shaft.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 6, 0)
				end, function()
					S.show("sparkle", ring, { c = GOLDKEY, n = 10 })
					S.say(u.model, "LE MIE CHIAVI!", GOLDKEY, 0.9)
					S.fade(ring, 0.5)
					S.fade(shaft, 0.5)
				end)
			end, "detector molla")
		end, "detector avviso molla")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 or G.now() < (w.digT or 0) then
				return
			end
			G.after(0.15, function()
				dig(ps, item, w)
			end, "metal_detector")
		end,
	}
end
