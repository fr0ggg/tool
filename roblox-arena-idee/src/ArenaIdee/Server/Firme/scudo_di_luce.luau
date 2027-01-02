-- SCUDO DI LUCE (stella M, shield): la cupola di luce dorata protegge te e chi ti sta vicino come sempre.
-- In piu' tiri fuori il SOLE IN BARATTOLO, quello messo da parte l'estate scorsa: il barattolo di vetro con
-- dentro un soletto sorridente ("SOLE D'AGOSTO") rotola saltellando fino ai piedi del nemico. Il coperchio
-- si svita da solo, "SVIT... SVIT... SVIT...", mentre il soletto si gonfia (il cerchio e' l'avviso), poi
-- "POP!": la luce d'agosto esplode fuori e abbaglia il nemico. Il soletto vola via e gli manda l'ultimo raggio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local LID = Color3.fromRGB(190, 60, 50)
	local INK = Color3.fromRGB(90, 50, 20)

	local function jar(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		G.after(0.2, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 60)
			if not e then
				return
			end
			local P = S.ground(G.pos(e))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local J = S.ground(P - d * 2.5)
			local L = 3
			local glass = S.part({ shape = "Cylinder", size = Vector3.new(3, 2.4, 2.4), color = GLASS, mat = "Glass", transp = 0.55, life = L })
			local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.6, 2.6), color = LID, mat = "Metal", life = L })
			local sun = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cG, neon = true, life = L })
			local eyes = {
				S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = INK, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(0.22, 0.22, 0.22), color = INK, life = L }),
			}
			local st = { pos = G.pos(u) + UP * 1.5, lid = 0, lidRot = 0, sun = 1, sunPos = nil, roll = 0 }
			S.loop(function(dt, t)
				if not sun.Parent then
					return false
				end
				local base = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(0, 0, math.sin(st.roll * 10) * 0.25)
				if glass.Parent then
					glass.CFrame = base * CFrame.new(0, 1.5, 0) * CFrame.Angles(0, 0, math.pi / 2)
				end
				if lid.Parent and st.lid < 5 then
					lid.CFrame = base * CFrame.new(0, 3.2 + st.lid, 0) * CFrame.Angles(0, st.lidRot, math.pi / 2)
				end
				local sp = st.sunPos or (base * CFrame.new(0, 1.4, 0)).Position
				local s = st.sun + math.sin(t * 12) * 0.05 * st.sun
				sun.Size = Vector3.new(1.3, 1.3, 1.3) * s
				local scf = CFrame.lookAt(sp, sp - d)
				sun.CFrame = scf
				eyes[1].CFrame = scf * CFrame.new(-0.22 * s, 0.15 * s, -0.6 * s)
				eyes[2].CFrame = scf * CFrame.new(0.22 * s, 0.15 * s, -0.6 * s)
				return u.alive
			end, L)
			S.say(st.pos + UP * 4, "SOLE D'AGOSTO", cG, 0.8)
			S.warn(P, 5, 1.45, c)
			local from = st.pos
			S.anim(0.5, function(a)
				st.pos = from:Lerp(J, a) + UP * math.abs(math.sin(a * math.pi * 3)) * 1.5
				st.roll = a
			end, function()
				st.roll = 0
				S.fx("thud", { pos = J, r = 1.5 })
				S.say(J + UP * 6, "SVIT... SVIT... SVIT...", LID, 0.9)
				S.anim(0.9, function(a)
					st.lidRot = a * math.pi * 4
					st.lid = a * 0.4
					st.sun = 1 + 0.6 * a
				end)
			end)
			S.seq({
				{ 1.45, function()
					if not u.alive then
						return
					end
					S.show("label", J + UP * 6, { tx = "POP!", c = LID, size = 1.2 })
					S.fly(lid, lid.Position, J + UP * 10 + d * 3, 0.5, 0, function()
						S.fade(lid, 0.2)
					end, 2)
					st.lid = 9
					S.show("spot", J, { c = c, r = 5 })
					S.show("flash", P, { c = c, r = 12 })
					S.flash(J + UP * 3, c, 8)
					S.hit(u, P, 5, 10 * k, { knock = 20, up = 8, stun = 0.7, fx = item.fx, bag = bag })
					S.show("glyphs", P + UP * 3, { tx = "*", c = c, n = 8, mode = "burst" })
					local sFrom = sun.Position
					S.anim(0.5, function(a)
						st.sunPos = sFrom:Lerp(P + UP * 9, S.ease.out(a))
					end)
					S.say(P + UP * 11, "CHE CALDO!", c, 0.8)
				end },
				{ 1.9, function()
					S.warn(P, 3, 0.6, c)
				end },
				{ 2.5, function()
					if not u.alive then
						return
					end
					S.fx("line", { c = c, from = P + UP * 9, to = P, w = 0.6 })
					S.hit(u, P, 3, 4 * k, { knock = 8, fx = item.fx, bag = bag })
					S.fade(glass, 0.3)
					S.fade(sun, 0.4)
					S.fade(eyes[1], 0.3)
					S.fade(eyes[2], 0.3)
				end },
			})
		end, "sole in barattolo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			jar(ps, item)
		end,
	}
end
