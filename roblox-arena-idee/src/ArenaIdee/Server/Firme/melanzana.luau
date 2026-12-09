-- MELANZANA (stella H, mischia): le mazzate normali restano. Al primo colpo e poi ogni quinto gridi
-- "PARMIGIANA!" e dal cielo cadono sul nemico, uno alla volta, gli strati del piatto (ognuno col suo
-- cerchio d'avviso): una fetta di melanzana, il sugo, il formaggio. Se lo prendono gli restano impilati
-- in testa come una torre che pesa e rallenta. Poi un ultimo cerchio e "GRATINATA!": la torre prende fuoco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LAYERS = {
		{ c = Color3.fromRGB(110, 50, 140), tx = "FETTA!" },
		{ c = Color3.fromRGB(220, 40, 30), tx = "SUGO!" },
		{ c = Color3.fromRGB(250, 235, 170), tx = "FORMAGGIO!" },
	}
	local FIRE = Color3.fromRGB(255, 130, 40)

	local function parmigiana(ps, item, w)
		local u = ps.unit
		local e = S.enemy(u, 32)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or LAYERS[1].c
		S.say(u.model, "PARMIGIANA!", c1, 1)
		local stack = {}
		-- gli strati in testa seguono il nemico finche' la torre regge
		S.loop(function(dt, t)
			local any = false
			for i = 1, #stack do
				local s = stack[i]
				if s.p.Parent then
					any = true
					if e.alive and s.on then
						s.p.CFrame = CFrame.new(G.pos(e) + UP * (2.8 + i * 0.45)) * CFrame.Angles(0, t * 0.5, math.rad(90))
					end
				end
			end
			return any or t < 2.5
		end, 3.5)

		local function drop(i)
			if not (u.alive and e.alive) then
				return
			end
			local L = LAYERS[i]
			local col = (i == 1) and c1 or L.c
			local P = S.ground(G.pos(e))
			S.warn(P, 3, 0.55, col)
			local slice = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 3.4, 3.4), color = col, life = 3.4 })
			stack[i] = { p = slice, on = false }
			local top, low = P + UP * 16, P + UP * (2.8 + i * 0.45)
			S.anim(0.55, function(a)
				if slice.Parent then
					slice.CFrame = CFrame.new(top:Lerp(low, a * a)) * CFrame.Angles(0, a * 6, math.rad(90))
				end
			end, function()
				if not (u.alive and slice.Parent) then
					return
				end
				S.show("label", P + UP * 5, { tx = L.tx, c = col, size = 0.8 })
				local n = S.hit(u, P, 3, 3 * k, { bag = w, fx = item.fx, knock = 4, slow = 1 + i * 0.4 })
				stack[i].on = n > 0
				if n == 0 then
					slice.CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, 0, math.rad(90))
				end
			end)
		end

		for i = 1, 3 do
			G.after((i - 1) * 0.55, function()
				drop(i)
			end, "melanzana strato")
		end
		-- il forno: ultimo cerchio e fiammata
		G.after(1.65, function()
			if not (u.alive and e.alive) then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, 5, 0.65, FIRE)
			G.after(0.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "GRATINATA!", c = FIRE, size = 1.2 })
				S.show("smoke", P + UP * 3, { c = Color3.fromRGB(90, 80, 80), n = 6, r = 2 })
				S.boom(u, P, 5, 8 * k, { bag = w, fx = item.fx, burn = 1.5, knock = 20, up = 6, c = FIRE })
				for i = 1, #stack do
					local s = stack[i].p
					if s.Parent then
						stack[i].on = false
						S.fly(s, s.Position, s.Position + Vector3.new(math.random(-6, 6), 2, math.random(-6, 6)), 0.5, 4, function()
							S.fade(s, 0.3)
						end, 1)
					end
				end
			end, "melanzana forno")
		end, "melanzana")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not (w and ps.unit and ps.unit.alive) then
				return
			end
			if w.n ~= 1 and w.n % 5 ~= 0 then
				return
			end
			if w.parmUntil and G.now() < w.parmUntil then
				return
			end
			w.parmUntil = G.now() + 5
			parmigiana(ps, item, w)
		end,
	}
end
