-- REGISTRO DI CLASSE (stella M, melee): la librata del librone che spinge via resta. Al primo colpo e poi
-- ogni quattro, accanto al nemico il registro si apre in piedi e sfoglia da solo come un BLOCCHETTO ANIMATO,
-- "SFOGLIA SFOGLIA!". Dal margine salta fuori l'omino disegnato a penna, "CIAO!", che fa un salto sul nemico
-- (cerchio d'avviso), "OPLA'!", e poi un bel calcio a forbice: "CALCIONE!". Poi torna a casa e il registro si chiude.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COVER = Color3.fromRGB(30, 90, 60)
	local PAGE = Color3.fromRGB(250, 248, 235)
	local INK = Color3.fromRGB(40, 60, 170)

	local function flipbook(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		w.bookBusy = G.now() + 3.5
		local k = S.mul(item)
		local cC = item.colors[1] or COVER
		local cI = G.fxColor(item.fx, INK)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - side * 5 + UP * 2.5
		local L = 3.5
		local covers = {
			S.part({ size = Vector3.new(2.6, 3.8, 0.3), color = cC, mat = "Fabric", life = L }),
			S.part({ size = Vector3.new(2.6, 3.8, 0.3), color = cC, mat = "Fabric", life = L }),
		}
		local page = S.part({ size = Vector3.new(2.4, 3.5, 0.05), color = PAGE, life = L })
		local doodle = {
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.2), color = cI, neon = true, life = L }),
			S.part({ size = Vector3.new(0.25, 1.7, 0.1), color = cI, neon = true, life = L }),
			S.part({ size = Vector3.new(1.8, 0.2, 0.1), color = cI, neon = true, life = L }),
			S.part({ size = Vector3.new(0.22, 1.5, 0.1), color = cI, neon = true, life = L }),
			S.part({ size = Vector3.new(0.22, 1.5, 0.1), color = cI, neon = true, life = L }),
		}
		local st = { open = 0.5, ph = 0.5, flip = true, pos = B, kick = 0 }
		S.loop(function(dt, t)
			if not page.Parent then
				return false
			end
			local base = S.face(B, side)
			covers[1].CFrame = base * CFrame.Angles(0, st.open, 0) * CFrame.new(1.3, 0, 0)
			covers[2].CFrame = base * CFrame.Angles(0, -st.open, 0) * CFrame.new(-1.3, 0, 0)
			if st.flip then
				st.ph = st.ph + dt * 14
				if st.ph > math.pi - 0.5 then
					st.ph = 0.5
				end
			end
			page.CFrame = base * CFrame.Angles(0, st.ph, 0) * CFrame.new(1.2, 0, -0.1)
			local D = S.face(st.pos, -side)
			doodle[1].CFrame = D * CFrame.new(0, 1.4, 0)
			doodle[2].CFrame = D * CFrame.new(0, 0.1, 0)
			doodle[3].CFrame = D * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.sin(t * 8) * 0.4)
			doodle[4].CFrame = D * CFrame.new(-0.3, -0.7, 0) * CFrame.Angles(0, 0, -0.3) * CFrame.new(0, -0.5, 0)
			doodle[5].CFrame = D * CFrame.new(0.3, -0.7, 0) * CFrame.Angles(st.kick, 0, 0.3) * CFrame.new(0, -0.5, 0)
			return true
		end, L)
		S.say(B + UP * 4, "SFOGLIA SFOGLIA!", cC, 0.8)
		S.show("glyphs", B + UP * 2, { tx = "~", c = cI, n = 4 })
		S.seq({
			{ 0.5, function()
				st.flip = false
				S.anim(0.2, function(a)
					st.pos = B:Lerp(B + side * 1.5, a)
				end)
				S.say(doodle[1], "CIAO!", cI, 0.5)
			end },
			{ 0.7, function()
				S.warn(P, 3, 0.9, cI)
				local from = st.pos
				local to = P + UP * 5.5
				S.anim(0.85, function(a)
					st.pos = from:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "OPLA'!", c = cI, size = 1.1 })
				S.hit(u, P, 3, 5 * k, { knock = 0, stun = 0.6, fx = item.fx, bag = w })
				S.warn(P, 3.5, 0.65, cI)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.anim(0.15, function(a)
					st.kick = -1.6 * a
				end)
				S.show("label", P + UP * 8, { tx = "CALCIONE!", c = cI, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = cI, n = 8 })
				S.hit(u, P, 3.5, 6 * k, { knock = 28, up = 6, fx = item.fx, bag = w })
			end },
			{ 2.5, function()
				local from = st.pos
				st.kick = 0
				S.anim(0.5, function(a)
					st.pos = from:Lerp(B, a) + UP * (4 * 4 * a * (1 - a))
				end, function()
					for i = 1, #doodle do
						S.remove(doodle[i])
					end
					S.anim(0.2, function(a)
						st.open = 0.5 + 1.07 * a
					end)
					S.show("label", B + UP * 3, { tx = "TUD!", c = cC, size = 0.9 })
				end)
			end },
			{ 3.25, function()
				S.fade(covers[1], 0.25)
				S.fade(covers[2], 0.25)
				S.fade(page, 0.25)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.bookBusy or 0) then
				return
			end
			flipbook(ps, item, w)
		end,
	}
end
