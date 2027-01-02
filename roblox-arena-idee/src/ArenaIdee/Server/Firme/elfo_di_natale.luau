-- ELFO DI NATALE (stella D, summon): i quattro elfi indaffarati corrono a martellare come sempre. Ogni tanto pero'
-- tirano fuori i BASTONCINI DI ZUCCHERO e giocano a hockey con un biscotto di pan di zenzero! Si mettono a
-- zig zag verso il nemico, "PASSA!": il biscotto scivola da un elfo all'altro. L'ultimo carica il tiro (il
-- cerchio sotto il nemico e' l'avviso): "TIRO!", il biscotto lo centra e lo sbalza via, "CROC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 40, 50)
	local WHITE = Color3.fromRGB(250, 248, 240)
	local GINGER = Color3.fromRGB(185, 110, 55)
	local GOLD = Color3.fromRGB(255, 210, 70)

	local function game(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or GOLD)
		local team = { me }
		for _, o in ipairs(rec.units) do
			if o ~= me and o.alive and o.model and o.model.Parent and #team < 3 then
				team[#team + 1] = o
			end
		end
		local n = #team
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(8, (P - A).Magnitude)
		-- i posti a zig zag: il primo elfo resta li', gli altri si mettono tra lui e il nemico
		local spots = { A, S.ground(A + d * (dist * 0.3) + side * 4), S.ground(A + d * (dist * 0.55) - side * 4) }
		local L = 3.4
		local sticks = {}
		for i = 1, n do
			local e = team[i]
			S.hold(e, L)
			local from = S.ground(G.pos(e))
			if i > 1 then
				S.anim(0.4, function(a)
					if e.alive then
						e.pos = from:Lerp(spots[i], a)
						e.hover = 1.5 * math.sin(a * math.pi)
					end
				end)
			end
			sticks[i] = {
				shaft = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 0.3, 0.3), color = (i % 2 == 0) and WHITE or RED, life = L }),
				hook = S.part({ size = Vector3.new(0.3, 0.35, 1.1), color = RED, life = L }),
				sw = 0,
			}
		end
		local puck = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 1.5, 1.5), color = GINGER, life = L })
		local icing = S.part({ shape = "Cylinder", size = Vector3.new(0.38, 1, 1), color = WHITE, life = L })
		local st = { pp = A + d * 1.4, aim = {} }
		for i = 1, n do
			st.aim[i] = (i < n) and spots[i + 1] or P
		end
		S.loop(function()
			if not puck.Parent then
				return false
			end
			for i = 1, n do
				local e, sk = team[i], sticks[i]
				if e.alive and sk.shaft.Parent then
					local feet = S.ground(G.pos(e))
					local f = G.flatDir(feet, st.aim[i])
					if f.Magnitude < 0.1 then
						f = d
					end
					local top = feet + UP * 2.4 - f * 0.2
					local blade = feet + f * (1.3 - 1.6 * sk.sw) + UP * (0.2 + 1.4 * sk.sw)
					local mid = (top + blade) / 2
					sk.shaft.Size = Vector3.new((top - blade).Magnitude, 0.3, 0.3)
					sk.shaft.CFrame = CFrame.lookAt(mid, blade) * CFrame.Angles(0, math.pi / 2, 0)
					sk.hook.CFrame = CFrame.lookAt(blade, blade + f) * CFrame.new(0, 0, -0.3)
				end
			end
			local cf = CFrame.new(st.pp + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
			puck.CFrame = cf
			icing.CFrame = cf
			return S.alive(rec) and me.alive
		end, L)
		local function swing(i, back)
			S.anim(0.15, function(a)
				sticks[i].sw = back and a or (1 - a)
			end)
		end
		S.say(me.model, "HOCKEY!", c, 0.6)
		-- i passaggi da un elfo all'altro
		for i = 1, n - 1 do
			local T = 0.5 + (i - 1) * 0.5
			G.after(T, function()
				if not (S.alive(rec) and team[i].alive) then
					return
				end
				swing(i, false)
				S.say(team[i].model, "PASSA!", WHITE, 0.4)
				local from = st.pp
				local to = spots[i + 1] + d * 1
				S.anim(0.35, function(a)
					st.pp = from:Lerp(to, a)
				end)
				S.show("label", from + UP * 3, { tx = "TAC!", c = c, size = 0.6 })
			end, "elfo passa")
		end
		-- l'ultimo carica e tira
		local TF = 0.5 + (n - 1) * 0.5
		local T
		G.after(TF, function()
			if not (S.alive(rec) and team[n].alive) then
				return
			end
			T = (t and t.alive) and S.ground(G.pos(t)) or P
			st.aim[n] = T
			S.warn(T, 3.4, 0.7, c)
			S.say(team[n].model, "CARICO...", GOLD, 0.6)
			swing(n, true)
		end, "elfo carica")
		G.after(TF + 0.7, function()
			if not (T and S.alive(rec) and team[n].alive) then
				return
			end
			swing(n, false)
			S.show("label", st.pp + UP * 4, { tx = "TIRO!", c = c, size = 1.1 })
			local from = st.pp
			S.anim(0.15, function(a)
				st.pp = from:Lerp(T, a)
			end, function()
				if not S.alive(rec) then
					return
				end
				S.show("label", T + UP * 6, { tx = "CROC!", c = GINGER, size = 1.3 })
				S.show("props", T + UP * 1.5, { c = GINGER, c2 = WHITE, n = 10 })
				S.fx("pop", { c = GINGER, pos = T + UP, r = 3 })
				S.hit(team[n].alive and team[n] or me, T, 3.4, 9 * k, { knock = 26, up = 7, stun = 0.3, fx = item.fx, bag = rec })
				S.fade(puck, 0.3)
				S.fade(icing, 0.3)
			end)
		end, "elfo tiro")
		G.after(TF + 1.3, function()
			for i = 1, n do
				S.release(team[i])
				team[i].hover = 0
				S.fade(sticks[i].shaft, 0.3)
				S.fade(sticks[i].hook, 0.3)
			end
		end, "elfo fine")
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 22,
				pause = 3,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) or (rec.hockeyT and G.now() < rec.hockeyT) then
						return false
					end
					rec.hockeyT = G.now() + 6
					game(me, t, rec)
					return true
				end,
			}
		end,
	}
end
