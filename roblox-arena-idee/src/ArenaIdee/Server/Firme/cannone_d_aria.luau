-- CANNONE D'ARIA (stella M, shoot): i colpi d'aria compressa che scaraventano restano. Al primo colpo e poi
-- ogni tre il cannone smette di sparare a sbuffi e fa un SOFFIO CONTINUO: sotto il nemico si alza una colonna
-- d'aria azzurra (il cerchio e' l'avviso) e lui ci resta sopra a galleggiare come una pallina leggera sul
-- getto d'aria, "GALLEGGIA!", ballonzolando su e giu' con a fianco una pallina vera che fa lo stesso. Poi il
-- cannone sbuffa a vuoto, "PFF... OPS!", l'aria si ferma e lui ricade giu' di colpo: "TONF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(170, 220, 255)
	local BALL = Color3.fromRGB(250, 250, 245)

	local function float(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		w.ariaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or AIR
		local c = G.fxColor(item.fx, cA)
		G.after(0.1, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 55)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 18))
			local L = 2.8
			local col = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 4.4, 4.4), color = cA, transp = 0.6, life = L, shadow = false,
				cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
			local streaks = {}
			for i = 1, 4 do
				streaks[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 3, 3), color = Color3.new(1, 1, 1), transp = 0.5, life = L, shadow = false })
			end
			local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = BALL, life = L })
			local side = Vector3.new(-S.dir(u, ps.aim).Z, 0, S.dir(u, ps.aim).X)
			-- h = altezza della colonna (0..8), on = il soffio va
			local st = { h = 0, on = true }
			S.loop(function(dt, t)
				if not col.Parent then
					return false
				end
				local h = st.h
				col.Size = Vector3.new(math.max(0.1, h), 4.4, 4.4)
				col.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
				for i = 1, 4 do
					local y = ((t * 7 + i * 2) % 8) * (h / 8)
					streaks[i].CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
					streaks[i].Transparency = st.on and 0.5 or 1
				end
				local bob = st.on and (h * 0.55 + math.sin(t * 6) * 0.6) or math.max(0.6, (ball.Position - P).Y - dt * 25)
				ball.Position = P + side * 2.6 + UP * bob
				return true
			end, L)
			S.warn(P, 2.4, 0.6, c)
			S.say(u.model, "SOFFIO CONTINUO!", cA, 0.6)
			S.anim(0.5, function(a)
				st.h = 8 * S.ease.out(a)
			end)
			-- tre spinte in su: lui resta a galla sul getto
			for i = 1, 3 do
				G.after(0.6 + (i - 1) * 0.4, function()
					if not (u.alive and w.item == item) then
						return
					end
					if i == 1 then
						S.show("label", P + UP * 9, { tx = "GALLEGGIA!", c = cA, size = 1.1 })
					end
					local _, list = S.hit(u, P, 2.4, (i == 1 and 4 or 2) * k, { knock = 0, up = 16, fx = item.fx, bag = bag })
					for j = 1, #list do
						S.status(list[j].u, "lift", 0.45, 1, u)
					end
				end, "cannone d'aria galleggia")
			end
			G.after(1.55, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.say(u.model, "PFF... OPS!", cA, 0.6)
				S.warn(P, 3, 0.6, Color3.fromRGB(255, 120, 80))
			end, "cannone d'aria vuoto")
			G.after(1.85, function()
				st.on = false
				S.anim(0.25, function(a)
					st.h = 8 * (1 - a)
				end)
			end, "cannone d'aria stop")
			G.after(2.2, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.show("label", P + UP * 5, { tx = "TONF!", c = cA, size = 1.2 })
				S.fx("thud", { pos = P, r = 3 })
				S.shake(P, 0.4)
				S.hit(u, P, 3, 7 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = bag })
				S.fade(ball, 0.3)
			end, "cannone d'aria tonf")
		end, "cannone d'aria")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.ariaT or 0) then
				return
			end
			float(ps, item, w)
		end,
	}
end
