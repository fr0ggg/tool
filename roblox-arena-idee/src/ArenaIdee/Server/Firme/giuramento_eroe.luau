-- GIURAMENTO DELL'EROE (stella Q, buff): prometti di proteggere tutti e tu e i tuoi alleati vi curate piano
-- piano, come sempre. In piu' accanto a te spunta una penna d'oca gigante blu e bianca che mette la FIRMA
-- sulla promessa... direttamente per terra attorno al nemico! Disegna un ricciolo d'inchiostro a spirale
-- (prima trasparente: l'avviso) che lo invischia, poi sale in alto e "E... PUNTO!": giu' col pennino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(50, 90, 210)
	local WHITE = Color3.fromRGB(245, 248, 255)
	local INK = Color3.fromRGB(25, 35, 110)
	local DOTS = 10

	local function oath(ps, item)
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
		local cB = item.colors[1] or BLUE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		-- la penna: pennino, asta, piuma
		local nib = S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.2, 0.6), color = cB, mat = "Metal", life = L })
		local shaft = S.part({ size = Vector3.new(0.3, 5.5, 0.3), color = cW, life = L })
		local vane = S.part({ size = Vector3.new(0.15, 4.2, 1.8), color = cW, life = L })
		local vane2 = S.part({ size = Vector3.new(0.16, 2, 1.2), color = cB, life = L })
		local st = { tip = G.pos(u) + side * 3 + UP * 1, tilt = 0.35 }
		local function place()
			local F = CFrame.new(st.tip) * CFrame.lookAt(Vector3.new(), d).Rotation * CFrame.Angles(st.tilt, 0, 0)
			nib.CFrame = F * CFrame.new(0, 0.6, 0) * CFrame.Angles(math.pi, 0, 0)
			shaft.CFrame = F * CFrame.new(0, 3.9, 0)
			vane.CFrame = F * CFrame.new(0, 4.6, 0.8)
			vane2.CFrame = F * CFrame.new(0, 5.4, 0.9)
		end
		S.loop(function(dt, t)
			if not nib.Parent then
				return false
			end
			place()
			return u.alive
		end, L)
		place()
		S.show("bubble", st.tip + UP * 6, { tx = "PROMETTO DI PROTEGGERE TUTTI!", c = cB, dur = 1.2 })
		-- il ricciolo della firma: una spirale che finisce al centro
		local pts = {}
		local dots = {}
		for i = 1, DOTS do
			local a = i / DOTS * math.pi * 2.6
			local r = 3.2 * (1 - (i - 1) / DOTS)
			pts[i] = P + (side * math.cos(a) + d * math.sin(a)) * r + UP * 0.1
			dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.4, 1.4), color = INK, transp = 0.75, life = L, cf = CFrame.new(pts[i]) * CFrame.Angles(0, 0, math.pi / 2) })
		end
		S.warn(P, 3.4, 1.35, c)
		S.seq({
			-- la penna vola al primo punto e firma
			{ 0.3, function()
				local t0 = st.tip
				S.anim(0.3, function(a)
					st.tip = t0:Lerp(pts[1], a) + UP * math.sin(a * math.pi) * 4
					st.tilt = 0.35 + 0.3 * a
				end)
			end },
			{ 0.6, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "SCRIC SCRAC...", cB, 0.8)
				S.anim(0.85, function(a)
					local f = 1 + a * (DOTS - 1)
					local i = math.floor(f)
					local j = math.min(DOTS, i + 1)
					st.tip = pts[i]:Lerp(pts[j], f - i)
					for q = 1, i do
						dots[q].Transparency = 0
					end
				end)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FIRMATO!", c = cB, size = 1.2 })
				S.hit(u, P, 3.4, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
				S.warn(P, 2.8, 0.8, c)
				local t0 = st.tip
				S.anim(0.5, function(a)
					st.tip = t0:Lerp(P + UP * 9, S.ease.out(a))
					st.tilt = 0.65 * (1 - a)
				end)
				S.say(P + UP * 12, "E...", cW, 0.6)
			end },
			{ 2.15, function()
				local t0 = st.tip
				S.anim(0.15, function(a)
					st.tip = t0:Lerp(P + UP * 0.3, a * a)
				end)
			end },
			{ 2.3, function()
				if not u.alive then
					return
				end
				S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.4, 3.4), color = INK, life = 1.2, cf = CFrame.new(P + UP * 0.12) * CFrame.Angles(0, 0, math.pi / 2) })
				S.show("label", P + UP * 7, { tx = "PUNTO!", c = cB, size = 1.5 })
				S.show("ring", P + UP * 0.3, { c = cB, r = 3 })
				S.fx("thud", { pos = P, r = 3 })
				S.hit(u, P, 2.8, 6 * k, { knock = 6, up = 24, fx = item.fx, bag = bag })
				for i = 1, DOTS do
					S.fade(dots[i], 0.8)
				end
				local t0 = st.tip
				S.anim(0.6, function(a)
					st.tip = t0 + UP * 6 * S.ease.out(a)
				end, function()
					S.fade(nib, 0.3)
					S.fade(shaft, 0.3)
					S.fade(vane, 0.3)
					S.fade(vane2, 0.3)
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
			G.after(0.15, function()
				oath(ps, item)
			end, "giuramento_eroe")
		end,
	}
end
