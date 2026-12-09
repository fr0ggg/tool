-- GIOCO DELLA CAMPANA (stella M, buff): le molle nelle gambe (salto e corsa) restano. In piu' un GESSETTO
-- gigante vola verso il nemico e gli disegna davanti la campana: 1, 2, la casella doppia 3-4, il 5 e il
-- CIELO tondo proprio sotto di lui (le caselle sono l'avviso). Poi arrivano saltellando due scarpe da
-- ginnastica giganti: "UNO!", "DUE!" su un piede solo, "TRE-QUATTRO!" a piedi uniti, "CINQUE!"... e nel
-- CIELO saltano altissime e pestano giu' insieme: "CIELO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHALK = Color3.fromRGB(245, 245, 240)
	local SOLE = Color3.fromRGB(250, 250, 250)

	local function hopscotch(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CHALK
		local cS = item.colors[2] or Color3.fromRGB(255, 120, 170)
		local c = G.fxColor(item.fx, cS)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 16))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = 3.9
		-- caselle: centro, numero, piede (0 = destro, 2 = due piedi), danno
		local boxes = {
			{ P - d * 12.5, "UNO!", 0 },
			{ P - d * 9.5, "DUE!", 0 },
			{ P - d * 6.5 + side * 1.5, "TRE-QUATTRO!", 2 },
			{ P - d * 3.5, "CINQUE!", 0 },
		}
		local chalk = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), cf = CFrame.new(G.pos(u) + UP * 3), color = cC, life = 1.4 })
		local slabs = {}
		for i = 1, 4 do
			local b = boxes[i]
			G.after(0.1 + i * 0.12, function()
				if not u.alive then
					return
				end
				local at = S.ground(b[1]) + UP * 0.06
				local w = (b[3] == 2) and 6 or 3
				local cen = (b[3] == 2) and (at - side * 1.5) or at
				slabs[#slabs + 1] = S.part({ size = Vector3.new(w - 0.3, 0.1, 2.7), cf = S.face(cen, d), color = cC, transp = 0.35, life = T - i * 0.1 })
				S.show("label", cen + UP * 1.5, { tx = tostring(i == 3 and "3 4" or (i == 4 and 5 or i)), c = cC, size = 0.6 })
				chalk.CFrame = CFrame.new(cen + UP * 1.6) * CFrame.Angles(0.6, 0, 0.9)
			end, "campana gesso")
		end
		G.after(0.75, function()
			if not u.alive then
				return
			end
			local sky = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 6.5, 6.5), cf = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2), color = cC, transp = 0.35, life = T - 0.6 })
			slabs[#slabs + 1] = sky
			S.say(P + UP * 4, "CIELO", cC, 1)
			S.fade(chalk, 0.3)
		end, "campana cielo")
		-- le due scarpe: suola, tomaia, punta
		local shoes = {}
		for s = 1, 2 do
			local sole = S.part({ size = Vector3.new(1.6, 0.45, 3.2), color = SOLE, life = T })
			local up = S.part({ size = Vector3.new(1.45, 1.1, 2.2), color = cS, mat = "Fabric", life = T })
			local toe = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.2, 1.5), color = cS, mat = "Fabric", life = T })
			shoes[s] = { sole = sole, up = up, toe = toe, pos = G.pos(u) + side * (s == 1 and 1 or -1) * 1.1 + UP * 4 }
		end
		S.loop(function(dt, t)
			if not shoes[1].sole.Parent then
				return false
			end
			for s = 1, 2 do
				local sh = shoes[s]
				local cf = S.face(sh.pos, d)
				sh.sole.CFrame = cf * CFrame.new(0, 0.22, 0)
				sh.up.CFrame = cf * CFrame.new(0, 0.95, 0.4)
				sh.toe.CFrame = cf * CFrame.new(0, 0.7, -1)
			end
			return t < T - 0.05
		end, T)
		-- un saltello: dove scendono le due scarpe (il piede sinistro resta su se salta sul destro)
		local function hop(i, t0, dur, hgt, center, both, label, r, dmg, opts)
			G.after(t0, function()
				if not u.alive then
					return
				end
				for s = 1, 2 do
					local sh = shoes[s]
					local from = sh.pos
					local off = side * (s == 1 and 1 or -1) * ((both or s == 1) and 1.5 or 0.8)
					local lift = (both or s == 1) and 0 or 1.8
					local to = S.ground(center) + off + UP * lift
					S.anim(dur, function(a)
						sh.pos = from:Lerp(to, a) + UP * hgt * math.sin(a * math.pi)
					end)
				end
				G.after(dur, function()
					if not u.alive then
						return
					end
					S.show("label", center + UP * 3.5, { tx = label, c = cS, size = (i == 5) and 1.5 or 0.8 })
					S.fx("thud", { pos = S.ground(center), r = r })
					S.hit(u, S.ground(center), r, dmg * k, opts)
				end, "campana pestata")
			end, "campana salto")
		end
		local small = { knock = 6, fx = item.fx, bag = bag }
		for i = 1, 4 do
			local b = boxes[i]
			local cen = (b[3] == 2) and (b[1] - side * 1.5) or b[1]
			hop(i, 0.9 + (i - 1) * 0.35, 0.3, 2.5, cen, b[3] == 2, b[2], (b[3] == 2) and 3 or 2, 2, small)
		end
		G.after(2.0, function()
			if u.alive then
				S.warn(P, 4.5, 0.85, Color3.fromRGB(255, 90, 120))
			end
		end, "campana avviso")
		hop(5, 2.3, 0.55, 9, P, true, "CIELO!", 4.5, 9, { knock = 16, up = 18, stun = 0.5, fx = item.fx, bag = bag })
		G.after(3.1, function()
			if not shoes[1].sole.Parent then
				return
			end
			S.show("sparkle", P + UP * 2, { c = cC, c2 = cS, n = 10 })
			for s = 1, 2 do
				local sh = shoes[s]
				for _, p in ipairs({ sh.sole, sh.up, sh.toe }) do
					S.fade(p, 0.5)
				end
			end
			for i = 1, #slabs do
				if slabs[i].Parent then
					S.fade(slabs[i], 0.6)
				end
			end
		end, "campana fine")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				hopscotch(ps, item)
			end, "gioco_campana")
		end,
	}
end
