-- UTILITARIA (stella J, cavalcatura): la macchinetta carica e rimbalza come sempre. Ogni tanto vede un
-- posto libero... proprio dove sta il nemico! Per terra si disegnano le strisce bianche del parcheggio
-- (l'avviso) e lei fa manovra in retromarcia: "BIP... BIP... BIP...", "TOC!" col paraurti, avanti, di nuovo
-- indietro, "TOC!". Al terzo tentativo si stufa: fa un saltello sulle molle e ci atterra sopra. "PARCHEGGIATA!"
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function dims(model, h)
		local ok, _, size = pcall(function()
			return model:GetBoundingBox()
		end)
		if ok and typeof(size) == "Vector3" then
			return math.clamp(math.max(size.X, size.Z), h, h * 4), math.clamp(math.min(size.X, size.Z), h * 0.5, h * 2)
		end
		return h * 2.2, h
	end

	local function park(me, t, rec)
		local model = me.model
		if me.parking or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(90, 180, 255))
		local h = math.clamp(S.height(model), 2, 8)
		local Lc, Wc = dims(model, h)
		me.parking = true
		me.dash = nil
		S.hold(me, 3.6)
		local P = S.ground(G.pos(t))
		local A = S.ground(me.pos)
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = math.max(3.2, Wc * 0.75)
		-- le strisce del posto auto attorno al nemico
		local lines = {}
		local sw, sl = Wc + 2, Lc + 2
		local spec = {
			{ Vector3.new(0.3, 0.1, sl), side * (sw / 2) },
			{ Vector3.new(0.3, 0.1, sl), -side * (sw / 2) },
			{ Vector3.new(sw, 0.1, 0.3), d * (sl / 2) },
		}
		for i = 1, 3 do
			lines[i] = S.part({ size = spec[i][1], color = WHITE, neon = true, transp = 0.2, life = 3.4,
				cf = S.face(P + spec[i][2] + UP * 0.07, d) })
		end
		S.say(model, "POSTO LIBERO!", c, 0.8)
		-- la retromarcia: il muso guarda via, il paraurti dietro verso il nemico
		local rearGap = Lc / 2 + 1
		local function reverse(from, word, dmg, knock)
			local to = P - d * rearGap
			local seen = {}
			S.anim(0.25, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(from:Lerp(to, S.ease.inOut(a)))
				me.facing = -d
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 5, { tx = word, c = WHITE, size = 1 })
				S.fx("thud", { pos = P, r = 2 })
				local rear = me.pos + d * (Lc / 2)
				S.sweep(me, rear - side * Wc * 0.6, rear + side * Wc * 0.6 + d * 2, R * 0.8, dmg * k,
					{ knock = knock, fx = item.fx, bag = rec }, seen)
			end)
		end
		local function forward(to)
			local from = me.pos
			S.anim(0.3, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(to, S.ease.out(a)))
					me.facing = -d
				end
			end)
		end
		local start = P - d * (rearGap + 7)
		me.facing = -d
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.2, function()
				if me.alive and S.alive(rec) then
					S.show("label", me.pos + UP * (h + 1.5), { tx = "BIP...", c = Color3.fromRGB(255, 200, 60), size = 0.6 })
				end
			end, "utilitaria bip")
		end
		S.warn(P, R, 1, c)
		S.seq({
			{ 0, function()
				forward(start)
			end },
			{ 0.75, function()
				if me.alive and S.alive(rec) then
					reverse(me.pos, "TOC!", 3, 18)
				end
			end },
			{ 1.05, function()
				if me.alive and S.alive(rec) then
					forward(P - d * (rearGap + 4))
					S.warn(P, R, 0.85, c)
					S.say(model, "AVANTI... INDIETRO...", c, 0.7)
				end
			end },
			{ 1.65, function()
				if me.alive and S.alive(rec) then
					reverse(me.pos, "TOC! TOC!", 4, 22)
				end
			end },
			{ 1.95, function()
				if me.alive and S.alive(rec) then
					forward(P - d * (rearGap + 3))
					S.warn(P, R + 0.5, 0.8, WHITE)
					S.say(model, "UFFA! CI SALTO SOPRA!", c, 0.8)
				end
			end },
			-- il saltello sulle molle: atterra dentro il posto
			{ 2.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local from = me.pos
				S.anim(0.4, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(P, a))
						me.hover = 7 * 4 * a * (1 - a)
						me.facing = -d
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					me.hover = 0
					S.show("label", P + UP * (h + 3), { tx = "PARCHEGGIATA!", c = c, size = 1.3 })
					S.say(model, "PEEP PEEP!", WHITE, 0.7)
					S.fx("quake", { pos = P, r = R + 2 })
					S.hit(me, P, R + 0.5, 8 * k, { knock = 30, up = 14, fx = item.fx, bag = rec })
				end)
			end },
			{ 3.0, function()
				for i = 1, 3 do
					S.fade(lines[i], 0.4)
				end
			end },
			{ 3.6, function()
				me.parking = nil
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				next = G.now() + 0.6,
				fn = function(me, target)
					return park(me, target, rec)
				end,
			}
		end,
	}
end
