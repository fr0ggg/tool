-- SALTA PUBBLICITA (stella O, move): lo scatto in avanti resta. In piu' davanti al nemico si alza un grosso
-- SCHERMO che gli fa vedere per forza la pubblicita' di un "SUPER COSO!" che saltella, con il conto alla
-- rovescia "3... 2... 1..." (il cerchio e' l'avviso). Nell'angolo cresce il tasto "SALTA >>", arriva la
-- freccina del mouse e "CLIC!": lo schermo salta... addosso a lui, gli cade sopra di faccia: "SALTATA!".
-- Poi il tasto vola via facendo le capriole.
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
		local L = 3.2
		local frame = S.part({ size = Vector3.new(W, H, 0.4), color = cB, life = L })
		local panel = S.part({ size = Vector3.new(W - 0.8, H - 0.8, 0.1), color = ADS[1], neon = true, life = L })
		local btn = S.part({ size = Vector3.new(2.6, 1, 0.3), color = cW, life = L })
		local coso = S.part({ size = Vector3.new(1.6, 1.6, 1.6), color = ADS[2], life = L })
		local cur = S.prop("symbol", "cursor", { cW, cB }, 2.4)
		S.remove(cur, L)
		-- rise = schermo che sale, fall = schermo che cade, btn = tasto (0..1), cur = dove sta la freccina
		local st = { rise = 0, fall = 0, btn = 0, cur = G.pos(u) + UP * 6, fly = 0 }
		S.loop(function(dt, t)
			if not (frame.Parent and panel.Parent and btn.Parent and coso.Parent) then
				return false
			end
			local base = CFrame.lookAt(Bp, Bp - d) * CFrame.new(0, -H * (1 - st.rise), 0) * CFrame.Angles(-st.fall * math.pi / 2, 0, 0)
			frame.CFrame = base * CFrame.new(0, H / 2, 0)
			panel.CFrame = base * CFrame.new(0, H / 2, -0.25)
			panel.Color = ADS[1 + math.floor(t * 4) % #ADS]
			local bc = base * CFrame.new(W / 2 - 1.6, 1, -0.4 - st.fly * 6) * CFrame.Angles(st.fly * 9, 0, 0)
			btn.CFrame = bc + UP * st.fly * 5
			btn.Size = Vector3.new(2.6 * math.max(0.05, st.btn), math.max(0.05, st.btn), 0.3)
			if st.fall < 0.05 then
				coso.Transparency = 0
				coso.CFrame = base * CFrame.new(-1.2, 1.4 + math.abs(math.sin(t * 7)) * 2, -1.6) * CFrame.Angles(t * 3, t * 4, 0)
			else
				coso.Transparency = 1
			end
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
				S.warn(P, 4.5, 1.5, c)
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
				S.show("glyphs", Bp + UP * 3, { tx = ">>", c = cW, n = 6 })
				S.anim(0.35, function(a)
					st.fall = a * a
				end)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SALTATA!", c = c, size = 1.4 })
				S.fx("thud", { pos = P, r = 4 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.5, 11 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = bag })
				if cur.Parent then
					S.remove(cur, 0.1)
				end
			end },
			{ 2.2, function()
				S.anim(0.6, function(a)
					st.fly = a
				end)
			end },
			{ 2.75, function()
				S.fade(frame, 0.4)
				S.fade(panel, 0.4)
				S.fade(btn, 0.3)
				coso.Transparency = 1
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
