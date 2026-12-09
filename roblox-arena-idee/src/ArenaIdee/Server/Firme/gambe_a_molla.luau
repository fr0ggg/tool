-- GAMBE A MOLLA (stella N, move): il super salto che atterra con la scossa resta. In piu' dal tuo zaino
-- saltano fuori le GAMBE DI RISERVA: due stivali rossi su due molle e un paio di braghette, senza nessuno
-- sopra! Rimbalzano da sole fino al nemico, "BOING! BOING!", e gli fanno il CAN-CAN: calcio, "HOP!",
-- altro calcio, "HOP!" (ogni volta il cerchio e' l'avviso). Per finire la SPACCATA: le molle si aprono
-- di colpo, le braghette sbattono a terra e il prato trema, "TA-DAAN!". Poi le gambe si inchinano e spariscono.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(185, 190, 200)
	local RED = Color3.fromRGB(215, 45, 45)
	local SHORTS = Color3.fromRGB(60, 110, 220)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function legs(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or STEEL
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local L = 3.4
		local O = S.ground(G.pos(u))
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(O, P)
		local Q = S.ground(P - d * 3.2)
		local pelvis = S.part({ size = Vector3.new(2, 1, 1.2), color = SHORTS, mat = "Fabric", life = L })
		local parts = { pelvis }
		local leg = {}
		for s = 1, 2 do
			local rings = {}
			for j = 1, 4 do
				rings[j] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 0.9, 0.9), color = cS, mat = "Metal", life = L })
				parts[#parts + 1] = rings[j]
			end
			local boot = S.part({ size = Vector3.new(0.9, 0.8, 1.6), color = cR, life = L })
			parts[#parts + 1] = boot
			leg[s] = { rings = rings, boot = boot, kick = 0 }
		end
		local st = { pos = O, lift = 0, comp = 1, spread = 0, low = 0 }
		S.loop(function(dt, t)
			if not pelvis.Parent then
				return false
			end
			local len = 3 * st.comp
			local hip = st.pos + UP * (len + 1.2 + st.lift - st.low)
			local F = CFrame.lookAt(hip, hip + d)
			pelvis.CFrame = F
			for s = 1, 2 do
				local sg = (s == 1) and 1 or -1
				local Lc = F * CFrame.new(0.55 * sg, -0.4, 0) * CFrame.Angles(leg[s].kick, 0, st.spread * sg)
				for j = 1, 4 do
					leg[s].rings[j].CFrame = Lc * CFrame.new(0, -len * j / 4.5, 0) * VERT
				end
				leg[s].boot.CFrame = Lc * CFrame.new(0, -len - 0.3, -0.35)
			end
			return true
		end, L)
		S.say(pelvis, "BOING! BOING!", cR, 0.7)
		local mid = O:Lerp(Q, 0.5)
		local function hop(a0, a1, t0)
			S.seq({ { t0, function()
				S.anim(0.3, function(a)
					st.pos = a0:Lerp(a1, a)
					st.lift = math.sin(a * math.pi) * 4
					st.comp = 1 + 0.3 * math.sin(a * math.pi)
				end, function()
					st.comp = 0.7
					S.anim(0.12, function(a)
						st.comp = 0.7 + 0.3 * a
					end)
				end)
			end } })
		end
		hop(O, mid, 0.05)
		hop(mid, Q, 0.38)
		G.after(0.65, function()
			S.warn(P, 4, 0.6, c)
		end, "gambe avviso")
		local function kick(s, t0, label, warnNext)
			S.seq({ { t0, function()
				S.anim(0.15, function(a)
					leg[s].kick = 1.6 * S.ease.out(a)
				end, function()
					S.anim(0.2, function(a)
						leg[s].kick = 1.6 * (1 - a)
					end)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = label, c = cR, size = 1 })
				S.hit(u, P, 4, 4 * k, { knock = 8, fx = item.fx, bag = bag })
				if warnNext then
					S.warn(P, warnNext, 0.6, c)
				end
			end } })
		end
		G.after(0.7, function()
			S.say(pelvis, "CAN-CAN!", SHORTS, 0.6)
		end, "gambe cancan")
		kick(1, 1.25, "HOP!", 4)
		kick(2, 1.85, "HOP!", 5)
		S.seq({
			{ 2.25, function()
				S.anim(0.2, function(a)
					st.spread = 1.45 * S.ease.out(a)
					st.low = 2.6 * a
				end)
			end },
			{ 2.45, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TA-DAAN!", c = cR, size = 1.3 })
				S.fx("quake", { pos = Q, r = 5 })
				S.shake(Q, 0.5)
				S.hit(u, P, 5, 7 * k, { knock = 10, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.85, function()
				for i = 1, #parts do
					S.fade(parts[i], 0.35)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			legs(ps, item)
		end,
	}
end
