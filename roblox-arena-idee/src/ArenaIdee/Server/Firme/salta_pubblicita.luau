-- SALTA PUBBLICITA (stella O, move): lo scatto in avanti resta. In piu' dietro al nemico si alza un grosso
-- SCHERMO con la pubblicita' di un "SUPER COSO!" che saltella, e il conto alla rovescia "3... 2... 1...".
-- Nell'angolo cresce il tasto "SALTA >>", arriva la freccina del mouse e "CLIC!"... ma il Super Coso lo
-- prende alla lettera: "SALTO!", schizza fuori dallo schermo e gli salta addosso due volte (ogni salto ha il
-- suo cerchio). Lo schermo resta spento e il tasto vola via facendo le capriole.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local ADS = { Color3.fromRGB(255, 90, 160), Color3.fromRGB(255, 210, 60), Color3.fromRGB(80, 200, 255), Color3.fromRGB(120, 230, 110) }

	local function ad(ps, item)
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
		local cW = item.colors[1] or WHITE
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 60, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Bp = P + d * 2.5
		local W, H = 8, 6
		local L = 3.5
		local frame = S.part({ size = Vector3.new(W, H, 0.4), color = cB, life = L })
		local panel = S.part({ size = Vector3.new(W - 0.8, H - 0.8, 0.1), color = ADS[1], neon = true, life = L })
		local btn = S.part({ size = Vector3.new(2.6, 1, 0.3), color = cW, life = L })
		local coso = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = ADS[2], life = L })
		local cur = S.prop("symbol", "cursor", { cW, cB }, 2.4)
		S.remove(cur, L)
		-- rise = schermo che sale, fall = schermo che cade, btn = tasto (0..1), cur = dove sta la freccina
		local eye = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = WHITE, life = L })
		local st = { rise = 0, btn = 0, cur = G.pos(u) + UP * 6, fly = 0, out = nil, spin = 0, off = false }
		S.loop(function(dt, t)
			if not (frame.Parent and panel.Parent and btn.Parent and coso.Parent) then
				return false
			end
			local base = CFrame.lookAt(Bp, Bp - d) * CFrame.new(0, -H * (1 - st.rise), 0)
			frame.CFrame = base * CFrame.new(0, H / 2, 0)
			panel.CFrame = base * CFrame.new(0, H / 2, -0.25)
			if st.off then
				panel.Color = cB
			else
				panel.Color = ADS[1 + math.floor(t * 4) % #ADS]
			end
			local bc = base * CFrame.new(W / 2 - 1.6, 1, -0.4 - st.fly * 6) * CFrame.Angles(st.fly * 9, 0, 0)
			btn.CFrame = bc + UP * st.fly * 5
			btn.Size = Vector3.new(2.6 * math.max(0.05, st.btn), math.max(0.05, st.btn), 0.3)
			if st.out then
				coso.CFrame = CFrame.lookAt(st.out, st.out - d) * CFrame.Angles(st.spin, 0, 0)
			else
				coso.CFrame = base * CFrame.new(-1.2, 1.4 + math.abs(math.sin(t * 7)) * 2, -1.6) * CFrame.Angles(0, math.sin(t * 4) * 0.4, 0)
			end
			eye.CFrame = coso.CFrame * CFrame.new(0, 0.3, -0.75)
			if cur.Parent then
				S.place(cur, CFrame.lookAt(st.cur, st.cur - d) * CFrame.Angles(0, 0, 0.5))
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.show("label", Bp + UP * (H + 2), { tx = "PUBBLICITA'!", c = ADS[2], size = 1 })
		S.say(Bp + UP * 1, "SUPER COSO!", ADS[1], 1.1)
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				S.show("count", Bp + UP * (H + 0.5), { n = 3, tx = "SALTA >>", c = cW, dur = 1.2 })
			end },
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.anim(0.3, function(a)
					st.btn = S.ease.back(a)
				end)
				local target = (CFrame.lookAt(Bp, Bp - d) * CFrame.new(W / 2 - 1.6, 1.2, -1.4)).Position
				local from = st.cur
				S.anim(0.6, function(a)
					st.cur = from:Lerp(target, S.ease.inOut(a)) + UP * math.sin(a * math.pi) * 2
				end)
			end },
			{ 1.45, function()
				if not u.alive then
					return
				end
				st.cur = st.cur - d * 0.5
				S.show("label", st.cur + UP * 2, { tx = "CLIC!", c = cW, size = 0.9 })
				S.say(coso, "SALTO!", ADS[2], 0.6)
				st.out = coso.Position
				st.off = true
				if cur.Parent then
					S.remove(cur, 0.1)
				end
			end },
		})
		-- due salti fuori dallo schermo: ognuno col suo cerchio, mira bloccata all'avviso
		local function hop(t0, n)
			G.after(t0, function()
				if not (u.alive and coso.Parent) then
					return
				end
				local T = e.alive and S.ground(G.pos(e)) or P
				local r = (n == 2) and 4 or 3
				S.warn(T, r, 0.55, c)
				local p0 = st.out or coso.Position
				S.anim(0.55, function(a)
					st.out = p0:Lerp(T + UP * 1, a) + UP * ((n == 2) and 9 or 6) * 4 * a * (1 - a)
					st.spin = a * math.pi * 2
				end, function()
					if not u.alive then
						return
					end
					S.fx("thud", { pos = T, r = r })
					if n == 2 then
						S.show("label", T + UP * 5, { tx = "SALTATO!", c = c, size = 1.4 })
						S.show("glyphs", T + UP * 3, { tx = ">>", c = cW, n = 6 })
						S.shake(T, 0.5)
						S.hit(u, T, r, 8 * k, { knock = 14, up = 10, stun = 0.6, fx = item.fx, bag = bag })
					else
						S.show("label", T + UP * 4, { tx = "BOING!", c = ADS[2], size = 0.9 })
						S.hit(u, T, r, 4 * k, { knock = 4, fx = item.fx, bag = bag })
					end
				end)
			end, "salta_pubblicita salto")
		end
		hop(1.5, 1)
		hop(2.1, 2)
		S.seq({
			{ 2.0, function()
				S.anim(0.6, function(a)
					st.fly = a
				end)
			end },
			{ 3.0, function()
				S.fade(frame, 0.4)
				S.fade(panel, 0.4)
				S.fade(btn, 0.3)
				S.fade(coso, 0.4)
				S.fade(eye, 0.4)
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
				ad(ps, item)
			end, "salta_pubblicita")
		end,
	}
end
