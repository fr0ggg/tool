-- MACCHINA DA CUCIRE (stella J, shoot): i punti a raffica che ti incollano a terra restano. Al primo colpo
-- e poi ogni quindici un AGO gigante corre per terra da dietro il nemico fino a te, "TAC TAC TAC!", e
-- lascia una cucitura tratteggiata (l'avviso). Poi "TIRA IL FILO!": il pavimento si ARRICCIA come stoffa,
-- tre pieghe corrono lungo la cucitura verso di te e trascinano il nemico, che vola via tra i bottoni.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(215, 215, 225)
	local RED = Color3.fromRGB(220, 40, 60)
	local CLOTH = Color3.fromRGB(240, 225, 200)

	local function gather(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cT = G.fxColor(item.fx, item.colors[2] or RED)
		local cC = item.colors[1] or CLOTH
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local E = P + d * 6
		local Z = A + d * 3
		local len = (E - Z).Magnitude
		local mid = (E + Z) / 2
		S.part({ size = Vector3.new(4.5, 0.08, len), color = cC, mat = "Fabric", transp = 0.35, life = 1.9, cf = S.face(mid + UP * 0.06, d) })
		S.warn(P, 3, 1.0, cT)
		S.say(u.model, "AGO E FILO!", cT, 0.7)
		local needle = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 0.35, 0.35), color = SILVER, mat = "Metal", life = 1.1 })
		local thread = S.part({ size = Vector3.new(0.15, 3, 0.15), color = cT, neon = true, life = 1.1 })
		local dashes = 0
		S.anim(0.8, function(a)
			local p = E:Lerp(Z, a)
			local bob = math.abs(math.sin(a * 40)) * 1.4
			needle.CFrame = CFrame.new(p + UP * (1.7 + bob)) * CFrame.Angles(0, 0, math.pi / 2)
			thread.CFrame = CFrame.new(p + UP * (4.4 + bob))
			local want = math.floor(a * len / 1.7)
			while dashes < want and dashes < 16 do
				dashes = dashes + 1
				local q = E - d * (dashes * 1.7)
				S.part({ size = Vector3.new(0.25, 0.12, 0.9), color = cT, neon = true, life = 1.6 - a * 0.7, cf = S.face(q + UP * 0.12, d) })
			end
		end, function()
			S.remove(needle)
			S.remove(thread)
		end)
		S.say(P + UP * 4, "TAC TAC TAC!", SILVER, 0.7)
		-- tira il filo: tre pieghe corrono verso di te
		G.after(1.0, function()
			if not u.alive then
				return
			end
			S.show("label", Z + UP * 6, { tx = "TIRA IL FILO!", c = cT, size = 1 })
			local folds = {}
			for i = 1, 3 do
				folds[i] = S.part({ shape = "Wedge", size = Vector3.new(4.5, 1.6, 1.8), color = cC, mat = "Fabric", life = 0.9 })
			end
			local seen = {}
			local last = E + UP
			S.anim(0.5, function(a)
				for i = 1, 3 do
					local f = math.clamp(a * 1.3 - (i - 1) * 0.15, 0, 1)
					local p = E:Lerp(Z, f)
					local hgt = math.sin(f * math.pi) * 1.4
					folds[i].CFrame = S.face(p + UP * (hgt * 0.5), -d)
					folds[i].Size = Vector3.new(4.5, math.max(0.2, hgt + 0.2), 1.8)
				end
				local lead = E:Lerp(Z, math.clamp(a * 1.3, 0, 1)) + UP
				S.sweep(u, last, lead, 2.4, 6 * k, { knock = 22, up = 12, slow = 1, fx = item.fx, bag = w }, seen)
				last = lead
			end, function()
				S.show("label", P + UP * 6, { tx = "ARRICCIATO!", c = cC, size = 1.1 })
				S.show("props", P + UP * 2, { c = cT, n = 6, mode = "cyl", dur = 0.6 })
				for i = 1, 3 do
					S.fade(folds[i], 0.3)
				end
			end)
		end, "cucire")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 15 ~= 1 or G.now() - (w.orloT or -10) < 3.5 then
				return
			end
			w.orloT = G.now()
			gather(ps, item, w)
		end,
	}
end
