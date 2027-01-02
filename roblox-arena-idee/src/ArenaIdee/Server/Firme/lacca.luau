-- LACCA (stella N, aura): la nuvola di lacca che lascia tutti fermi come statue pettinate resta. In piu'
-- sopra la testa del nemico vola la bomboletta dorata: "UN TOCCO DI LACCA!". A ogni "PSST!" gli cresce in
-- testa un'acconciatura a ricciolo di mare, con le punte dorate sempre piu' lunghe e dure: "PIU' VOLUME!".
-- Alla terza spruzzata e' TROPPO FISSATA: le punte tremano e partono tutte insieme a raggiera, "SPLING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(240, 195, 60)
	local BLACK = Color3.fromRGB(35, 30, 30)
	local N = 8

	local function hairdo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GOLD
		local cN = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 45)
		local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
		local H = P + UP * 5.8
		local L = 2.9
		local can = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 1, 1), color = cG, mat = "Metal", life = L })
		local nozzle = S.part({ size = Vector3.new(0.5, 0.4, 0.5), color = cN, life = L })
		local bun = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cG, life = L })
		local spikes, dirs = {}, {}
		for i = 1, N do
			local a = (i - 1) / N * math.pi * 2
			local tilt = (i % 2 == 0) and 0.35 or 0.85
			dirs[i] = Vector3.new(math.cos(a) * math.cos(tilt), math.sin(tilt), math.sin(a) * math.cos(tilt))
			spikes[i] = S.part({ size = Vector3.new(0.45, 0.45, 0.4), color = cG, life = L })
		end
		local st = { len = 0.3, shake = 0, free = false, ang = 0 }
		S.loop(function(dt, t)
			if not bun.Parent then
				return false
			end
			st.ang = st.ang + dt * 2.5
			local cp = H + Vector3.new(math.cos(st.ang) * 3, 1.5, math.sin(st.ang) * 3)
			local cf = CFrame.lookAt(cp, H) * CFrame.Angles(0, 0, math.pi / 2)
			can.CFrame = cf
			nozzle.CFrame = CFrame.lookAt(cp, H) * CFrame.new(0, 0.9, -0.3)
			local j = Vector3.new(math.sin(t * 60), 0, math.cos(t * 53)) * st.shake
			bun.CFrame = CFrame.new(H + j)
			if not st.free then
				for i = 1, N do
					local s = spikes[i]
					s.Size = Vector3.new(0.45, 0.45, st.len)
					local a0 = H + j + dirs[i] * 0.4
					s.CFrame = CFrame.lookAt(a0 + dirs[i] * (st.len / 2), a0 + dirs[i] * st.len)
				end
			end
			return true
		end, L)
		S.say(can, "UN TOCCO DI LACCA!", cG, 0.7)
		S.warn(P, 3.5, 1.3, c)
		local function psst(i)
			S.show("smoke", H + UP * 0.5, { c = cG, n = 3 })
			S.show("label", H + UP * 2.5, { tx = "PSST!", c = cG, size = 0.8 })
			local from = st.len
			S.anim(0.2, function(a)
				st.len = from + 1.1 * S.ease.back(a)
				bun.Size = Vector3.new(1, 1, 1) * (1 + 0.25 * (i - 1 + a))
			end)
		end
		S.seq({
			{ 0.3, function()
				psst(1)
			end },
			{ 0.75, function()
				psst(2)
				S.say(bun, "PIU' VOLUME!", cG, 0.6)
				if u.alive then
					S.hit(u, P, 3.5, 3 * k, { knock = 1, slow = 1, fx = item.fx, bag = bag })
				end
			end },
			{ 1.2, function()
				psst(3)
				if u.alive then
					S.hit(u, P, 3.5, 3 * k, { knock = 1, slow = 1, fx = item.fx, bag = bag })
				end
			end },
			{ 1.4, function()
				S.say(bun, "TROPPO FISSATA!", cN, 0.7)
				S.warn(P, 7, 0.75, c)
				S.anim(0.75, function(a)
					st.shake = 0.35 * a
				end)
			end },
			{ 2.15, function()
				st.free = true
				st.shake = 0
				S.show("label", H + UP * 3, { tx = "SPLING!", c = cG, size = 1.3 })
				S.show("sparkle", H, { c = cG, n = 14 })
				S.flash(H, cG, 6)
				for i = 1, N do
					local s = spikes[i]
					local to = S.ground(P + Vector3.new(dirs[i].X, 0, dirs[i].Z).Unit * 9) + UP * 0.5
					S.fly(s, s.Position, to, 0.35, 2, function()
						S.fade(s, 0.3)
					end)
				end
				S.fade(bun, 0.4)
				S.fade(can, 0.5)
				S.fade(nozzle, 0.5)
				if u.alive then
					S.hit(u, P, 7, 9 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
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
			G.after(0.1, function()
				hairdo(ps, item)
			end, "lacca acconciatura")
		end,
	}
end
