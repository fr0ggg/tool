-- LAVAVETRI (stella K, move): ti agganci con la corda e voli via, come sempre. In piu' dietro al nemico sale
-- da terra una grande VETRATA col telaio giallo. "SPRUZZ!": schiuma sul vetro e per terra (il cerchio e'
-- l'avviso), che lo rallenta. Poi il tergivetro gigante passa da un lato all'altro, "SKWIIIK!", e lo spinge
-- via di traverso. Il vetro resta cosi' pulito che brilla: "SBRILLUCCICA!", un lampo che lo abbaglia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(170, 220, 250)
	local FRAME = Color3.fromRGB(250, 200, 40)
	local RUBBER = Color3.fromRGB(30, 30, 35)
	local FOAM = Color3.fromRGB(250, 252, 255)
	local W, Hh = 11, 8

	local function shine(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cF = item.colors[1] or FRAME
		local cG = item.colors[2] or GLASS
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local cf0 = S.face(P + d * 3, d)
		local glass = S.part({ size = Vector3.new(W, Hh, 0.3), color = cG, transp = 0.55, mat = "Glass", life = L })
		local bars = {
			{ S.part({ size = Vector3.new(W + 0.6, 0.5, 0.5), color = cF, life = L }), CFrame.new(0, Hh / 2, 0) },
			{ S.part({ size = Vector3.new(W + 0.6, 0.5, 0.5), color = cF, life = L }), CFrame.new(0, -Hh / 2, 0) },
			{ S.part({ size = Vector3.new(0.5, Hh, 0.5), color = cF, life = L }), CFrame.new(W / 2, 0, 0) },
			{ S.part({ size = Vector3.new(0.5, Hh, 0.5), color = cF, life = L }), CFrame.new(-W / 2, 0, 0) },
		}
		local foam = {}
		for i = 1, 5 do
			foam[i] = { S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 0.6), color = FOAM, life = L }), CFrame.new(-4 + i * 1.6, math.sin(i * 2) * 2, 0.3) }
		end
		local blade = S.part({ size = Vector3.new(0.5, 7, 0.5), color = RUBBER, life = L })
		local handle = S.part({ size = Vector3.new(0.3, 0.3, 3.5), color = cF, life = L })
		local st = { y = -Hh, sx = -W / 2 - 1, foam = 0 }
		S.loop(function(dt, t)
			if not glass.Parent then
				return false
			end
			local b = cf0 * CFrame.new(0, Hh / 2 + st.y, 0)
			glass.CFrame = b
			for i = 1, #bars do
				bars[i][1].CFrame = b * bars[i][2]
			end
			for i = 1, #foam do
				local f = foam[i]
				local x = f[2].Position.X
				local seen = st.foam > 0 and x > st.sx
				f[1].Transparency = seen and 0.1 or 1
				f[1].CFrame = b * f[2]
			end
			local bc = b * CFrame.new(st.sx, -0.3, 2.5)
			blade.CFrame = bc
			handle.CFrame = bc * CFrame.new(0, 0, 1.8)
			return t < L - 0.05
		end, L)
		S.anim(0.35, function(a)
			st.y = -Hh + Hh * S.ease.out(a)
		end)
		S.seq({
			{ 0.35, function()
				st.foam = 1
				S.say(glass, "SPRUZZ! SPRUZZ!", c, 0.7)
				S.warn(P, 5, 0.9, c)
				S.show("smoke", P + UP * 1, { c = FOAM, n = 8 })
			end },
			{ 0.95, function()
				S.anim(0.4, function(a)
					st.sx = -W / 2 - 1 + (W + 2) * a
				end)
				S.show("label", P + UP * 7, { tx = "SKWIIIK!", c = cF, size = 1.2 })
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				S.hit(u, P - side * 3, 5.5, 5 * k, { knock = 28, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				P = S.ground(G.pos(e))
				S.warn(P, 5, 0.7, FOAM)
				S.show("sparkle", glass, { c = FOAM, n = 14 })
				S.say(glass, "SBRILLUCCICA!", cF, 0.7)
				glass.Material = Enum.Material.Neon
				glass.Transparency = 0.7
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.show("flash", P, { c = FOAM, r = 12 })
				S.show("label", P + UP * 6, { tx = "ABBAGLIATO!", c = cG, size = 1.2 })
				S.hit(u, P, 5, 6 * k, { knock = 10, stun = 1, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.anim(0.45, function(a)
					st.y = -Hh * a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.3, function()
				shine(ps, item)
			end, "lavavetri")
		end,
	}
end
