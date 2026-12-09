-- BOTTIGLIA DI PLASTICA (stella T, throw): la bottiglia che rimbalza facendo un baccano tremendo resta. In
-- piu' accanto al nemico atterra in piedi una BOTTIGLIONA vuota: il tappo si svita da solo e lei si succhia
-- via l'aria, "SVUOTO L'ARIA!", accartocciandosi a scatti: "CRIC!" "CRAC!" "CROC!". A ogni scricchiolio parte
-- un'onda di baccano (il cerchio si accende prima). Quando e' piatta si ribalta e parte strisciando come un
-- disco da hockey, mentre dall'altra parte del nemico arriva di corsa la campana gialla della plastica:
-- la bottiglia lo travolge e ci finisce dritta dentro: "DIFFERENZIATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLEAR = Color3.fromRGB(170, 220, 245)
	local CAP = Color3.fromRGB(40, 90, 200)
	local BIN = Color3.fromRGB(250, 205, 40)
	local V = CFrame.Angles(0, 0, math.pi / 2)

	local function go(rec, spot, dir, u)
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or CLEAR
		local cC = item.colors[2] or CAP
		local c = G.fxColor(item.fx, cC)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = dir
		end
		local side = d:Cross(UP).Unit
		local B = P - side * 5
		local E = P + side * 7
		local L = 4
		local body = S.part({ shape = "Cylinder", size = Vector3.new(6, 2.8, 2.8), color = cB, mat = "Glass", transp = 0.35, life = L })
		local neck = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = cB, mat = "Glass", transp = 0.35, life = L })
		local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.3, 1.3), color = cC, life = L })
		local bin = S.part({ shape = "Cylinder", size = Vector3.new(4, 3.6, 3.6), color = BIN, life = L })
		local lid = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.9, 3.9), color = BIN:Lerp(Color3.new(1, 1, 1), 0.2), life = L })
		-- h = altezza della bottiglia, flat = 1 quando e' sdraiata, bp = posizione, binP = posizione campana
		local st = { h = 6, flat = 0, bp = B, binP = E + side * 14, lid = 0, capOff = 0 }
		S.loop(function(dt, t)
			if st.done or not body.Parent then
				return false
			end
			local g = S.ground(st.bp)
			local base = S.face(g, side) * CFrame.Angles(-st.flat * math.pi / 2, 0, 0)
			body.Size = Vector3.new(st.h, 2.8 + (6 - st.h) * 0.25, 2.8)
			body.CFrame = base * CFrame.new(0, st.h / 2 + 0.1 * st.flat, 0) * V
			neck.CFrame = base * CFrame.new(0, st.h + 0.6, 0) * V
			cap.CFrame = base * CFrame.new(0, st.h + 1.5 + st.capOff, 0) * CFrame.Angles(0, st.capOff * 8, 0) * V
			local bg = S.ground(st.binP)
			bin.CFrame = CFrame.new(bg + UP * 2) * V
			lid.CFrame = S.face(bg + UP * 4.1 + side * 1.9, -side) * CFrame.Angles(st.lid, 0, 0) * CFrame.new(0, 0, -1.9) * V
			return true
		end, L)
		S.anim(0.4, function(a)
			st.capOff = 3 * a
		end, function()
			S.fade(cap, 0.2)
		end)
		S.say(neck, "SVUOTO L'ARIA!", cC, 0.7)
		S.show("smoke", B + UP * 7, { c = Color3.new(1, 1, 1), n = 4 })
		S.warn(B, 6.5, 0.6, c)
		local WORDS = { "CRIC!", "CRAC!", "CROC!" }
		for i = 1, 3 do
			G.after(0.6 * i, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.12, function(a)
					st.h = 6 - (i - 1 + a) * 1.6
				end)
				S.show("label", B + UP * (5 + i * 0.5), { tx = WORDS[i], c = cB, size = 0.8 + i * 0.15 })
				S.show("ring", B + UP * 2, { c = cB, r = 6.5 })
				S.hit(u, B, 6.5, 3 * k, { knock = 10, fx = item.fx, bag = rec })
				if i < 3 then
					S.warn(B, 6.5, 0.6, c)
				end
			end, "bottiglia crac")
		end
		local T
		S.seq({
			{ 2.0, function()
				S.anim(0.25, function(a)
					st.flat = a
				end)
				S.anim(0.5, function(a)
					st.binP = (E + side * 14):Lerp(E, S.ease.out(a))
					st.lid = 1.4 * a
				end)
				T = S.ground((e and e.alive) and G.pos(e) or P)
				S.warn(T, 3, 0.65, c)
				S.say(bin, "QUI LA PLASTICA!", BIN, 0.7)
			end },
			{ 2.65, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local seen = {}
				local last = st.bp
				local A = st.bp
				local Z = A + G.flatDir(A, T) * ((T - A).Magnitude + 2)
				S.anim(0.3, function(a)
					st.bp = A:Lerp(Z, a)
					S.sweep(u, last + UP, st.bp + UP, 2.6, 8 * k, { knock = 24, up = 8, fx = item.fx, bag = rec }, seen)
					last = st.bp
				end, function()
					S.fly(body, body.Position, S.ground(E) + UP * 3, 0.35, 4)
				end)
			end },
			{ 3.35, function()
				S.fade(body, 0.1)
				S.fade(neck, 0.1)
				st.lid = 0
				S.show("label", S.ground(E) + UP * 6, { tx = "DIFFERENZIATA!", c = BIN, size = 1.1 })
				S.show("confetti", S.ground(E) + UP * 4, { c = BIN, c2 = cC, n = 12 })
			end },
			{ 3.65, function()
				st.done = true
				S.fade(bin, 0.3)
				S.fade(lid, 0.3)
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.1
			rec.expires = G.now() + 4.1
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			pcall(S.base, u, rec.item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if S.alive(rec) and u.alive and u.root then
					go(rec, spot, dir, u)
				end
			end, "bottiglia_plastica")
		end,
	}
end
