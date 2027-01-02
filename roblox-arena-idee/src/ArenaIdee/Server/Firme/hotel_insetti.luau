-- HOTEL PER INSETTI (stella N, summon): gli ospiti a sei zampe escono e pungono tutti come sempre. Ogni
-- tanto pero' uno suona il campanello: "DIN DIN! UNA CAMERA?". Sopra il nemico arriva in volo l'hotel di
-- legno coi buchini (cerchio d'avviso) e gli cade addosso come una scatola: "CHECK-IN!", e sul tetto
-- compare il cartello "OCCUPATO". Dentro ronza, ronza... secondo cerchio, e "SVEGLIA DEL MATTINO!":
-- l'hotel schizza in cielo e coccinelle, api e grilli escono di corsa da tutte le camere, lanciandolo in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local LIGHTW = Color3.fromRGB(215, 175, 120)
	local HOLE = Color3.fromRGB(45, 30, 20)
	local GUESTS = { Color3.fromRGB(220, 40, 40), Color3.fromRGB(255, 200, 40), Color3.fromRGB(90, 170, 60) }

	local function checkin(me, t, rec)
		if rec.hotelBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.hotelBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cL = item.colors[2] or LIGHTW
		local c = G.fxColor(item.fx, GUESTS[2])
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		local L = 3.2
		S.say(me.model, "DIN DIN! UNA CAMERA?", GUESTS[2], 0.8)
		local body = S.part({ size = Vector3.new(4.4, 4.6, 3.4), color = cW, mat = "WoodPlanks", life = L })
		local roofL = S.part({ shape = "Wedge", size = Vector3.new(3.8, 1.6, 2.5), color = cL, mat = "Wood", life = L })
		local roofR = S.part({ shape = "Wedge", size = Vector3.new(3.8, 1.6, 2.5), color = cL, mat = "Wood", life = L })
		local holes = {}
		for i = 1, 4 do
			holes[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.9, 0.9), color = HOLE, life = L })
		end
		-- pos = base dell'hotel, shake = tremolio quando ronza dentro
		local st = { pos = P + UP * 14, shake = 0 }
		S.loop(function(dt, tt)
			if not body.Parent then
				return false
			end
			local j = Vector3.new(math.sin(tt * 50), 0, math.cos(tt * 45)) * 0.15 * st.shake
			local cf = CFrame.lookAt(st.pos + j, st.pos + j - d)
			body.CFrame = cf * CFrame.new(0, 2.3, 0)
			roofL.CFrame = cf * CFrame.new(0, 5.4, 1.25) * CFrame.Angles(0, math.pi / 2, 0)
			roofR.CFrame = cf * CFrame.new(0, 5.4, -1.25) * CFrame.Angles(0, -math.pi / 2, 0)
			for i = 1, 4 do
				local x = (i % 2 == 0) and 1 or -1
				local y = (i <= 2) and 3.3 or 1.6
				holes[i].CFrame = cf * CFrame.new(x, y, -1.72) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return S.alive(rec)
		end, L)
		S.warn(P, 3.5, 0.9, c)
		S.anim(0.6, function(a)
			st.pos = P + UP * (14 - 4 * a)
		end)
		S.seq({
			{ 0.6, function()
				S.anim(0.3, function(a)
					st.pos = P + UP * (10 * (1 - a * a))
				end)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "CHECK-IN!", c = cL, size = 1.2 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.hit(me, P, 3.5, 4 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				S.say(P + UP * 8.5, "OCCUPATO", Color3.fromRGB(230, 60, 60), 1)
				st.shake = 1
				S.show("glyphs", P + UP * 3, { tx = "z", c = HOLE, n = 8, mode = "orbit", r = 3 })
			end },
			{ 1.3, function()
				S.warn(P, 4.5, 0.75, c)
				S.say(P + UP * 6, "BZZ... BZZ...", GUESTS[2], 0.6)
			end },
			{ 2.05, function()
				st.shake = 0
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SVEGLIA DEL MATTINO!", c = c, size = 1.1 })
				S.anim(0.5, function(a)
					st.pos = P + UP * (16 * S.ease.out(a))
				end)
				for i = 1, 6 do
					local a = i / 6 * math.pi * 2
					local g = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.6, 1), color = GUESTS[(i - 1) % 3 + 1], life = 1.2 })
					S.fly(g, P + UP * 1.5, P + Vector3.new(math.cos(a) * 6, 0.5, math.sin(a) * 6), 0.5, 3)
					S.fade(g, 1.1)
				end
				S.show("props", P + UP * 2, { mode = "cube", c = cW, c2 = cL, n = 8, size = 0.35 })
				S.hit(me, P, 4.5, 8 * k, { knock = 20, up = 26, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				for _, p in ipairs({ body, roofL, roofR, holes[1], holes[2], holes[3], holes[4] }) do
					S.fade(p, 0.4)
				end
			end },
			{ 3.0, function()
				rec.hotelBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 0.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return checkin(me, t, rec)
				end,
			}
		end,
	}
end
