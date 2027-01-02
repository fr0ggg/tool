-- SIGILLO DI CERALACCA (stella S, throw): il timbro di cera che incolla a terra resta. In piu' dall'alto
-- cade una goccia gigante di ceralacca gia' morbida e tiepida, "PLOF!", che si spande sotto il nemico e gli
-- incolla i piedi. Poi scende il SIGILLO col manico di legno: "PREMI... E DONDOLA..." (il cerchio avvisa),
-- "STAMP!", e dondola di qua e di la' per lasciare un'impronta perfetta. Quando si
-- rialza la cera tira come una molla, "STRAPP!", e lo sbalza in alto col bollo appeso: "APPROVATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WAX = Color3.fromRGB(150, 25, 35)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local WOOD = Color3.fromRGB(110, 70, 40)

	local function go(rec, spot, u)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WAX
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local FLAT = CFrame.Angles(0, 0, math.pi / 2)
		S.warn(P, 3.5, 0.6, c)
		S.say(P + UP * 7, "CERA MORBIDA IN ARRIVO!", cW, 0.6)
		local blob = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cW, life = 1 })
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1, 1), color = cW, life = L, transp = 1 })
		S.anim(0.6, function(a)
			blob.CFrame = CFrame.new(P + UP * (16 - 14.7 * a * a))
		end, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			blob.Transparency = 1
			puddle.Transparency = 0
			S.show("label", P + UP * 4, { tx = "PLOF!", c = cW, size = 1 })
			local n, list = S.hit(u, P, 3.5, 3 * k, { knock = 1, slow = 1.5, fx = item.fx, bag = rec })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.2, 1, u)
			end
			S.anim(0.25, function(a)
				local r = 1 + 6 * S.ease.out(a)
				puddle.Size = Vector3.new(0.3, r, r)
				puddle.CFrame = CFrame.new(P + UP * 0.1) * FLAT
			end)
		end)
		-- il sigillo
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(4, 1.2, 1.2), color = WOOD, mat = "Wood", life = L, transp = 1 })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = WOOD, mat = "Wood", life = L, transp = 1 })
		local stamp = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 5, 5), color = cG, mat = "Metal", life = L, transp = 1 })
		local st = { y = 14, tilt = 0 }
		local function placeSeal()
			local base = CFrame.new(P + UP * st.y) * CFrame.fromAxisAngle(d, st.tilt)
			stamp.CFrame = base * CFrame.new(0, 0.4, 0) * FLAT
			handle.CFrame = base * CFrame.new(0, 2.8, 0) * FLAT
			knob.CFrame = base * CFrame.new(0, 5.1, 0)
		end
		G.after(0.85, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			for _, p in ipairs({ handle, knob, stamp }) do
				p.Transparency = 0
			end
			S.anim(0.25, function(a)
				st.y = 14 - 6 * S.ease.out(a)
				placeSeal()
			end)
			S.say(knob, "PREMI... E DONDOLA...", cG, 0.7)
			S.warn(P, 3, 0.7, c)
		end, "sigillo arriva")
		G.after(1.55, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.anim(0.12, function(a)
				st.y = 8 - 7.6 * a * a
				placeSeal()
			end, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "STAMP!", c = cG, size = 1.2 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 3, 6 * k, { knock = 2, stun = 0.5, fx = item.fx, bag = rec })
				S.anim(0.5, function(a)
					st.tilt = math.sin(a * math.pi * 2) * 0.25
					placeSeal()
				end)
			end)
		end, "sigillo stamp")
		G.after(2.2, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.warn(P, 3.2, 0.6, c)
			S.say(P + UP * 7, "E ORA SI STACCA...", cW, 0.5)
			S.anim(0.6, function(a)
				st.y = 0.4 + 1.2 * a
				st.tilt = 0
				placeSeal()
				local r = 7 - 2.5 * a
				puddle.Size = Vector3.new(0.3 + a * 1.2, r, r)
				puddle.CFrame = CFrame.new(P + UP * (0.1 + a * 0.6)) * FLAT
			end)
		end, "sigillo tira")
		G.after(2.8, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			S.show("label", P + UP * 6, { tx = "STRAPP!", c = cW, size = 1.1 })
			S.hit(u, P, 3.2, 6 * k, { knock = 6, up = 30, fx = item.fx, bag = rec })
			local medal = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 2.6, 2.6), color = cW, life = 1.1 })
			local rib = S.part({ size = Vector3.new(0.8, 2, 0.1), color = cG, life = 1.1 })
			S.anim(0.8, function(a)
				local p = P + UP * (2 + 9 * S.ease.out(a))
				medal.CFrame = CFrame.lookAt(p, p - d) * CFrame.Angles(0, math.pi / 2, 0)
				rib.CFrame = CFrame.lookAt(p - UP * 1.6, p - UP * 1.6 - d)
			end)
			S.say(P + UP * 12, "APPROVATO!", cG, 0.8)
			S.anim(0.3, function(a)
				st.y = 1.6 + 10 * a
				placeSeal()
			end)
			for _, p in ipairs({ handle, knob, stamp, puddle }) do
				S.fade(p, 0.5)
			end
		end, "sigillo strapp")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, u)
				end
			end, "sigillo")
		end,
	}
end
