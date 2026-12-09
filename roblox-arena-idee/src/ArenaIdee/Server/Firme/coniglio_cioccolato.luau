-- CONIGLIO DI CIOCCOLATO (stella S, buff): gli mordi le orecchie e ti curi saltando come un coniglio, come
-- sempre. In piu' davanti al nemico spunta un CONIGLIONE DI CIOCCOLATO col fiocco dorato: "CRAC!", le sue
-- orecchie si staccano e volano come due boomerang, una per lato, incrociandosi proprio sul nemico (il cerchio
-- e' l'avviso). Tornano indietro e si riattaccano storte: "LE MIE ORECCHIE!". Offeso, il coniglio appallottola
-- la carta dorata in una pallina luccicante, si gira e la calcia all'indietro con le zampone: "SBAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHOC = Color3.fromRGB(120, 70, 35)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local PINK = Color3.fromRGB(255, 150, 170)
	local WHITE = Color3.fromRGB(250, 245, 235)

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
		local cC = item.colors[1] or CHOC
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local U = S.ground(G.pos(u))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - d * 5.5
		local L = 3.2
		local body = S.part({ shape = "Ball", size = Vector3.new(2.8, 3.2, 2.6), color = cC, life = L })
		local head = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = cC, life = L })
		local ears = {}
		for i = 1, 2 do
			ears[i] = S.part({ size = Vector3.new(0.6, 2.2, 0.35), color = cC, life = L })
		end
		local nose = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = PINK, life = L })
		local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.2), color = WHITE, life = L })
		local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.2), color = WHITE, life = L })
		local foil = S.part({ size = Vector3.new(2.2, 0.5, 2), color = cG, mat = "Foil", life = L })
		-- rise = uscita, yaw = giro del coniglio, lean = calcio, ear = 0 attaccate / 1 in volo / 2 storte
		local st = { rise = 0, yaw = 0, lean = 0, ear = 0, ea = 0, foilOn = true }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local hop = math.abs(math.sin(t * 6)) * 0.3
			local F = S.face(B + UP * (-3 + 3 * st.rise + hop), d) * CFrame.Angles(0, st.yaw, 0)
			local Bd = F * CFrame.Angles(st.lean, 0, 0)
			body.CFrame = Bd * CFrame.new(0, 1.6, 0)
			head.CFrame = Bd * CFrame.new(0, 3.6, -0.3)
			nose.CFrame = Bd * CFrame.new(0, 3.5, -1.3)
			eyeL.CFrame = Bd * CFrame.new(-0.45, 3.9, -1.1)
			eyeR.CFrame = Bd * CFrame.new(0.45, 3.9, -1.1)
			if st.foilOn then
				foil.CFrame = Bd * CFrame.new(0, 2.7, 0)
			end
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				if st.ear == 0 then
					ears[i].CFrame = Bd * CFrame.new(s * 0.5, 5.2, -0.2) * CFrame.Angles(0, 0, s * -0.15 + math.sin(t * 5 + i) * 0.08)
				elseif st.ear == 1 then
					-- boomerang: un anello che passa sul nemico e torna, uno per lato
					local M = (B + P) / 2 + d * 0.5 + UP * 3
					local half = (P + d * 1 + UP * 3) - M
					local a = st.ea
					local p = M + half * -math.cos(2 * math.pi * a) + side * (s * 5 * math.sin(2 * math.pi * a))
					ears[i].CFrame = CFrame.new(p) * CFrame.Angles(math.pi / 2, t * 18, 0)
				else
					ears[i].CFrame = Bd * CFrame.new(s * 0.7, 4.9, -0.2) * CFrame.Angles(0, 0, s * 0.9)
				end
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(head, "TUTTO CIOCCOLATO!", cG, 0.6)
		S.warn(P, 4, 0.65, c)
		S.seq({
			{ 0.3, function()
				st.ear = 1
				S.show("label", head.Position + UP * 3, { tx = "CRAC!", c = cC, size = 0.9 })
				S.anim(1, function(a)
					st.ea = a
				end, function()
					st.ear = 2
				end)
			end },
			{ 0.8, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "ZING!", c = cG, size = 1 })
				S.hit(u, P, 4, 5 * k, { knock = 12, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				S.say(head, "LE MIE ORECCHIE!", cG, 0.7)
				st.foilOn = false
				-- la carta dorata diventa una pallina davanti al coniglio
				local p0 = foil.Position
				local ball = B + d * 1.8 + UP * 0.9
				S.anim(0.35, function(a)
					local sz = 0.5 + 1.3 * a
					foil.Size = Vector3.new(2.2 - 0.4 * a, sz, 2 - 0.2 * a)
					foil.CFrame = CFrame.new(p0:Lerp(ball, a)) * CFrame.Angles(a * 4, a * 3, 0)
				end)
				S.anim(0.4, function(a)
					st.yaw = math.pi * S.ease.inOut(a)
				end)
				S.warn(P, 4.5, 0.85, c)
			end },
			{ 2.0, function()
				S.anim(0.15, function(a)
					st.lean = -0.6 * a
				end)
			end },
			{ 2.1, function()
				if not u.alive then
					return
				end
				S.fly(foil, foil.Position, P + UP * 1.5, 0.12, 0.5)
			end },
			{ 2.22, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBAM!", c = cG, size = 1.3 })
				S.show("sparkle", P + UP * 2, { c = cG, n = 10 })
				S.hit(u, P, 4.5, 9 * k, { knock = 28, up = 12, fx = item.fx, bag = bag })
			end },
			{ 2.45, function()
				S.anim(0.2, function(a)
					st.lean = -0.6 * (1 - a)
				end)
				S.fade(foil, 0.3)
			end },
			{ 2.75, function()
				S.anim(0.35, function(a)
					st.rise = 1 - a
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
				go(ps, item)
			end, "coniglio cioccolato")
		end,
	}
end
