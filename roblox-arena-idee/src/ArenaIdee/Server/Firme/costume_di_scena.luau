-- COSTUME DI SCENA (stella P, transform): indossi il costume da drago della recita e diventi una bestia,
-- come sempre. Ma e' pur sempre un costume di scuola: "ROOOAR!", dalla bocca escono tre FIAMME DI CARTA
-- CRESPA sui bastoncini che si allungano fino al nemico e gli sventolano in faccia, "FLAP! FLAP!" (il cerchio
-- avvisa). Poi la zip si incastra, "ZIP... BLOCCATA!", tiri forte e la TESTA DEL DRAGO si stacca, vola
-- roteando e gli rimbalza in testa: "BONK!". Torna da te da sola: "RIATTACCATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(70, 180, 80)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local FLAMES = { Color3.fromRGB(255, 90, 40), Color3.fromRGB(255, 170, 40), Color3.fromRGB(255, 230, 80) }
	local STICK = Color3.fromRGB(170, 125, 75)

	local function act(ps, item)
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
		local cG = item.colors[1] or GREEN
		local cY = item.colors[2] or YELLOW
		local c = G.fxColor(item.fx, FLAMES[1])
		local P = S.ground(G.pos(e))
		local L = 3.6
		local sticks, flames = {}, {}
		for i = 1, 3 do
			sticks[i] = S.part({ size = Vector3.new(0.18, 0.18, 1), color = STICK, mat = "Wood", transp = 1, life = L })
			flames[i] = S.part({ shape = "Wedge", size = Vector3.new(0.12, 1.8, 1.2), color = FLAMES[i], mat = "Fabric", transp = 1, life = L })
		end
		local st = { ext = 0, flap = 0 }
		S.loop(function(dt, t)
			if not (flames[1].Parent and u.alive) then
				return false
			end
			local O = G.pos(u) + UP * 1.5
			local to = P + UP * 2.5
			local d = to - O
			local len = d.Magnitude
			if len < 0.5 then
				return true
			end
			local f = d.Unit
			local side = f:Cross(UP)
			if side.Magnitude < 0.1 then
				side = Vector3.new(1, 0, 0)
			end
			side = side.Unit
			for i = 1, 3 do
				local spread = side * ((i - 2) * 1.1 * st.ext) + UP * ((i == 2) and 0.6 or 0)
				local l = math.max(0.3, (len - 0.5) * st.ext)
				local a = O + spread * 0.3
				local b = O + f * l + spread
				sticks[i].Transparency = (st.ext > 0.02) and 0 or 1
				flames[i].Transparency = (st.ext > 0.02) and 0 or 1
				sticks[i].Size = Vector3.new(0.18, 0.18, (b - a).Magnitude)
				sticks[i].CFrame = CFrame.lookAt((a + b) / 2, b)
				local wave = math.sin(t * 22 + i * 2) * (0.25 + st.flap)
				flames[i].CFrame = CFrame.lookAt(b, b + f) * CFrame.Angles(0, 0, wave) * CFrame.new(0, 0.6, 0)
			end
			return true
		end, L)
		S.say(G.pos(u) + UP * 5, "ROOOAR!", cG, 0.7)
		S.warn(P, 3.4, 0.7, c)
		S.anim(0.6, function(a)
			st.ext = S.ease.out(a)
		end)
		S.seq({
			{ 0.7, function()
				if not u.alive then
					return
				end
				st.flap = 0.6
				S.show("label", P + UP * 6, { tx = "FLAP!", c = FLAMES[2], size = 0.9 })
				local _, list = S.hit(u, P, 3.4, 3 * k, { knock = 0, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1)
				end
				S.warn(P, 3.4, 0.55, c)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				st.flap = 1
				S.show("label", P + UP * 6.5, { tx = "FLAP! FLAP!", c = FLAMES[1], size = 1.1 })
				S.show("confetti", P + UP * 2, { c = FLAMES[2], n = 10 })
				S.hit(u, P, 3.4, 3 * k, { knock = 12, fx = item.fx, bag = bag })
			end },
			{ 1.5, function()
				S.anim(0.3, function(a)
					st.ext = 1 - a
				end)
			end },
		})
		-- la testa del costume si stacca
		G.after(1.8, function()
			if not (u.alive and e.alive) then
				return
			end
			local Q = S.ground(G.pos(e))
			local from = G.pos(u) + UP * 4
			local head = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.2, 2.4), color = cG, mat = "Fabric", pos = from, life = 1.9 })
			local snout = S.part({ size = Vector3.new(1.4, 1, 1.4), color = cG, mat = "Fabric", life = 1.9 })
			local eyes = {}
			for i = 1, 2 do
				eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = Color3.fromRGB(255, 255, 255), life = 1.9 })
			end
			local crest = S.part({ shape = "Wedge", size = Vector3.new(0.3, 1, 1.6), color = cY, mat = "Fabric", life = 1.9 })
			S.loop(function()
				if not head.Parent then
					return false
				end
				local cf = head.CFrame
				snout.CFrame = cf * CFrame.new(0, -0.3, -1.3)
				eyes[1].CFrame = cf * CFrame.new(-0.6, 0.6, -0.9)
				eyes[2].CFrame = cf * CFrame.new(0.6, 0.6, -0.9)
				crest.CFrame = cf * CFrame.new(0, 1.3, 0.2)
				return true
			end, 1.9)
			S.say(head, "ZIP... BLOCCATA!", cY, 0.6)
			S.warn(Q, 3.2, 0.75, c)
			G.after(0.15, function()
				S.fly(head, from, Q + UP * 3, 0.6, 5, function()
					if not (u.alive and head.Parent) then
						return
					end
					S.show("label", Q + UP * 6.5, { tx = "BONK!", c = cY, size = 1.3 })
					S.fx("pop", { c = cG, pos = Q + UP * 3, r = 2 })
					S.hit(u, Q, 3.2, 6 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
					G.after(0.25, function()
						if not (u.alive and head.Parent) then
							return
						end
						S.fly(head, head.Position, G.pos(u) + UP * 4, 0.5, 4, function()
							S.say(G.pos(u) + UP * 5, "RIATTACCATA!", cG, 0.6)
						end)
					end, "costume ritorno")
				end, 2)
			end, "costume testa")
		end, "costume zip")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.1, function()
				act(ps, item)
			end, "costume_di_scena")
		end,
	}
end
