-- BOTOLA DEL PALCO (stella M, trap): le botole che si aprono sotto i piedi restano. In piu' sotto il nemico
-- spunta un pezzo di palco con l'occhio di bue: "IN SCENA!". La botola e' un ascensore di scena: schizza in
-- alto e lo lancia in aria come la star dello spettacolo, "TA-DAAA!". Poi ridiscende, si spalanca in due
-- ante e lo inghiotte: "USCITA DI SCENA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 100, 60)
	local DARK = Color3.fromRGB(90, 58, 34)
	local GOLD = Color3.fromRGB(255, 215, 90)

	local function stage(rec, u, spot)
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or WOOD
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, GOLD)
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local L = 3.9
		local floor = S.part({ size = Vector3.new(8, 0.4, 8), cf = S.face(P + UP * 0.2, d), color = cD, mat = "WoodPlanks", life = L })
		local pit = S.part({ size = Vector3.new(3.5, 0.1, 3.5), cf = S.face(P + UP * 0.42, d), color = Color3.fromRGB(10, 10, 12), life = L })
		local piston = S.part({ size = Vector3.new(1, 1, 1), color = Color3.fromRGB(120, 120, 130), mat = "Metal", life = L })
		local halves = {
			S.part({ size = Vector3.new(1.8, 0.4, 3.6), color = cW, mat = "Wood", life = L }),
			S.part({ size = Vector3.new(1.8, 0.4, 3.6), color = cW, mat = "Wood", life = L }),
		}
		local st = { h = 0, open = 0 }
		S.loop(function()
			if not floor.Parent then
				return false
			end
			local base = S.face(P + UP * (0.65 + st.h), d)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				halves[i].CFrame = base * CFrame.new(s * 1.8, 0, 0) * CFrame.Angles(0, 0, s * st.open) * CFrame.new(-s * 0.9, 0, 0)
			end
			if st.h > 0.05 then
				piston.Size = Vector3.new(1, st.h, 1)
				piston.CFrame = CFrame.new(P + UP * (0.45 + st.h / 2))
			else
				piston.CFrame = CFrame.new(P - UP * 5)
			end
			return S.alive(rec)
		end, L)
		S.say(P + UP * 8, "IN SCENA!", c, 0.8)
		S.show("spot", P, { c = GOLD, r = 3, dur = 1.4 })
		S.warn(P, 2.8, 0.9, c)
		S.seq({
			{ 0.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.2, function(a)
					st.h = 7 * S.ease.out(a)
				end)
				S.show("label", P + UP * 10, { tx = "TA-DAAA!", c = GOLD, size = 1.3 })
				S.show("confetti", P + UP * 6, { c = GOLD, c2 = Color3.fromRGB(230, 60, 80), n = 14 })
				S.hit(u, P, 2.8, 5 * k, { knock = 0, up = 28, fx = item.fx, bag = rec })
			end },
			{ 1.4, function()
				S.anim(0.35, function(a)
					st.h = 7 * (1 - a)
				end)
			end },
			{ 1.8, function()
				S.say(P + UP * 7, "USCITA DI SCENA!", Color3.fromRGB(230, 60, 80), 0.8)
				S.warn(P, 3, 0.7, Color3.fromRGB(230, 60, 80))
			end },
			{ 2.5, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.2, function(a)
					st.open = 1.45 * S.ease.out(a)
				end)
				S.fx("pit", { pos = P, r = 3 })
				S.show("label", P + UP * 6, { tx = "GIU'!", c = c, size = 1.2 })
				S.hit(u, P, 3, 7 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
			end },
			{ 3.2, function()
				S.anim(0.2, function(a)
					st.open = 1.45 * (1 - a)
				end, function()
					S.show("label", P + UP * 4, { tx = "CLAC!", c = cW, size = 0.9 })
				end)
			end },
			{ 3.45, function()
				for _, p in ipairs({ floor, pit, halves[1], halves[2] }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive then
					stage(rec, u, spot)
				end
			end, "botola del palco")
		end,
	}
end
