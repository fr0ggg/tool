-- DISTRIBUTORE DI PALLINE (stella O, shoot): giri la manovella e tre palline sorpresa volano in parabola,
-- come sempre. Al primo giro e poi ogni quattro, "CLONK!", esce la PALLONA SORPRESA gigante: vola ad
-- arco e atterra sul nemico (il cerchio e' l'avviso), traballa piena di punti di domanda... e si apre:
-- "SORPRESA!". Dentro c'e' ogni volta una cosa diversa: un SERPENTE A MOLLA che salta fuori, una
-- TROMBETTA da festa che strombazza "PRRRR!" e stordisce, o una manciata di SLIME verde appiccicoso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 230, 255)
	local SLIME = Color3.fromRGB(110, 230, 80)

	local function surprise(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(220, 40, 50)
		local c = G.fxColor(item.fx, cR)
		local L = 3.2
		local P = S.ground(G.pos(e))
		local A = u.root.Position + UP * 2
		local low = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cR, life = L })
		local cap = S.part({ shape = "Ball", size = Vector3.new(3.1, 3.1, 3.1), color = GLASS, mat = "Glass", transp = 0.5, life = L })
		local st = { pos = A, wob = 0, capUp = 0, capSpin = 0 }
		S.loop(function(dt, t)
			if not (low.Parent and cap.Parent) then
				return false
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(math.sin(t * 25) * st.wob, 0, math.cos(t * 21) * st.wob)
			low.CFrame = cf * CFrame.new(0, -0.6, 0)
			cap.CFrame = cf * CFrame.new(0, 0.6 + st.capUp, 0) * CFrame.Angles(st.capSpin, 0, 0)
			return true
		end, L)
		S.say(A, "CLONK!", cR, 0.4)
		S.warn(P, 3.5, 0.6, c)
		S.anim(0.6, function(a)
			st.pos = A:Lerp(P + UP * 1.6, a) + UP * math.sin(a * math.pi) * 8
		end, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.show("label", P + UP * 5, { tx = "TONC!", c = cR, size = 0.9 })
			S.hit(u, P, 3.5, 2 * k, { knock = 2, fx = item.fx, bag = w })
			st.wob = 0.2
			S.show("glyphs", P + UP * 4, { tx = "???", c = GLASS, n = 6, mode = "up" })
			S.say(P + UP * 8, "COSA C'E' DENTRO?", cR, 0.6)
		end)
		G.after(0.95, function()
			if u.alive and w.item == item then
				S.warn(P, 4, 0.6, Color3.fromRGB(255, 70, 50))
			end
		end, "sorpresa avviso")
		G.after(1.55, function()
			if not (u.alive and w.item == item) then
				return
			end
			st.wob = 0
			S.anim(0.4, function(a)
				st.capUp = a * 4
				st.capSpin = a * 4
			end, function()
				S.fade(cap, 0.3)
			end)
			S.show("label", P + UP * 7, { tx = "SORPRESA!", c = cR, size = 1.3 })
			S.show("confetti", P + UP * 3, { c = cR, c2 = GLASS, n = 12 })
			local pick = math.random(1, 3)
			if pick == 1 then
				-- il serpente a molla: le spire salgono e la testa piomba sul nemico
				local col = item.colors[2] or Color3.fromRGB(60, 180, 90)
				local coils = {}
				for i = 1, 5 do
					coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), color = (i % 2 == 0) and cR or col, life = 1.6 })
				end
				local head = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5), color = col, life = 1.6 })
				S.anim(0.3, function(a)
					local h = 7 * S.ease.back(a)
					for i = 1, 5 do
						coils[i].CFrame = CFrame.new(P + UP * (1.5 + h * i / 6)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					head.CFrame = CFrame.new(P + UP * (2 + h))
				end, function()
					S.say(head, "SPROING!", col, 0.6)
				end)
				S.hit(u, P, 4, 7 * k, { knock = 8, up = 16, fx = item.fx, bag = w })
			elseif pick == 2 then
				-- la trombetta da festa si srotola e strombazza
				local horn = S.part({ size = Vector3.new(0.5, 0.5, 5), color = item.colors[2] or Color3.fromRGB(255, 200, 40), life = 1.4 })
				S.anim(0.3, function(a)
					horn.CFrame = CFrame.new(P + UP * 3) * CFrame.Angles(0, a * 6, 0) * CFrame.new(0, 0, -2.5 * a)
				end)
				S.show("label", P + UP * 4, { tx = "PRRRR!", c = Color3.fromRGB(255, 200, 40), size = 1.1 })
				S.show("ring", P + UP, { c = Color3.fromRGB(255, 200, 40), n = 3, r = 5 })
				local _, list = S.hit(u, P, 4, 5 * k, { knock = 10, stun = 0.8, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
			else
				-- lo slime: una pozza verde che incolla
				local goo = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = SLIME, transp = 0.2, life = 2, cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
				S.anim(0.25, function(a)
					if goo.Parent then
						goo.Size = Vector3.new(0.2, 8 * a, 8 * a)
					end
				end)
				S.show("props", P + UP * 2, { mode = "ball", c = SLIME, c2 = SLIME, n = 10, size = 0.6 })
				S.show("label", P + UP * 4, { tx = "SPLOTCH!", c = SLIME, size = 1.1 })
				local _, list = S.hit(u, P, 4, 5 * k, { knock = 0, slow = 2.5, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sticky", 1.5, 1, u)
				end
				G.after(1.6, function()
					if goo.Parent then
						S.fade(goo, 0.3)
					end
				end, "slime via")
			end
		end, "sorpresa apre")
		G.after(2.6, function()
			if low.Parent then
				S.fade(low, 0.4)
			end
		end, "sorpresa via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			surprise(ps, item, w)
		end,
	}
end
