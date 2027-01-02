-- APPLAUSO (stella F, arma): l'onda dell'applauso normale resta. Al primo colpo e poi ogni 3 sopra di te
-- si accende l'APPLAUSOMETRO, che si riempie a ogni battito ("CLAP! CLAP! CLAP!"). Quando e' pieno:
-- "BRAVO! BIS!". Dal pubblico invisibile alle tue spalle volano mazzi di rose sul nemico (un cerchio rosa
-- dove cade ognuno) e l'ultimo, enorme, gli piomba in testa in una pioggia di petali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 70)
	local PINK = Color3.fromRGB(255, 120, 170)
	local ROSE = Color3.fromRGB(220, 30, 60)
	local LEAF = Color3.fromRGB(60, 150, 60)

	local function bouquet(u, item, w, from, p, big, k)
		local c = G.fxColor(item.fx, PINK)
		local r = big and 3.5 or 2.5
		local wt = big and 0.8 or 0.6
		S.warn(p, r, wt, c)
		local fl = S.prop("plant", "rose", { ROSE, LEAF }, big and 3 or 1.5)
		S.remove(fl, wt + 1)
		S.fly(fl, from, p + UP * 0.5, wt, big and 12 or 8, function()
			if not u.alive then
				S.remove(fl)
				return
			end
			S.show("confetti", p, { c = ROSE, c2 = PINK, n = big and 24 or 10 })
			if big then
				S.show("label", p + UP * 5, { tx = "BRAVO!", c = GOLD, size = 1.4 })
				S.hit(u, p, r, 8 * k, { knock = 35, stun = 0.8, fx = item.fx, bag = w })
			else
				S.hit(u, p, r, 4 * k, { knock = 15, fx = item.fx, bag = w })
			end
			S.fade(fl, 0.4)
		end, 1)
	end

	local function ovation(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		S.show("meter", u, { tx = "APPLAUSOMETRO", c = GOLD, dur = 0.9 })
		for i = 1, 3 do
			G.after((i - 1) * 0.3, function()
				if u.alive then
					S.say(u.model, "CLAP!", GOLD, 0.3)
					S.show("ring", G.pos(u), { c = GOLD, r = 2 + i, n = 1 })
				end
			end, "applauso clap")
		end
		G.after(0.9, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 32)
			if not e then
				return
			end
			S.show("label", G.pos(u) + UP * 6, { tx = "BRAVO! BIS!", c = GOLD, size = 1.2 })
			S.show("bubble", e, { tx = "PER ME?", c = PINK })
			local p = S.ground(G.pos(e))
			local d = G.flatDir(G.pos(u), p)
			local side = Vector3.new(-d.Z, 0, d.X)
			local from = G.pos(u) - d * 10 + UP * 14
			local spots = { p + side * 2.5, p - side * 2.5, p + d * 2 }
			for i = 1, 3 do
				G.after((i - 1) * 0.25, function()
					if u.alive then
						bouquet(u, item, w, from + side * (i - 2) * 4, S.ground(spots[i]), false, k)
					end
				end, "applauso rose")
			end
			G.after(0.9, function()
				if u.alive and e.alive then
					bouquet(u, item, w, from + UP * 6, S.ground(G.pos(e)), true, k)
				end
			end, "applauso mazzo")
		end, "applauso bis")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			ovation(ps, item, w)
		end,
	}
end
