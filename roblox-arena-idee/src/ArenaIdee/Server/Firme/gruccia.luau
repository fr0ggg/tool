-- GRUCCIA (stella J, throw): i lanci a boomerang che tornano restano. Al primo lancio e poi ogni quarto
-- parte anche una GRUCCIA GIGANTE che vola girando fino sopra il nemico (cerchio d'avviso): il gancio lo
-- prende per il colletto, "APPESO!", e accanto a lui spunta da terra un attaccapanni. Lui resta sospeso a
-- dondolare come un cappotto ("IN ORDINE PER TAGLIA..."), poi la gruccia si sgancia e lo lascia cadere
-- di sedere: "TUMP!". La gruccia torna da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(205, 210, 220)
	local WOOD = Color3.fromRGB(140, 90, 50)

	local function hang(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cH = item.colors[1] or SILVER
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		-- gruccia: barra in basso, due lati inclinati, gancio in cima
		local bar = S.part({ size = Vector3.new(4.4, 0.25, 0.25), color = cH, mat = "Metal", life = L })
		local sL = S.part({ size = Vector3.new(2.6, 0.25, 0.25), color = cH, mat = "Metal", life = L })
		local sR = S.part({ size = Vector3.new(2.6, 0.25, 0.25), color = cH, mat = "Metal", life = L })
		local stem = S.part({ size = Vector3.new(0.25, 1, 0.25), color = cH, mat = "Metal", life = L })
		local hook = S.part({ size = Vector3.new(0.8, 0.25, 0.25), color = cH, mat = "Metal", life = L })
		local st = { pos = G.pos(u) + UP * 3, spin = 0, sway = 0 }
		S.loop(function()
			if not bar.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(0, 0, st.sway)
			bar.CFrame = cf
			sL.CFrame = cf * CFrame.new(-1.1, 0.75, 0) * CFrame.Angles(0, 0, 0.6)
			sR.CFrame = cf * CFrame.new(1.1, 0.75, 0) * CFrame.Angles(0, 0, -0.6)
			stem.CFrame = cf * CFrame.new(0, 1.9, 0)
			hook.CFrame = cf * CFrame.new(0.3, 2.4, 0)
			return true
		end, L)
		S.warn(P, 3, 0.7, c)
		local A = st.pos
		S.anim(0.45, function(a)
			st.pos = A:Lerp(P + UP * 7, a) + UP * (3 * 4 * a * (1 - a))
			st.spin = a * math.pi * 6
		end)
		local pole, top
		S.seq({
			{ 0.7, function()
				if not (u.alive and e.alive) then
					return
				end
				st.spin = 0
				st.pos = G.pos(e) + UP * 2.6
				S.show("label", P + UP * 7, { tx = "APPESO!", c = cH, size = 1.1 })
				S.hitOne(u, e, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				S.status(e, "lift", 1.4, 1, u)
				-- l'attaccapanni spunta accanto a lui
				local R = S.ground(P + side * 2.6)
				pole = S.part({ size = Vector3.new(0.5, 9, 0.5), color = item.colors[2] or WOOD, mat = "Wood", cf = CFrame.new(R - UP * 4.5), life = 2.4 })
				top = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = item.colors[2] or WOOD, mat = "Wood", cf = CFrame.new(R - UP * 0.5), life = 2.4 })
				S.anim(0.3, function(a)
					if pole.Parent then
						pole.CFrame = CFrame.new(R + UP * (9 * a - 4.5))
						top.CFrame = CFrame.new(R + UP * (9 * a + 0.1))
					end
				end)
				S.anim(1.3, function(a)
					if e.alive then
						st.pos = G.pos(e) + UP * 2.6
					end
					st.sway = 0.35 * math.sin(a * math.pi * 4)
				end)
			end },
			{ 1.1, function()
				if u.alive then
					S.say(P + UP * 8, "IN ORDINE PER TAGLIA...", cH, 0.7)
					S.warn(P, 3.5, 0.9, c)
				end
			end },
			{ 2.0, function()
				if not (u.alive and e.alive) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TUMP!", c = cH, size = 1.2 })
				S.shake(P, 0.5)
				S.hit(u, P, 3.5, 7 * k, { knock = 10, stun = 0.6, fx = item.fx, bag = bag })
				local B = st.pos
				S.anim(0.6, function(a)
					st.pos = B:Lerp(G.pos(u) + UP * 3, a) + UP * (4 * 4 * a * (1 - a))
					st.spin = -a * math.pi * 6
				end, function()
					S.fx("poof", { c = cH, pos = st.pos, r = 1.5 })
					S.remove(bar)
					S.remove(sL)
					S.remove(sR)
					S.remove(stem)
					S.remove(hook)
				end)
				if pole then
					S.fade(pole, 0.4)
					S.fade(top, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() - (w.hangT or -10) < 3 then
				return
			end
			w.hangT = G.now()
			hang(ps, item)
		end,
	}
end
