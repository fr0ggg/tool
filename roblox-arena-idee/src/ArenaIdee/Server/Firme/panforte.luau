-- PANFORTE (stella K, transform): diventi di pietra come sempre, duro come il panforte. In piu' sopra il
-- nemico gira una fetta tonda di panforte gigante, zuccherata e piena di noci (cerchio d'avviso), che gli
-- cade addosso: "TONK!... DURO!". Si crepa e si spacca in quattro spicchi che schizzano via. E finche' sei
-- di pietra, chi ti colpisce si becca indietro una noce: "CRAC!" (prima un cerchietto sotto di lui).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)
	local CAKE = Color3.fromRGB(95, 55, 30)
	local SUGAR = Color3.fromRGB(245, 240, 230)
	local NUT = Color3.fromRGB(190, 140, 80)

	local function slab(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cK = item.colors[1] or CAKE
		local cN = item.colors[2] or NUT
		local c = G.fxColor(item.fx, cN)
		-- le noci di ritorno: al massimo quattro, una ogni mezzo secondo
		local nuts, lastT = 0, -10
		S.onHurt(u, function(amount, src)
			if nuts >= 4 or G.now() - lastT < 0.6 or not (src and src.alive and src.team ~= u.team and src.root) then
				return
			end
			nuts = nuts + 1
			lastT = G.now()
			local T = S.ground(G.pos(src))
			S.say(u.model, "CRAC!", cN, 0.5)
			S.warn(T, 2.5, 0.55, c)
			local nut = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = cN, mat = "Wood", life = 1 })
			S.fly(nut, G.pos(u) + UP * 2, T + UP * 1.5, 0.55, 5, function()
				S.fade(nut, 0.2)
				S.fx("pop", { c = cN, pos = T + UP, r = 2 })
				if u.alive then
					S.hit(u, T, 2.5, 3 * k, { knock = 10, fx = item.fx, bag = bag })
				end
			end, 2)
		end, 8)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local R = 4.5
		local L = 3
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(1.2, R * 2, R * 2), color = cK, mat = "Slate", life = L })
		local sugar = S.part({ shape = "Cylinder", size = Vector3.new(0.15, R * 1.9, R * 1.9), color = SUGAR, mat = "Sand", life = L })
		local dots = {}
		for i = 1, 5 do
			dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cN, life = L })
		end
		local st = { pos = P + UP * 13, spin = 0, tip = 1.2 }
		S.loop(function(dt, t)
			if not disc.Parent then
				return false
			end
			st.spin = st.spin + dt * 8 * st.tip
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(st.tip, 0, 0)
			disc.CFrame = cf * Z90
			sugar.CFrame = cf * CFrame.new(0, 0.62, 0) * Z90
			for i = 1, 5 do
				local a = i * math.pi * 2 / 5
				dots[i].CFrame = cf * CFrame.new(math.cos(a) * R * 0.55, 0.65, math.sin(a) * R * 0.55)
			end
			return t < L - 0.05
		end, L)
		S.say(sugar, "UNA FETTINA?", SUGAR, 0.8)
		S.warn(P, R + 0.5, 1, c)
		local top = st.pos
		S.seq({
			{ 0.6, function()
				S.anim(0.4, function(a)
					st.tip = 1.2 * (1 - a)
					st.pos = top:Lerp(P + UP * 0.6, a * a)
				end, function()
					st.tip = 0
					S.show("label", P + UP * 7, { tx = "TONK!", c = cK, size = 1.4 })
					S.fx("thud", { pos = P, r = R })
					S.shake(P, 0.9)
					if u.alive then
						S.hit(u, P, R + 0.5, 9 * k, { knock = 4, stun = 0.8, fx = item.fx, bag = bag })
					end
				end)
			end },
			{ 1.25, function()
				S.say(sugar, "DURO!", cK, 0.7)
				S.warn(P, 7, 0.65, c)
			end },
			{ 1.9, function()
				disc.Transparency = 1
				sugar.Transparency = 1
				for i = 1, 5 do
					S.fade(dots[i], 0.2)
				end
				S.show("smoke", P + UP, { c = SUGAR, n = 6 })
				for i = 1, 4 do
					local a = i * math.pi / 2 + math.pi / 4
					local o = Vector3.new(math.cos(a), 0, math.sin(a))
					local w = S.part({ size = Vector3.new(R, 1.2, R), color = cK, mat = "Slate", life = 1 })
					S.fly(w, P + o * R * 0.5 + UP * 0.6, S.ground(P + o * 8) + UP * 0.6, 0.4, 3, function()
						S.fade(w, 0.3)
					end, 1)
				end
				if u.alive then
					S.hit(u, P, 7, 5 * k, { knock = 22, up = 8, fx = item.fx, bag = bag })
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
			G.after(0.2, function()
				slab(ps, item)
			end, "panforte")
		end,
	}
end
