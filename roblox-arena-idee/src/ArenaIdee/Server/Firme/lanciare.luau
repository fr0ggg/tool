-- LANCIARE (stella R, throw): la cassa lanciata che scaraventa via chiunque resta. In piu' accanto a te
-- spunta da terra un BRACCIONE gigante con la manica arrotolata che stringe un'altra cassa e la carica come
-- un lanciatore: gira il braccio a mulino, "CARICA... CARICA...", mentre sul nemico si accende il cerchio di
-- arrivo. "LANCIOOO!": la cassa vola altissima facendo le capriole e gli piomba addosso, "CRAC!", spaccandosi
-- in assi. Poi dal braccio al punto d'arrivo si srotola un metro giallo da gara: "RECORD!", e il braccio
-- alza il pollice soddisfatto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 150)
	local SLEEVE = Color3.fromRGB(60, 110, 210)
	local TAPE = Color3.fromRGB(255, 220, 40)
	local WOOD = Color3.fromRGB(170, 120, 70)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cS = item.colors[3] or SLEEVE
				local c = G.fxColor(item.fx, TAPE)
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local S0 = S.ground(G.pos(u) + side * 4)
				local L = 3.6
				local sleeve = S.part({ shape = "Cylinder", size = Vector3.new(3, 1.6, 1.6), color = cS, mat = "Fabric", life = L })
				local cuff = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.9, 1.9), color = cS, mat = "Fabric", life = L })
				local arm = S.part({ size = Vector3.new(1, 1, 4.4), color = SKIN, life = L })
				local fist = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = SKIN, life = L })
				local thumb = S.part({ size = Vector3.new(0.45, 1, 0.45), color = SKIN, transp = 1, life = L })
				local crate = S.model(item, { height = 2.2 })
				S.remove(crate, L)
				-- y: salita; th: angolo del braccio (0 = su, cresce: avanti, giu', indietro); held: cassa in mano
				local st = { y = -6, th = 0, held = true }
				S.loop(function(dt, t)
					if not arm.Parent then
						return false
					end
					local SH = S0 + UP * (3 + st.y)
					sleeve.CFrame = CFrame.new(SH - UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2)
					cuff.CFrame = CFrame.new(SH - UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
					local v = UP * math.cos(st.th) + d * math.sin(st.th)
					local ac = SH + v * 2.4
					arm.CFrame = CFrame.lookAt(ac, ac + v)
					fist.CFrame = CFrame.new(SH + v * 4.9)
					thumb.CFrame = CFrame.new(SH + v * 4.9 + UP * 1)
					if st.held and crate.Parent then
						S.place(crate, CFrame.lookAt(SH + v * 6.4, SH + v * 6.4 + d) * CFrame.new(0, -1.1, 0))
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -6 * (1 - S.ease.out(a))
				end)
				S.say(fist, "CARICA... CARICA...", cS, 0.9)
				S.seq({
					{ 0.3, function()
						S.anim(0.9, function(a)
							st.th = (4 * math.pi + 0.7) * a * a
						end)
					end },
					{ 0.5, function()
						S.warn(P, 4, 1.35, c)
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.held = false
						S.show("label", fist.Position + UP * 3, { tx = "LANCIOOO!", c = cS, size = 1.2 })
						local from = S.cf(crate).Position
						S.fly(crate, from, P + UP * 0.2, 0.65, 12, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * 6, { tx = "CRAC!", c = WOOD, size = 1.4 })
							S.show("props", P + UP, { mode = "wedge", c = WOOD, n = 8, size = 0.6 })
							S.fx("thud", { pos = P, r = 4 })
							S.shake(P, 0.6)
							S.hit(u, P, 4, 11 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
							if crate.Parent then
								crate:Destroy()
							end
						end, 2)
						S.anim(0.4, function(a)
							st.th = 4 * math.pi + 0.7 + 1.2 * a
						end)
					end },
					{ 2.05, function()
						if not S.alive(rec) then
							return
						end
						local from = S0 + d * 1.5
						local dist = (Vector3.new(P.X, 0, P.Z) - Vector3.new(from.X, 0, from.Z)).Magnitude
						local tape = S.part({ size = Vector3.new(0.7, 0.06, 0.2), color = TAPE, life = 1.5 })
						S.anim(0.45, function(a)
							if tape.Parent then
								local l = math.max(0.2, dist * a)
								local m = from:Lerp(P, a / 2)
								tape.Size = Vector3.new(0.7, 0.06, l)
								tape.CFrame = CFrame.lookAt(m + UP * 0.08, P + UP * 0.08)
							end
						end, function()
							S.show("label", P + UP * 4, { tx = math.floor(dist * 0.3) .. " METRI!", c = TAPE, size = 1 })
							S.fade(tape, 0.6)
						end)
					end },
					{ 2.5, function()
						st.th = 4 * math.pi
						thumb.Transparency = 0
						S.say(fist, "RECORD!", TAPE, 0.8)
						S.show("confetti", fist.Position + UP, { c = TAPE, c2 = cS, n = 10 })
					end },
					{ 3.1, function()
						S.anim(0.4, function(a)
							st.y = -6 * a
						end)
						S.fade(arm, 0.4)
						S.fade(fist, 0.4)
						S.fade(thumb, 0.4)
						S.fade(sleeve, 0.4)
						S.fade(cuff, 0.4)
					end },
				})
			end, "lanciare")
		end,
	}
end
