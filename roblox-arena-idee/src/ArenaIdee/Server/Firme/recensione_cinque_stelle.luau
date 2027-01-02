-- RECENSIONE A CINQUE STELLE (stella O, shoot): il ventaglio di stelle resta. Al primo colpo e poi ogni
-- quarto sopra il nemico compare la pagella: cinque stelle vuote in fila che si accendono d'oro una alla
-- volta, "1... 2... 3... 4... 5!". "CINQUE STELLE!": le stelle scendono a timbrarsi per terra in cerchio
-- attorno a lui ("TAC!" a ognuna: e' l'avviso), poi sparano insieme una colonna di luce dorata che lo
-- lancia in aria: "CONSIGLIATISSIMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 40)
	local YELLOW = Color3.fromRGB(255, 240, 120)
	local GREY = Color3.fromRGB(140, 140, 150)
	local N = 5

	local function review(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cG = item.colors[1] or GOLD
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local stars = {}
		local st = { pos = {}, flat = {}, spin = 0 }
		for i = 1, N do
			stars[i] = {
				S.part({ size = Vector3.new(1.5, 1.5, 0.25), color = GREY, transp = 0.4, life = L }),
				S.part({ size = Vector3.new(1.5, 1.5, 0.25), color = GREY, transp = 0.4, life = L }),
			}
			st.pos[i] = P + UP * 8 + side * ((i - 3) * 2)
			st.flat[i] = 0
		end
		S.loop(function(dt, t)
			if not stars[1][1].Parent then
				return false
			end
			st.spin = st.spin + dt * 2
			for i = 1, N do
				local q = st.pos[i]
				local cf = CFrame.lookAt(q, q - d) * CFrame.Angles(-st.flat[i] * math.pi / 2, 0, 0) * CFrame.Angles(0, 0, st.spin * st.flat[i])
				stars[i][1].CFrame = cf
				stars[i][2].CFrame = cf * CFrame.Angles(0, 0, math.pi / 4)
			end
			return true
		end, L)
		-- le stelle si accendono una alla volta
		for i = 1, N do
			G.after(0.15 + i * 0.2, function()
				if not stars[i][1].Parent then
					return
				end
				for j = 1, 2 do
					stars[i][j].Color = (j == 1) and cG or cY
					stars[i][j].Material = Enum.Material.Neon
					stars[i][j].Transparency = 0
				end
				S.show("label", st.pos[i] + UP * 1.5, { tx = tostring(i), c = cG, size = 0.6 })
			end, "recensione stella")
		end
		S.warn(P, 4, 2.25, c)
		S.seq({
			{ 1.3, function()
				S.say(P + UP * 7, "CINQUE STELLE!", cG, 0.8)
				for i = 1, N do
					local a = (i / N) * math.pi * 2
					local to = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.2 + UP * 0.2
					G.after(i * 0.08, function()
						local from = st.pos[i]
						S.anim(0.25, function(b)
							st.pos[i] = from:Lerp(to, b * b)
							st.flat[i] = b
						end, function()
							S.show("label", to + UP * 1.5, { tx = "TAC!", c = cY, size = 0.5 })
						end)
					end, "recensione timbro")
				end
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.show("spot", P, { c = cG, r = 4, dur = 0.6 })
				S.show("label", P + UP * 7, { tx = "CONSIGLIATISSIMO!", c = cG, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "★", c = cY, n = 10, mode = "burst" })
				S.flash(P + UP * 2, cY, 6)
				S.hit(u, P, 4, 11 * k, { knock = 4, up = 30, fx = item.fx, bag = w })
				for i = 1, N do
					for j = 1, 2 do
						S.fade(stars[i][j], 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.starT or 0) then
				return
			end
			w.starT = G.now() + 3
			G.after(0.1, function()
				review(ps, item, w)
			end, "recensione_cinque_stelle")
		end,
	}
end
