-- GINOCCHIATA (stella K, melee): la ginocchiata corta che stordisce resta. Al primo colpo e poi ogni quarto,
-- sotto il nemico si accende il cerchio e dal terreno spunta un GINOCCHIO GIGANTE da cartone animato, col
-- calzettone a righe: "HOP! HOP!", lo fa saltellare due volte come su un pallone. Poi il ginocchio si
-- sposta, prende la rincorsa all'indietro e "TOC!": una ginocchiata gommosa che lo spedisce via con le
-- stelline che gli girano sopra la testa. Nessuno si fa male: e' tutta gomma.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 195, 150)
	local SOCK = Color3.fromRGB(60, 110, 220)
	local WHITE = Color3.fromRGB(245, 245, 245)

	local function knee(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 220, 80))
		local sock = item.colors[2] or SOCK
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local axis = UP:Cross(d)
		local st = { base = P, h = -5, tilt = 0 }
		local shin = S.part({ shape = "Cylinder", size = Vector3.new(5, 2.6, 2.6), color = sock, life = 3.4 })
		local ring1 = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.75, 2.75), color = WHITE, life = 3.4 })
		local ring2 = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.75, 2.75), color = WHITE, life = 3.4 })
		local cap = S.part({ shape = "Ball", size = Vector3.new(3.4, 3, 3.4), color = item.colors[1] or SKIN, life = 3.4 })
		S.loop(function(dt, t)
			if not cap.Parent then
				return false
			end
			local f = CFrame.new(st.base + UP * (st.h - 4)) * CFrame.fromAxisAngle(axis, st.tilt) * CFrame.new(0, 4, 0)
			local up = CFrame.Angles(0, 0, math.pi / 2)
			shin.CFrame = f * CFrame.new(0, -2.5, 0) * up
			ring1.CFrame = f * CFrame.new(0, -1.6, 0) * up
			ring2.CFrame = f * CFrame.new(0, -3.2, 0) * up
			cap.CFrame = f * CFrame.new(0, 0.6, 0)
			return true
		end, 3.4)
		S.warn(P, 3.5, 0.8, c)
		S.say(P + UP * 5, "HOP!", c, 0.6)
		local function bounce(at, up, txt, warnNext)
			S.seq({
				{ at, function()
					if not u.alive then
						return
					end
					S.anim(0.3, function(a)
						st.h = -0.6 + 1.8 * math.sin(a * math.pi)
					end)
					S.show("label", P + UP * 5, { tx = txt, c = c, size = 0.9 })
					S.hit(u, P, 3.5, 3 * k, { knock = 2, up = up, stun = 0.3, fx = item.fx, bag = w })
					S.warn(warnNext, 3.5, 0.75, c)
				end },
			})
		end
		S.anim(0.6, function(a)
			st.h = -5 + 4.4 * S.ease.out(a)
		end)
		bounce(0.8, 20, "HOP!", P)
		bounce(1.4, 24, "HOP!", P + d * 1.5)
		S.seq({
			-- il ginocchio si sposta dietro di lui e carica all'indietro
			{ 1.75, function()
				if not u.alive then
					return
				end
				local from = st.base
				S.anim(0.35, function(a)
					st.base = from:Lerp(P - d * 2.4, a)
					st.h = -0.6 + 0.8 * a
					st.tilt = -0.6 * a
				end)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.tilt = -0.6 + 1.6 * a
				end)
				S.show("label", P + UP * 6, { tx = "TOC!", c = WHITE, size = 1.3 })
				S.show("glyphs", P + UP * 5, { tx = "*", c = c, n = 7, mode = "orbit" })
				S.shake(P, 0.3)
				S.hit(u, P + d * 1.5, 3.8, 7 * k, { knock = 45, up = 12, stun = 0.8, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.anim(0.5, function(a)
					st.tilt = 1 - a
					st.h = 0.2 - 5.5 * a
				end)
				S.show("smoke", P - d * 2.4, { c = sock, n = 3, r = 1.5 })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.ginT or -10) < 3 then
				return
			end
			w.ginT = G.now()
			knee(ps, item, w)
		end,
	}
end
