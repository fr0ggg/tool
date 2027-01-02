-- MATCHA (stella S, buff): il te' verde carichissimo che ti fa correre resta. In piu' sopra il nemico
-- compare un SETACCIO che si scuote da solo e gli fa piovere addosso la polvere verde, che si posa a terra
-- (il cerchio verde e' l'avviso). Poi scende la FRUSTA gigante di bambu': "FRUSC! FRUSC! FRUSC!", tre
-- frustate avanti e indietro proprio dove sta lui, e a ogni giro la schiuma cresce. Alla fine la schiuma
-- e' una cupola verde chiaro che fa "POP!" e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 180, 70)
	local FOAM = Color3.fromRGB(200, 230, 150)
	local BAMBOO = Color3.fromRGB(225, 205, 150)
	local RIM = Color3.fromRGB(170, 130, 90)
	local NT = 6

	local function go(ps, item)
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
		local cG = item.colors[1] or GREEN
		local cF = item.colors[2] or FOAM
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local flat = CFrame.Angles(0, 0, math.pi / 2)
		local sieve = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 5, 5), color = RIM, mat = "Wood", life = L })
		local mesh = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 4.6, 4.6), color = cG, transp = 0.4, life = L })
		local dust = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = cG, life = L, cf = CFrame.new(P + UP * 0.1) * flat })
		local foam = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cF, life = L, transp = 1 })
		local grip = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.7, 0.7), color = BAMBOO, mat = "Wood", life = L, transp = 1 })
		local tines = {}
		for i = 1, NT do
			tines[i] = S.part({ size = Vector3.new(0.15, 2.6, 0.15), color = BAMBOO, mat = "Wood", life = L, transp = 1 })
		end
		local st = { shake = 1, whisk = nil, foam = 0 }
		S.loop(function(dt, t)
			if not sieve.Parent then
				return false
			end
			local sp = P + UP * 8 + side * math.sin(t * 25) * 0.4 * st.shake
			sieve.CFrame = CFrame.new(sp) * flat
			mesh.CFrame = CFrame.new(sp - UP * 0.1) * flat
			if st.whisk then
				local w = st.whisk
				local cf = CFrame.new(w) * CFrame.Angles(0, t * 12, 0)
				grip.CFrame = cf * CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, NT do
					local a = i * math.pi * 2 / NT
					tines[i].CFrame = cf * CFrame.new(math.cos(a) * 0.5, 1.2, math.sin(a) * 0.5) * CFrame.Angles(math.sin(a) * 0.35, 0, -math.cos(a) * 0.35)
				end
			end
			local r = 0.5 + st.foam * 5
			foam.Size = Vector3.new(r, r * 0.6, r)
			foam.CFrame = CFrame.new(P + UP * r * 0.15)
			return u.alive
		end, L)
		S.say(P + UP * 10, "SETACCIA...", cG, 0.7)
		S.show("smoke", P + UP * 6, { c = cG, n = 8 })
		S.warn(P, 5, 1.1, c)
		S.anim(0.8, function(a)
			local r = 1 + 9 * a
			dust.Size = Vector3.new(0.2, r, r)
		end)
		S.seq({
			{ 0.8, function()
				st.shake = 0
				S.fade(sieve, 0.3)
				S.fade(mesh, 0.3)
				grip.Transparency = 0
				for i = 1, NT do
					tines[i].Transparency = 0
				end
				foam.Transparency = 0.1
				S.say(P + UP * 7, "FRUSC! FRUSC! FRUSC!", cF, 1)
			end },
		})
		-- tre frustate da un lato all'altro, la prima dopo 1,1 s dall'inizio dell'avviso
		for j = 1, 3 do
			local s = (j % 2 == 1) and 1 or -1
			local a0 = P + side * 5.5 * s + d * (j - 2) * 1.2
			local b0 = P - side * 5.5 * s + d * (j - 2) * 1.2
			S.seq({
				{ 0.8 + (j - 1) * 0.35, function()
					st.whisk = a0
				end },
				{ 1.1 + (j - 1) * 0.35, function()
					if j == 1 then
						S.warn(P, 5, 1.05, c)
					end
					local seen = {}
					local last = a0
					S.anim(0.3, function(a)
						local p = a0:Lerp(b0, S.ease.inOut(a))
						st.whisk = p
						if u.alive then
							S.sweep(u, last + UP, p + UP, 1.6, 3 * k, { knock = 7, fx = item.fx, bag = bag }, seen)
						end
						last = p
					end, function()
						st.foam = j / 3
					end)
				end },
			})
		end
		S.seq({
			{ 2.0, function()
				S.fade(grip, 0.3)
				for i = 1, NT do
					S.fade(tines[i], 0.3)
				end
				S.warn(P, 4, 0.6, cF)
				S.anim(0.6, function(a)
					st.foam = 1 + 0.3 * a
				end)
			end },
			{ 2.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "POP!", c = cF, size = 1.3 })
				S.show("props", P + UP * 2, { mode = "ball", c = cF, n = 10, size = 0.5 })
				S.hit(u, P, 4, 5 * k, { knock = 20, up = 14, fx = item.fx, bag = bag })
				foam.Transparency = 1
				S.fade(dust, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "matcha")
		end,
	}
end
