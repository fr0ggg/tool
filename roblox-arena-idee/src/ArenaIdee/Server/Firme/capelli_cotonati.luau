-- CAPELLI COTONATI (stella S, summon): gli uccellini che abitano nella cotonatura escono e sputano semi, come
-- sempre. In piu' accanto al nemico galleggia una COTONATURA gigante tutta vaporosa, tenuta su da tre forcine.
-- Due uccellini le tirano via col becco una alla volta, "TIRA!", e ogni forcina salta via, "PING!", dritta
-- addosso al nemico (il cerchio avvisa). Senza l'ultima forcina la pettinatura si sfa: "VOLUMEEE... OH NO!",
-- e rotola giu' come un'ONDA di capelli soffici che lo travolge lungo la striscia accesa: "FLOOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HAIR = Color3.fromRGB(250, 205, 130)
	local HAIR2 = Color3.fromRGB(240, 170, 110)
	local PIN = Color3.fromRGB(60, 50, 60)
	local BIRD = Color3.fromRGB(110, 190, 245)
	local NP = 6

	local function show(rec)
		local u = S.owner(rec)
		if not (u and u.alive and S.alive(rec)) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[2] or HAIR
		local cBird = item.colors[1] or BIRD
		local c = G.fxColor(item.fx, cBird)
		local P = S.ground(G.pos(e))
		local f = G.flatDir(G.pos(u), P)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-f.Z, 0, f.X)
		local C0 = P + side * 7 + UP * 5
		local L = 3.8
		local puffs, pins = {}, {}
		for i = 1, NP do
			puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4), color = (i % 2 == 0) and HAIR2 or cA, mat = "Fabric", life = L })
		end
		for i = 1, 3 do
			pins[i] = S.part({ size = Vector3.new(0.2, 0.2, 2.4), color = PIN, mat = "Metal", life = L })
		end
		local birds = {}
		for i = 1, 2 do
			birds[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cBird, life = L })
		end
		-- s = gonfiore, roll = 0..1 l'onda che rotola dalla cotonatura fino oltre il nemico
		local st = { s = 0, pinOn = { true, true, true }, roll = -1, tug = 0 }
		local function pinPos(i)
			local a = i * 2.1
			return C0 + Vector3.new(math.cos(a), 0.4, math.sin(a)) * 2.6 * st.s
		end
		local A = S.ground(C0)
		local B = S.ground(P - side * 5)
		S.loop(function(dt, t)
			if not puffs[1].Parent then
				return false
			end
			for i = 1, NP do
				local r = 2.4 * st.s * (1 + 0.07 * math.sin(t * 5 + i))
				puffs[i].Size = Vector3.new(r, r, r)
				if st.roll < 0 then
					local a = i * math.pi * 2 / NP + t * 0.4
					puffs[i].Position = C0 + Vector3.new(math.cos(a) * 1.4, (i % 2) * 1.2, math.sin(a) * 1.4) * st.s
				else
					-- onda: le palle rotolano in fila lungo la striscia
					local x = math.clamp(st.roll - (i - 1) * 0.05, 0, 1)
					local p = A:Lerp(B, x) + f * ((i % 3) - 1) * 1.8
					puffs[i].Position = p + UP * (1.4 + math.abs(math.sin(t * 9 + i)) * 0.8)
				end
			end
			for i = 1, 3 do
				if st.pinOn[i] and pins[i].Parent then
					local p = pinPos(i)
					local wig = (st.tug == i) and math.sin(t * 40) * 0.2 or 0
					pins[i].CFrame = CFrame.lookAt(p, C0 + UP * 0.4) * CFrame.Angles(wig, 0, 0)
				end
			end
			for i = 1, 2 do
				local p = st.tug > 0 and st.pinOn[st.tug] and pinPos(st.tug) or (C0 + UP * (2.6 + i * 0.5))
				birds[i].Position = p + Vector3.new(i * 0.9 - 1.35, 0.8, 0) + UP * math.abs(math.sin(t * 12 + i)) * 0.3
			end
			return S.alive(rec)
		end, L)
		S.anim(0.35, function(a)
			st.s = S.ease.back(a)
		end, function()
			S.say(birds[1], "CIP! QUI SI STA STRETTI!", cBird, 0.6)
		end)
		for i = 1, 3 do
			S.seq({
				{ 0.1 + i * 0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.tug = i
					S.say(birds[1], "TIRA!", cBird, 0.35)
					if e.alive then
						P = S.ground(G.pos(e))
					end
					S.warn(P, 2.6, 0.5, c)
				end },
				{ 0.6 + i * 0.5, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.pinOn[i] = false
					local pin = pins[i]
					local T = P
					S.show("label", pin.Position + UP, { tx = "PING!", c = PIN, size = 0.7 })
					S.fly(pin, pin.Position, T + UP * 1.5, 0.2, 1, function()
						S.hit(u, T, 2.6, 3 * k, { knock = 6, fx = item.fx, bag = rec })
						S.fade(pin, 0.3)
					end, 3)
					st.s = st.s + 0.15
				end },
			})
		end
		S.seq({
			{ 1.9, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				st.tug = 0
				S.show("label", C0 + UP * 4, { tx = "VOLUMEEE... OH NO!", c = cA, size = 1.1 })
				for j = 0, 3 do
					S.warn(A:Lerp(B, j / 3), 3, 0.7, cA)
				end
			end },
			{ 2.6, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local seen = {}
				local last = A
				st.roll = 0
				S.anim(0.6, function(a)
					st.roll = a * 1.25
					local now = A:Lerp(B, math.clamp(a, 0, 1))
					S.sweep(u, last + UP, now + UP, 3, 8 * k, { knock = 20, up = 8, slow = 1.2, fx = item.fx, bag = rec }, seen)
					last = now
				end, function()
					S.show("label", B + UP * 4, { tx = "FLOOF!", c = cA, size = 1.3 })
					S.show("smoke", B + UP, { c = cA, n = 5 })
					for i = 1, NP do
						S.fade(puffs[i], 0.3)
					end
					for i = 1, 2 do
						S.fade(birds[i], 0.3)
					end
				end)
			end },
		})
	end

	return {
		onSpawn = function(rec)
			G.after(0.3, function()
				show(rec)
			end, "capelli cotonati")
		end,
	}
end
