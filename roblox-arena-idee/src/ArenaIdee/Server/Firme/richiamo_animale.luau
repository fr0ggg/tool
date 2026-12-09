-- RICHIAMO ANIMALE (stella Q, summon): fischi e arrivano gli animali a darti una mano, come sempre. Ogni
-- tanto il primo fa un fischio lungo, "FIII-FIU'!", e accanto al nemico spunta un CARTELLO GIALLO
-- "ATTENZIONE: ANIMALI!" con la corsia che lo attraversa (l'avviso). Di corsa passano una paperella, un
-- coniglietto e un riccio arrotolato, uno dietro l'altro, e lo scansano di lato. Poi tornano indietro tutti
-- insieme in fila, "DI NUOVO!", e alla fine salutano contenti: "CIAO!". Nessun animale si fa male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SIGN = Color3.fromRGB(255, 210, 40)
	local LANE = Color3.fromRGB(255, 240, 150)
	local KINDS = {
		{ "bird", "duck", Color3.fromRGB(255, 220, 60), 2 },
		{ "quad", "rabbit", Color3.fromRGB(245, 245, 240), 2.2 },
		{ "quad", "hedgehog", Color3.fromRGB(150, 100, 60), 1.6 },
	}

	local function crossing(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SIGN)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 13
		S.hold(me, 2.6)
		S.say(me.model, "FIII-FIU'!", SIGN, 0.7)
		-- il cartello e la corsia che attraversa il nemico
		local post = S.part({ size = Vector3.new(0.3, 4, 0.3), color = Color3.fromRGB(150, 150, 155), mat = "Metal", life = 3.4, cf = CFrame.new(P - d * 4 - side * 3 + UP * 2) })
		local board = S.part({ size = Vector3.new(2.4, 2.4, 0.15), color = SIGN, life = 3.4, cf = S.face(P - d * 4 - side * 3 + UP * 4.6, -d) * CFrame.Angles(0, 0, math.pi / 4) })
		local lane = S.part({ size = Vector3.new(L * 2, 0.1, 3.6), color = LANE, neon = true, transp = 0.55, shadow = false, life = 3.2, cf = S.face(P + UP * 0.08, d) })
		S.say(board, "ATTENZIONE: ANIMALI!", SIGN, 1)
		S.warn(P, 3.5, 0.9, c)
		local pets = {}
		for i = 1, 3 do
			local kd = KINDS[i]
			local ok, m = pcall(S.prop, kd[1], kd[2], { kd[3] }, kd[4])
			if ok and m then
				pets[i] = m
				S.remove(m, 3.3)
				S.place(m, S.face(P - side * (L + 2 + i * 2), side))
			end
		end
		-- una corsa da un lato all'altro: ogni animale fa il suo tratto e spinge chi trova
		local function run(i, from, to, dur, dmg, opts)
			local m = pets[i]
			if not m then
				return
			end
			local face = G.flatDir(from, to)
			local prev = from
			local seen = {}
			S.anim(dur, function(a)
				if not m.Parent then
					return
				end
				local p = from:Lerp(to, a)
				local hop = (i == 2) and math.abs(math.sin(a * math.pi * 6)) * 1.5 or math.abs(math.sin(a * math.pi * 10)) * 0.3
				local roll = (i == 3) and CFrame.Angles(a * 25, 0, 0) or CFrame.new()
				S.place(m, S.face(p + UP * hop, face) * roll)
				if dmg > 0 and S.alive(rec) and me.alive then
					S.sweep(me, prev, p, 2, dmg, opts, seen)
				end
				prev = p
			end)
		end
		local hit1 = { knock = 18, stun = 0.3, fx = item.fx, bag = rec }
		for i = 1, 3 do
			G.after(0.9 + (i - 1) * 0.18, function()
				if S.alive(rec) then
					run(i, P - side * L, P + side * L, 0.7, 3 * k, hit1)
				end
			end, "animali corsa")
		end
		S.seq({
			{ 1.8, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local Q = t.alive and S.ground(G.pos(t)) or P
				if (Q - P).Magnitude > L then
					Q = P
				end
				S.warn(P + side * side:Dot(Q - P), 3.5, 0.6, c)
				S.say(P + side * L + UP * 4, "DI NUOVO!", SIGN, 0.6)
			end },
			-- tutti insieme in fila, di ritorno
			{ 2.4, function()
				if not S.alive(rec) then
					return
				end
				local hit2 = { knock = 30, up = 10, fx = item.fx, bag = rec }
				for i = 1, 3 do
					local off = d * ((i - 2) * 1.3)
					run(i, P + side * (L + 1) + off, P - side * (L + 1) + off, 0.5, (i == 2) and 6 * k or 0, hit2)
				end
				S.show("label", P + UP * 6, { tx = "TUTTI IN FILA!", c = SIGN, size = 1.1 })
			end },
			{ 2.95, function()
				for i = 1, 3 do
					if pets[i] and pets[i].Parent then
						S.show("glyphs", S.cf(pets[i]).Position + UP * 2, { tx = "♥", c = Color3.fromRGB(255, 120, 160), n = 3 })
					end
				end
				if pets[2] and pets[2].Parent then
					S.say(pets[2], "CIAO!", SIGN, 0.5)
				end
				S.fade(board, 0.3)
				S.fade(post, 0.3)
				S.fade(lane, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la traversata la chiama solo il primo animale
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return crossing(me, t, rec)
				end,
			}
		end,
	}
end
