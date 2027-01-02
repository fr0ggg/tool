-- GIRANDOLA DI CARTA (stella M, force): il ventaccio che spazza via resta. Al primo soffio e poi ogni
-- terzo, le quattro pale di carta si staccano, volano fino al nemico e si rimontano per terra in una
-- GIRANDOLA GIGANTE sdraiata attorno a lui. Gira sempre piu' forte ("FRRRRR...", il cerchio e' l'avviso)
-- finche' "DECOLLA!": si alza come un elicottero di carta, il nemico vola su con lei e poi le pale
-- ricadono piano piano come foglietti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PIN = Color3.fromRGB(245, 245, 240)

	local function whirl(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.girBusy = G.now() + 3
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or Color3.fromRGB(230, 50, 50)
		local c2 = item.colors[2] or Color3.fromRGB(250, 210, 40)
		local c = G.fxColor(item.fx, c1)
		local R = 5 * sz
		local L = 3.6
		local P = S.ground(G.pos(e))
		local hand = G.pos(u) + UP * 2
		local st = { g = 0, ang = 0, w = 1, y = 0.4 }
		local petals = {}
		for i = 1, 4 do
			petals[i] = S.part({ shape = "Wedge", size = Vector3.new(0.15, R, R), color = (i % 2 == 0) and c2 or c1, mat = "Fabric", life = L })
		end
		local pin = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 0.8, 0.8), color = PIN, life = L })
		S.loop(function(dt)
			if not pin.Parent then
				return false
			end
			st.ang = st.ang + st.w * dt
			local C = hand:Lerp(P + UP * st.y, S.ease.out(st.g)) + UP * math.sin(st.g * math.pi) * 4
			local scale = 0.3 + 0.7 * st.g
			for i = 1, 4 do
				local base = CFrame.new(C) * CFrame.Angles(0, st.ang + i * math.pi / 2, 0)
				petals[i].Size = Vector3.new(0.15, R * scale, R * scale)
				petals[i].CFrame = base * CFrame.new(R * scale / 2, 0, R * scale / 2) * CFrame.Angles(0, 0, math.pi / 2)
			end
			pin.CFrame = CFrame.new(C) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		S.say(u.root, "VOLATE, PALE!", c2, 0.7)
		S.anim(0.5, function(a)
			st.g = a
		end)
		S.seq({
			{ 0.5, function()
				S.warn(P, R + 1, 1.1, c)
				S.say(P + UP * 6, "FRRRRR...", c, 1)
				S.anim(1.1, function(a)
					st.w = 2 + a * a * 22
				end)
			end },
			{ 1.0, function()
				if u.alive then
					S.fx("vortex", { c = c2, pos = P, r = R, time = 0.6 })
				end
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "DECOLLA!", c = c1, size = 1.3 })
				S.fx("force", { c = c, mode = "lift", pos = P, r = R, time = 0.6 })
				S.hit(u, P, R + 1, 8 * k, { knock = 4, up = 30, slow = 1.2, fx = item.fx, bag = w })
				S.anim(0.9, function(a)
					st.y = 0.4 + a * 14
				end)
			end },
			{ 2.5, function()
				-- le pale ricadono come foglietti
				for i = 1, 4 do
					local p = petals[i]
					if p.Parent then
						local from = p.Position
						local to = S.ground(P + Vector3.new(math.random() * 10 - 5, 0, math.random() * 10 - 5)) + UP * 0.3
						S.anim(1, function(a)
							if p.Parent then
								p.CFrame = CFrame.new(from:Lerp(to, a) + Vector3.new(math.sin(a * 12 + i) * 1.5, 0, 0)) * CFrame.Angles(a * 6, i, a * 3) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
						S.fade(p, 1.05)
					end
				end
			end },
		})
		-- il loop sposta le pale finche' gira: smetto di guidarle prima che ricadano
		G.after(2.48, function()
			st.g = 1
			if pin.Parent then
				pin:Destroy()
			end
		end, "girandola stop")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.girBusy or 0) then
				return
			end
			whirl(ps, item, w)
		end,
	}
end
