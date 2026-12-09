-- PULLMAN DEL TOUR (stella P, mount): il pullman della band corre e le casse sparano note come sempre.
-- Ogni tanto pero' inchioda, "TAPPA DEL TOUR!", e si spalanca il portellone dei bagagli: tre BAULI neri
-- dagli spigoli d'argento volano fuori e atterrano attorno al nemico (un cerchio per ognuno), "MONTIAMO IL
-- PALCO!". Per ultima arriva la cassa piu' grossa, la band conta "UN! DUE! TRE! QUATTRO!" (il cerchio
-- grande avvisa) e parte il primo accordo del concerto: "BUUUM!", un'onda di bassi che spazza via tutti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local VIOLET = Color3.fromRGB(150, 70, 230)

	local function gig(me, t, rec, hatch, side)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cV = item.colors[2] or VIOLET
		local c = G.fxColor(item.fx, cV)
		S.hold(me, 3.2)
		S.say(model, "TAPPA DEL TOUR!", cV, 0.8)
		if hatch then
			hatch:open(0.3, 100)
		end
		local P = S.ground(G.pos(t))
		local d = G.flatDir(G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local from = (S.cf(model) * CFrame.new(side, 2, 0)).Position
		local L = 3.6
		local spots = { P - s * 2.6, P + s * 2.6, P + d * 2.6 }
		for i = 1, 3 do
			local at = 0.3 + (i - 1) * 0.35
			local spot = spots[i]
			G.after(at, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local box = S.part({ size = Vector3.new(2.2, 1.6, 1.6), color = BLACK, mat = "Metal", pos = from, life = L - at })
				local band = S.part({ size = Vector3.new(2.3, 0.3, 1.7), color = SILVER, mat = "Metal", pos = from, life = L - at })
				S.warn(spot, 2.2, 0.6, c)
				S.loop(function()
					if not (box.Parent and band.Parent) then
						return false
					end
					band.CFrame = box.CFrame
					return true
				end, L - at)
				S.fly(box, from, spot + UP * 0.8, 0.6, 6, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					box.CFrame = S.face(spot + UP * 0.8, d)
					S.fx("thud", { pos = spot, r = 2 })
					S.show("label", spot + UP * 4, { tx = "TUD!", c = SILVER, size = 0.7 })
					S.hit(me, spot, 2.2, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end, 1)
			end, "pullman baule")
		end
		G.after(1, function()
			if S.alive(rec) then
				S.say(model, "MONTIAMO IL PALCO!", cV, 0.8)
			end
		end, "pullman palco")
		-- la cassa grande e il conto della band
		G.after(1.4, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local back = P + d * 4.4
			local amp = S.part({ size = Vector3.new(3, 3, 1.8), color = BLACK, mat = "Fabric", pos = from, life = 2.2 })
			local cone = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.2, 2.2), color = SILVER, pos = from, life = 2.2 })
			S.loop(function()
				if not (amp.Parent and cone.Parent) then
					return false
				end
				cone.CFrame = amp.CFrame * CFrame.new(0, 0, -0.95) * CFrame.Angles(0, math.pi / 2, 0)
				return true
			end, 2.2)
			S.fly(amp, from, back + UP * 1.5, 0.5, 6, function()
				amp.CFrame = S.face(back + UP * 1.5, -d)
			end)
			S.warn(P, 5, 1.2, c)
			local words = { "UN!", "DUE!", "TRE!", "QUATTRO!" }
			for i = 1, 4 do
				G.after(0.25 + (i - 1) * 0.25, function()
					if S.alive(rec) then
						S.show("label", P + UP * (6 + i * 0.4), { tx = words[i], c = cV, size = 0.7 + i * 0.1 })
					end
				end, "pullman conto")
			end
			G.after(1.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "BUUUM!", c = c, size = 1.4 })
				S.show("ring", back + UP * 1.5, { c = cV, r = 6, n = 3, dur = 0.5 })
				S.show("glyphs", P + UP * 2, { tx = "~", c = cV, n = 8, mode = "burst" })
				S.shake(P, 0.6)
				S.hit(me, P, 5, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
				S.anim(0.3, function(a)
					if amp.Parent then
						amp.Size = Vector3.new(3, 3, 1.8) * (1 + 0.15 * math.sin(a * math.pi * 4))
					end
				end)
			end, "pullman accordo")
		end, "pullman cassa")
		G.after(2.9, function()
			if hatch and model.Parent then
				hatch:close(0.3)
			end
		end, "pullman chiude")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			local model = u.model
			local h = S.height(model)
			local okE, ext = pcall(function()
				return model:GetExtentsSize()
			end)
			if not (okE and typeof(ext) == "Vector3") then
				ext = Vector3.new(h * 0.7, h, h * 1.6)
			end
			local side = ext.X * 0.5 + 0.1
			local hatch = S.lid(model, {
				size = Vector3.new(0.2, math.max(1, h * 0.3), math.max(1.5, ext.Z * 0.3)),
				pos = Vector3.new(side, h * 0.35, 0),
				hinge = Vector3.new(0, math.max(1, h * 0.3) / 2, 0),
				axis = "z",
				color = rec.item.colors[1] or BLACK,
			})
			u.special = {
				every = 7,
				range = 16,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return gig(me, t, rec, hatch, side + 1)
				end,
			}
		end,
	}
end
