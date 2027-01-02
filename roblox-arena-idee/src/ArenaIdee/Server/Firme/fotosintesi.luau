-- FOTOSINTESI (stella L, buff): ti metti al sole e ti ricarichi di vita, come sempre. In piu' sopra la tua
-- testa si apre una FOGLIA gigante e un raggio di sole la colpisce. La foglia "respira": "SLURP... CO2!",
-- dal nemico partono sbuffi di fumo grigio che volano dentro la foglia (il cerchio sotto di lui avvisa).
-- Poi la foglia si piega verso di lui e soffia fuori tutto l'ossigeno: "PUFF! O2!", una folata verde
-- che lo spinge via con un mucchio di bollicine.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 180, 60)
	local SUN = Color3.fromRGB(255, 230, 90)
	local GREY = Color3.fromRGB(130, 130, 135)
	local AIR = Color3.fromRGB(200, 255, 220)

	local function breathe(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEAF
		local c = G.fxColor(item.fx, AIR)
		local L = 2.6
		local blade = S.part({ size = Vector3.new(5, 0.3, 3), color = cL, mat = "Grass", life = L })
		local vein = S.part({ size = Vector3.new(4.6, 0.35, 0.18), color = item.colors[2] or Color3.fromRGB(150, 220, 90), life = L })
		local stem = S.part({ size = Vector3.new(0.25, 2.2, 0.25), color = cL, life = L })
		local ray = S.part({ size = Vector3.new(1.4, 30, 1.4), color = SUN, neon = true, transp = 0.55, life = 1 })
		local st = { tilt = 0, grow = 0.1, d = S.dir(u, ps.aim) }
		S.loop(function()
			if not (blade.Parent and u.alive) then
				return false
			end
			local top = G.pos(u) + UP * 5.2
			local cf = S.face(top, st.d) * CFrame.Angles(-st.tilt, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			blade.Size = Vector3.new(5, 0.3, 3) * st.grow
			blade.CFrame = cf
			vein.Size = Vector3.new(4.6 * st.grow, 0.35, 0.18)
			vein.CFrame = cf
			stem.CFrame = CFrame.new(top - UP * 1.1)
			if ray.Parent then
				ray.CFrame = CFrame.new(top + UP * 15)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.grow = 0.1 + 0.9 * S.ease.back(a)
		end)
		S.show("sparkle", G.pos(u) + UP * 5, { c = SUN, n = 10 })
		G.after(0.25, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 40)
			if not e then
				S.say(blade, "CHE BEL SOLE!", SUN, 1)
				return
			end
			local P = S.ground(G.pos(e))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude > 0.1 then
				st.d = d
			end
			S.say(blade, "SLURP... CO2!", GREY, 0.8)
			S.warn(P, 4, 0.9, c)
			-- gli sbuffi grigi volano dal nemico alla foglia
			for i = 1, 4 do
				G.after(0.08 * i, function()
					if not (u.alive and blade.Parent) then
						return
					end
					local puff = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = GREY, transp = 0.3, life = 0.6 })
					local off = Vector3.new(math.cos(i * 1.7), 0, math.sin(i * 1.7)) * 1.5
					S.fly(puff, P + UP * 2 + off, blade.Position, 0.45, 2, function()
						S.remove(puff)
					end)
				end, "fotosintesi")
			end
			S.seq({
				{ 0.6, function()
					S.anim(0.3, function(a)
						st.tilt = 0.9 * a
					end)
				end },
				{ 0.9, function()
					if not (u.alive and blade.Parent) then
						return
					end
					local from = G.pos(u) + UP * 3
					S.show("label", P + UP * 5, { tx = "PUFF! O2!", c = cL, size = 1.2 })
					S.fx("cone", { c = c, dir = st.d, from = from, range = 20 })
					S.show("props", P, { c = AIR, c2 = Color3.new(1, 1, 1), n = 10, mode = "ball", size = 0.6 })
					S.cone(u, from, st.d, 20, 35, 8 * k, { knock = 45, up = 10, fx = item.fx, bag = bag })
					S.hit(u, P, 4, 4 * k, { knock = 20, fx = item.fx, bag = bag })
				end },
				{ 1.4, function()
					S.anim(0.4, function(a)
						st.tilt = 0.9 * (1 - a)
						st.grow = 1 - 0.9 * a
					end)
				end },
			})
		end, "fotosintesi")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			breathe(ps, item)
		end,
	}
end
