-- GREMBIULE (stella S, shield): la bolla che ti ripara dagli schizzi e dai colpi resta. In piu' davanti a
-- te si gonfia un grembiule da cucina gigante col TASCONE: per due secondi tutto quello che ti sparano
-- finisce nella tasca, "IN TASCA!". Poi il grembiule si scrolla e svuota la tasca sul nemico: un mestolo,
-- una frusta e un mattarello gli piovono addosso uno dopo l'altro (i cerchi avvisano), "TOC!", "DLIN!",
-- "BONK!", con dentro anche i colpi che ha preso. Per finire una nuvola di farina: "PULITO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOTH = Color3.fromRGB(245, 245, 240)
	local RED = Color3.fromRGB(205, 50, 55)
	local WOOD = Color3.fromRGB(190, 140, 85)
	local STEEL = Color3.fromRGB(200, 205, 215)
	local TOOLS = {
		{ tx = "TOC!", dmg = 4, a = Vector3.new(0.4, 0.4, 3), ac = WOOD, b = Vector3.new(1.4, 1.4, 1.4), bc = WOOD, ball = true },
		{ tx = "DLIN!", dmg = 4, a = Vector3.new(0.35, 0.35, 2.4), ac = STEEL, b = Vector3.new(1.6, 1.6, 1.6), bc = STEEL, ball = true },
		{ tx = "BONK!", dmg = 7, a = Vector3.new(4, 0.9, 0.9), ac = WOOD, b = Vector3.new(5.6, 0.5, 0.5), bc = WOOD, roll = true },
	}

	local function apron(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CLOTH
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local d = G.flatDir(G.pos(u), G.pos(e))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.6
		local bib = S.part({ size = Vector3.new(2.4, 2.2, 0.2), color = cC, mat = "Fabric", life = L })
		local skirt = S.part({ size = Vector3.new(4, 3.4, 0.2), color = cC, mat = "Fabric", life = L })
		local pocket = S.part({ size = Vector3.new(2.6, 1.3, 0.35), color = cR, mat = "Fabric", life = L })
		local strapL = S.part({ size = Vector3.new(0.25, 1.6, 0.15), color = cR, mat = "Fabric", life = L })
		local strapR = S.part({ size = Vector3.new(0.25, 1.6, 0.15), color = cR, mat = "Fabric", life = L })
		local tieL = S.part({ size = Vector3.new(1.8, 0.25, 0.1), color = cR, mat = "Fabric", life = L })
		local tieR = S.part({ size = Vector3.new(1.8, 0.25, 0.1), color = cR, mat = "Fabric", life = L })
		local st = { caught = 0, sh = 0, grow = 0, lastSay = -9 }
		local AC = CFrame.new()
		S.loop(function(dt, t)
			if not bib.Parent then
				return false
			end
			local g = math.max(0.05, st.grow)
			AC = S.face(G.pos(u) + d * 3.5 + UP * (0.5 + 2 * (1 - g)), d) * CFrame.Angles(0, 0, math.sin(t * 40) * st.sh)
			local bulge = 0.35 + math.min(1.2, st.caught * 0.3)
			bib.CFrame = AC * CFrame.new(0, 1.6 * g, 0)
			skirt.CFrame = AC * CFrame.new(0, -1.2 * g, 0) * CFrame.Angles(math.sin(t * 6) * 0.06, 0, 0)
			pocket.Size = Vector3.new(2.6, 1.3, bulge)
			pocket.CFrame = AC * CFrame.new(0, -1.2 * g, -0.1 - bulge / 2)
			strapL.CFrame = AC * CFrame.new(-0.9, 3.4 * g, 0) * CFrame.Angles(0, 0, -0.4)
			strapR.CFrame = AC * CFrame.new(0.9, 3.4 * g, 0) * CFrame.Angles(0, 0, 0.4)
			tieL.CFrame = AC * CFrame.new(-2.7, 0.2, 0) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.5)
			tieR.CFrame = AC * CFrame.new(2.7, 0.2, 0) * CFrame.Angles(0, 0, -math.sin(t * 9 + 1) * 0.5)
			if t < 2 then
				local pp = pocket.Position
				local list = S.projectiles(u, pp, 9)
				for i = 1, #list do
					S.absorb(list[i])
					st.caught = st.caught + 1
					if t - st.lastSay > 0.5 then
						st.lastSay = t
						S.say(pocket, "IN TASCA!", cR, 0.5)
					end
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.grow = S.ease.back(a)
		end)
		S.say(bib, "TUTTO IN TASCA!", cR, 0.7)
		for i = 1, 3 do
			local tl = TOOLS[i]
			local T = 0.75 + (i - 1) * 0.55
			G.after(T, function()
				if not (u.alive and e) then
					return
				end
				local Pi = S.ground(e.alive and G.pos(e) or (G.pos(u) + d * 12))
				local r = (i == 3) and 4.5 or 3.5
				S.warn(Pi, r, 0.6, c)
				st.sh = 0.12
				G.after(0.3, function()
					st.sh = 0
				end, "grembiule scrollo")
				local h = S.part({ size = tl.a, color = tl.ac, shape = tl.roll and "Cylinder" or nil, mat = "Wood", life = 1.6 })
				local b = S.part({ size = tl.b, color = tl.bc, shape = tl.ball and "Ball" or "Cylinder", mat = tl.ball and "Metal" or "Wood", transp = (i == 2) and 0.4 or 0, life = 1.6 })
				local A = pocket.Position
				local Z = Pi + UP * 3
				S.anim(0.6, function(a)
					local p = A:Lerp(Z, a) + UP * 9 * math.sin(a * math.pi) * 0.9
					local cf = CFrame.lookAt(p, p + d) * CFrame.Angles(a * 8, a * 3, 0)
					h.CFrame = cf
					b.CFrame = cf * CFrame.new(0, 0, tl.roll and 0 or (-tl.a.Z / 2 - 0.4))
				end, function()
					if not u.alive then
						return
					end
					local dmg = tl.dmg
					if i == 3 and st.caught > 0 then
						dmg = dmg + math.min(6, st.caught * 2)
						S.say(Pi + UP * 8, "TE LI RENDO TUTTI!", cR, 0.7)
					end
					S.show("label", Pi + UP * 6, { tx = tl.tx, c = tl.ac, size = 0.8 + i * 0.15 })
					S.hit(u, Pi, r, dmg * k, { knock = 6 + i * 3, stun = 0.3, slow = (i == 3) and 1.5 or nil, up = (i == 3) and 14 or nil, fx = item.fx, bag = bag })
					if i == 3 then
						S.fx("cloud", { c = CLOTH, pos = Pi + UP * 2, r = 5, time = 1 })
						S.say(bib, "PULITO!", cR, 0.7)
					end
					local q = h.Position
					S.anim(0.4, function(a)
						local p = q + d * 4 * a + UP * 3 * math.sin(a * math.pi)
						h.CFrame = CFrame.new(p) * CFrame.Angles(a * 5, 0, a * 3)
						b.CFrame = h.CFrame * CFrame.new(0, 0, tl.roll and 0 or (-tl.a.Z / 2 - 0.4))
					end, function()
						S.fade(h, 0.2)
						S.fade(b, 0.2)
					end)
				end)
			end, "grembiule attrezzo")
		end
		G.after(3.1, function()
			for _, p in ipairs({ bib, skirt, pocket, strapL, strapR, tieL, tieR }) do
				S.fade(p, 0.3)
			end
		end, "grembiule fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				apron(ps, item)
			end, "grembiule")
		end,
	}
end
