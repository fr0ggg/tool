-- COLLA (stella F, sparo): gli spruzzi normali restano. Al primo colpo e poi ogni 5 strizzi il tubetto
-- "SQUIIIZ!" e lanci un goccione bianco ad arco: dove cadra' si accende il cerchio (l'avviso). SPLAT: a
-- terra resta una pozza di supercolla e chi ci sta sopra resta incollato. Poi la colla ATTACCA TUTTO:
-- una sedia, una scatola e una sveglia volano dai lati e gli si appiccicano addosso "TAC! TAC! TAC!",
-- finche' il mucchio crolla con un "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLUE = Color3.fromRGB(245, 245, 235)
	local JUNK = { { "chair", "", 2.4 }, { "box", "cardboard", 1.8 }, { "clock", "alarm", 1.4 } }

	local function bigBlob(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 150, 40))
		local sz = math.clamp(item.size or 1, 0.8, 1.5)
		local R = 4.5 * sz
		local e = S.enemy(u, 45)
		local at = S.ground(e and G.pos(e) or S.aim(u, ps.aim, 40))
		item.ready = math.max(item.ready or 0, G.now() + 1.2)
		S.say(u.model, "SQUIIIZ!", GLUE, 0.6)
		S.warn(at, R, 0.75, c)
		local blob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6) * sz, color = GLUE, mat = "Glass", life = 1 })
		S.fly(blob, G.pos(u) + UP * 2, at + UP * 0.5, 0.75, 7, function()
			S.remove(blob)
			if not u.alive then
				return
			end
			local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 2, R * 2), cf = CFrame.new(at + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), color = GLUE, mat = "Glass", transp = 0.15, life = 3.4 })
			S.show("label", at + UP * 4, { tx = "SPLAT!", c = GLUE })
			S.fx("pop", { pos = at, r = R, c = GLUE })
			local _, list = S.hit(u, at, R, 4 * k, { knock = 0, fx = item.fx, bag = w })
			local stuck = {}
			for i = 1, #list do
				local o = list[i].u
				S.status(o, "glue", 2.4, 1, u)
				stuck[#stuck + 1] = o
			end
			-- la roba che vola dai lati e si appiccica (solo se qualcuno e' incollato)
			local victim = stuck[1]
			if not victim then
				G.after(1.5, function()
					S.fade(pool, 0.5)
				end, "colla")
				return
			end
			local glued = {}
			for i = 1, #JUNK do
				G.after(0.25 + (i - 1) * 0.4, function()
					if not (victim.alive and u.alive) then
						return
					end
					local j = JUNK[i]
					local m = S.prop(j[1], j[2], { item.colors[1] or GLUE, c }, j[3])
					S.remove(m, 3)
					glued[#glued + 1] = m
					local ang = i * 2.1
					local start = G.pos(victim) + Vector3.new(math.cos(ang) * 14, 6, math.sin(ang) * 14)
					local slot = Vector3.new(math.cos(ang) * 1.2, i * 1.1 - 0.5, math.sin(ang) * 1.2)
					S.fly(m, start, G.pos(victim) + slot, 0.5, 3, function()
						if not (victim.alive and m.Parent) then
							return
						end
						S.show("label", G.pos(victim) + UP * (3 + i), { tx = "TAC!", c = GLUE, size = 0.7 })
						S.hitOne(u, victim, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = w })
						-- resta attaccata e lo segue
						S.loop(function(dt, tt)
							if tt > 2.4 - i * 0.4 or not (victim.alive and m.Parent) then
								return false
							end
							S.place(m, CFrame.new(G.pos(victim) + slot) * CFrame.Angles(0, ang, 0.4))
							return true
						end, 2.5)
					end, 2)
				end, "colla")
			end
			G.after(2.4, function()
				S.fade(pool, 0.5)
				if victim.alive then
					S.show("label", G.pos(victim) + UP * 5, { tx = "PLOF!", c = c })
					S.show("props", G.pos(victim), { c = GLUE, n = 6, mode = "ball" })
				end
				for i = 1, #glued do
					local m = glued[i]
					if m.Parent then
						local p = S.cf(m).Position
						S.fly(m, p, S.ground(p + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))), 0.4, 2, function()
							S.fade(m, 0.4)
						end)
					end
				end
			end, "colla")
		end)
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 then
				return false
			end
			return bigBlob(ps, item, w)
		end,
	}
end
