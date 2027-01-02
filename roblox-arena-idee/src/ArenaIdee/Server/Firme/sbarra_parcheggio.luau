-- SBARRA DEL PARCHEGGIO (stella Q, melee): la sbarra che ruota e spazza la fila resta. Al primo colpo e poi
-- ogni quattro, ai due lati del nemico spuntano due colonnine con le sbarre ALZATE: "PREGO, PASSI PURE!".
-- Le lucine gialle fanno "BIP BIP" (il cerchio e' l'avviso) e le due sbarre calano insieme come un paio di
-- forbici: "CLAC!", lui resta pizzicato in mezzo. Poi "USCITA!": le sbarre scattano su di colpo come una
-- catapulta e lo sparano in aria, mentre le colonnine salutano lampeggiando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local RED = Color3.fromRGB(220, 40, 40)
	local YELLOW = Color3.fromRGB(255, 200, 40)
	local LEN = 6.8

	local function gate(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.sbarraT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WHITE
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, YELLOW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local s = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local kiosk, light, arm, bands = {}, {}, {}, {}
		for j = 1, 2 do
			kiosk[j] = S.part({ size = Vector3.new(1.6, 3.5, 1.6), color = cR, life = L })
			light[j] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = L })
			arm[j] = S.part({ size = Vector3.new(0.6, 0.6, LEN), color = cW, life = L })
			bands[j] = {}
			for b = 1, 2 do
				bands[j][b] = S.part({ size = Vector3.new(0.65, 0.65, 1.1), color = cR, life = L })
			end
		end
		-- y: colonnine che escono da terra; th: angolo delle sbarre (0 = alzate, pi/2 = giu' verso il nemico)
		local st = { y = -4, th = 0, blink = false }
		S.loop(function(dt, t)
			if not kiosk[1].Parent then
				return false
			end
			for j = 1, 2 do
				local side = (j == 1) and -1 or 1
				local B = P + s * side * 7 + UP * st.y
				kiosk[j].CFrame = S.face(B + UP * 1.75, d)
				local on = (not st.blink) or (math.floor(t * 8) % 2 == 0)
				light[j].Transparency = on and 0 or 0.8
				light[j].CFrame = CFrame.new(B + UP * 3.9)
				local H = B + UP * 3.2 + d * 0.9
				local dv = UP * math.cos(st.th) - s * side * math.sin(st.th)
				local ctr = H + dv * (LEN / 2)
				arm[j].CFrame = CFrame.lookAt(ctr, ctr + dv)
				bands[j][1].CFrame = CFrame.lookAt(H + dv * 2.2, H + dv * 3)
				bands[j][2].CFrame = CFrame.lookAt(H + dv * 4.6, H + dv * 5.4)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -4 * (1 - S.ease.back(a))
		end)
		S.say(P + UP * 8, "PREGO, PASSI PURE!", cW, 0.8)
		S.seq({
			{ 0.45, function()
				st.blink = true
				S.show("label", P + s * 7 + UP * 6, { tx = "BIP BIP", c = c, size = 0.7 })
				S.warn(P, 3.5, 0.65, c)
			end },
			{ 1.1, function()
				S.anim(0.12, function(a)
					st.th = (math.pi / 2) * a
				end)
			end },
			{ 1.2, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "CLAC!", c = cR, size = 1.2 })
				S.shake(P, 0.4)
				S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				S.say(P + UP * 9, "USCITA!", c, 0.7)
				S.warn(P, 4, 0.7, c)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				S.anim(0.1, function(a)
					st.th = (math.pi / 2) * (1 - a) - 0.25 * a
				end)
				S.show("label", P + UP * 7, { tx = "HOPLA'!", c = c, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cR, c2 = cW, n = 8 })
				S.hit(u, P, 4, 8 * k, { knock = 6, up = 32, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				S.anim(0.2, function(a)
					st.th = -0.25 * (1 - a)
				end)
			end },
			{ 2.7, function()
				st.blink = false
				S.anim(0.4, function(a)
					st.y = -4.5 * a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.sbarraT or 0) then
				return
			end
			gate(ps, item, w)
		end,
	}
end
