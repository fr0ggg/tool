-- SCIENZIATO (stella G, bomba): davanti a te si monta un treppiede col fornellino e sopra una provetta
-- tappata. La fiamma si accende, sale la barra "TEMPERATURA" e il liquido bolle sempre di piu'
-- ("BLUB... BLUB BLUB!"). Sotto il nemico si accende il cerchio: "POP!" il tappo salta, la provetta
-- decolla come un razzo, gli piomba addosso e scoppia in una nube colorata che resta e pizzica.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local METAL = Color3.fromRGB(150, 150, 160)
	local FLAME = Color3.fromRGB(80, 160, 255)
	local CORK = Color3.fromRGB(170, 120, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(120, 230, 80))
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local R = 5 * sz
			local base = S.ground(G.pos(u) + dir * 5)
			local top = base + UP * 2.4
			local rig = {}
			rig[1] = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2, 2), color = METAL, mat = "Metal", life = 4.8,
				cf = CFrame.new(top) * CFrame.Angles(0, 0, math.pi / 2) })
			for i = 1, 3 do
				local a = i * 2.09
				local foot = base + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.1
				rig[#rig + 1] = S.part({ size = Vector3.new(0.15, 0.15, 2.6), color = METAL, mat = "Metal", life = 4.8,
					cf = CFrame.lookAt((foot + top) / 2, top) })
			end
			local flame = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = FLAME, neon = true, transp = 0.2, life = 4.8 })
			rig[#rig + 1] = flame
			local flask = S.model(item, { height = 2 * sz })
			S.remove(flask, 4.8)
			S.place(flask, CFrame.new(top + UP * 0.1))
			local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.6, 0.6) * sz, color = CORK, mat = "Wood", life = 4.8,
				cf = CFrame.new(top + UP * (2.1 * sz)) * CFrame.Angles(0, 0, math.pi / 2) })
			S.fx("build", { pos = base, r = 3, c = METAL })
			local st = {}
			-- la fiamma cresce e la provetta trema sempre di piu'
			S.loop(function(dt, t)
				if st.gone or not (flask.Parent and S.alive(rec)) then
					return false
				end
				local heat = math.min(1, t / 1.5)
				local f = 0.5 + heat * 1.2 + math.sin(t * 30) * 0.1
				flame.Size = Vector3.new(f, f * 1.4, f)
				flame.CFrame = CFrame.new(top - UP * (0.2 + f * 0.6))
				local j = heat * 0.15
				S.place(flask, CFrame.new(top + UP * 0.1 + Vector3.new(math.sin(t * 41) * j, 0, math.cos(t * 37) * j)))
				return true
			end, 2)
			local P
			S.seq({
				{ 0.2, function()
					S.show("meter", flask, { tx = "TEMPERATURA", c = c, dur = 1.3 })
				end },
				{ 0.6, function()
					S.say(flask, "BLUB... BLUB BLUB!", c, 0.9)
					S.show("smoke", top + UP * 2.5, { c = c, n = 4 })
				end },
				-- mira bloccata: cerchio sotto il nemico
				{ 0.9, function()
					local e = S.enemy(u, 50)
					P = e and S.ground(G.pos(e)) or S.ground(base + dir * 16)
					S.warn(P, R, 1.0, c)
					S.show("label", top + UP * 4, { tx = "TEMPERATURA CRITICA!", c = Color3.fromRGB(255, 80, 60), size = 0.8 })
				end },
				-- POP! il tappo salta e la provetta decolla
				{ 1.5, function()
					st.gone = true
					if not (S.alive(rec) and flask.Parent) then
						return
					end
					S.say(cork, "POP!", CORK, 0.6)
					local cp = cork.Position
					S.fly(cork, cp, cp + UP * 9 + dir * 2, 0.6, 2, function()
						S.fade(cork, 0.3)
					end, 3)
					S.show("smoke", top, { c = c, n = 6 })
					S.fly(flask, top, P + UP * 0.5, 0.45, 12, function()
						S.remove(flask)
						if not S.alive(rec) then
							return
						end
						S.show("props", P + UP, { mode = "wedge", c = Color3.fromRGB(200, 230, 255), n = 8, size = 0.3 })
						S.boom(u, P, R, 10 * k, { knock = 25, up = 10, fx = item.fx, bag = rec, c = c })
						S.fx("cloud", { pos = P, r = R + 1, c = c, time = 1.8 })
					end, 2)
				end },
				-- la nube resta e pizzica
				{ 2.6, function()
					if S.alive(rec) and P then
						S.hit(u, P, R, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
					end
				end },
				{ 3.3, function()
					if S.alive(rec) and P then
						S.hit(u, P, R, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = rec })
						S.say(P + UP * 3, "ETCI'!", c, 0.6)
					end
				end },
				{ 3.8, function()
					for i = 1, #rig do
						if rig[i].Parent then
							S.fade(rig[i], 0.5)
						end
					end
				end },
			})
		end,
	}
end
