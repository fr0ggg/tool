-- SAPONE LIQUIDO (stella R, shoot): pump pump, i getti di sapone che fanno scivolare restano. Al primo colpo
-- e poi ogni cinque accanto al nemico spunta un DOSATORE gigante col beccuccio puntato ai suoi piedi. Pompa:
-- "PFFT..." niente. Ripompa: "PFT!" una bollicina sola. Il dosatore si arrabbia e trema, "GRRR!" (il cerchio
-- avvisa), poi una pompata fortissima: "SPLORT!", un blob rosa enorme gli atterra sui piedi e lo fa
-- rimbalzare come una gelatina. Il contraccolpo spedisce il dosatore all'indietro, a testa in giu': "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PUMP = Color3.fromRGB(250, 250, 250)

	local function pump(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.saponeT = G.now() + 3.5
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(255, 150, 200)
		local cH = item.colors[2] or PUMP
		local c = G.fxColor(item.fx, cS)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B0 = S.ground(P + side * 6)
		local L = 3.6
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local body = S.part({ shape = "Cylinder", size = Vector3.new(5, 3.6, 3.6), color = cS, mat = "Glass", transp = 0.15, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 0.9, 0.9), color = cH, life = L })
		local head = S.part({ size = Vector3.new(1.6, 0.7, 1.6), color = cH, life = L })
		local spout = S.part({ size = Vector3.new(0.5, 0.5, 2.2), color = cH, life = L })
		local jelly = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cS, mat = "Glass", transp = 1, life = L })
		local look = -side
		-- st.press: pompata (0..1); st.shake: tremore; st.pos: base del dosatore; st.flip: a testa in giu'
		local st = { press = 0, shake = 0, pos = B0, flip = 0, rise = 0, js = 0, jw = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local bp = st.pos + UP * (6.6 * st.flip)
			local cf = CFrame.lookAt(bp, bp + look) * CFrame.Angles(0, 0, math.sin(t * 40) * st.shake * 0.12) * CFrame.Angles(st.flip * math.pi, 0, 0)
			local h = 5 * st.rise
			body.CFrame = cf * CFrame.new(0, h / 2, 0) * V
			body.Size = Vector3.new(h + 0.1, 3.6, 3.6)
			local top = h - st.press * 0.7
			neck.CFrame = cf * CFrame.new(0, top + 0.5, 0) * V
			head.CFrame = cf * CFrame.new(0, top + 1.2, 0)
			spout.CFrame = cf * CFrame.new(0, top + 1.2, -1.6)
			if st.js > 0 then
				local wob = 1 + math.sin(t * 25) * st.jw
				jelly.Size = Vector3.new(st.js * wob, st.js * 0.6 / wob, st.js * wob)
				jelly.CFrame = CFrame.new(P + UP * (st.js * 0.25))
			end
			return true
		end, L)
		S.anim(0.25, function(a)
			st.rise = S.ease.back(a)
		end)
		local function press(t0, txt)
			S.seq({
				{ t0, function()
					S.anim(0.15, function(a)
						st.press = a
					end, function()
						S.say(head, txt, cS, 0.4)
						S.anim(0.15, function(a)
							st.press = 1 - a
						end)
					end)
				end },
			})
		end
		press(0.3, "PFFT...")
		press(0.8, "PFT!")
		S.seq({
			{ 1.0, function()
				local b = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = cS, mat = "Glass", transp = 0.4, life = 0.8 })
				local from = B0 + UP * 6.2 + look * 1.6
				S.fly(b, from, from + look * 1.5 + UP * 1.5, 0.5, 0.5, function()
					S.show("label", from + UP * 2, { tx = "pop.", c = cS, size = 0.5 })
					S.fade(b, 0.05)
				end)
			end },
			{ 1.3, function()
				st.shake = 1
				S.say(B0 + UP * 9, "GRRR!", cS, 0.7)
				S.warn(P, 4, 0.8, c)
			end },
			{ 2.1, function()
				st.shake = 0
				st.press = 1
				local blob = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6), color = cS, mat = "Glass", transp = 0.15, life = 0.6 })
				local from = B0 + UP * 6.2 + look * 2
				S.fly(blob, from, P + UP * 0.8, 0.22, 2.5, function()
					S.remove(blob)
					jelly.Transparency = 0.2
					st.jw = 0.25
					S.anim(0.2, function(a)
						st.js = 7 * S.ease.back(a)
					end)
					S.anim(0.9, function(a)
						st.jw = 0.25 * (1 - a)
					end)
					S.show("label", P + UP * 6, { tx = "SPLORT!", c = cS, size = 1.4 })
					if u.alive then
						S.hit(u, P, 4, 9 * k, { knock = 6, up = 30, slow = 2, fx = item.fx, bag = bag })
					end
				end)
				-- contraccolpo: il dosatore vola all'indietro e atterra capovolto
				local from2 = st.pos
				local to2 = S.ground(B0 + side * 6)
				S.anim(0.5, function(a)
					st.pos = from2:Lerp(to2, a) + UP * (5 * 4 * a * (1 - a))
					st.flip = a
				end, function()
					S.show("label", to2 + UP * 4, { tx = "TOC!", c = cH, size = 0.9 })
				end)
			end },
			{ 3.0, function()
				for _, p in ipairs({ body, neck, head, spout, jelly }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() < (w.saponeT or 0) then
				return
			end
			pump(ps, item, w)
		end,
	}
end
