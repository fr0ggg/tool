-- SPAZZOLINO (stella D, arma): le spazzolate normali restano. Al primo colpo e poi ogni 8, la
-- STRISCIA DI DENTIFRICIO: un tubetto gigante appare sopra di te e si strizza ("SQUISH!"), stendendo per
-- terra una striscia a tre colori verso il nemico (e' anche l'avviso). Poi uno spazzolone enorme
-- scende sulla striscia e la strofina avanti e indietro: due passate che fanno schiuma e bolle.
-- Chi e' pulito brilla con un "TING!" e scivola via sulla schiuma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PASTE = { Color3.fromRGB(245, 250, 255), Color3.fromRGB(90, 200, 255), Color3.fromRGB(240, 70, 80) }
	local FOAM = Color3.fromRGB(235, 250, 255)

	local function scrub(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local a0 = S.ground(G.pos(u) + dir * 3)
		local L = 16 * math.clamp(item.size or 1, 0.8, 1.4)
		local mid = a0 + dir * (L / 2)
		local b0 = a0 + dir * L
		-- il tubetto si strizza sopra di te
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.3, 1.3), color = PASTE[1], life = 1.2,
			cf = S.face(G.pos(u) + UP * 4, dir) * CFrame.Angles(0, math.pi / 2, 0) })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.8, 0.8), color = PASTE[3], life = 1.2,
			cf = tube.CFrame * CFrame.new(-1.5, 0, 0) })
		S.say(u.model, "SQUISH!", PASTE[2], 0.7)
		S.anim(0.6, function(a)
			if tube.Parent then
				tube.Size = Vector3.new(2.6 - a * 1.4, 1.3 + math.sin(a * 20) * 0.15, 1.3)
			end
		end, function()
			S.fade(tube, 0.3)
			S.fade(cap, 0.3)
		end)
		-- la striscia a tre colori si stende (avviso: 0,8 s prima della prima passata)
		local strips = {}
		for i = 1, 3 do
			strips[i] = S.part({ size = Vector3.new(0.9, 0.35, 0.1), color = PASTE[i], life = 3.2 })
		end
		S.anim(0.5, function(a)
			local len = math.max(0.1, L * a)
			for i = 1, 3 do
				if strips[i].Parent then
					strips[i].Size = Vector3.new(0.9, 0.35, len)
					strips[i].CFrame = S.face(a0 + dir * (len / 2) + side * ((i - 2) * 0.9) + UP * 0.2, dir)
				end
			end
		end)
		S.warn(mid, L / 2, 0.8, PASTE[2])
		-- lo spazzolone: manico + setole
		local handle = S.part({ size = Vector3.new(0.8, 0.8, 7), color = item.colors[1] or PASTE[2], life = 3 })
		local brist = S.part({ size = Vector3.new(3.2, 1.6, 2.2), color = PASTE[1], mat = "Fabric", life = 3 })
		local function placeBrush(p)
			brist.CFrame = S.face(p + UP * 1, side)
			handle.CFrame = S.face(p + UP * 2.4 + side * 4, side) * CFrame.Angles(math.rad(-15), 0, 0)
		end
		placeBrush(a0 + UP * 8)
		local seen = {}
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				local last = a0
				S.anim(1.2, function(a)
					if not brist.Parent then
						return
					end
					-- avanti e indietro: due passate
					local f = a < 0.5 and a * 2 or (1 - a) * 2
					local p = a0:Lerp(b0, f)
					placeBrush(p)
					if a > 0.48 and a < 0.52 then
						seen = {}
					end
					S.sweep(u, last, p, 3, 5 * k, { fx = item.fx, knock = 8, slow = 1.5, bag = w }, seen)
					last = p
					if math.random() < 0.25 then
						S.show("bubble", p + UP * 2, { tx = "o O o", c = FOAM, dur = 0.5 })
					end
				end, function()
					S.fade(handle, 0.3)
					S.fade(brist, 0.3)
				end)
			end },
			-- TING!: chi e' pulito brilla e scivola sulla schiuma
			{ 2.1, function()
				if not u.alive then
					return
				end
				local list = S.targets(u.team, mid, L / 2 + 1.5)
				for i = 1, #list do
					local t = list[i].u
					S.show("sparkle", t, { c = FOAM, n = 10 })
					S.show("label", t, { tx = "TING!", c = PASTE[2] })
					S.hitOne(u, t, 4 * k, { knock = 45, bag = w })
				end
				S.fx("cloud", { c = FOAM, pos = mid, r = L / 2, time = 0.8 })
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 then
				return false
			end
			return scrub(ps, item, w)
		end,
	}
end
