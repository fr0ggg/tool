-- AUTO DELLA POLIZIA (stella B): l'auto arriva di traverso e accende i lampeggianti rosso-blu: il fascio
-- di luce (prima la sagoma a terra) abbaglia e stordisce chi ha davanti. Dal tetto spunta un megafono
-- "FERMI TUTTI!", poi dal finestrino esce un braccio meccanico a molla che si allunga fino al nemico piu'
-- vicino (mirino giallo), gli chiude le manette e lo trascina accanto all'auto. "IN ARRESTO!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 40, 50)
	local BLUE = Color3.fromRGB(40, 110, 255)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local YELLOW = Color3.fromRGB(255, 220, 60)

	local function okm(rec, m)
		return S.alive(rec) and m and m.Parent
	end

	local function sizeOf(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2.2, h
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local car = S.model(item, { height = math.clamp(item.height * (item.size or 1) * 0.6, 2.5, 6) })
		rec.model = car
		local h = math.clamp(S.height(car), 2, 7)
		local L, W = sizeOf(car, h)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local P0 = S.ground(spot)
		local face = S.face(P0, dir)
		local extra = {}
		rec.extra = extra

		-- 1) arriva derapando di traverso e si raddrizza verso il nemico
		local from = P0 - side * 18
		S.anim(0.7, function(a)
			if car.Parent then
				local p = S.ground(from:Lerp(P0, S.ease.out(a)))
				S.place(car, S.face(p, dir) * CFrame.Angles(0, math.rad(80) * (1 - S.ease.out(a)), 0))
			end
		end)

		-- lampeggianti
		local lights = {}
		for i = 1, 2 do
			lights[i] = S.part({ size = Vector3.new(W * 0.22, h * 0.14, h * 0.22), color = (i == 1) and RED or BLUE, neon = true, life = 7 })
			extra[#extra + 1] = lights[i]
		end
		local mega = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9, 0.9), color = Color3.fromRGB(230, 230, 230), life = 7 })
		extra[#extra + 1] = mega
		local st = { flash = false, mega = 0 }
		S.loop(function(dt, t)
			if not okm(rec, car) then
				return false
			end
			local cf = S.cf(car)
			for i = 1, 2 do
				local sx = (i == 1) and -1 or 1
				lights[i].CFrame = cf * CFrame.new(sx * W * 0.18, h + h * 0.05, 0)
				local on = math.floor(t * (st.flash and 10 or 4)) % 2 == i - 1
				lights[i].Transparency = on and 0 or 0.7
			end
			-- megafono: un cono che sale dal tetto
			local len = math.max(0.1, st.mega * 1.4)
			mega.Size = Vector3.new(len, 0.5 + st.mega * 0.5, 0.5 + st.mega * 0.5)
			mega.Transparency = st.mega > 0.05 and 0 or 1
			mega.CFrame = cf * CFrame.new(0, h + 0.4 + st.mega * 0.6, -L * 0.15 - len * 0.5) * CFrame.Angles(0, math.pi / 2, 0)
			return true
		end, 7)

		S.seq({
			-- 2) lampeggianti: sagoma del fascio a terra, poi abbaglia
			{ 0.8, function()
				if not okm(rec, car) then
					return
				end
				local front = S.cf(car).Position + dir * (L * 0.5)
				S.warn(S.ground(front + dir * 7), 6, 0.65, BLUE)
				S.fx("line", { from = front + UP * 0.3, to = front + dir * 14 + UP * 0.3, c = RED, w = 6 })
				S.say(car, "UIII-UOOO!", BLUE, 1)
			end },
			{ 1.45, function()
				if not okm(rec, car) then
					return
				end
				st.flash = true
				local p = S.cf(car).Position + UP * h
				S.show("flash", p, { c = BLUE, r = 18 })
				S.fx("cone", { from = p, dir = dir, range = 14, c = RED })
				S.fx("cone", { from = p, dir = dir, range = 14, c = BLUE })
				local n = S.cone(u, p - UP * h, dir, 14, 70, 4 * k, { knock = 10, stun = 1.2, bag = rec })
				if n > 0 then
					S.show("label", p + dir * 8, { tx = "ABBAGLIATO!", c = YELLOW })
				end
			end },
			-- 3) megafono
			{ 1.9, function()
				if not okm(rec, car) then
					return
				end
				S.anim(0.3, function(a)
					st.mega = S.ease.back(a)
				end)
				S.say(car, "FERMI TUTTI!", YELLOW, 1.3)
				S.show("ring", S.cf(car).Position + UP * (h + 1), { c = YELLOW, r = 8 })
			end },
			-- 4) braccio meccanico: mirino sul nemico piu' vicino, si allunga, manette, trascina
			{ 2.5, function()
				if not okm(rec, car) then
					return
				end
				local e = S.enemy(u, 30)
				if not e then
					S.say(car, "NESSUNO? STRANO...", Color3.new(1, 1, 1), 1)
					return
				end
				local tp0 = G.pos(e)
				S.warn(S.ground(tp0), 3, 0.7, YELLOW)
				S.show("spot", S.ground(tp0), { c = YELLOW, r = 3, dur = 0.7 })
				local segs = {}
				for i = 1, 4 do
					segs[i] = S.part({ size = Vector3.new(0.4, 0.4, 0.1), color = (i % 2 == 0) and STEEL or Color3.fromRGB(70, 70, 80), mat = "Metal", life = 4 })
					extra[#extra + 1] = segs[i]
				end
				local claw = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = YELLOW, mat = "Metal", life = 4 })
				extra[#extra + 1] = claw
				local function arm(a, tgt)
					local base = S.cf(car) * Vector3.new(W * 0.5, h * 0.55, -L * 0.05)
					local tip = base:Lerp(tgt, a)
					local d = tip - base
					local len = math.max(0.2, d.Magnitude)
					for i = 1, 4 do
						local s0 = (i - 1) / 4
						local s1 = i / 4
						local mid = base + d * ((s0 + s1) / 2) + UP * math.sin((s0 + s1) / 2 * math.pi) * a * 1.5
						segs[i].Size = Vector3.new(0.4, 0.4, len / 4 + 0.2)
						segs[i].CFrame = CFrame.lookAt(mid, mid + (d.Magnitude > 0.01 and d.Unit or dir))
					end
					claw.CFrame = CFrame.new(tip)
				end
				S.say(car, "BRACCIO DELLA LEGGE!", STEEL, 0.9)
				S.anim(0.7, function(a)
					if claw.Parent then
						-- prima si carica a molla, poi scatta
						arm(a < 0.6 and 0.15 * a / 0.6 or 0.15, tp0 + UP * 1)
					end
				end, function()
					if not okm(rec, car) then
						return
					end
					local tgt = tp0 + UP * 1
					S.anim(0.2, function(a)
						if claw.Parent then
							arm(0.15 + 0.85 * a, tgt)
						end
					end, function()
						if not okm(rec, car) then
							return
						end
						-- manette: chi e' ancora nel cerchio viene preso
						local list = G.targets(u.team, S.ground(tp0) + UP * 1.5, 3)
						local t = list[1] and list[1].u
						if not t then
							S.say(tgt, "MANCATO!", Color3.new(1, 1, 1), 0.8)
						else
							S.hitOne(u, t, 10 * k, { knock = 0, fx = item.fx, bag = rec })
							S.status(t, "glue", 1.6, 1, u)
							S.show("label", t, { tx = "IN ARRESTO!", c = BLUE })
							local cuffs = {}
							for i = 1, 2 do
								cuffs[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 1.1, 1.1), color = STEEL, mat = "Metal", life = 2.2 })
								extra[#extra + 1] = cuffs[i]
							end
							-- lo trascina verso l'auto
							local dest = S.cf(car).Position + dir * (L * 0.5 + 2.5)
							S.anim(0.8, function(a, dt)
								if not (claw.Parent and t.alive) then
									return
								end
								local tp = G.pos(t)
								local step = G.flatDir(tp, dest) * math.min((tp - dest).Magnitude, 18 * dt)
								G.pull(t, step)
								arm(1, tp + UP * 1)
								for i = 1, 2 do
									if cuffs[i].Parent then
										cuffs[i].CFrame = CFrame.new(tp + UP * (0.4 + i * 0.3)) * CFrame.Angles(0, 0, math.pi / 2) * CFrame.Angles(a * 4 + i, 0, 0)
									end
								end
							end, function()
								for i = 1, 2 do
									S.remove(cuffs[i], 1.2)
								end
							end)
						end
						-- il braccio rientra
						S.seq({
							{ 1.0, function()
								if not okm(rec, car) then
									return
								end
								local tgt2 = S.cf(claw).Position
								S.anim(0.3, function(a)
									if claw.Parent then
										arm(1 - a, tgt2)
									end
								end, function()
									for i = 1, 4 do
										S.remove(segs[i])
									end
									S.remove(claw)
								end)
							end },
						})
					end)
				end)
			end },
			-- 5) riparte a sirena spiegata
			{ 5.0, function()
				if not okm(rec, car) then
					return
				end
				st.mega = 0
				local f0 = S.cf(car)
				S.say(car, "CASO CHIUSO!", BLUE, 0.8)
				S.anim(0.6, function(a)
					if car.Parent then
						S.place(car, f0 + side * (24 * a * a))
					end
				end, function()
					if car.Parent then
						S.fade(car, 0.3)
					end
				end)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6
			rec.expires = G.now() + 6
			run(rec, spot or S.front(u, 7), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
			end
			for _, p in ipairs(rec.extra or {}) do
				S.remove(p)
			end
		end,
	}
end
