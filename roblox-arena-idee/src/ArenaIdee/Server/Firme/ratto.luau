-- RATTO (stella F, creatura): i ratti mordono a sciame come sempre, ma il capobanda ha un piano. Quando e'
-- vicino al nemico si ferma e srotola una mappetta con una X rossa: "IL PIANO!". Per terra si disegnano
-- tre linee tratteggiate che arrivano al nemico da tre lati, e in cima a ognuna sbuca un ratto: "AGLI
-- ORDINI!". Al "VIA!" corrono lungo le linee e arrivano tutti insieme su di lui: "SQUIIIT!". Poi tornano
-- di corsa ai loro posti e spariscono in uno sbuffo. "PIANO RIUSCITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUR = Color3.fromRGB(120, 115, 110)
	local PINK = Color3.fromRGB(240, 160, 170)
	local PAPER = Color3.fromRGB(240, 225, 185)

	local function plan(me, t, rec)
		local model = me.model
		local u = S.owner(rec)
		if not (model and model.Parent and t and t.alive and u and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local c1 = item.colors[1] or FUR
		local c2 = item.colors[2] or PINK
		local cfx = G.fxColor(item.fx, Color3.fromRGB(255, 240, 120))
		S.hold(me, 2.4)
		local base = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local f = G.flatDir(base, P)
		if f.Magnitude < 0.1 then
			f = me.facing or Vector3.new(0, 0, -1)
		end
		-- la mappa del piano srotolata davanti al capobanda
		local M = base + f * 1.8 + UP * 0.1
		local map = S.part({ size = Vector3.new(2.6, 0.08, 0.2), color = PAPER, life = 2.6, cf = S.face(M, f) })
		local mark = S.part({ size = Vector3.new(0.9, 0.1, 0.18), color = Color3.fromRGB(220, 40, 40), life = 2.6, transp = 1 })
		S.anim(0.25, function(a)
			if map.Parent then
				map.Size = Vector3.new(2.6, 0.08, 0.2 + 1.8 * a)
			end
		end, function()
			if mark.Parent then
				mark.Transparency = 0
				mark.CFrame = S.face(M + UP * 0.06, f) * CFrame.Angles(0, math.rad(45), 0)
			end
		end)
		S.say(model, "IL PIANO!", c2, 0.7)
		S.show("label", M + UP * 3, { tx = "X", c = Color3.fromRGB(220, 40, 40), size = 1 })
		-- tre linee tratteggiate che arrivano da tre lati
		local R = 9
		local a0 = math.atan2(f.Z, f.X) + math.pi
		local rats, starts, dots = {}, {}, {}
		for i = 1, 3 do
			local ang = a0 + (i - 2) * 1.1
			starts[i] = S.ground(P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
			for j = 1, 4 do
				local q = starts[i]:Lerp(P, j / 5) + UP * 0.06
				local dot = S.part({ size = Vector3.new(0.5, 0.06, 1), color = cfx, neon = true, life = 2.4, transp = 1, cf = S.face(q, G.flatDir(starts[i], P)) })
				dots[#dots + 1] = dot
				G.after(0.2 + j * 0.08, function()
					if dot.Parent then
						dot.Transparency = 0.1
					end
				end, "ratto tratteggio")
			end
			local r = S.prop("quad", "rat", { c1, c2 }, 1.3 * sz)
			S.remove(r, 2.4)
			rats[i] = r
			S.place(r, S.face(starts[i], G.flatDir(starts[i], P)))
			S.fx("poof", { pos = starts[i], r = 1.2, c = c1 })
		end
		S.seq({
			{ 0.6, function()
				S.warn(P, 3.5, 0.9, cfx)
				for i = 1, 3 do
					if rats[i].Parent then
						S.say(rats[i], "AGLI ORDINI!", c2, 0.5)
					end
				end
			end },
			{ 1.1, function()
				S.say(model, "VIA!", c2, 0.4)
				for i = 1, 3 do
					local r = rats[i]
					local from = starts[i]
					local dd = G.flatDir(from, P)
					S.anim(0.4, function(a)
						if r.Parent then
							S.place(r, S.face(from:Lerp(P - dd * 0.8, a) + UP * math.abs(math.sin(a * 16)) * 0.3, dd))
						end
					end)
				end
			end },
			{ 1.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "SQUIIIT!", c = c2, size = 1.2 })
				S.show("glyphs", P + UP * 3, { tx = "!!!", c = c2, n = 4, mode = "spin", dur = 0.7 })
				S.fx("pop", { pos = P + UP, r = 3, c = c1 })
				S.hit(u, P, 3.5, 9 * k, { knock = 20, up = 8, stun = 0.5, fx = item.fx, bag = rec })
				for i = 1, 3 do
					local r = rats[i]
					if r.Parent then
						local from = S.cf(r).Position
						local back = S.ground(starts[i])
						S.fly(r, from, back, 0.4, 3, function()
							S.fx("poof", { pos = back, r = 1.5, c = c1 })
							S.remove(r)
						end)
					end
				end
			end },
			{ 1.9, function()
				S.say(model, "PIANO RIUSCITO!", c2, 0.6)
				for i = 1, #dots do
					S.fade(dots[i], 0.3)
				end
				S.fade(map, 0.4)
				S.fade(mark, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.rattoCapo or not u.model then
				return
			end
			rec.rattoCapo = u
			u.special = {
				every = 6,
				range = 12,
				pause = 2.4,
				next = G.now() + 1.2,
				fn = function(me, t)
					return plan(me, t, rec)
				end,
			}
		end,
	}
end
