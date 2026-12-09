-- TORTELLINI (stella K, shoot): la raffica di tortellini a tutta forza resta. Al primo colpo e poi ogni
-- cinque, sotto il nemico si allarga una piscina di brodo fumante (il cerchio d'avviso): "TUTTI IN BRODO!".
-- Dal bordo quattro tortellini saltano come delfini uno dopo l'altro e si tuffano proprio al centro,
-- "SPLASH!" a ogni tuffo. Per finire arriva il TORTELLONE gigante e fa una gran panciata: "SPLASHONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local Z90 = CFrame.Angles(0, 0, math.pi / 2)
	local BROTH = Color3.fromRGB(240, 190, 80)
	local STEAM = Color3.fromRGB(250, 250, 250)

	local function pool(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local cT = item.colors[1] or Color3.fromRGB(250, 225, 140)
		local cF = item.colors[2] or Color3.fromRGB(230, 190, 120)
		local c = G.fxColor(item.fx, BROTH)
		local P = S.ground(G.pos(e))
		local R = 6
		local L = 3.2
		local soup = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = BROTH, transp = 0.25, cf = CFrame.new(P + UP * 0.1) * Z90, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1, 1), color = cF, cf = CFrame.new(P + UP * 0.05) * Z90, life = L })
		S.anim(0.35, function(a)
			local r = 2 * R * S.ease.back(a)
			soup.Size = Vector3.new(0.2, r, r)
			rim.Size = Vector3.new(0.15, r + 1, r + 1)
		end)
		S.say(P + UP * 6, "TUTTI IN BRODO!", c, 0.9)
		S.warn(P, 3.5, 2.0, c)
		S.show("smoke", P + UP, { c = STEAM, n = 5 })
		local function tortello(size)
			local body = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6) * size, color = cT, mat = "Sand", life = L })
			local fold = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2.2, 2.2) * size, color = cF, mat = "Sand", life = L })
			return body, fold
		end
		local function leap(i, size, time, done)
			local body, fold = tortello(size)
			local a0 = i * math.pi / 2 + 0.4
			local from = P + Vector3.new(math.cos(a0), 0, math.sin(a0)) * (R + 1)
			local face = G.flatDir(from, P)
			S.anim(time, function(a)
				local p = from:Lerp(P, a) + UP * ((6 + size * 2) * 4 * a * (1 - a) + 0.5)
				local cf = CFrame.lookAt(p, p + face) * CFrame.Angles(math.pi * (a - 0.5), 0, 0)
				body.CFrame = cf
				fold.CFrame = cf * CFrame.new(0, 0, -0.2 * size)
			end, function()
				S.fade(body, 0.15)
				S.fade(fold, 0.15)
				S.fx("geyser", { c = BROTH, pos = P, r = 1.5 + size })
				done()
			end)
		end
		for i = 1, 4 do
			G.after(0.35 + (i - 1) * 0.28, function()
				leap(i, 1, 0.55, function()
					S.show("label", P + UP * (5 + i * 0.6), { tx = "SPLASH!", c = cT, size = 0.9 })
					if u.alive then
						S.hit(u, P, 3.5, 3 * k, { knock = 3, stun = 0.25, fx = item.fx, bag = w })
					end
				end)
			end, "tortellini")
		end
		S.seq({
			{ 1.6, function()
				S.warn(P, R, 0.85, c)
				S.say(P + UP * 9, "TORTELLONE!", cT, 0.8)
				leap(0, 2.6, 0.85, function()
					S.show("label", P + UP * 8, { tx = "SPLASHONE!", c = c, size = 1.4 })
					S.shake(P, 0.8)
					S.show("props", P + UP, { c = BROTH, n = 12, mode = "ball", dur = 0.7 })
					if u.alive then
						S.hit(u, P, R, 8 * k, { knock = 16, up = 14, fx = item.fx, bag = w })
					end
				end)
			end },
			{ 2.7, function()
				S.fade(soup, 0.4)
				S.fade(rim, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.brodoT or -10) < 3.3 then
				return
			end
			w.brodoT = G.now()
			G.after(0.15, function()
				pool(ps, item, w)
			end, "tortellini")
		end,
	}
end
