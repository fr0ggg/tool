-- PREZZEMOLO (stella Q, move): come il prezzemolo spunti ovunque, e ti teletrasporti come sempre. In piu'
-- dal terreno spuntano dei ciuffetti di prezzemolo con gli occhietti, uno dopo l'altro a zig-zag, sempre piu'
-- veloci, fino al nemico: "QUI!", "QUI!", "E QUI!". Attorno a lui ne saltano fuori altri tre, "CI SONO
-- ANCH'IO!", che gli fanno lo scherzo e lo bloccano un attimo. Poi la terra sotto di lui si gonfia di verde
-- (cerchio = avviso) e "SPUNTATO!": un ciuffone gigante esplode dal suolo e lo sbalza in aria tra le foglie.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 160, 60)
	local DARK = Color3.fromRGB(30, 100, 40)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local NT = 4
	local LINES = { "QUI!", "QUI!", "E QUI!", "ANCHE QUI!" }

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cD = item.colors[2] or DARK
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
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 2.8
				-- ciuffetti: la scia a zig-zag (1..NT) e i tre attorno al nemico (NT+1..NT+3)
				local sp = {}
				for i = 1, NT + 3 do
					local pos
					if i <= NT then
						pos = S.ground(A:Lerp(P, i / (NT + 1.5)) + side * ((i % 2 == 0) and 1.8 or -1.8))
					else
						local a = (i - NT) * 2 * math.pi / 3
						pos = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2)
					end
					sp[i] = {
						pos = pos, y = -3,
						stem = S.part({ size = Vector3.new(0.3, 2, 0.3), color = cD, life = L }),
						leaf = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cG, mat = "Grass", life = L }),
						eyes = S.part({ size = Vector3.new(0.8, 0.25, 0.1), color = WHITE, life = L }),
					}
				end
				local big = {}
				for i = 1, 3 do
					big[i] = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = (i == 2) and cD or cG, mat = "Grass", life = L })
				end
				local st = { by = -4 }
				S.loop(function(dt, t)
					if not big[1].Parent then
						return false
					end
					for i = 1, #sp do
						local s = sp[i]
						local f = G.flatDir(s.pos, P)
						if f.Magnitude < 0.1 then
							f = d
						end
						local F = S.face(s.pos + UP * s.y, f) * CFrame.Angles(0, 0, math.sin(t * 8 + i) * 0.15)
						s.stem.CFrame = F * CFrame.new(0, 1, 0)
						s.leaf.CFrame = F * CFrame.new(0, 2.4, 0)
						s.eyes.CFrame = F * CFrame.new(0, 2.5, -0.68)
					end
					for i = 1, 3 do
						local a = i * 2.1 + t * 3
						big[i].CFrame = CFrame.new(P + UP * (st.by + (i == 2 and 1.6 or 0)) + Vector3.new(math.cos(a), 0, math.sin(a)) * (i == 2 and 0 or 1.2))
					end
					return u.alive
				end, L)
				local function pop(s, up, txt)
					S.anim(0.15, function(a)
						s.y = up and (-3 + 3 * S.ease.back(a)) or (-3 * a)
					end)
					if txt then
						S.say(s.pos + UP * 4, txt, cG, 0.35)
					end
				end
				-- la scia, sempre piu' veloce
				local tt = 0
				for i = 1, NT do
					tt = tt + 0.22 - i * 0.03
					G.after(tt, function()
						pop(sp[i], true, LINES[i])
						G.after(0.3, function()
							pop(sp[i], false)
						end, "prezzemolo giu'")
					end, "prezzemolo scia")
				end
				S.warn(P, 3.5, 0.75, c)
				G.after(0.55, function()
					for i = NT + 1, NT + 3 do
						pop(sp[i], true, (i == NT + 1) and "CI SONO ANCH'IO!" or nil)
					end
				end, "prezzemolo attorno")
				G.after(0.75, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "CUCU'!", c = cG, size = 0.9 })
					S.hit(u, P, 3.5, 3 * k, { stun = 0.6, knock = 0, fx = item.fx, bag = bag })
					S.warn(P, 4, 0.75, c)
					S.fx("uproot", { pos = P, r = 3 })
					S.say(P + UP * 8, "ATTENTO AI PIEDI...", cD, 0.5)
				end, "prezzemolo scherzo")
				G.after(1.5, function()
					if not u.alive then
						return
					end
					S.anim(0.25, function(a)
						st.by = -4 + 5.5 * S.ease.back(a)
					end)
					S.show("label", P + UP * 8, { tx = "SPUNTATO!", c = cG, size = 1.4 })
					S.show("props", P + UP * 3, { mode = "ball", c = cG, c2 = cD, n = 12, size = 0.5 })
					S.shake(P, 0.5)
					S.hit(u, P, 4, 9 * k, { up = 26, knock = 8, fx = item.fx, bag = bag })
					for i = NT + 1, NT + 3 do
						pop(sp[i], false)
					end
				end, "prezzemolo ciuffone")
				G.after(2.3, function()
					for i = 1, #sp do
						S.fade(sp[i].stem, 0.3)
						S.fade(sp[i].leaf, 0.3)
						S.fade(sp[i].eyes, 0.3)
					end
					for i = 1, 3 do
						S.fade(big[i], 0.3)
					end
				end, "prezzemolo via")
			end, "prezzemolo")
		end,
	}
end
