-- DIRETTA STREAMING (stella O, buff): sei in diretta e i vicini picchiano piu' forte, come sempre. In piu'
-- una telecamerina col lucino rosso ti vola accanto, "IN DIRETTA!", poi va a riprendere il nemico. Sopra di
-- lui parte un SONDAGGIO del pubblico: "COSA GLI FACCIO?", con due barre che si riempiono di voti (il
-- cerchio e' l'avviso): TORTA o CORIANDOLI? Vince la torta: gli arriva in faccia, "SPLAT!". Vincono i
-- coriandoli: un cannone spunta da terra e lo spara in aria, "BOOM!". Alla fine: "GRAZIE A TUTTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 50)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local CREAM = Color3.fromRGB(255, 245, 225)
	local PINK = Color3.fromRGB(255, 130, 180)
	local GOLD = Color3.fromRGB(255, 210, 60)

	local function live(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or RED
		local cK = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cR)
		local L = 3.4
		local cam = S.prop("gadget", "camera", { cK, cR }, 1.4)
		S.remove(cam, L)
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.45, 0.45), color = cR, neon = true, life = L })
		local e = S.enemy(u, 50)
		local P = S.ground(e and G.pos(e) or S.front(u, 14))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { pos = G.pos(u) + side * 2.5 + UP * 3, look = P }
		S.loop(function(dt, t)
			if not (cam.Parent and dot.Parent) then
				return false
			end
			local cf = CFrame.lookAt(st.pos + UP * math.sin(t * 5) * 0.2, st.look + UP * 2)
			S.place(cam, cf)
			dot.CFrame = cf * CFrame.new(0.5, 0.6, 0)
			dot.Transparency = (math.floor(t * 3) % 2 == 0) and 0 or 0.8
			return true
		end, L)
		S.say(u.model, "IN DIRETTA!", cR, 0.8)
		-- la telecamera va a riprendere il nemico
		local p0 = st.pos
		S.anim(0.5, function(a)
			st.pos = p0:Lerp(P - d * 6 + side * 2 + UP * 3, S.ease.inOut(a))
		end)
		-- il sondaggio: due barre che si riempiono
		local R = P + UP * 8
		local bars = {
			S.part({ size = Vector3.new(0.1, 0.8, 0.3), color = PINK, neon = true, life = L }),
			S.part({ size = Vector3.new(0.1, 0.8, 0.3), color = GOLD, neon = true, life = L }),
		}
		local pie = math.random() < 0.5
		local fill = { 0, 0 }
		S.loop(function()
			if not bars[1].Parent then
				return false
			end
			for i = 1, 2 do
				local w = 0.1 + fill[i] * 5
				local left = R - side * 2.5 + UP * ((i == 1) and 0.6 or -0.6)
				bars[i].Size = Vector3.new(w, 0.8, 0.3)
				bars[i].CFrame = CFrame.lookAt(left + side * (w / 2), left + side * (w / 2) - d)
			end
			return true
		end, L)
		S.seq({
			{ 0.55, function()
				S.say(R + UP * 0.5, "COSA GLI FACCIO?", cR, 1)
				S.say(R - side * 4.2 - UP * 3.4, "TORTA", PINK, 1.2)
				S.say(R - side * 4.2 - UP * 4.6, "CORIANDOLI", GOLD, 1.2)
				S.warn(P, 4, 1.4, c)
				S.show("glyphs", R - UP, { tx = "♥", c = PINK, n = 8, mode = "rise" })
				S.anim(1, function(a)
					local wob = math.sin(a * 18) * 0.08 * (1 - a)
					fill[1] = a * ((pie and 1 or 0.65) + wob)
					fill[2] = a * ((pie and 0.6 or 1) - wob)
				end)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", R + UP * 2, { tx = pie and "VINCE: TORTA!" or "VINCE: CORIANDOLI!", c = pie and PINK or GOLD, size = 1 })
				if pie then
					local cake = S.part({ shape = "Cylinder", size = Vector3.new(0.7, 2.4, 2.4), color = CREAM, life = 1 })
					S.fly(cake, st.pos, P + UP * 3, 0.35, 2, nil, 1)
				else
					local gun = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 1.4, 1.4), color = GOLD, mat = "Metal", life = 1.2 })
					S.anim(0.3, function(a)
						gun.CFrame = CFrame.new(P + d * 2.2 + UP * (-1.3 + 2.6 * a)) * CFrame.Angles(0, 0, math.pi / 2)
					end)
				end
			end },
			{ 1.95, function()
				for i = 1, 2 do
					S.fade(bars[i], 0.3)
				end
				if not u.alive then
					return
				end
				if pie then
					S.show("label", P + UP * 5, { tx = "SPLAT!", c = PINK, size = 1.3 })
					S.show("props", P + UP * 3, { mode = "ball", c = CREAM, c2 = PINK, n = 12, size = 0.4 })
					S.hit(u, P, 4, 10 * k, { knock = 8, slow = 2, stun = 0.4, fx = item.fx, bag = bag })
				else
					S.show("label", P + UP * 5, { tx = "BOOM!", c = GOLD, size = 1.3 })
					S.show("confetti", P + UP * 3, { c = GOLD, c2 = PINK, n = 26, r = 4 })
					S.hit(u, P, 4, 10 * k, { knock = 12, up = 26, fx = item.fx, bag = bag })
				end
			end },
			{ 2.6, function()
				S.say(cam, "GRAZIE A TUTTI!", cR, 0.7)
				S.fade(cam, 0.6)
				S.fade(dot, 0.4)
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
				live(ps, item)
			end, "diretta_streaming")
		end,
	}
end
