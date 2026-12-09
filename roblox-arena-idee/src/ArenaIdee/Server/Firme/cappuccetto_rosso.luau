-- CAPPUCCETTO ROSSO (stella G, potere): corri veloce nel bosco e incassi meglio, come sempre. In piu' lanci
-- il CESTINO della merenda accanto al nemico: "MERENDA PER LA NONNA!". Il coperchio si apre e le cose buone
-- saltano fuori una alla volta, ognuna col suo cerchio: la pagnotta rotonda che gli rimbalza addosso,
-- "BOING! BOING!", il vasetto di marmellata che stappa e lo lascia appiccicato, e il mazzo di fiori che
-- scoppia in una pioggia di petali. Poi il cestino torna da te saltellando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 25, 35)
	local WICKER = Color3.fromRGB(180, 130, 70)
	local BREAD = Color3.fromRGB(205, 150, 80)
	local JAM = Color3.fromRGB(150, 30, 90)
	local GLASS = Color3.fromRGB(230, 240, 245)
	local PETALS = { Color3.fromRGB(255, 220, 60), Color3.fromRGB(255, 140, 190), Color3.fromRGB(150, 120, 255) }

	local function basket(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cr = G.fxColor(item.fx, item.colors[1] or RED)
		local cw = item.colors[2] or Color3.fromRGB(250, 245, 240)
		local L = 4
		local box = S.prop("container", "basket", { WICKER, cr }, 1.8)
		S.remove(box, L)
		local lid = S.part({ size = Vector3.new(2, 0.2, 1.4), color = cw, mat = "Fabric", life = L, transp = 1 })
		S.say(u.model, "MERENDA PER LA NONNA!", cr, 0.9)
		local e, B, P
		local function aimAt()
			if e and e.alive then
				P = S.ground(G.pos(e))
			end
			return P
		end
		S.seq({
			{ 0.2, function()
				if not u.alive then
					return
				end
				e = S.enemy(u, 45)
				P = e and S.ground(G.pos(e)) or S.ground(G.pos(u) + S.dir(u, ps.aim) * 12)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				B = S.ground(P - d * 3.5)
				S.fly(box, G.pos(u) + UP * 2, B, 0.45, 5, function()
					if box.Parent then
						S.place(box, S.face(B, d))
						lid.Transparency = 0
						lid.CFrame = CFrame.new(B + UP * 2) * CFrame.Angles(0, 0, 0.9)
						S.show("label", B + UP * 3.5, { tx = "CLIC!", c = cw, size = 0.6 })
					end
				end)
			end },
			-- 1) la pagnotta rimbalza due volte
			{ 0.7, function()
				if not (u.alive and B) then
					return
				end
				local Q = aimAt()
				S.warn(Q, 3, 1.3, BREAD)
				local loaf = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.2, 1.8), color = BREAD, mat = "SmoothPlastic", cf = CFrame.new(B + UP * 1.5), life = 2.4 })
				S.fly(loaf, B + UP * 1.5, Q + UP * 0.6, 0.6, 5, function()
					S.show("label", Q + UP * 4, { tx = "BOING!", c = BREAD, size = 0.8 })
					S.hit(u, Q, 3, 3 * k, { knock = 4, up = 8, fx = item.fx, bag = bag })
					S.fly(loaf, Q + UP * 0.6, Q + UP * 0.6, 0.5, 4, function()
						S.show("label", Q + UP * 4, { tx = "BOING!", c = BREAD, size = 1 })
						S.hit(u, Q, 3, 3 * k, { knock = 10, up = 6, fx = item.fx, bag = bag })
						S.fade(loaf, 0.3)
					end)
				end)
			end },
			-- 2) la marmellata stappa e appiccica
			{ 1.75, function()
				if not (u.alive and B) then
					return
				end
				local Q = aimAt()
				S.warn(Q, 3.5, 0.65, JAM)
				local jar = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = GLASS, transp = 0.3, cf = CFrame.new(B + UP * 1.5), life = 2 })
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.3, 1.3), color = cr, cf = CFrame.new(B + UP * 2.3), life = 2 })
				S.fly(cap, B + UP * 2.3, Q + UP * 1.5, 0.6, 4)
				S.fly(jar, B + UP * 1.5, Q + UP * 0.8, 0.6, 4, function()
					S.show("label", Q + UP * 4.5, { tx = "STAP! SPLAT!", c = JAM, size = 0.9 })
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, 6, 6), color = JAM, transp = 0.2, cf = CFrame.new(Q + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), life = 1.8 })
					local _, list = S.hit(u, Q, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 1.2, 1, u)
					end
					S.remove(jar)
					S.remove(cap)
				end)
			end },
			-- 3) il mazzo di fiori scoppia in petali
			{ 2.45, function()
				if not (u.alive and B) then
					return
				end
				local Q = aimAt()
				S.warn(Q, 4.5, 0.65, PETALS[2])
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.4, 0.4), color = Color3.fromRGB(80, 160, 70), cf = CFrame.new(B + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), life = 1.2 })
				local bloom = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = PETALS[2], cf = CFrame.new(B + UP * 2.5), life = 1.2 })
				S.fly(stem, B + UP * 1.5, Q + UP * 1, 0.6, 6)
				S.fly(bloom, B + UP * 2.5, Q + UP * 2, 0.6, 6, function()
					S.remove(stem)
					S.remove(bloom)
					S.show("label", Q + UP * 5, { tx = "FIORI PER TUTTI!", c = PETALS[2], size = 1.1 })
					S.show("props", Q + UP * 2, { c = PETALS[1], c2 = PETALS[3], n = 12, mode = "ball", size = 0.4 })
					S.show("sparkle", Q + UP * 2, { c = PETALS[2], n = 8 })
					S.hit(u, Q, 4.5, 6 * k, { knock = 18, up = 6, slow = 1.5, fx = item.fx, bag = bag })
				end)
			end },
			{ 3.3, function()
				if not (box.Parent and B and u.alive) then
					return
				end
				lid.Transparency = 1
				S.fly(box, B, G.pos(u) + UP, 0.4, 4, function()
					S.fade(box, 0.2)
				end)
				S.say(B + UP * 3, "LA NONNA CAPIRA'!", cr, 0.7)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			basket(ps, item)
		end,
	}
end
