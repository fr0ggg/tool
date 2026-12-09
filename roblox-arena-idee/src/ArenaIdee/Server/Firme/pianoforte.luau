-- PIANOFORTE (stella C): un'ombra nera si allarga sotto il nemico piu' vicino e il pianoforte a coda
-- cade dal cielo con un accordo stonato: "DLONG!". Poi, piantato per terra, si mette a SUONARE da solo:
-- i tasti si abbassano uno dopo l'altro, il coperchio si apre e ne saltano fuori tre note giganti,
-- ognuna sul suo cerchio d'avviso ("DO?", "RE?", "MI...NO!"), sempre piu' stonate e piu' grosse.
-- Finale: il coperchio sbatte giu' con un "SBAM!" e un'onda d'urto tutt'intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local IVORY = Color3.fromRGB(245, 240, 225)
	local GOLD = Color3.fromRGB(255, 215, 90)
	local NOTES = { "DO?", "RE?", "MI...NO!" }

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.7, 2.5)
		local c = G.fxColor(item.fx, GOLD)
		local tg = S.enemy(u, 60)
		local P = S.ground(tg and G.pos(tg) or spot)
		local face = G.flatDir(P, G.pos(u))
		if face.Magnitude < 0.1 then
			face = -dir
		end
		-- 1) l'ombra che si allarga: insegue il nemico per 0,4 s, poi si ferma (avviso 0,6 s)
		local shadow = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = BLACK, transp = 0.5, life = 1.2 })
		local fixed = false
		S.anim(1, function(a)
			if not fixed and a >= 0.4 then
				fixed = true
				S.warn(P, 4.5 * size, 0.6, c)
				S.say(P + UP * 5, "...", IVORY, 0.6)
			elseif not fixed and tg and tg.alive then
				P = S.ground(G.pos(tg))
			end
			if shadow.Parent then
				local r = 1 + 8 * size * a
				shadow.Size = Vector3.new(0.15, r, r)
				shadow.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		local piano = S.model(item, { height = 4 * size })
		rec.model = piano
		S.place(piano, S.face(P + UP * 60, face))
		S.seq({
			{ 0.6, function()
				if piano.Parent then
					local f = G.flatDir(P, G.pos(u))
					if f.Magnitude > 0.1 then
						face = f
					end
					S.place(piano, S.face(P + UP * 40, face))
					S.fly(piano, P + UP * 40, P, 0.4, 0, nil, 0)
				end
			end },
			-- 2) schianto: accordo stonato
			{ 1, function()
				S.remove(shadow)
				if not (S.alive(rec) and piano.Parent and u.alive) then
					return
				end
				S.place(piano, S.face(P, face))
				S.boom(u, P + UP, 4.5 * size, 14 * k, { fx = item.fx, knock = 45, c = c, bag = rec })
				S.fx("crater", { pos = P, r = 4 * size })
				S.shake(P, 1.5)
				S.show("label", P + UP * 6 * size, { tx = "DLONG!", c = c })
				S.show("glyphs", P + UP * 3, { tx = "#b?", c = IVORY, mode = "burst", n = 12 })
			end },
			-- 3) i tasti si muovono da soli e il coperchio si apre
			{ 1.6, function()
				if not (S.alive(rec) and piano.Parent) then
					return
				end
				local h = S.height(piano)
				local side = Vector3.new(-face.Z, 0, face.X)
				local keys = {}
				for i = 1, 7 do
					local kp = S.part({ size = Vector3.new(0.35, 0.25, 0.9) * size, color = (i % 2 == 0) and BLACK or IVORY, life = 6 })
					keys[i] = kp
				end
				local base = P + face * 2.2 * size + UP * h * 0.55
				S.loop(function(dt, t)
					if t > 5.2 or not (S.alive(rec) and piano.Parent) then
						for i = 1, #keys do
							S.remove(keys[i])
						end
						return false
					end
					for i = 1, #keys do
						local dn = math.max(0, math.sin(t * 9 - i * 0.8)) * 0.3 * size
						keys[i].CFrame = S.face(base + side * (i - 4) * 0.4 * size - UP * dn, face)
					end
					return true
				end, 6)
				rec.lid = S.lid(piano, { size = Vector3.new(2.8, 0.2, 3.2) * size, pos = Vector3.new(0, h * 0.75, 0), color = BLACK, hinge = Vector3.new(1.4 * size, 0, 0), axis = "z" })
				rec.lid:open(0.5, 70)
				S.say(piano, "LA LA LAAA?", GOLD, 1)
			end },
		})
		-- 4) tre note giganti, ognuna col suo avviso
		for i = 1, 3 do
			local t0 = 2.3 + (i - 1) * 1.1
			local L
			S.seq({
				{ t0, function()
					if not (S.alive(rec) and piano.Parent and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					L = S.ground(e and G.pos(e) or (P - face * (6 + i * 2)))
					S.warn(L, (2.5 + i * 0.6) * size, 0.7, c)
					S.say(L + UP * 4, NOTES[i], (i == 3) and Color3.fromRGB(255, 90, 90) or IVORY, 0.8)
				end },
				{ t0 + 0.2, function()
					if not (L and S.alive(rec) and piano.Parent and u.alive) then
						return
					end
					local note = S.prop("symbol", "note", { BLACK, IVORY }, (1.5 + i * 0.5) * size)
					local from = P + UP * S.height(piano)
					S.place(note, CFrame.new(from))
					S.fly(note, from, L + UP, 0.5, 6, function()
						S.remove(note)
						if S.alive(rec) and u.alive then
							S.hit(u, L + UP * 1.5, (2.5 + i * 0.6) * size, (4 + i) * k, { fx = item.fx, knock = 25 + i * 10, bag = rec })
							S.fx("pulse", { pos = L, r = 3 + i, c = c })
							S.show("ring", L + UP, { c = c, n = i })
						end
					end, 2)
				end },
			})
		end
		-- 5) il coperchio sbatte: onda d'urto
		S.seq({
			{ 5.9, function()
				if not (S.alive(rec) and piano.Parent and u.alive) then
					return
				end
				S.warn(P, 7 * size, 0.6, c)
				S.say(piano, "BASTA!", Color3.fromRGB(255, 90, 90), 0.6)
			end },
			{ 6.5, function()
				if not (S.alive(rec) and piano.Parent and u.alive) then
					return
				end
				if rec.lid then
					rec.lid:close(0.15)
				end
				S.hit(u, P + UP * 1.5, 7 * size, 8 * k, { knock = 70, fx = item.fx, bag = rec })
				S.fx("quake", { pos = P, r = 7 * size })
				S.show("label", P + UP * 6 * size, { tx = "SBAM!", c = IVORY })
			end },
			{ 7.4, function()
				if piano.Parent then
					S.show("smoke", P + UP, { c = Color3.fromRGB(200, 200, 200), n = 8 })
					S.fade(piano, 0.6)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 8.5
			rec.expires = G.now() + 8.5
			run(rec, spot, dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
		end,
	}
end
