-- SORPRESA (stella F, trappola): il pacco regalo non aspetta che lo apri: gli spuntano due zampette e
-- trotterella verso il nemico ("PER TE!"). Quando gli arriva vicino si ferma, trema e il cerchio viola
-- lampeggia; poi le pareti del pacco saltano via e si richiudono attorno a lui: IMPACCHETTATO! con il
-- fiocco in testa. Un secondo dopo il pacco esplode in coriandoli e lo lancia in aria ("SORPRESA!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 70, 200)
	local GOLD = Color3.fromRGB(255, 210, 50)

	local function wrap(rec, u, model, walker, P)
		local item = rec.item
		local k = S.mul(item)
		local cp = G.fxColor(item.fx, item.colors[1] or PURPLE)
		local cr = item.colors[2] or GOLD
		S.warn(P, 3.5, 0.7, cp)
		S.say(model, "SORPRESA...?", cr, 0.7)
		local base = S.cf(model)
		S.anim(0.7, function(a)
			if model.Parent then
				S.place(model, base * CFrame.new(math.sin(a * 50) * 0.2, 0, 0))
			end
		end)
		G.after(0.7, function()
			walker:stop()
			local from = S.cf(model).Position
			S.remove(model)
			if not (S.alive(rec) and u.alive) then
				return
			end
			-- quattro pareti + coperchio col fiocco che si chiudono attorno al punto
			local panels = {}
			for i = 1, 4 do
				local d = Vector3.new(math.cos(i * math.pi / 2), 0, math.sin(i * math.pi / 2))
				local p = S.part({ size = Vector3.new(4, 5, 0.3), color = cp, life = 2.2 })
				panels[i] = { p = p, d = d }
				local to = P + d * 2 + UP * 2.5
				S.anim(0.25, function(a)
					if p.Parent then
						local pos = from:Lerp(to, a) + UP * (4 * a * (1 - a) * 3)
						p.CFrame = CFrame.lookAt(pos, pos + d)
					end
				end)
			end
			local lid = S.part({ size = Vector3.new(4.4, 0.4, 4.4), color = cp, cf = CFrame.new(P + UP * 5.2), life = 2.2 })
			local bow = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cr, neon = true, cf = CFrame.new(P + UP * 6.2), life = 2.2 })
			local _, list = S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 1.3, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.show("label", list[i].u, { tx = "IMPACCHETTATO!", c = cr })
			end
			G.after(0.6, function()
				S.warn(P, 4, 0.6, cr)
			end, "pacco")
			G.after(1.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("confetti", P + UP * 4, { c = cp, c2 = cr, n = 30 })
				S.show("label", P + UP * 7, { tx = "SORPRESA!", c = cr, size = 1.3 })
				for i = 1, 4 do
					local pn = panels[i]
					S.fly(pn.p, pn.p.Position, P + pn.d * 9 + UP * 0.5, 0.4, 3)
					S.remove(pn.p, 0.5)
				end
				S.fly(bow, bow.Position, P + UP * 14, 0.5, 0)
				S.remove(bow, 0.5)
				S.remove(lid, 0.1)
				S.hit(u, P, 4, 9 * k, { knock = 20, up = 45, fx = item.fx, bag = rec })
			end, "pacco")
		end, "pacco")
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 8
			rec.expires = G.now() + 8
			if not (u and u.alive) then
				return
			end
			dir = dir or S.dir(u)
			local start = S.ground(spot or (G.pos(u) + dir * 6))
			local model = S.model(item, { height = 2.4 })
			S.place(model, S.face(start, dir))
			S.remove(model, 8)
			S.fx("poof", { pos = start, r = 2, c = item.colors[1] or PURPLE })
			local walker = S.legs(model, { n = 2, len = 1.3, color = item.colors[2] or GOLD })
			S.say(model, "PER TE!", item.colors[2] or GOLD, 0.9)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive and model.Parent) then
					return
				end
				local t = S.enemy(u, 45)
				if not t then
					walker:hop(1.5)
					return
				end
				local tp = S.ground(G.pos(t))
				local d = G.flatDir(start, tp)
				walker:go(tp - d * 2.5, 18, function()
					if not (S.alive(rec) and model.Parent) then
						return
					end
					local P = (t.alive and (G.pos(t) - tp).Magnitude < 8) and S.ground(G.pos(t)) or tp
					wrap(rec, u, model, walker, P)
				end)
			end, "pacco")
		end,
	}
end
