-- ARRAMPICARSI (stella R, move): ti aggrappi e ti tiri su in un attimo, come sempre. In piu' accanto al
-- nemico spunta da terra un ALBERO DELLA CUCCAGNA, un palo liscio a strisce con un pacco regalo in cima, e un
-- omino tondo ci si arrampica abbracciato: "SU... SU...", scivola giu' un pezzo ("UNTO!") e riparte. In cima
-- grida "IL PREMIO!" e tira il fiocco (il cerchio sul nemico e' l'avviso): il coperchio salta e dal pacco
-- schizza una MOLLA DI CORIANDOLI con una stella in punta che si allunga ad arco fino al nemico, "BOIIING!".
-- Poi la molla torna dentro e l'omino scende a scivolone lungo il palo: "CHE PREMIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 75)
	local BAND = Color3.fromRGB(220, 60, 60)
	local GOLD = Color3.fromRGB(245, 200, 60)
	local GUY = Color3.fromRGB(255, 160, 60)
	local BLUE = Color3.fromRGB(70, 140, 235)
	local PL = 12
	local NC = 8

	local function climb(ps, item)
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
		local cP = item.colors[1] or WOOD
		local cG = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, GOLD)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local fd = Vector3.new(-d.Z, 0, d.X)
		local Q = S.ground(P - fd * 6)
		local L = 3
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(PL, 0.9, 0.9), color = cP, mat = "Glass", life = L })
		local bands = {}
		for i = 1, 3 do
			bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.05, 1.05), color = BAND, life = L })
		end
		local box = S.part({ size = Vector3.new(2, 1.6, 2), color = cG, life = L })
		local lid = S.part({ size = Vector3.new(2.3, 0.4, 2.3), color = BAND, life = L })
		local body = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GUY, life = L })
		local limbs = {}
		for i = 1, 4 do
			limbs[i] = S.part({ size = Vector3.new(0.35, 0.35, 1.3), color = GUY, life = L })
		end
		local coils = {}
		for i = 1, NC do
			coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = (i % 2 == 0) and GOLD or BAND, neon = (i % 2 == 0), transp = 1, life = L })
		end
		local star = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = GOLD, neon = true, transp = 1, life = L })
		-- y: salita del palo; h: altezza dell'omino; ext: molla fuori (0..1); lidOff: coperchio saltato
		local st = { y = -PL, h = 1.2, shim = 0, ext = 0, lidOff = false, to = P }
		S.loop(function(dt, t)
			if not pole.Parent then
				return false
			end
			local base = Q + UP * st.y
			pole.CFrame = CFrame.new(base + UP * (PL / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 3 do
				bands[i].CFrame = CFrame.new(base + UP * (PL * i / 4)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			local top = base + UP * (PL + 0.8)
			box.CFrame = CFrame.lookAt(top, top + d)
			if not st.lidOff then
				lid.CFrame = CFrame.lookAt(top + UP * 1, top + UP * 1 + d)
			end
			local cp = base + UP * st.h - d * 1.1
			body.CFrame = CFrame.new(cp)
			local w = math.sin(st.shim) * 0.4
			for i = 1, 4 do
				local s = (i % 2 == 0) and 1 or -1
				local up = (i <= 2) and (1 + w * s) or (-1 + w * s)
				local p = cp + UP * up + fd * (0.6 * s) + d * 0.5
				limbs[i].CFrame = CFrame.lookAt(p, p + UP)
			end
			-- la molla: arco dal pacco fino al nemico, lunga quanto ext
			if st.ext > 0 then
				local A = top + UP * 1.2
				local B = st.to + UP * 2.5
				local M = (A + B) / 2 + UP * 6
				local prev = A
				for i = 1, NC + 1 do
					local f = st.ext * i / (NC + 1)
					local p = A * (1 - f) * (1 - f) + M * 2 * f * (1 - f) + B * f * f
					local wob = Vector3.new(0, math.sin(t * 30 + i) * 0.15 * st.ext, 0)
					if i <= NC then
						coils[i].CFrame = CFrame.lookAt(p + wob, p + wob + (p - prev)) * CFrame.Angles(0, math.pi / 2, 0)
					else
						star.CFrame = CFrame.new(p)
					end
					prev = p
				end
			end
			return u.alive
		end, L)
		S.fx("uproot", { pos = Q, r = 2 })
		S.anim(0.25, function(a)
			st.y = -PL * (1 - S.ease.out(a))
		end)
		local function goUp(h0, h1, t)
			S.anim(t, function(a)
				st.h = h0 + (h1 - h0) * a
				st.shim = a * 12
			end)
		end
		S.seq({
			{ 0.25, function()
				S.say(body, "SU... SU...", GUY, 0.6)
				goUp(1.2, 6.5, 0.35)
			end },
			{ 0.6, function()
				S.show("label", body.Position + UP * 2, { tx = "UNTO!", c = cP, size = 0.8 })
				S.anim(0.12, function(a)
					st.h = 6.5 - 2.5 * a
				end)
			end },
			{ 0.75, function()
				goUp(4, PL - 1.2, 0.3)
			end },
			{ 1.05, function()
				if not u.alive then
					return
				end
				-- la mira si ferma qui, dove il nemico e' adesso
				if e.alive then
					st.to = S.ground(G.pos(e))
				end
				S.say(body, "IL PREMIO!", GUY, 0.6)
				S.warn(st.to, 3.5, 0.65, c)
			end },
			{ 1.35, function()
				if not u.alive then
					return
				end
				st.lidOff = true
				S.fly(lid, lid.Position, lid.Position + UP * 6 - d * 3, 0.5, 2, function()
					S.fade(lid, 0.2)
				end, 2)
				S.show("label", box.Position + UP * 3, { tx = "TLAC!", c = BAND, size = 0.9 })
				for i = 1, NC do
					coils[i].Transparency = 0
				end
				star.Transparency = 0
				S.anim(0.35, function(a)
					st.ext = S.ease.out(a)
				end)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				S.show("label", st.to + UP * 6, { tx = "BOIIING!", c = GOLD, size = 1.4 })
				S.show("confetti", st.to + UP * 3, { c = GOLD, c2 = cG, n = 16 })
				S.hit(u, st.to, 3.5, 12 * k, { knock = 14, up = 18, stun = 0.8, fx = item.fx, bag = bag })
			end },
			{ 2.0, function()
				S.anim(0.3, function(a)
					st.ext = 1 - a
				end, function()
					for i = 1, NC do
						if coils[i].Parent then
							coils[i].Transparency = 1
						end
					end
					if star.Parent then
						star.Transparency = 1
					end
				end)
				S.say(body, "WIII!", GUY, 0.4)
				local h0 = st.h
				S.anim(0.35, function(a)
					st.h = h0 + (1.2 - h0) * a * a
				end)
			end },
			{ 2.4, function()
				S.say(body, "CHE PREMIO!", GUY, 0.6)
				S.fade(pole, 0.4)
				S.fade(box, 0.4)
				S.fade(body, 0.4)
				for i = 1, 3 do
					S.fade(bands[i], 0.4)
				end
				for i = 1, 4 do
					S.fade(limbs[i], 0.3)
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
			-- dopo lo slancio della corda (0,45 s): il palo si pianta accanto al nemico da dove sei arrivato
			G.after(0.45, function()
				climb(ps, item)
			end, "arrampicarsi")
		end,
	}
end
