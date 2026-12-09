-- COSTUME DI HALLOWEEN (stella S, transform): ti travesti da mostro e lo diventi, come sempre. In piu' il
-- tuo costume di riserva, un LENZUOLO DA FANTASMA vuoto coi buchi per gli occhi, si mette a camminare da solo
-- verso il nemico: "BU... BUUU!". Ma e' troppo lungo: ci mette il piede sopra e cade lungo disteso su di lui,
-- "FLOP!" (il cerchio e' l'avviso). Si rialza offeso, "ADESSO FACCIO PAURA!", e gira su se stesso come una
-- trottola: l'orlo si allarga come una gonna e spazza via tutti, "FRUUUSH!". Poi si ingarbuglia e si
-- affloscia per terra in un mucchietto, con i due buchi che sbattono: "...BU?".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHEET = Color3.fromRGB(245, 245, 250)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local ORANGE = Color3.fromRGB(250, 150, 50)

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
		local cS = SHEET
		local c = G.fxColor(item.fx, item.colors[2] or ORANGE)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.6
		local head = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, mat = "Fabric", life = L })
		local body = S.part({ size = Vector3.new(3, 3.4, 3), color = cS, mat = "Fabric", life = L })
		local hem = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 4, 4), color = cS, mat = "Fabric", life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.8, 0.3), color = BLACK, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.8, 0.3), color = BLACK, life = L })
		-- pos = punto a terra, tilt = caduta in avanti (0..1), spin = giro, wide = orlo allargato, squash = afflosciato
		local st = { pos = U + d * 3, tilt = 0, spin = 0, spd = 0, wide = 1, squash = 1, step = 1, blink = 0 }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			st.spin = st.spin + st.spd * dt
			local wob = math.sin(t * 12) * 0.12 * st.step
			-- la caduta ruota tutto attorno al bordo davanti, a terra
			local F = S.face(st.pos, d) * CFrame.new(0, 0, -1.5) * CFrame.Angles(-st.tilt * math.pi / 2, 0, wob) * CFrame.new(0, 0, 1.5)
			F = F * CFrame.Angles(0, st.spin, 0)
			local h = st.squash
			hem.Size = Vector3.new(0.4, 4 * st.wide, 4 * st.wide)
			hem.CFrame = F * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			body.CFrame = F * CFrame.new(0, 1.9 * h, 0)
			body.Size = Vector3.new(3, 3.4 * h, 3)
			head.CFrame = F * CFrame.new(0, 3.9 * h, 0)
			local ey = (st.blink > 0 and math.floor(t * 8) % 2 == 0) and 0.1 or 0.8
			eyeL.Size = Vector3.new(0.6, ey, 0.3)
			eyeR.Size = Vector3.new(0.6, ey, 0.3)
			eyeL.CFrame = F * CFrame.new(-0.6, 4.1 * h, -1.4)
			eyeR.CFrame = F * CFrame.new(0.6, 4.1 * h, -1.4)
			return u.alive
		end, L)
		S.say(head, "BU... BUUU!", c, 0.8)
		local from = st.pos
		local stop = P - d * 3.2
		S.anim(0.75, function(a)
			st.pos = from:Lerp(stop, a)
		end)
		S.warn(P, 4, 0.8, c)
		S.seq({
			{ 0.75, function()
				st.step = 0
				S.say(head, "OPS!", cS, 0.5)
				S.anim(0.3, function(a)
					st.tilt = S.ease.bounce(a)
				end)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 4, { tx = "FLOP!", c = cS, size = 1.1 })
				S.fx("poof", { c = cS, pos = P, r = 4 })
				S.hit(u, P, 4, 6 * k, { knock = 8, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 1.35, function()
				-- si rialza dove e' caduto, sopra il nemico
				local p0 = st.pos
				S.anim(0.35, function(a)
					st.tilt = 1 - S.ease.out(a)
					st.pos = p0:Lerp(P - d * 0.5, a)
				end)
				S.say(P + UP * 6, "ADESSO FACCIO PAURA!", c, 0.8)
				S.warn(P, 5.5, 0.9, c)
			end },
			{ 1.7, function()
				S.anim(0.7, function(a)
					st.spd = 4 + 22 * a
					st.wide = 1 + 1.6 * S.ease.out(a)
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FRUUUSH!", c = c, size = 1.3 })
				S.show("ring", P + UP, { c = cS, r = 6 })
				local _, list = S.hit(u, P, 5.5, 9 * k, { knock = 28, up = 8, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.2, 1, u)
				end
			end },
			{ 2.6, function()
				S.anim(0.4, function(a)
					st.spd = 26 * (1 - a)
					st.wide = 2.6 - 0.8 * a
					st.squash = 1 - 0.75 * S.ease.out(a)
				end)
			end },
			{ 3.0, function()
				st.blink = 1
				S.say(P + UP * 2, "...BU?", cS, 0.5)
			end },
			{ 3.2, function()
				S.fade(head, 0.3)
				S.fade(body, 0.3)
				S.fade(hem, 0.3)
				S.fade(eyeL, 0.3)
				S.fade(eyeR, 0.3)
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
				go(ps, item)
			end, "costume halloween")
		end,
	}
end
