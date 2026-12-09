-- FOTO MOSSA (stella S, aura): tutto sfocato attorno a te e tu scappi veloce, come sempre. In piu' sopra
-- il nemico esce una FOTO ISTANTANEA gigante, ancora tutta grigia: "SCUOTILA!". La foto si scuote a destra
-- e a sinistra sempre piu' forte e ogni sventolata gli soffia addosso una folata (il cerchio e' l'avviso).
-- Piano piano l'immagine compare... ed e' solo un GHIRIGORO tutto mosso! "OPS... MOSSA!": il ghirigoro
-- salta fuori dalla foto e gli gira attorno come un mulinello, e lui resta confuso e al buio.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(250, 250, 245)
	local BLANK = Color3.fromRGB(70, 72, 80)
	local SWIRL = { Color3.fromRGB(255, 120, 90), Color3.fromRGB(90, 180, 255), Color3.fromRGB(250, 210, 80), Color3.fromRGB(160, 230, 120) }
	local NS = 4

	local function shakeIt(ps, item)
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
		local cG = item.colors[1] or Color3.fromRGB(150, 150, 160)
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local pivot = P + UP * 12.5
		local frame = S.part({ size = Vector3.new(5.2, 6.2, 0.25), color = FRAME, life = L })
		local img = S.part({ size = Vector3.new(4.4, 4.4, 0.3), color = BLANK, life = L })
		local swirl = {}
		for i = 1, NS do
			swirl[i] = S.part({ size = Vector3.new(2.2, 0.35, 0.35), color = SWIRL[i], neon = true, transp = 1, life = L })
		end
		-- ang: oscillazione, out: il ghirigoro e' uscito (0..1), orbit: angolo del mulinello, drop: discesa
		local st = { ang = 0, out = 0, orbit = 0, drop = 8, dev = 0 }
		S.loop(function(dt, t)
			if not frame.Parent then
				return false
			end
			local cf = CFrame.lookAt(pivot + UP * st.drop, pivot + UP * st.drop - d) * CFrame.Angles(0, 0, st.ang) * CFrame.new(0, -4.5, 0)
			frame.CFrame = cf
			img.CFrame = cf * CFrame.new(0, 0.5, -0.05)
			img.Color = BLANK:Lerp(cG, st.dev)
			st.orbit = st.orbit + dt * (3 + 9 * st.out)
			for i = 1, NS do
				local onPic = cf * CFrame.new(math.sin(t * 9 + i * 1.7) * 1.2, 0.5 + (i - 2.5) * 0.9, -0.3) * CFrame.Angles(0, 0, t * 6 + i)
				local a = st.orbit + i * math.pi / 2
				local around = CFrame.new(P + (side * math.cos(a) + d * math.sin(a)) * 2.8 + UP * (1.2 + i * 0.9)) * CFrame.Angles(0, -a, t * 8)
				swirl[i].CFrame = onPic:Lerp(around, st.out)
				if not st.gone then
					swirl[i].Transparency = 1 - math.min(1, st.dev * 1.5)
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.drop = 8 * (1 - S.ease.out(a))
		end)
		S.say(pivot + UP * 1.5, "SCUOTILA!", FRAME, 0.8)
		S.warn(P, 3.6, 0.7, c)
		-- tre sventolate: la foto si piega da un lato e la folata spinge il nemico dall'altro
		local function wave(t0, sg, amp)
			G.after(t0, function()
				if not frame.Parent then
					return
				end
				local a0 = st.ang
				S.anim(0.18, function(a)
					st.ang = a0 + (sg * amp - a0) * S.ease.inOut(a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6 - side * sg * 2, { tx = "FRUSH!", c = FRAME, size = 0.8 })
					S.show("smoke", P + UP * 2 + side * sg * 2, { c = cG, n = 4, r = 2 })
					S.hit(u, P + side * sg * 1.5, 3.6, 2 * k, { knock = 10, fx = item.fx, bag = bag })
				end)
				S.anim(0.6, function(a)
					st.dev = math.max(st.dev, (t0 - 0.35) / 1 + a * 0.3)
				end)
			end, "foto mossa sventolata")
		end
		wave(0.55, 1, 0.35)
		wave(0.85, -1, 0.5)
		wave(1.15, 1, 0.65)
		S.seq({
			{ 1.35, function()
				S.anim(0.2, function(a)
					st.ang = 0.65 * (1 - a)
				end)
				st.dev = 1
				S.say(pivot + UP * 1.5, "OPS... MOSSA!", SWIRL[1], 0.8)
				S.warn(P, 3.4, 0.6, c)
			end },
			{ 1.5, function()
				S.anim(0.3, function(a)
					st.out = S.ease.out(a)
				end)
			end },
			{ 1.95, function()
				if not u.alive then
					return
				end
				S.fx("vortex", { c = c, pos = P, r = 3.5, time = 0.8 })
				S.show("label", P + UP * 7, { tx = "TUTTO MOSSO!", c = SWIRL[2], size = 1.2 })
				local n, list = S.hit(u, P, 3.4, 8 * k, { knock = 6, up = 8, fx = item.fx, bag = bag })
				for i = 1, n do
					S.status(list[i].u, "confuse", 1.5)
				end
			end },
			{ 2.5, function()
				st.gone = true
				S.fade(frame, 0.3)
				S.fade(img, 0.3)
				for i = 1, NS do
					S.fade(swirl[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				shakeIt(ps, item)
			end, "foto_mossa")
		end,
	}
end
