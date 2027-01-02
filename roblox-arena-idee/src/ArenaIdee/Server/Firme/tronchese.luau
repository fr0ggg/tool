-- TRONCHESE (stella N, melee): il colpo che taglia lucchetti e scudi resta. Al primo colpo e poi ogni terzo
-- davanti al nemico atterra una SCATOLA A SORPRESA che fa "TIC TAC" con tre fili colorati: "QUALE FILO?".
-- Sopra arriva un tronchese gigante che dondola indeciso e taglia il blu: "CLIC!"... niente. Allora taglia
-- il giallo (il cerchio lampeggia): "OPS!", e il coperchio salta su una molla gigante che spara in aria il
-- nemico tra i coriandoli: "BOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local STEEL = Color3.fromRGB(180, 185, 195)
	local BOX = Color3.fromRGB(120, 85, 160)
	local WIRES = { Color3.fromRGB(60, 110, 230), Color3.fromRGB(230, 60, 60), Color3.fromRGB(250, 210, 40) }
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function surprise(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.filoT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or RED
		local cJ = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, WIRES[3])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local B = P - d * 1.5
		local st = { y = 10, lid = 0, shake = 0, pv = B + UP * 9, open = 0.5 }
		local box = S.part({ size = Vector3.new(3, 2.4, 3), color = BOX, life = L })
		local lid = S.part({ size = Vector3.new(3.3, 0.4, 3.3), color = c, life = L })
		local spring = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4, 1.4), color = STEEL, mat = "Metal", transp = 1, life = L })
		local wire = {}
		for i = 1, 3 do
			wire[i] = S.part({ size = Vector3.new(0.25, 1.6, 0.25), color = WIRES[i], neon = true, life = L })
		end
		-- il tronchese: due bracci incrociati (ganascia d'acciaio + manico rosso)
		local jaw, hnd = {}, {}
		for i = 1, 2 do
			jaw[i] = S.part({ size = Vector3.new(0.5, 1.4, 0.35), color = cJ, mat = "Metal", life = L })
			hnd[i] = S.part({ size = Vector3.new(0.45, 4, 0.45), color = cH, life = L })
		end
		local function wirePos(i)
			return B + UP * (1.2 + st.y) - d * 1.65 + side * ((i - 2) * 0.8)
		end
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local wob = side * (math.sin(t * 50) * 0.2 * st.shake)
			local base = CFrame.lookAt(B + UP * (1.2 + st.y) + wob, B + UP * (1.2 + st.y) + wob + d)
			box.CFrame = base
			lid.CFrame = base * CFrame.new(0, 1.4 + st.lid, 0)
			spring.Size = Vector3.new(math.max(0.1, st.lid), 1.4, 1.4)
			spring.CFrame = base * CFrame.new(0, 1.2 + st.lid / 2, 0) * VERT
			for i = 1, 3 do
				if wire[i].Parent then
					wire[i].CFrame = CFrame.new(wirePos(i) + wob)
				end
			end
			local F = CFrame.lookAt(st.pv, st.pv + d)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local arm = F * CFrame.Angles(0, 0, s * st.open)
				jaw[i].CFrame = arm * CFrame.new(0, -0.7, 0)
				hnd[i].CFrame = arm * CFrame.new(0, 2, 0)
			end
			return true
		end, L)
		-- la scatola cade
		S.warn(B, 4.5, 0.6, c)
		S.anim(0.6, function(a)
			st.y = 10 * (1 - a * a)
		end, function()
			if not u.alive then
				return
			end
			S.hit(u, B, 4.5, 3 * k, { knock = 3, slow = 1.5, fx = item.fx, bag = bag })
			S.say(B + UP * 5, "QUALE FILO?", c, 0.8)
			S.show("glyphs", B + UP * 3, { tx = "TIC TAC", c = c, n = 2, mode = "burst" })
		end)
		-- il tronchese dondola indeciso sopra i fili
		S.anim(0.6, function(a)
			local t = a * math.pi * 2
			st.pv = wirePos(2) + UP * (1.6 + 4 * (1 - a)) + side * (math.sin(t) * 1.2)
			st.open = 0.5
		end)
		local function snip(i, then_)
			local from = st.pv
			S.anim(0.25, function(a)
				st.pv = from:Lerp(wirePos(i) + UP * 1.5, a)
			end, function()
				S.anim(0.1, function(a)
					st.open = 0.5 - 0.45 * a
				end, function()
					if wire[i].Parent then
						S.fx("pop", { c = WIRES[i], pos = wire[i].Position, r = 1 })
						wire[i]:Destroy()
					end
					S.anim(0.15, function(a)
						st.open = 0.05 + 0.45 * a
					end)
					then_()
				end)
			end)
		end
		G.after(0.95, function()
			if not (u.alive and box.Parent) then
				return
			end
			snip(1, function()
				S.say(B + UP * 6, "CLIC!", WIRES[1], 0.5)
				G.after(0.3, function()
					S.show("glyphs", B + UP * 4, { tx = "...", c = STEEL, n = 1 })
				end, "tronchese niente")
			end)
		end, "tronchese blu")
		G.after(1.45, function()
			if not (u.alive and box.Parent) then
				return
			end
			S.warn(B, 5, 0.85, c)
			snip(3, function()
				S.say(B + UP * 6, "OPS!", WIRES[3], 0.5)
				st.shake = 1
			end)
		end, "tronchese giallo")
		G.after(2.3, function()
			if not (u.alive and box.Parent) then
				return
			end
			st.shake = 0
			S.show("label", B + UP * 8, { tx = "BOING!", c = c, size = 1.3 })
			S.show("confetti", B + UP * 3, { n = 24 })
			spring.Transparency = 0
			S.anim(0.18, function(a)
				st.lid = 7 * S.ease.out(a)
			end)
			S.hit(u, B, 5, 10 * k, { knock = 10, up = 34, fx = item.fx, bag = bag })
			S.anim(0.25, function(a)
				st.pv = st.pv + UP * 0.6
			end)
		end, "tronchese boing")
		G.after(2.85, function()
			S.fade(box, 0.4)
			S.fade(lid, 0.4)
			S.fade(spring, 0.4)
			if wire[2].Parent then
				S.fade(wire[2], 0.4)
			end
			for i = 1, 2 do
				S.fade(jaw[i], 0.3)
				S.fade(hnd[i], 0.3)
			end
		end, "tronchese via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.filoT or 0) then
				return
			end
			surprise(ps, item, w)
		end,
	}
end
