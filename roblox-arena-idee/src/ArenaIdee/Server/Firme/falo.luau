-- FALO' (stella G, potere): il fuoco che scotta resta. In piu' accanto a te si alza una catasta altissima
-- di tre tronchi in fiamme. "CRAC... CRAC...": a terra si accendono tre file di cerchi a ventaglio verso il
-- nemico e i tronchi crollano uno dopo l'altro come alberi tagliati, sbattendo giu' infuocati lungo le file.
-- Dalle braci rimaste salta fuori una pigna rovente che vola sul nemico e scoppia: "PIGNA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 130, 30)
	local LOG = Color3.fromRGB(110, 70, 40)
	local PINE = Color3.fromRGB(140, 90, 50)

	local function collapse(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local fc = G.fxColor(item.fx, FIRE)
		local foe = S.enemy(u, 45)
		local me = S.ground(G.pos(u))
		local d0 = foe and G.flatDir(me, G.pos(foe)) or S.dir(u, ps.aim)
		local F = S.ground(me + d0 * 2.5)
		-- mira bloccata subito: le file di cerchi restano ferme fino al crollo
		local P = foe and foe.alive and S.ground(G.pos(foe)) or S.ground(F + d0 * 14)
		local d = G.flatDir(F, P)
		local L = math.clamp((P - F).Magnitude + 2, 8, 20)
		local embers = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3, 3), cf = CFrame.new(F + UP * 0.2) * CFrame.Angles(0, 0, math.rad(90)), color = fc, neon = true, transp = 0.2, life = 3.6 })
		local logs, flames, ang, dirs = {}, {}, {}, {}
		for i = 1, 3 do
			local a = (i - 2) * 0.28
			local ca, sa = math.cos(a), math.sin(a)
			dirs[i] = Vector3.new(d.X * ca - d.Z * sa, 0, d.X * sa + d.Z * ca)
			ang[i] = 0.12
			logs[i] = S.part({ size = Vector3.new(1.1, 1.1, 1), color = item.colors[1] or LOG, mat = "Wood", life = 3.4 })
			flames[i] = S.part({ shape = "Ball", size = Vector3.new(1.6, 2.4, 1.6), color = fc, neon = true, transp = 0.25, life = 3.4 })
		end
		local grow = 0
		S.loop(function(dt, t)
			if not embers.Parent then
				return false
			end
			for i = 1, 3 do
				if logs[i].Parent then
					local len = math.max(1, L * grow)
					-- ang = 0 dritto in piedi (catasta), pi/2 sdraiato a terra lungo la sua fila
					local v = UP * math.cos(ang[i]) + dirs[i] * math.sin(ang[i])
					local c = F + v * len / 2 - dirs[i] * 0.4 * math.cos(ang[i])
					logs[i].Size = Vector3.new(1.1, 1.1, len)
					logs[i].CFrame = CFrame.lookAt(c, c + v)
					local s = 1 + math.sin(t * 13 + i) * 0.2
					flames[i].Size = Vector3.new(1.6 * s, 2.4 * s, 1.6 * s)
					flames[i].CFrame = CFrame.new(F + v * len + UP * 0.8)
				end
			end
			return t < 3.4
		end, 3.5)
		S.anim(0.45, function(a)
			grow = S.ease.back(a)
		end)
		S.say(embers, "CRAC... CRAC...", fc, 0.9)
		-- tre tronchi: avviso a file di cerchi, poi crollano uno dopo l'altro
		for i = 1, 3 do
			local t0 = 0.35 + (i - 1) * 0.25
			S.seq({
				{ t0, function()
					for j = 1, 3 do
						S.warn(S.ground(F + dirs[i] * L * (j / 3.3)), 2, 0.9, fc)
					end
				end },
				{ t0 + 0.55, function()
					if not (u.alive and logs[i].Parent) then
						return
					end
					local a0 = ang[i]
					S.anim(0.35, function(a)
						ang[i] = a0 + (math.pi / 2 - 0.05 - a0) * (a * a)
					end, function()
						if not u.alive then
							return
						end
						local tip = S.ground(F + dirs[i] * L)
						S.fx("thud", { pos = tip, r = 3 })
						S.show("sparkle", F + dirs[i] * L * 0.6, { c = fc, n = 8 })
						S.sweep(u, F + dirs[i] * 1.5, tip, 1.6, 4 * k, { knock = 6, burn = 1.5, fx = item.fx, bag = bag }, {})
					end)
				end },
			})
		end
		-- la pigna rovente dalle braci (avviso fermo 0,7 s sul nemico)
		S.seq({
			{ 1.75, function()
				if not u.alive then
					return
				end
				local Q = (foe and foe.alive) and S.ground(G.pos(foe)) or P
				S.warn(Q, 3.5, 0.7, fc)
				local pine = S.part({ size = Vector3.new(0.9, 1.3, 0.9), color = PINE, mat = "Wood", life = 1.2 })
				S.say(embers, "POP!", fc, 0.4)
				S.fly(pine, F + UP * 1.5, Q + UP * 0.6, 0.7, 7, function()
					S.remove(pine)
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 4, { tx = "PIGNA!", c = fc, size = 1.2 })
					S.show("props", Q + UP, { c = PINE, mode = "wedge", n = 8 })
					S.fx("blast", { c = fc, pos = Q, r = 3.5 })
					S.hit(u, Q, 3.5, 7 * k, { knock = 22, up = 14, burn = 2, fx = item.fx, bag = bag })
				end, 3)
			end },
			{ 3, function()
				for i = 1, 3 do
					S.fade(logs[i], 0.4)
					S.fade(flames[i], 0.3)
				end
				S.fade(embers, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			collapse(ps, item)
		end,
	}
end
