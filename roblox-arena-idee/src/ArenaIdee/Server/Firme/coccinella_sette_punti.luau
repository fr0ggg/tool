-- COCCINELLA SETTE PUNTI (stella R, shoot): i sette puntini neri sparati a ventaglio restano. Al primo colpo
-- e poi ogni sei, sette puntini volano sul nemico e gli si attaccano addosso come adesivi a pois: "1! 2! ...
-- 7!". Al settimo due mezze ali rosse gli si chiudono intorno come un costume, "SEI UNA DI NOI!", e lui si
-- ribalta a pancia in su agitando le zampine. Arriva una coccinella vera e lo rimette dritto: "OPLA'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(225, 35, 35)
	local BLACK = Color3.fromRGB(25, 25, 30)

	local function costume(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local cB = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, cR)
		local L = 3.4
		local st = { close = 0, flip = 0, wave = 0, P = G.pos(e), d = G.flatDir(G.pos(u), G.pos(e)) }
		if st.d.Magnitude < 0.1 then
			st.d = Vector3.new(0, 0, -1)
		end
		-- dove si attacca ogni puntino (attorno al corpo) e quanto e' arrivato
		local dots, spots, prog = {}, {}, {}
		for i = 1, 7 do
			local an = i * 2.4
			spots[i] = Vector3.new(math.cos(an), 0.2 + (i % 3) * 0.35, math.sin(an))
			prog[i] = 0
			dots[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.8, 0.8), color = cB, transp = 1, life = L })
		end
		local halves = {}
		for i = 1, 2 do
			halves[i] = S.part({ shape = "Ball", size = Vector3.new(3.2, 3.2, 3.2), color = cR, transp = 1, life = L })
		end
		local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = cB, transp = 1, life = L })
		local legs = {}
		for i = 1, 4 do
			legs[i] = S.part({ size = Vector3.new(0.15, 1.1, 0.15), color = cB, transp = 1, life = L })
		end
		local from = G.pos(u) + UP * 1.5
		S.loop(function(dt, t)
			if not (head.Parent and u.alive) then
				return false
			end
			if e.alive and st.flip < 0.01 then
				st.P = G.pos(e)
			end
			local base = CFrame.lookAt(st.P, st.P + st.d) * CFrame.Angles(0, 0, st.flip * math.pi)
			for i = 1, 7 do
				if prog[i] > 0 then
					local r = 1.1 + st.close * 0.6
					local tgt = base * (spots[i] * r)
					local p = from:Lerp(tgt, prog[i]) + UP * math.sin(prog[i] * math.pi) * 2
					dots[i].Transparency = 0
					dots[i].CFrame = CFrame.lookAt(p, p + (tgt - st.P)) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				halves[i].CFrame = base * CFrame.new(s * (0.75 + 3 * (1 - st.close)), 0.3, 0.2)
			end
			head.CFrame = base * CFrame.new(0, 0.4, -1.9)
			for i = 1, 4 do
				local x = (i <= 2) and -0.6 or 0.6
				local z = (i % 2 == 0) and -0.6 or 0.6
				legs[i].Transparency = st.flip > 0.6 and 0 or 1
				legs[i].CFrame = base * CFrame.new(x, -1.9, z) * CFrame.Angles(math.sin(t * 18 + i) * 0.6 * st.wave, 0, 0)
			end
			return true
		end, L)
		local lock = S.ground(st.P)
		S.warn(lock, 3, 0.65, c)
		S.show("label", st.P + UP * 4, { tx = "A POIS!", c = cR, size = 0.8 })
		-- i sette adesivi uno dopo l'altro
		for i = 1, 7 do
			G.after(0.1 + i * 0.08, function()
				S.anim(0.25, function(a)
					prog[i] = math.max(0.01, a)
				end)
				S.show("label", st.P + UP * (3 + i * 0.25), { tx = tostring(i) .. "!", c = cB, size = 0.5 + i * 0.05 })
			end, "coccinella adesivo")
		end
		G.after(0.85, function()
			if u.alive and w.item == item then
				S.hit(u, lock, 3, 3 * k, { knock = 0, slow = 1, fx = item.fx, bag = w })
			end
		end, "coccinella pois")
		-- il costume si chiude
		G.after(1, function()
			if not (u.alive and head.Parent) then
				return
			end
			for i = 1, 2 do
				halves[i].Transparency = 0.1
			end
			head.Transparency = 0
			lock = S.ground(st.P)
			S.warn(lock, 3.2, 0.6, c)
			S.anim(0.3, function(a)
				st.close = S.ease.back(a)
			end)
			S.say(head, "SEI UNA DI NOI!", cR, 0.7)
		end, "coccinella costume")
		G.after(1.6, function()
			if not (u.alive and w.item == item) then
				return
			end
			S.anim(0.3, function(a)
				st.flip = S.ease.out(a)
			end)
			st.wave = 1
			S.show("label", st.P + UP * 4.5, { tx = "A PANCIA IN SU!", c = cR, size = 1 })
			S.hit(u, lock, 3.2, 6 * k, { knock = 4, up = 6, stun = 1, fx = item.fx, bag = w })
		end, "coccinella ribalta")
		-- la coccinella vera arriva a rimetterlo dritto
		local bug
		G.after(2, function()
			if not (u.alive and head.Parent) then
				return
			end
			bug = S.prop("bug", "ladybug", { cR, cB }, 1.4)
			S.remove(bug, 1.4)
			local side = Vector3.new(-st.d.Z, 0, st.d.X)
			S.fly(bug, st.P + side * 8 + UP * 6, st.P + side * 2 + UP * 1, 0.55, 2)
			S.warn(lock, 3.5, 0.6, c)
		end, "coccinella arriva")
		G.after(2.6, function()
			if not (u.alive and w.item == item) then
				return
			end
			if bug and bug.Parent then
				S.say(bug, "OPLA'!", cR, 0.6)
			end
			st.wave = 0
			S.anim(0.25, function(a)
				st.flip = 1 - a
				st.close = 1 - a
			end)
			S.show("confetti", st.P + UP * 2, { c = cR, c2 = cB, n = 10 })
			S.hit(u, lock, 3.5, 5 * k, { knock = 30, up = 8, fx = item.fx, bag = w })
		end, "coccinella opla")
		G.after(2.9, function()
			for i = 1, 7 do
				S.fade(dots[i], 0.3)
			end
			for i = 1, 2 do
				S.fade(halves[i], 0.3)
			end
			S.fade(head, 0.3)
		end, "coccinella via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return
			end
			costume(ps, item, w)
		end,
	}
end
