-- CANNA DA MOSCA (stella P, shoot): le mosche finte che inseguono e confondono restano. Al primo colpo e poi
-- ogni quarto fai il LANCIO A FRUSTA: sopra la tua testa la lenza disegna grandi anelli, "FRUSC! FRUSC!",
-- e la mosca piumata si posa leggera sul nemico (il cerchio verde e' l'avviso). "ABBOCCATO... IL CAPPELLO!":
-- la lenza gli porta via il cappellino in aria e lui gira su se stesso per riprenderlo. Poi "PRENDI E
-- RILASCIA!": il cappello torna indietro e gli ricade in testa, "TOC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 170, 80)
	local BRONZE = Color3.fromRGB(190, 130, 60)
	local HAT = Color3.fromRGB(215, 195, 140)
	local NL = 8

	local function cast(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cA = item.colors[1] or GREEN
		local cB = item.colors[2] or BRONZE
		local c = G.fxColor(item.fx, cA)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local beads = {}
		for i = 1, NL do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = cB, neon = true, life = 1.1 })
		end
		local fly = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cA, life = L })
		local tuft = S.part({ shape = "Wedge", size = Vector3.new(0.2, 0.7, 0.9), color = Color3.fromRGB(240, 90, 70), life = L })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.2, 2.2), color = HAT, transp = 1, life = L })
		local crown = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 1.4, 1.4), color = HAT, transp = 1, life = L })
		local thread = S.part({ size = Vector3.new(0.08, 0.08, 1), color = Color3.fromRGB(245, 245, 230), transp = 1, life = L })
		local st = { fly = nil, hat = nil, loops = true }
		S.loop(function(dt, t)
			if not (fly.Parent and u.alive and u.root) then
				return false
			end
			local tip = u.root.Position + UP * 3 + d * 2
			if st.loops then
				-- i falsi lanci: la lenza fa anelli avanti e indietro sopra la testa
				for i = 1, NL do
					local f = i / NL
					local sw = math.sin(t * 9 - f * 4)
					beads[i].Position = tip + UP * (1.5 + f * 4 + math.cos(t * 9 - f * 4) * f * 1.5) + d * (sw * f * 6)
				end
			end
			local fp = st.fly or (tip + UP * 5)
			fly.CFrame = CFrame.lookAt(fp, fp + d)
			tuft.CFrame = fly.CFrame * CFrame.new(0, 0.3, 0.4) * CFrame.Angles(math.sin(t * 20) * 0.3, 0, 0)
			if st.hat then
				local hc = CFrame.new(st.hat) * CFrame.Angles(0, t * 6, 0)
				brim.CFrame = hc * CFrame.Angles(0, 0, math.pi / 2)
				crown.CFrame = hc * CFrame.new(0, 0.45, 0) * CFrame.Angles(0, 0, math.pi / 2)
				local len = (st.hat - tip).Magnitude
				thread.Transparency = st.hold and 0.2 or 1
				thread.Size = Vector3.new(0.08, 0.08, math.max(0.1, len))
				thread.CFrame = CFrame.lookAt((tip + st.hat) / 2, st.hat)
			end
			return true
		end, L)
		S.say(u.model, "FRUSC! FRUSC!", cA, 0.8)
		S.warn(P, 3, 1.3, c)
		S.seq({
			{ 0.8, function()
				st.loops = false
				for i = 1, NL do
					S.fade(beads[i], 0.25)
				end
				if not u.alive then
					return
				end
				local from = u.root.Position + UP * 8
				local to = P + UP * 5.6
				S.anim(0.5, function(a)
					st.fly = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 3 + side * math.sin(a * math.pi * 3) * 0.8
				end)
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				st.hat = P + UP * 5
				st.hold = true
				brim.Transparency = 0
				crown.Transparency = 0
				S.show("label", P + UP * 7.5, { tx = "ABBOCCATO... IL CAPPELLO!", c = cA, size = 0.8 })
				local _, list = S.hit(u, P, 3, 5 * k, { knock = 0, up = 12, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.4, 1, u)
					S.show("glyphs", list[i].u, { tx = "?", c = HAT, n = 5, mode = "orbit" })
				end
				S.say(P + UP * 4, "IL MIO CAPPELLO!", HAT, 0.8)
				local h0 = st.hat
				S.anim(0.6, function(a)
					st.hat = h0 + UP * (4 * S.ease.out(a))
					st.fly = st.hat + UP * 0.9
				end)
			end },
			{ 2.0, function()
				if not (u.alive and u.root) then
					return
				end
				P = S.ground(e.alive and G.pos(e) or P)
				S.warn(P, 3, 0.7, c)
				S.say(u.model, "PRENDI E RILASCIA!", cB, 0.8)
				local h0 = st.hat
				local top = u.root.Position + UP * 7
				S.anim(0.35, function(a)
					st.hat = h0:Lerp(top, a)
					st.fly = st.hat + UP * 0.9
				end, function()
					st.hold = false
					S.anim(0.35, function(a)
						st.hat = top:Lerp(P + UP * 4.8, a) + UP * math.sin(a * math.pi) * 4
						st.fly = st.hat + UP * 0.9
					end)
				end)
			end },
			{ 2.72, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TOC!", c = HAT, size = 1.2 })
				S.show("sparkle", P + UP * 5, { c = cA, n = 6 })
				S.hit(u, P, 3, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = w })
			end },
			{ 3.1, function()
				S.fade(brim, 0.3)
				S.fade(crown, 0.3)
				S.fade(fly, 0.3)
				S.fade(tuft, 0.3)
				S.remove(thread)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.flyT or 0) then
				return
			end
			w.flyT = G.now() + 3.5
			G.after(0.1, function()
				cast(ps, item, w)
			end, "canna_mosca")
		end,
	}
end
