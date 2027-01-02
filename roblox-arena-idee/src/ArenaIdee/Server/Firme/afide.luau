-- AFIDE (stella N, summon): i sei afidi ciccioni fanno da esca come sempre. Ma gli afidi si moltiplicano
-- a vista d'occhio! Ogni tanto il piu' grosso salta in testa al nemico, "CIAO!", e comincia la conta:
-- "x2!" "x4!" "x8!", e attorno a lui spuntano sempre piu' afidini verdi che gli saltellano intorno e lo
-- rallentano (il cerchio verde e' l'avviso). Quando sono troppi scoppiano tutti insieme in bollicine
-- dolci e appiccicose: "TROPPO DOLCI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIME = Color3.fromRGB(150, 230, 80)
	local SWEET = Color3.fromRGB(255, 230, 140)
	local N = 8

	local function multiply(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or LIME
		local cB = item.colors[2] or Color3.fromRGB(110, 200, 60)
		local c = G.fxColor(item.fx, cA)
		S.hold(me, 3)
		S.say(model, "CIAO!", cA, 0.6)
		local st = { n = 0, pop = false }
		local mama = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.5), color = cA, life = 3, pos = me.pos + UP })
		local kids = {}
		for i = 1, N do
			kids[i] = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.6, 0.8), color = i % 2 == 0 and cA or cB, transp = 1, life = 3 })
		end
		local onHead = false
		S.warn(S.ground(G.pos(t)), 2.6, 0.6, c)
		S.fly(mama, mama.Position, G.pos(t) + UP * ((t.height or 5) * 0.5 + 0.8), 0.4, 4, function()
			onHead = true
		end)
		S.loop(function(dt, tt)
			if not (mama.Parent and t.alive) then
				return false
			end
			local tp = G.pos(t)
			if onHead then
				mama.Position = tp + UP * ((t.height or 5) * 0.5 + 0.8 + math.abs(math.sin(tt * 8)) * 0.3)
			end
			for i = 1, N do
				if i <= st.n and not st.pop then
					local an = i * math.pi * 2 / N + tt * 1.5
					local r = 1.6 + (i % 2) * 0.6
					kids[i].Transparency = 0
					kids[i].Position = tp + Vector3.new(math.cos(an) * r, -1.8 + i * 0.3 + math.abs(math.sin(tt * 10 + i)) * 0.4, math.sin(an) * r)
				end
			end
			return true
		end, 3)
		local counts = { { 0.6, 2, "x2!" }, { 0.85, 4, "x4!" }, { 1.1, 8, "x8!" } }
		for i = 1, 3 do
			local cnt = counts[i]
			G.after(cnt[1], function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				st.n = cnt[2]
				S.show("label", G.pos(t) + UP * (4 + i * 0.5), { tx = cnt[3], c = cA, size = 0.7 + i * 0.15 })
				S.hitOne(me, t, 1 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
			end, "afidi conta")
		end
		local lock
		S.seq({
			{ 1.1, function()
				if t.alive and S.alive(rec) then
					lock = S.ground(G.pos(t))
					S.warn(lock, 3.4, 0.6, c)
					S.say(mama, "SIAMO TROPPI!", cA, 0.5)
				end
			end },
			-- tutti insieme: bollicine dolci
			-- la conta e' partita: il finale arriva anche se intanto la mamma afide e' stata schiacciata
			{ 1.7, function()
				if not (lock and t.alive) then
					return
				end
				st.pop = true
				local Q = t.alive and (G.pos(t) - lock).Magnitude < 4 and S.ground(G.pos(t)) or lock
				for i = 1, N do
					if kids[i].Parent then
						S.fx("pop", { c = SWEET, pos = kids[i].Position, r = 0.8 })
						S.remove(kids[i])
					end
				end
				S.remove(mama)
				S.show("label", Q + UP * 5, { tx = "TROPPO DOLCI!", c = SWEET, size = 1.2 })
				S.show("props", Q + UP * 2, { mode = "ball", c = SWEET, n = 10, size = 0.35 })
				S.hit(me, Q, 3.4, 7 * k, { knock = 20, up = 6, slow = 2, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			-- la conta la fa solo il primo afide (gli altri fanno da esca)
			if rec.units[1] ~= u then
				return
			end
			-- il piu' grosso e ciccione: un po' piu' di vita
			u.maxHp = u.maxHp * 2
			u.hp = u.maxHp
			u.special = {
				every = 8,
				range = 24,
				pause = 2.6,
				fn = function(me, t)
					return multiply(me, t, rec)
				end,
			}
		end,
	}
end
