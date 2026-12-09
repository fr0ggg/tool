-- CALZINO ROSSO NEL BUCATO (stella N, aura): l'aura che fa innamorare resta. In piu' sotto il nemico compare
-- una grande tinozza d'acqua pulita, con sopra un filo e tre camicie bianche stese. Dall'alto cade un CALZINO
-- ROSSO: "PLUF!". Gira nell'acqua e la tinge: l'acqua diventa rossa, poi rosa, e le camicie una dopo l'altra
-- diventano rosa ("NOOO, LA CAMICIA BIANCA!"). L'onda rosa si allarga (cerchio d'avviso): "TUTTO ROSA!" e
-- il nemico, rosa pure lui, resta incantato fra i cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 30, 40)
	local PINK = Color3.fromRGB(255, 140, 190)
	local WATER = Color3.fromRGB(170, 215, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function dye(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = RED
		local cP = G.fxColor(item.fx, item.colors[1] or PINK)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local R = 5
		local L = 3.6
		local tub = S.part({ shape = "Cylinder", size = Vector3.new(1.2, R * 2 + 0.6, R * 2 + 0.6), color = Color3.fromRGB(160, 120, 80), mat = "Wood", life = L, cf = CFrame.new(P + UP * 0.4) * VERT })
		local water = S.part({ shape = "Cylinder", size = Vector3.new(0.2, R * 2, R * 2), color = WATER, transp = 0.2, life = L, cf = CFrame.new(P + UP * 1.05) * VERT })
		local line = S.part({ size = Vector3.new(0.12, 0.12, R * 2.4), color = Color3.new(1, 1, 1), life = L, cf = CFrame.lookAt(P + UP * 8, P + UP * 8 + side) })
		local shirts = {}
		for i = 1, 3 do
			shirts[i] = S.part({ size = Vector3.new(1.8, 2, 0.15), color = Color3.new(1, 1, 1), mat = "Fabric", life = L, cf = CFrame.lookAt(P + UP * 7 + side * ((i - 2) * 3.2), P + UP * 7 + side * ((i - 2) * 3.2) - d) })
		end
		local sock = S.part({ size = Vector3.new(0.7, 0.5, 2), color = cR, mat = "Fabric", life = L })
		S.warn(P, R, 0.65, cP)
		S.say(P + UP * 10, "BUCATO BIANCO...", WATER, 0.7)
		local st = { swirl = false, ang = 0, dyed = 0 }
		S.loop(function(dt, t)
			if not (sock.Parent and water.Parent) then
				return false
			end
			for i = 1, 3 do
				local s = shirts[i]
				if s.Parent then
					local base = P + UP * 7 + side * ((i - 2) * 3.2)
					s.CFrame = CFrame.lookAt(base, base - d) * CFrame.Angles(math.sin(t * 4 + i) * 0.15, 0, 0)
				end
			end
			if st.swirl then
				st.ang = st.ang + dt * 6
				local o = Vector3.new(math.cos(st.ang), 0, math.sin(st.ang)) * R * 0.5
				sock.CFrame = CFrame.lookAt(P + UP * 1.2 + o, P + UP * 1.2 + o + Vector3.new(-o.Z, 0, o.X))
			end
			return true
		end, L)
		S.fly(sock, P + UP * 14, P + UP * 1.2, 0.6, 0, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 4, { tx = "PLUF!", c = cR, size = 1.1 })
			S.show("props", P + UP * 1.5, { mode = "ball", c = WATER, n = 10, size = 0.4 })
			S.hit(u, P, R, 3 * k, { knock = 6, fx = item.fx, bag = bag })
			st.swirl = true
			-- l'acqua si tinge: rosso, poi rosa
			S.anim(0.9, function(a)
				if water.Parent then
					local cc = (a < 0.4) and WATER:Lerp(cR, a / 0.4) or cR:Lerp(cP, (a - 0.4) / 0.6)
					water.Color = cc
				end
			end)
		end)
		for i = 1, 3 do
			G.after(0.8 + (i - 1) * 0.25, function()
				local s = shirts[i]
				if not s.Parent then
					return
				end
				S.anim(0.3, function(a)
					if s.Parent then
						s.Color = Color3.new(1, 1, 1):Lerp(cP, a)
					end
				end)
				if i == 1 then
					S.say(s, "NOOO, LA CAMICIA BIANCA!", cP, 0.9)
				end
			end, "calzino camicia")
		end
		G.after(1.0, function()
			if u.alive then
				S.warn(P, R + 2.5, 0.75, cP)
				S.show("ring", P + UP, { c = cP, r = R + 2.5 })
			end
		end, "calzino onda avviso")
		G.after(1.8, function()
			if not u.alive then
				return
			end
			S.show("label", P + UP * 10, { tx = "TUTTO ROSA!", c = cP, size = 1.4 })
			S.show("glyphs", P + UP * 3, { tx = "♥", c = cP, n = 10, mode = "burst" })
			local _, got = S.hit(u, P, R + 2.5, 8 * k, { knock = 10, up = 8, fx = item.fx, bag = bag })
			for i = 1, #got do
				S.status(got[i].u, "charm", 2.2, 1, u)
				S.show("tint", got[i].u, { c = cP, dur = 2 })
			end
		end, "calzino tutto rosa")
		G.after(2.6, function()
			for _, p in ipairs({ tub, water, line, sock, shirts[1], shirts[2], shirts[3] }) do
				if p.Parent then
					S.fade(p, 0.4)
				end
			end
		end, "calzino via")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				dye(ps, item)
			end, "calzino_rosso_bucato")
		end,
	}
end
